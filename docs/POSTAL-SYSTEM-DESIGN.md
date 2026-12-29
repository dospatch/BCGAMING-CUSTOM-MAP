# BCGAMING San Andreas Postal System — Hybrid Design

**Status:** Design approved; sector boundaries and coordinate assignment remain pending.  
**Target:** GTA V / FiveM San Andreas world.  
**Number format:** Four numeric digits, stored and displayed as strings.

## 1. Design decision

BCGAMING owns an original postal dataset and numbering plan. The system uses a geographic grid to organize coverage and road-aware anchors to make each postal useful for navigation and dispatch.

- **Grid responsibility:** organize coverage into stable geographic regions and sectors.
- **Road responsibility:** place anchors at recognizable, accessible roads, intersections, entrances, trailheads, bridges, and useful landmarks.
- **Dispatch responsibility:** keep codes short, unambiguous, stable, searchable, and shareable across the map, /postal, BC-MDT and emergency communications.

A postal is a dispatch/navigation reference anchored to a verified world coordinate. It is not a claim that every point inside a grid cell is at that exact coordinate.

## 2. Four-digit numbering structure

The four digits follow this structure: **R-AAA** (stored without separators).

- **R — Region digit:** identifies the broad planning region.
- **AAA — Region-wide anchor sequence:** identifies a useful road/access anchor within the region. The sector remains explicit metadata on the postal record; it is not encoded into the four-digit code.

Example only: `1037` would mean region 1 and region-wide anchor sequence 037. Its sector is recorded separately in the postal record. This is a format illustration, not an assigned postal.

Sector IDs are stable once published. Sector numbering is assigned after boundaries are drawn, using a documented south-to-north progression and west-to-east ordering within comparable bands. Postal sequence numbers are allocated region-wide by traversing sectors in that order; within each sector, anchors follow a reviewed road/access sequence: primary roads and major junctions first, then secondary roads and named access points. Do not infer a sector or exact location from the code alone.

The three-digit sequence supports up to 999 anchors per region. If a region approaches capacity, review the numbering plan before assigning further codes; never silently overflow or renumber published codes.

## 3. Proposed regional number bands

These are planning bands, not live postal assignments. Boundaries must be drawn from GTA world X/Y coordinates after coordinate calibration.

| Region digit | Region ID | Intended coverage |
|---|---|---|
| 1 | los-santos-core | City neighborhoods and central urban districts |
| 2 | los-santos-outer | City edge, port/airport approaches and southern/western outskirts |
| 3 | western-blaine-county | Rural west, Route 1 approaches and western county settlements |
| 4 | sandy-shores-alamo-sea | Sandy Shores, shoreline access and nearby desert roads |
| 5 | eastern-blaine-county | Grapeseed and eastern county roads |
| 6 | northern-blaine-county | Paleto Bay and northern settlements |
| 7 | highlands-wilderness | Mount Chiliad, forests, trails and remote access points |
| 8 | reserved-transport-corridors | Reserved; not active unless a separate corridor namespace is approved |
| 9 | reserved-special-purpose | Reserved; not active for ordinary postal points |

The proposed region bands are mirrored in `resource/bcgaming-map/data/postals.json`. Do not assign codes by guessing from these bands. Finalize the regional and sector geometry before creating candidate anchors.

## 4. Hybrid placement rules

1. Divide playable coverage into documented geographic sectors using GTA world X/Y coordinates.
2. Keep sectors contiguous and avoid overlaps/gaps where practical; document coastlines, inaccessible terrain and map-edge exceptions.
3. Within each sector, identify named roads, intersections, public access points and useful landmarks.
4. Place an anchor on or immediately adjacent to a safe, reachable road/access point whenever possible.
5. For remote areas without roads, use a verified trailhead, landing/access point or clearly described landmark approach.
6. Add another postal only when it materially improves dispatch precision or navigation; do not create dense arbitrary point clusters.
7. Never silently renumber a published postal. Retire a code with an explicit status and replacement reference if a change is unavoidable.
8. Keep postal codes independent of LSPD/BCSO/SAHP/EMS jurisdictions. Jurisdictions are separate overlays.
9. Highway anchors may be included in their geographic sector. The reserved 8xxx range is not automatically activated.
10. Do not place postal points inside inaccessible interiors unless the point explicitly represents an interior and includes building/floor metadata.

