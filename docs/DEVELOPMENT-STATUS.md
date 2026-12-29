# Development Status — 0.1.0

## Implemented in this branch
- Standalone FiveM resource manifest and configuration.
- `/bcmap` command and F7 key mapping.
- `/postal` command and nearest-postal lookup engine.
- New read-only client-side `/bcmapcoords` developer command. It prints GTA world X/Y/Z, heading, street/cross-street and zone to F8; it does not write data or assign a postal.
- Empty, explicitly unverified postal dataset; no invented codes or coordinates.
- Original BCGAMING hybrid postal design with R-AAA numbering and proposed regional bands.
- Empty geographic sector register; no boundaries or anchors assigned.
- Dated immutable postal snapshots and documented offline backup procedure; r2 contains both canonical empty registers and recovery notes.
- Coordinate calibration and sector-boundary workflow documented in `docs/POSTAL-SECTOR-CALIBRATION-PLAN.md`.
- First-pass offline postal/sector validation script at `tools/validate_postals.py`.
- Regression test fixtures at `tools/test_validate_postals.py`, including a reviewed-sector verification gate.
- GitHub Actions workflow at `.github/workflows/validate-postals.yml` to validate canonical registers and run regression tests on relevant pushes/pull requests; first hosted run has not yet been confirmed.
- BCGAMING navy/gold NUI map foundation with layer toggles.
- Server-side ACE permission checks for map editor and dispatch viewing.
- Admin creation of POI and zone records with validation and unverified status.
- Optional read-only BC-MDT dispatch adapter for active calls and on-duty units.
- Data file contracts for businesses, roads, buildings, and jurisdictions.

## Postal system decisions (2026-12-29)
- Hybrid approach approved: geographic sectors organize numbering; road/access anchors determine useful postal locations.
- Four-digit structure is `R-AAA`: region digit + three-digit region-wide anchor sequence (sector stored separately).
- Region bands 1–7 are proposed; 8 and 9 remain reserved.
- No postal codes, sector boundaries or coordinates have been assigned. The postal register remains empty and runtime remains verified-only.
- Candidate coordinate capture is available through `/bcmapcoords`; each capture remains unverified until a separate review.
- The r2 snapshot preserves the canonical postal and sector registers together. Keep an additional copy outside the Git working folder and another trusted backup location.
- Initial empty register snapshot is stored under `backups/postals/2026-12-29/`; keep a second copy outside the Git working folder.

## Map source review (2026-12-29)
- Reviewed FiveNet livemap tiles, Oulsen postal map, DevBlocky postal data, VIRUXE GTAV coordinate lookup, Flamm64 world map, and a GTA: San Andreas (wrong game) vector map.
- Added `docs/MAP-DATA-SOURCE-REVIEW.md` with source URLs, declared licenses, provenance concerns, and the next validation sequence.
- No third-party imagery or postal dataset was imported: underlying map-art rights and/or postal-data provenance still need confirmation. `postals.json` remains empty and unverified.
- VIRUXE's Unlicense coordinate lookup is a possible offline QA reference for zone/road checks, not a substitute for calibrated map artwork or roleplay jurisdiction boundaries.

## Not complete yet
- Coordinate-aligned San Andreas base map artwork and calibrated world-to-pixel transform.
- Verified sector boundaries and postal, road, district, landmark, jurisdiction and POI datasets.
- First hosted GitHub Actions validation run (workflow committed; result pending).
- Production search and map projection.
- Full traffic/speed-limit management, business directory workflows, weather/road state feeds, and floor-plan viewer/editor.
- Full polygon editor, edit/archive controls, and durable audit log.
- Staging-server and multiplayer testing.

## Safety
No BC-MDT files, SQL schema, live server resources, or existing databases were changed by this work. No live deployment is authorized or performed.
