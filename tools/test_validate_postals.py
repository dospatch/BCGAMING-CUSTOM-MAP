#!/usr/bin/env python3
"""Regression tests for the BCGAMING postal validator.

Run from the repository root:
    python -m unittest tools/test_validate_postals.py
"""
from __future__ import annotations

import copy
import unittest

from tools.validate_postals import validate


def valid_documents():
    postals = {
        "schemaVersion": 2,
        "source": None,
        "verification": "design-only-empty",
        "numberingPlan": {
            "strategy": "hybrid-grid-road",
            "status": "proposed",
            "format": "R-AAA",
            "codeLength": 4,
            "regionBands": [
                {"prefix": "1", "regionId": "los-santos-core", "status": "proposed"},
                {"prefix": "8", "regionId": "transport-corridors-reserved", "status": "reserved"},
                {"prefix": "9", "regionId": "special-purpose-reserved", "status": "reserved"},
            ],
            "sectorRegister": "postal-sectors.json",
            "assignmentRule": "region digit plus region-wide sequence",
        },
        "postals": [],
    }
    sectors = {
        "schemaVersion": 1,
        "status": "draft",
        "coordinateSystem": "gta-world-xyz",
        "regions": [
            {
                "regionDigit": "1",
                "regionId": "los-santos-core",
                "status": "proposed",
                "sectors": [
                    {
                        "id": "los-santos-core-01",
                        "sectorNumber": "01",
                        "label": "Test sector",
                        "status": "reviewed",
                        "boundaryRef": "fixture-only",
                        "orderingRationale": "fixture",
                        "sourceRef": "fixture",
                        "reviewer": "test",
                        "reviewedAt": "2026-01-01",
                    }
                ],
            }
        ],
    }
    return postals, sectors


class PostalValidatorTests(unittest.TestCase):
    def test_empty_unassigned_register_is_valid(self):
        postals, sectors = valid_documents()
        self.assertEqual(validate(postals, sectors), [])

    def test_duplicate_postal_code_is_rejected(self):
        postals, sectors = valid_documents()
        base = {
            "id": "postal-one",
            "code": "1001",
            "regionId": "los-santos-core",
            "sectorId": "los-santos-core-01",
            "status": "draft",
            "verified": False,
        }
        postals["postals"] = [copy.deepcopy(base), {**copy.deepcopy(base), "id": "postal-two"}]
        errors = validate(postals, sectors)
        self.assertTrue(any("duplicate postal code" in error for error in errors))

    def test_reserved_region_code_is_rejected(self):
        postals, sectors = valid_documents()
        postals["postals"] = [{
            "id": "reserved-postal",
            "code": "8001",
            "regionId": "transport-corridors-reserved",
            "sectorId": "los-santos-core-01",
            "status": "draft",
            "verified": False,
        }]
        errors = validate(postals, sectors)
        self.assertTrue(any("reserved region prefix" in error for error in errors))

    def test_cross_region_sector_is_rejected(self):
        postals, sectors = valid_documents()
        postals["postals"] = [{
            "id": "wrong-sector-postal",
            "code": "1001",
            "regionId": "los-santos-core",
            "sectorId": "unknown-sector",
            "status": "draft",
            "verified": False,
        }]
        errors = validate(postals, sectors)
        self.assertTrue(any("unknown sector" in error for error in errors))

    def test_verified_record_requires_coordinates_and_provenance(self):
        postals, sectors = valid_documents()
        postals["postals"] = [{
            "id": "incomplete-verified-postal",
            "code": "1001",
            "regionId": "los-santos-core",
            "sectorId": "los-santos-core-01",
            "status": "verified",
            "verified": True,
        }]
        errors = validate(postals, sectors)
        self.assertTrue(any(".x must be a finite GTA world coordinate" in error for error in errors))
        self.assertTrue(any(".sourceRef is required" in error for error in errors))

    def test_verified_record_requires_reviewed_sector(self):
        postals, sectors = valid_documents()
        sectors["regions"][0]["sectors"][0]["status"] = "proposed"
        postals["postals"] = [{
            "id": "postal-reviewed-gate",
            "code": "1001",
            "regionId": "los-santos-core",
            "sectorId": "los-santos-core-01",
            "status": "verified",
            "verified": True,
            "x": 10.0,
            "y": 20.0,
            "z": 30.0,
            "sourceRef": "test-capture",
            "verificationNotes": "Fixture-only validation test",
            "verifiedAt": "2026-01-01",
        }]
        errors = validate(postals, sectors)
        self.assertTrue(any("requires a reviewed sector" in error for error in errors))

    def test_verified_record_passes_when_sector_reviewed(self):
        postals, sectors = valid_documents()
        postals["postals"] = [{
            "id": "postal-reviewed-pass",
            "code": "1001",
            "regionId": "los-santos-core",
            "sectorId": "los-santos-core-01",
            "status": "verified",
            "verified": True,
            "x": 10.0,
            "y": 20.0,
            "z": 30.0,
            "sourceRef": "test-capture",
            "verificationNotes": "Fixture-only validation test",
            "verifiedAt": "2026-01-01",
        }]
        self.assertEqual(validate(postals, sectors), [])


if __name__ == "__main__":
    unittest.main()