## 5. Sector register and record structure

The sector register is `resource/bcgaming-map/data/postal-sectors.json`. It begins empty and is populated only after map calibration and sector-boundary review. Each sector should record a stable ID, region digit, sector number, label, boundary geometry reference, ordering rationale, status, source/provenance, reviewer and verification date.

Each postal record should contain:

- `code`: four-digit string in R-AAA format (region digit + three-digit region-wide sequence).
- `id`: stable internal identifier.
- `regionId` and `sectorId`: geographic grouping.
- `label`: concise human-readable location.
- `roadName` and optional `crossStreet`: road context.
- `anchorType`: intersection, road, entrance, landmark, trailhead, bridge, or another reviewed type.
- `x`, `y`, `z`: GTA world coordinates.
- `status`: draft, field-check-required, verified, or retired.
- `verified`: true only after the in-game verification checklist passes.
- `sourceRef`, `verificationNotes`, author/reviewer and timestamps: provenance and auditability.

Do not expose private player/owner identifiers in public postal records. Codes remain strings so formatting is preserved.

## 6. Verification gate

A postal cannot be marked verified until all checks pass:

- Coordinates are GTA world X/Y/Z values, within intended playable bounds, not latitude/longitude.
- The location is reachable and its road/landmark description matches what a player sees.
- The in-game position is checked with a FiveM test client and recorded.
- The nearest-postal result is sensible from nearby roads and does not select a distant or inaccessible anchor.
- Duplicate codes and near-duplicate anchors are checked.
- The postal is tested across adjacent sector boundaries.
- Source, author/reviewer, verification notes and date are recorded.

Initial field-check coverage must include Los Santos, airport/port approaches, western Blaine County, Sandy Shores, Grapeseed, Paleto Bay, Mount Chiliad and remote wilderness access points.

## 7. Runtime behavior

- `/postal` with no argument reports the nearest verified postal.
- `/postal 1234` (syntax illustration only) selects/routes to a verified postal.
- HUD and NUI display only verified records.
- Search/filter supports code, region, sector, road and label.
- Dispatch and BC-MDT use the same canonical four-digit string.
- If no verified postal is within the configured maximum distance, report no nearby postal rather than returning a misleading far-away result.
- Postal data is read-only at runtime for ordinary players. Any future postal editing requires server-side permissions, validation and audit history.

## 8. Backup and change control

The canonical live-development register is `resource/bcgaming-map/data/postals.json`. Before each batch of postal assignments or any schema/numbering change:

1. Copy the current register byte-for-byte into `backups/postals/YYYY-MM-DD/postals.json` (add a sequence suffix if more than one snapshot is made that day).
2. Record the reason, author, branch and source commit in a companion `README.md` or change note.
3. Validate JSON, unique codes, unique stable IDs, valid region/sector references and the verified-only runtime rule.
4. Commit the canonical data and its dated snapshot together on the feature branch.
5. Keep an additional offline copy outside the Git working folder (for example, a dated ZIP on the development PC and a second trusted backup location). Git history is useful recovery, but is not the only backup.
6. Never edit historical snapshots to match later data. Create a new snapshot instead.

No snapshot or postal change authorizes a live-server deployment. Restore from a snapshot only through a reviewed commit on the development branch.

## 9. Rollout sequence

1. Approve the hybrid numbering structure and proposed region bands.
2. Calibrate the basemap to GTA world coordinates.
3. Draw and review geographic sector boundaries; populate the sector register.
4. Collect candidate anchors in-game, one region/sector at a time.
5. Review labels, road context, spacing and duplicate codes.
6. Verify each candidate in-game and promote it from draft to verified.
7. Enable /postal, nearest-postal HUD and NUI display only for verified entries.
8. Integrate the canonical postal field into BC-MDT only through a separately reviewed, backward-compatible adapter; do not alter BC-MDT schema during postal authoring.

## 10. Explicit non-goals and safety

- No importing unverified community postal JSON as production data.
- No guessed coordinates or fabricated postal labels.
- No automatic renumbering after release.
- No edits to live FiveM resources, BC-MDT files, or database tables during this phase.
- No activation of reserved 8xxx/9xxx ranges without a separate design review.
- No postal point is treated as a jurisdiction boundary or safe-zone boundary.
