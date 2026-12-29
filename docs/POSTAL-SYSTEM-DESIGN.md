# BCGAMING San Andreas Postal System — Hybrid Design

**Status:** Design approved; coordinate assignment and in-game verification not yet started.  
**Target:** GTA V / FiveM San Andreas world.  
**Number format:** Four numeric digits, displayed as a string so leading zeroes remain possible if the scheme is revised.

## 1. Design decision

BCGAMING will own an original postal dataset and numbering plan. The system uses a geographic grid to organize coverage and road-aware anchors to make each postal useful for navigation and dispatch.

- **Grid responsibility:** organize the map into stable geographic sectors and keep numbering predictable.
- **Road responsibility:** place postal anchors at recognizable, accessible roads, intersections, entrances, trailheads, bridges, and other useful access points.
- **Dispatch responsibility:** make the code short, unambiguous, stable, searchable, and shareable across the map, /postal, BC-MDT and emergency communications.

A postal code is a dispatch/navigation reference anchored to a verified world coordinate. It is not a claim that every point inside a square grid cell is at that exact coordinate.

## 2. Proposed regional number bands

These are reserved planning bands, not live postal assignments. Boundaries must be drawn from GTA world X/Y coordinates after the map coordinate reference is calibrated.

| Leading digit | Planning region | Intended coverage |
|---|---|---|
| 1 | Los Santos core | City neighborhoods and central urban districts |
| 2 | Los Santos outer areas | City edge, port/airport approaches and southern/western outskirts |
| 3 | Western Blaine County | Rural west, Route 1 approaches and western county settlements |
| 4 | Sandy Shores / Alamo Sea | Sandy Shores, shoreline access and nearby desert roads |
| 5 | Eastern Blaine County | Grapeseed and eastern county roads |
| 6 | Northern Blaine County | Paleto Bay and northern settlements |
| 7 | Highlands / wilderness | Mount Chiliad, forests, trails and remote access points |
| 8 | Major transport corridors | Reserved for later highway/rail/bridge corridor references if a separate corridor namespace proves useful |
| 9 | Special-purpose references | Reserved for later approved facilities or operational references; not for ordinary postal points |

Do not assign codes by guessing from these bands. First finalize geographic sector boundaries and the numbering register. If testing shows the bands are too restrictive, revise the proposal before publishing any codes.

## 3. Hybrid placement rules

1. Divide the playable map into documented geographic sectors using GTA world X/Y coordinates.
2. Within each sector, identify named roads, intersections, public access points and useful landmarks.
3. Place a postal anchor on or immediately adjacent to a safe, reachable road/access point whenever possible.
4. For remote areas without roads, use a verified trailhead, landing/access point or clearly described landmark approach.
5. Add another postal only when it materially improves dispatch precision or navigation; do not create dense arbitrary point clusters.
6. Use stable IDs and never silently renumber a published postal. Retire a code with an explicit status and replacement reference if a change is unavoidable.
7. Keep the postal code independent of department jurisdiction. LSPD/BCSO/SAHP/EMS boundaries are separate overlays.
8. A highway corridor may have useful road-specific anchors, but ordinary nearby neighborhood postals remain valid. The reserved 8xxx range is not automatically activated.
9. Postal locations must not be placed inside inaccessible interiors unless the point explicitly represents an interior location and includes building/floor metadata.

## 4. Proposed record structure

Each record should contain:

- code: four-digit string.
- id: stable internal identifier.
- regionId and sectorId: geographic grouping.
- label: concise human-readable location.
- roadName and optional crossStreet: road context.
- anchorType: intersection, road, entrance, landmark, trailhead, bridge, or other reviewed type.
- x, y, z: GTA world coordinates.
- status: draft, field-check-required, verified, or retired.
- verified: true only after the in-game verification checklist passes.
- sourceRef, verificationNotes, and timestamps: provenance and auditability.

Do not expose private player/owner identifiers in public postal records.

## 5. Verification gate

A postal cannot be marked verified until all checks pass:

- Coordinate is within the intended playable map bounds and is not a mistaken latitude/longitude value.
- The location is reachable and its road/landmark description matches what a player sees.
- The in-game position is checked with a FiveM test client and recorded.
- The nearest-postal result is sensible from nearby roads and does not select a distant or inaccessible anchor.
- Duplicate codes and near-duplicate anchors are checked.
- The postal is tested across the boundary with adjacent sectors.
- The record's source, author/reviewer and verification date are recorded.

Initial field-check coverage must include Los Santos, the airport/port approaches, western Blaine County, Sandy Shores, Grapeseed, Paleto Bay, Mount Chiliad and remote wilderness access points.

## 6. Runtime behavior

- /postal with no argument reports the nearest verified postal.
- /postal 1234 (example syntax only) routes to the selected verified postal.
- The nearest-postal HUD displays only verified records.
- The NUI map can filter/search by code, region, sector, road and label.
- Dispatch and BC-MDT use the same canonical four-digit code.
- If no verified postal is within the configured maximum distance, report that no nearby postal is available rather than returning a misleading far-away result.
- Postal data is read-only at runtime for ordinary players. Any future postal editing requires server-side permissions, validation and an audit trail.

## 7. Rollout sequence

1. Approve regional bands and document sector boundary methodology.
2. Calibrate the basemap to GTA world coordinates.
3. Create the sector register and empty postal register.
4. Collect candidate anchors in-game, one region at a time.
5. Review labels, road context, spacing and duplicate codes.
6. Verify each candidate in-game and promote it from draft to verified.
7. Enable /postal, nearest-postal HUD and NUI display only for verified entries.
8. Integrate the canonical postal field into BC-MDT only through a separately reviewed, backward-compatible adapter; do not alter BC-MDT schema as part of postal authoring.

## 8. Explicit non-goals and safety

- No importing unverified community postal JSON as production data.
- No guessed coordinates or fabricated postal labels.
- No automatic renumbering after release.
- No edits to live FiveM resources, BC-MDT files, or database tables during this phase.
- No activation of the reserved 8xxx/9xxx ranges without a separate design review.
- No postal point is treated as a jurisdiction boundary or safe-zone boundary.
