# Development Status — 0.1.0

## Implemented in this branch
- Standalone FiveM resource manifest and configuration.
- `/bcmap` command and F7 key mapping.
- `/postal` command and nearest-postal lookup engine.
- Empty, explicitly unverified postal dataset; no invented codes or coordinates.
- BCGAMING navy/gold NUI map foundation with layer toggles.
- Server-side ACE permission checks for map editor and dispatch viewing.
- Admin creation of POI and zone records with validation and unverified status.
- Optional read-only BC-MDT dispatch adapter for active calls and on-duty units.
- Data file contracts for businesses, roads, buildings, and jurisdictions.

## Map source review (2026-12-29)
- Reviewed FiveNet livemap tiles, Oulsen postal map, DevBlocky postal data, VIRUXE GTAV coordinate lookup, Flamm64 world map, and a GTA: San Andreas (wrong game) vector map.
- Added `docs/MAP-DATA-SOURCE-REVIEW.md` with source URLs, declared licenses, provenance concerns, and the next validation sequence.
- No third-party imagery or postal dataset was imported: underlying map-art rights and/or postal-data provenance still need confirmation. `postals.json` remains empty and unverified.
- VIRUXE's Unlicense coordinate lookup is a possible offline QA reference for zone/road checks, not a substitute for calibrated map artwork or roleplay jurisdiction boundaries.

## Not complete yet
- Coordinate-aligned San Andreas base map artwork.
- Verified postal, road, district, landmark, jurisdiction and POI datasets.
- Production search and map projection.
- Full traffic/speed-limit management, business directory workflows, weather/road state feeds, and floor-plan viewer/editor.
- Full polygon editor, edit/archive controls, and durable audit log.
- Staging-server and multiplayer testing.

## Safety
No BC-MDT files, SQL schema, live server resources, or existing databases were changed by this work.
