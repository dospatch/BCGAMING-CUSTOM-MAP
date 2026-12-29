# Integration Contract (Draft)

This document defines intended boundaries; it does not claim that integrations are already connected.

## Resource identity
- Resource name: `bcgaming-map`
- Public commands planned: `/postal`, `/bcmap`
- Optional integrations: BC-MDT, dispatch, weather, business registry.

## Suggested versioned events
- `bcgaming-map:v1:locationShared` — postal, street label, and world coordinates.
- `bcgaming-map:v1:dispatchSnapshot` — active calls and authorized responding units.
- `bcgaming-map:v1:businessDirectoryUpdated` — public business marker changes.
- `bcgaming-map:v1:weatherRoadStateUpdated` — current weather/road hazard state.

All event payloads require server-side validation. Consumers must ignore unknown schema versions.

## Data minimization
- Public map clients receive only public business fields and authorized operational markers.
- Do not send owner license identifiers, private staff notes, or internal dispatch metadata to clients.
- Unit locations are shared only with authorized roles/departments and only while operationally necessary.

## Permission model
- Admin editor: configurable ACE permission (default proposal: `bcgaming.map.admin`).
- Dispatch view: configurable ACE permission (default proposal: `bcgaming.map.dispatch`).
- Department visibility: configurable by server owner.
- These are proposed defaults and must be reviewed against the live server's existing permission model before enabling.

## Failure behavior
- If BC-MDT or dispatch is unavailable, the map continues to operate without live operational data.
- No optional adapter may restart, modify, or delete another resource.
- Integration failures must be logged without exposing secrets or private identifiers.
