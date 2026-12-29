# Geographic and operational data schemas

All coordinates use GTA world coordinates (X/Y/Z), not latitude/longitude. A map point is not geographically verified merely because it has numeric coordinates.

## Postal dataset

The original BCGAMING postal plan uses a hybrid geographic-grid and road-anchor strategy. See:
- `docs/POSTAL-SYSTEM-DESIGN.md` for numbering, placement and verification rules.
- `docs/POSTAL-BACKUP-AND-CHANGE-CONTROL.md` for immutable snapshots and recovery.
- `resource/bcgaming-map/data/postal-sectors.json` for the initially empty geographic sector register.

Four-digit codes use the `R-AAA` structure: one region digit and a three-digit region-wide anchor sequence; sector is stored as separate metadata. Store codes as strings. Region/sector geometry must be reviewed before any anchor numbers are assigned.

Postal register example (illustrative only; do not use these values as real San Andreas locations):

```json
{
  "schemaVersion": 2,
  "source": null,
  "verification": "design-only-empty",
  "numberingPlan": {
    "strategy": "hybrid-grid-road",
    "status": "proposed",
    "format": "R-AAA",
    "codeLength": 4,
    "regionBands": [],
    "sectorRegister": "postal-sectors.json",
    "assignmentRule": "region digit + three-digit region-wide sequence allocated in documented geographic-sector order"
  },
  "postals": [
    {
      "id": "stable-id",
      "code": "1037",
      "regionId": "los-santos-core",
      "sectorId": "los-santos-core-03",
      "label": "Reviewed location label",
      "roadName": "Road name",
      "crossStreet": null,
      "anchorType": "intersection",
      "x": 0.0,
      "y": 0.0,
      "z": 0.0,
      "status": "draft",
      "verified": false,
      "sourceRef": "source record",
      "verificationNotes": null,
      "verifiedAt": null
    }
  ]
}
```

The sample code and coordinates are format examples only. Postal codes and coordinates must be authored from reviewed GTA world coordinates and checked in-game. The runtime must continue to ignore every record unless `verified` is exactly `true`.

Run the first-pass offline validator from the repository root with `python tools/validate_postals.py`. It checks register structure, four-digit code format, uniqueness, region/sector references, reserved prefixes, coordinate bounds and required verification metadata. Local execution and automated test fixtures remain pending.

## Postal sector register

`postal-sectors.json` stores region and sector definitions separately from postal anchors. Each populated sector should have a stable ID, region digit/ID, two-digit sector number, display label, boundary geometry or reviewed boundary reference, ordering rationale, status, source/provenance, reviewer and verification date. It currently contains proposed regions with empty sector arrays; no boundaries have been invented.

## Points of interest

`pois.json`: `{ "schemaVersion": 1, "items": [{ "id": "stable-id", "label": "Location name", "category": "hospital|police|fire|tow|landmark|other", "x": 0.0, "y": 0.0, "z": 0.0, "verification": "verified-in-game" }] }`

## Zones

`zones.json`: zone records should ultimately support geometry types `circle` and `polygon`, a label, category, visibility, and optional enforcement policy. The current editor only creates unverified point records; it does not yet create polygon boundaries or enforce safe-zone rules.

## Businesses

`businesses.json`: public fields only — business ID, public name, category, public location, world coordinates, opening state, and verification status. Owner identifiers, private contact details, and staff notes must remain server-side.

## Roads and traffic

`roads.json`: road segment ID, public road name, geometry reference, speed limit, traffic state, temporary closure/hazard, and verification metadata. Speed values must be reviewed against the server's roleplay rules, not assumed from real-world signage.

## Weather and road conditions

`weather.json`: provider name, current server weather state, updated timestamp, and road condition records. Weather must come from the configured FiveM weather resource or an authorized server-side adapter; this project does not assume a public API.

## Buildings and floor plans

`buildings.json`: building ID, public name, exterior coordinates, floors array, and per-floor points of interest. Interior coordinates may use a separate local coordinate frame; document the transform and floor identifier.

## Jurisdictions

`jurisdictions.json`: department ID (LSPD, BCSO, SAHP, EMS), district ID, display name, and reviewed polygon geometry. Do not approximate district boundaries with guessed points.

## Audit

`audit.json` is a bounded, server-written log of admin map item creation. The current foundation keeps the latest 500 entries. Production audit storage should move to a durable server database or protected append-only log before broader editor operations are enabled.
