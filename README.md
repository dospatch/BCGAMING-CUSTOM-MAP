# BCGAMING Custom San Andreas Map

Standalone FiveM navigation and operations-map project for BCGAMING. Target coverage is the entire San Andreas playable map, using a hybrid realistic/tactical visual direction and navy-blue / metallic-gold branding.

## Current development build

The first resource foundation is committed under `resource/bcgaming-map/` on the feature branch.

- [Project specification](docs/PROJECT-SPECIFICATION.md)
- [Implementation roadmap](docs/IMPLEMENTATION-ROADMAP.md)
- [Data schemas and verification rules](docs/DATA-SCHEMAS.md)
- [Integration contract](docs/INTEGRATION-CONTRACT.md)
- [Installation guide](docs/INSTALLATION.md)
- [Development status](docs/DEVELOPMENT-STATUS.md)

## Foundation features implemented
- FiveM resource manifest and standalone configuration.
- `/bcmap` command and F7 key mapping.
- `/postal` nearest-postal lookup engine.
- BCGAMING navy/gold NUI shell with map layer controls.
- Server-side ACE permissions for editor and dispatch viewing.
- Admin creation of POI and zone point records with input validation and a bounded audit log.
- Optional, read-only BC-MDT adapter for active dispatch calls and on-duty unit roster.
- Structured data files for postals, POIs, zones, businesses, roads, buildings, jurisdictions, weather, and audit records.

## Important status notes
This is an early development foundation, **not a finished statewide map or production-ready release**. Postal data is intentionally empty. The coordinate-aligned San Andreas map artwork and world-to-pixel transform are still pending. Traffic, business, weather, jurisdiction, and building datasets are schemas/placeholders until populated and verified. See [Development Status](docs/DEVELOPMENT-STATUS.md).

## Development principles
- Work on feature branches; do not overwrite the default branch without review.
- Preserve existing BCGAMING resources and databases.
- Never mark postal points, POIs, or map artwork as verified until their source and in-game accuracy are checked.
- Keep BC-MDT, dispatch, business, and weather integrations optional and versioned.
- Do not deploy to the live server without explicit approval.
