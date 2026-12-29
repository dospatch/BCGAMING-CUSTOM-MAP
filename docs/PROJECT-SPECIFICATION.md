# BCGAMING Custom San Andreas Map — Project Specification

## Product identity
- Resource/repository: `bcgaming-map` / `BCGAMING-CUSTOM-MAP`
- Coverage: the entire GTA V / San Andreas playable map, including Los Santos, Blaine County, and surrounding regions.
- Visual direction: hybrid cartography — a realistic geographic base with tactical overlays.
- Brand palette: navy blue and metallic gold.
- Compatibility goal: standalone FiveM resource with optional integrations; do not require BC-MDT to run.

## Core map and navigation
- Full-map view with pan, zoom, layer visibility, legend, and location search.
- Original BCGAMING hybrid postal system: geographic grid sectors organize four-digit code bands; each postal anchor is placed at a useful, road-aware access point and verified in GTA world coordinates. Proposed regional bands and reserved ranges are documented in `docs/POSTAL-SYSTEM-DESIGN.md`.
- Postal lookup and nearest-postal display using verified GTA world coordinates; no guessed points or imported unverified data.
- Street and road labels, districts, neighborhoods, landmarks, and highway identifiers.
- GPS waypoint support and location sharing.
- Every postal/POI record must carry provenance and verification status. Do not ship guessed coordinates or placeholder postal codes as verified data.

## Operational overlays
1. Traffic and speed-limit overlays: road segments/zones, posted speed values, closures, and temporary hazards.
2. Player-owned business directory: business name, category, owner identifier (server-side only), public location, hours/status, and map marker. Never expose private owner data to clients.
3. Safe zones and restricted areas: configurable polygons/circles, descriptions, visibility rules, and optional server-side enforcement hooks. The map display alone must not be treated as enforcement.
4. Admin map editor: permission-gated create/update/archive workflows for POIs, zones, business markers, road conditions, and floor plans; audit every change.
5. Live emergency dispatch: opt-in integration for active calls and responding units, with role/department permissions and configurable update intervals.
6. Weather and road conditions: show server weather state and manually/automatically reported road hazards; do not assume a third-party weather API is required.
7. Interior/building floor maps: searchable building directory, floor selector, floor-specific points of interest, entrances/exits, and accessibility notes.

## Emergency-service structure
- Configurable jurisdictions for LSPD, BCSO, SAHP, and EMS.
- District/zone boundaries must be based on reviewed map geometry, not arbitrary guessed coordinates.
- Dispatch call and unit markers must be permission-scoped and removed when no longer active.

## Security and privacy
- All editor writes and sensitive dispatch/business data are server-authoritative.
- Validate all client-supplied IDs, coordinates, strings, and permissions on the server.
- Use ACE/framework permissions configured by the server owner; never trust a client-provided role.
- Keep personal identifiers and internal unit metadata out of public map payloads.
- Rate-limit editor and dispatch events; log administrative changes.
- NUI callbacks must always return a response and be restricted to the owning resource where supported.

## Integration principles
- Standalone operation first.
- Optional adapters for BC-MDT, dispatch, weather, and framework/business resources.
- Use documented exports/events with versioned payloads.
- Missing integrations must degrade gracefully without stopping the map.
- Never edit or replace another BCGAMING resource as part of this project.

## Data quality and testing
- Maintain a source/license note for every imported dataset or map asset.
- Verify postal points and POIs in-game before marking them verified.
- Test nearest-postal edge cases, map boundaries, inaccessible interiors, permission failures, disconnect cleanup, and multiplayer synchronization.
- Keep map artwork and coordinate reference system aligned; do not use decorative artwork as a substitute for geographic accuracy.
