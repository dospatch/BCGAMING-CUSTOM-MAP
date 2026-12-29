# BCGAMING Custom San Andreas Map

Standalone FiveM map/navigation resource for BCGAMING. The target is full San Andreas coverage with a hybrid realistic/tactical presentation and navy-blue / metallic-gold branding.

## Included in this foundation branch
- [Project specification](docs/PROJECT-SPECIFICATION.md)
- [Implementation roadmap](docs/IMPLEMENTATION-ROADMAP.md)
- [Integration contract](docs/INTEGRATION-CONTRACT.md)
- [Map data sourcing and verification rules](data/README.md)

## Planned features
- Verified statewide postal codes, roads, streets, districts, landmarks, and GPS lookup.
- LSPD, BCSO, SAHP, and EMS jurisdiction layers.
- Traffic and speed-limit overlays.
- Player-owned business directory.
- Safe zones and restricted areas.
- Permission-controlled admin map editor with audit history.
- Live, permission-scoped emergency dispatch and unit tracking.
- Weather and road-condition overlays.
- Building/interior directory with floor maps.
- Optional BC-MDT and dispatch integrations.

## Current status
This branch currently records the approved product scope, security boundaries, data-quality requirements, and implementation plan. It is **not yet a finished or installable FiveM resource**. No live server files or databases have been changed.

## Development principles
- Work on feature branches; do not overwrite the default branch without review.
- Preserve existing BCGAMING resources and databases.
- Never mark postal points or map artwork as verified until their source and in-game accuracy are checked.
- Keep BC-MDT, dispatch, business, and weather integrations optional and versioned.
- Do not deploy to the live server without explicit approval.
