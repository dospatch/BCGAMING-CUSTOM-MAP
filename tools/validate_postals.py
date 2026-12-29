#!/usr/bin/env python3
"""Validate the BCGAMING custom postal and sector JSON registers.

Run from the repository root:
    python tools/validate_postals.py
Optional paths:
    python tools/validate_postals.py --postals path/to/postals.json --sectors path/to/postal-sectors.json
"""
from __future__ import annotations

import argparse
import json
import math
import re
import sys
from pathlib import Path

CODE_RE = re.compile(r"^[0-9]{4}$")
SECTOR_RE = re.compile(r"^[0-9]{2}$")
VALID_POSTAL_STATES = {"draft", "field-check-required", "verified", "retired"}
MAX_WORLD_COORD = 10000.0


def load_json(path: Path, errors: list[str]):
    try:
        with path.open("r", encoding="utf-8") as handle:
            return json.load(handle)
    except FileNotFoundError:
        errors.append(f"{path}: file not found")
    except json.JSONDecodeError as exc:
        errors.append(f"{path}:{exc.lineno}:{exc.colno}: invalid JSON: {exc.msg}")
    except OSError as exc:
        errors.append(f"{path}: cannot read file: {exc}")
    return None


def is_world_number(value) -> bool:
    return (
        isinstance(value, (int, float))
        and not isinstance(value, bool)
        and math.isfinite(value)
        and abs(float(value)) <= MAX_WORLD_COORD
    )


