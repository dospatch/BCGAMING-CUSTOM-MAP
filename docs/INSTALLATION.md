# Installation (development foundation)

1. Copy the `resource/bcgaming-map` folder into the FiveM server resources directory.
2. Add `ensure bcgaming-map` to server.cfg after the core server resources.
3. Grant editor access only to trusted staff, for example:
   `add_ace group.admin bcgaming.map.admin allow`
4. To allow dispatch viewing, grant the permission only to approved roles:
   `add_ace group.admin bcgaming.map.dispatch allow`
5. Start with `/bcmap` to open the map shell and `/postal` to test postal lookup.
6. For development coordinate capture, use `/bcmapcoords` while standing at a candidate point. Open F8 and copy the line beginning `[BCGAMING MAP COORD CAPTURE]`. This is a local, read-only candidate capture; it does not create a postal or verify the location.

## Optional BC-MDT dispatch adapter
The adapter is disabled by default. It reads the existing `bc_mdt_calls` and `bc_mdt_units` tables and does not modify them. It requires oxmysql and the existing BC-MDT schema. After testing and reviewing department permissions, set `Config.Integrations.bcmdt = true`.

## Important limitations in this build
- Postal data is intentionally empty. `/postal` will report that no verified dataset is installed.
- The geographic base map artwork and world-to-pixel transform are pending; the NUI shows a clearly labelled foundation screen, not a falsely accurate map.
- The admin editor currently adds POI and zone records; it does not yet provide edit/delete history or polygon drawing.
- Traffic, businesses, weather, and building/floor datasets are schema-ready placeholders, not populated systems.
- Do not deploy to the live server until the resource is tested on a staging server and the geographic data is verified.
