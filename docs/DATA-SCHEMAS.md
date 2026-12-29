# Geographic and operational data schemas

All coordinates use GTA world coordinates (X/Y/Z), not latitude/longitude. A map point is not considered geographically verified merely because it has numeric coordinates.

## Postal dataset

The original BCGAMING postal plan uses a hybrid geographic-grid and road-anchor strategy. See `docs/POSTAL-SYSTEM-DESIGN.md` for proposed regional bands, placement rules, verification gates and rollout. Region bands remain proposals until coordinate calibration and sector mapping are complete.

```json
{
  "schemaVersion": 2,
  "source": null,
  "verification": "design-only-empty",
  "numberingPlan": { "strategy": "hybrid-grid-road", "status": "proposed", "codeLength": 4, "regionBands": [] },
  "postals": [
    { "id": "stable-id", "code": "1234", "regionId": "region-id", "sectorId": "sector-id", "label": "Reviewed location label", "roadName": "Road name", "crossStreet": null, "anchorType": "intersection", "x": 0.0, "y": 0.0, "z": 0.0, "status": "draft", "verified": false, "sourceRef": "source record", "verificationNotes": null, "verifiedAt": null }
  ]
}
```

Do not use the illustrative values above as actual San Andreas locations. Postal codes and coordinates must be authored from reviewed GTA world coordinates and checked in-game. The runtime must continue to ignore every record unless verified is exactly true. Keep code values as strings.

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