def validate(postals_doc, sectors_doc) -> list[str]:
    errors: list[str] = []
    if not isinstance(postals_doc, dict):
        return ["postal register must contain a JSON object"]
    if not isinstance(sectors_doc, dict):
        return ["sector register must contain a JSON object"]

    if postals_doc.get("schemaVersion") != 2:
        errors.append("postal register schemaVersion must be 2")
    plan = postals_doc.get("numberingPlan")
    if not isinstance(plan, dict):
        errors.append("numberingPlan must be an object")
        plan = {}

    if plan.get("strategy") != "hybrid-grid-road":
        errors.append("numberingPlan.strategy must be 'hybrid-grid-road'")
    if plan.get("format") != "R-AAA" or plan.get("codeLength") != 4:
        errors.append("numbering plan must declare four-digit R-AAA format")

    bands = plan.get("regionBands")
    if not isinstance(bands, list):
        errors.append("numberingPlan.regionBands must be an array")
        bands = []

    band_by_digit = {}
    band_by_id = {}
    for index, band in enumerate(bands):
        if not isinstance(band, dict):
            errors.append(f"regionBands[{index}] must be an object")
            continue
        digit, region_id = band.get("prefix"), band.get("regionId")
        if not isinstance(digit, str) or not re.fullmatch(r"[1-9]", digit):
            errors.append(f"regionBands[{index}].prefix must be a single digit 1-9")
            continue
        if digit in band_by_digit:
            errors.append(f"duplicate region prefix: {digit}")
        band_by_digit[digit] = band
        if not isinstance(region_id, str) or not region_id:
            errors.append(f"regionBands[{index}].regionId must be a non-empty string")
        elif region_id in band_by_id:
            errors.append(f"duplicate regionId in regionBands: {region_id}")
        else:
            band_by_id[region_id] = band
        state = band.get("status")
        if digit in {"8", "9"} and state != "reserved":
            errors.append(f"reserved region {digit} must remain status='reserved'")

    if sectors_doc.get("schemaVersion") != 1:
        errors.append("sector register schemaVersion must be 1")
    if sectors_doc.get("coordinateSystem") != "gta-world-xyz":
        errors.append("sector register coordinateSystem must be 'gta-world-xyz'")

    sector_by_id = {}
    region_digits_seen = set()
    regions = sectors_doc.get("regions")
    if not isinstance(regions, list):
        errors.append("sector register regions must be an array")
        regions = []

    for region_index, region in enumerate(regions):
        if not isinstance(region, dict):
            errors.append(f"regions[{region_index}] must be an object")
            continue
        digit, region_id = region.get("regionDigit"), region.get("regionId")
        if not isinstance(digit, str) or not re.fullmatch(r"[1-7]", digit):
            errors.append(f"regions[{region_index}].regionDigit must be a proposed region digit 1-7")
            continue
        if digit in region_digits_seen:
            errors.append(f"duplicate regionDigit in sector register: {digit}")
        region_digits_seen.add(digit)
        band = band_by_digit.get(digit)
        if not band or band.get("regionId") != region_id:
            errors.append(f"sector region {digit}/{region_id} does not match postal regionBands")
        sectors = region.get("sectors")
        if not isinstance(sectors, list):
            errors.append(f"regions[{region_index}].sectors must be an array")
            continue
        used_numbers = set()
        for sector_index, sector in enumerate(sectors):
            label = f"regions[{region_index}].sectors[{sector_index}]"
            if not isinstance(sector, dict):
                errors.append(f"{label} must be an object")
                continue
            sector_id = sector.get("id")
            number = sector.get("sectorNumber")
            if not isinstance(number, str) or not SECTOR_RE.fullmatch(number):
                errors.append(f"{label}.sectorNumber must be a two-digit string")
                continue
            if number in used_numbers:
                errors.append(f"duplicate sector number {digit}{number} in region {region_id}")
            used_numbers.add(number)
            if not isinstance(sector_id, str) or not sector_id:
                errors.append(f"{label}.id must be a non-empty stable identifier")
            elif sector_id in sector_by_id:
                errors.append(f"duplicate sector ID: {sector_id}")
            else:
                sector_by_id[sector_id] = {
                    "regionDigit": digit,
                    "regionId": region_id,
                    "sectorNumber": number,
                    "status": sector.get("status"),
                }

    records = postals_doc.get("postals")
    if not isinstance(records, list):
        errors.append("postals must be an array")
        records = []

    codes_seen, ids_seen = set(), set()
    for index, record in enumerate(records):
        label = f"postals[{index}]"
        if not isinstance(record, dict):
            errors.append(f"{label} must be an object")
            continue

        code, record_id = record.get("code"), record.get("id")
        if not isinstance(code, str) or not CODE_RE.fullmatch(code):
            errors.append(f"{label}.code must be a four-digit string")
            continue
        if code in codes_seen:
            errors.append(f"duplicate postal code: {code}")
        codes_seen.add(code)

        if code[0] in {"8", "9"}:
            errors.append(f"{label}.code uses reserved region prefix {code[0]}")
        band = band_by_digit.get(code[0])
        if not band:
            errors.append(f"{label}.code references unknown region digit {code[0]}")
        elif record.get("regionId") != band.get("regionId"):
            errors.append(f"{label}.regionId does not match code region digit")

        sector_id = record.get("sectorId")
        sector = sector_by_id.get(sector_id) if isinstance(sector_id, str) else None
        if not sector:
            errors.append(f"{label}.sectorId references unknown sector: {sector_id}")
        elif sector["regionDigit"] != code[0]:
            errors.append(f"{label}.sectorId must belong to the region encoded by the postal code")

        if not isinstance(record_id, str) or not record_id:
            errors.append(f"{label}.id must be a non-empty stable identifier")
        elif record_id in ids_seen:
            errors.append(f"duplicate postal ID: {record_id}")
        else:
            ids_seen.add(record_id)

        state = record.get("status")
        if not isinstance(state, str) or state not in VALID_POSTAL_STATES:
            errors.append(f"{label}.status must be one of {sorted(VALID_POSTAL_STATES)}")
        verified = record.get("verified")
        if not isinstance(verified, bool):
            errors.append(f"{label}.verified must be a boolean")
        if verified is True and state != "verified":
            errors.append(f"{label}: verified=true requires status='verified'")
        if state == "verified" and verified is not True:
            errors.append(f"{label}: status='verified' requires verified=true")
        if verified is True:
            if sector and sector.get("status") != "reviewed":
                errors.append(f"{label}: verified postal requires a reviewed sector")
            for field in ("sourceRef", "verificationNotes", "verifiedAt"):
                if not isinstance(record.get(field), str) or not record[field].strip():
                    errors.append(f"{label}.{field} is required for a verified postal")
            for axis in ("x", "y", "z"):
                if not is_world_number(record.get(axis)):
                    errors.append(f"{label}.{axis} must be a finite GTA world coordinate within +/-{MAX_WORLD_COORD:g}")

    return errors


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--postals", type=Path, default=Path("resource/bcgaming-map/data/postals.json"))
    parser.add_argument("--sectors", type=Path, default=Path("resource/bcgaming-map/data/postal-sectors.json"))
    args = parser.parse_args()

    errors: list[str] = []
    postals_doc = load_json(args.postals, errors)
    sectors_doc = load_json(args.sectors, errors)
    if not errors:
        errors.extend(validate(postals_doc, sectors_doc))

    if errors:
        print("POSTAL VALIDATION FAILED")
        for error in errors:
            print(f"- {error}")
        return 1

    count = len(postals_doc.get("postals", []))
    verified = sum(1 for item in postals_doc.get("postals", []) if item.get("verified") is True)
    sector_count = sum(len(region.get("sectors", [])) for region in sectors_doc.get("regions", []))
    print(f"POSTAL VALIDATION PASSED: {count} postal records ({verified} verified), {sector_count} sectors.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
