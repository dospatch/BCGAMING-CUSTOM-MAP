# Geographic and operational data schemas

All coordinates use GTA world coordinates (X/Y/Z), not latitude/longitude. A map point is not considered geographically verified merely because it has numeric coordinates.

## Postal dataset

```json
{
  "schemaVersion": 1,
  "source": "dataset name and source URL",
  "license": "license and attribution",
  "retrievedAt": "YYYY-MM-DD",
  "verification": "verified-in-game",
  "postals": [
    { "code": "postal-code", "x": 0.0, "y": 0.0, "z": 0.0, "verified": true, "sourceRef": "source record" }
  ]
}
```

Do not use the illustrative values above as actual San Andreas locations. Postal codes and coordinates must come from a reviewed dataset and be checked in-game.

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
