# Implementation Roadmap

## Phase 0 — Repository and compatibility audit
- [x] Confirm dedicated repository exists.
- [x] Create isolated feature branch for map foundation.
- [ ] Inspect existing server, BC-MDT, dispatch, and weather integration contracts.
- [ ] Record framework, inventory, database, and permission assumptions before implementation.

## Phase 1 — Verified map data foundation
- [x] Research candidate basemap/postal sources and document licensing/provenance gaps in `docs/MAP-DATA-SOURCE-REVIEW.md`.
- [ ] Select a legally reusable base map/artwork source and record its license (blocked pending upstream image-rights confirmation or an original basemap).
- [ ] Define world-coordinate to map-pixel transform and validate it in-game.
- [x] Define original hybrid grid-and-road postal strategy and proposed regional number bands (`docs/POSTAL-SYSTEM-DESIGN.md`).
- [x] Create an empty, versioned postal register with proposed/reserved bands; no postal points assigned.
- [ ] Establish geographic sector boundaries after basemap coordinate calibration.
- [ ] Author original postal anchors in-game, one region at a time.
- [ ] Verify postal locations against GTA world coordinates and promote only reviewed records.
- [ ] Build districts, streets, highways, landmarks, and service jurisdictions.
- [ ] Add data validation scripts and provenance metadata.

## Phase 2 — Standalone FiveM resource
- [x] Resource manifest, configuration, client/server separation.
- [x] Postal command and nearest-postal lookup engine (awaits verified data).
- [x] NUI map foundation with layer toggles and BCGAMING branding (geographic projection/artwork pending).
- [x] Waypoint callback for known world coordinates.
- [ ] Pan/zoom over the coordinate-aligned geographic artwork, searchable verified datasets, and map legend.
- [ ] Performance checks for large marker sets.

## Phase 3 — Operational layers
- [ ] Traffic and speed-limit zones.
- [ ] Business directory with public/private field separation.
- [ ] Safe/restricted areas and optional server enforcement adapters.
- [ ] Weather and road-condition layer.
- [ ] Building directory and floor maps.

## Phase 4 — Emergency operations
- [ ] LSPD, BCSO, SAHP, and EMS jurisdiction layers.
- [ ] Permission-scoped live calls and unit tracking.
- [ ] Cleanup on call closure, unit status change, and player disconnect.
- [ ] Optional BC-MDT/dispatch adapter with versioned events.

## Phase 5 — Admin editor and release
- [ ] ACE/framework permission checks on the server.
- [ ] Validated create/update/archive workflows.
- [ ] Immutable audit trail for editor changes.
- [ ] Test matrix, installation guide, rollback notes, and release package.
- [ ] Deploy only after explicit approval; no live-server changes during development.

## Definition of done
- Postal and POI coordinates are verified and attributable to a source.
- All requested overlays can be independently enabled/disabled.
- Unauthorized users cannot access editor actions or restricted operational data.
- Missing optional integrations do not crash the resource.
- No existing server resource, database, or repository content is deleted or overwritten.
