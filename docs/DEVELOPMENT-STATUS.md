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

## Not complete yet
- Coordinate-aligned San Andreas base map artwork.
- Verified postal, road, district, landmark, jurisdiction and POI datasets.
- Production search and map projection.
- Full traffic/speed-limit management, business directory workflows, weather/road state feeds, and floor-plan viewer/editor.
- Full polygon editor, edit/archive controls, and durable audit log.
- Staging-server and multiplayer testing.

## Safety
No BC-MDT files, SQL schema, live server resources, or existing databases were changed by this work.
