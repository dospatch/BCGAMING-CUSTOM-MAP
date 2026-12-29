# Map Data and Licensing Source Review

**Review date:** 2026-12-29  
**Project:** BCGAMING Custom San Andreas Map  
**Scope:** GTA V / FiveM (Southern San Andreas), not the separate GTA: San Andreas game map.

## Decision summary

No third-party map artwork or postal JSON has been copied into this repository in this review. The candidates below are useful research references, but the available evidence does not yet establish a clean, complete chain of rights for every underlying map image and data asset. The project will keep its postal dataset empty and its geographic basemap disabled until the source and coordinate registration are validated.

## Candidate review

### 1. FiveNet livemap tiles — best technical reference; rights clarification still required

- Repository: https://github.com/fivenet-app/livemap-tiles
- License declared by repository: Apache-2.0.
- README says the tiles are generated from the Virus_City Postal Code Map and DLK HD Atlas Map, and credits both upstream creators.
- It provides ready-made Leaflet tile pyramids for postal and satellite styles.
- The repository's Apache-2.0 declaration is useful, but the README identifies third-party source artwork. Before copying or redistributing the raster tiles, confirm the upstream map-image permissions cover this use. Do not treat the code/repository license alone as conclusive proof that every underlying image is independently licensed.
- Status: **reference only; not imported**.

### 2. Oulsen satellite/postal map — useful matching postal reference; not selected as basemap

- Repository: https://github.com/Oulsen/oulsen_satmap
- The author says the custom postals, road names, road signs and POIs are their work and that the files are released for the community to use and modify.
- The README also says the satellite base image came from a separate GTAForums high-resolution map release. That upstream image's rights need separate confirmation.
- The repository was archived on 2025-11-28.
- Its matching postal JSON is potentially useful for comparison, but must not be mixed with a different postal-map artwork or treated as verified without coordinate spot-checks.
- Status: **comparison candidate only; no files imported**.

### 3. DevBlocky nearest-postal data — useful candidate dataset; data rights/provenance unresolved

- Repository: https://github.com/DevBlocky/nearest-postal
- The repository's script is MIT licensed and documents three supported postal map variants: new, old and OCRP.
- new-postals.json contains GTA world-coordinate X/Y values and postal labels. The README associates it with the “New and Improved Postals” map.
- The MIT license clearly covers the repository software; it does not explicitly identify a separate license or source provenance for each postal data file. Treat the JSON as a comparison/reference dataset until that is clarified.
- Postal labels are map-specific. A valid-looking coordinate is not enough: the dataset must match the chosen artwork and pass representative in-game checks across Los Santos, Blaine County and the northern map.
- Status: **comparison candidate only; not imported**.

### 4. VIRUXE GTAV Coordinate Lookup — useful offline validation tool reference

- Repository: https://github.com/VIRUXE/gtav-coordinate-lookup
- License declared: Unlicense.
- The project resolves GTA V world X/Y/Z to zone names, nearby roads and intersections, using data attributed in its README to DurtyFree GTA V data dumps.
- This can help audit candidate coordinates and cross-check road/zone labels. It is not a basemap image, a postal dataset, or a source of police/EMS jurisdiction boundaries.
- Closest-road results must be distance-filtered; a mathematically nearest road can still be far away.
- Status: **validation-tool candidate; not imported or executed**.

### 5. Flamm64 GTA V World Map — not selected

- Repository: https://github.com/Flamm64/GTA-V-World-Map
- README describes map tiles based on the Google Maps API and a permissive author note allowing modified redistribution.
- Because the repository explicitly credits Google Maps API imagery, the underlying imagery's separate terms and redistribution rights need review. The project will not copy these tiles based solely on the repository author's note.
- Status: **not selected**.

### 6. Toliak San-Andreas vector map — wrong game/map scope

- Repository: https://github.com/Toliak/San-Andreas-vector-map
- Declares Apache-2.0 and contains an editable SVG road/rail map.
- It represents the separate GTA: San Andreas game map, not the GTA V / FiveM Southern San Andreas world required here.
- Status: **rejected for this project**.

## Data integrity rules

1. Keep all project coordinates in GTA world units (X/Y/Z); do not convert to latitude/longitude for the game map.
2. Never combine postal labels from one postal map with another map image unless every point has been reconciled.
3. Keep postals.json empty until source, matching artwork, schema conversion and validation are complete.
4. Record dataset URL, author, license, revision/commit, retrieval date, transformation steps and verification status.
5. Validate candidate points in-game at multiple separated locations: Los Santos, west/east Blaine County, Sandy Shores, Paleto Bay, Mount Chiliad and the airport.
6. Use the in-game map coordinate transform only after calibration against multiple known control points. Do not use an assumed linear transform or visually guessed bounds.
7. Do not infer LSPD, BCSO, SAHP or EMS jurisdictions from postal regions, map labels or GTA zone bounding boxes. Those are separate BCGAMING roleplay boundaries requiring review.

## Recommended next implementation sequence

1. Confirm a basemap whose underlying artwork permissions explicitly allow the intended use, or commission/create an original BCGAMING-styled vector basemap from independently usable source data.
2. Build a small coordinate calibration fixture using at least 6 well-separated control points and record residual error.
3. Select one postal scheme only after the map/artwork pairing is settled; compare candidate JSONs without copying them into production data.
4. Create a provenance-aware import/validation script that rejects duplicate postal codes, missing coordinates, out-of-bounds points and unverified records.
5. Populate roads/POIs from separately reviewed sources and verify them in-game before enabling display.

## Review outcome

This review intentionally makes no data import and no live-server changes. The current empty/unverified postal file remains the safe state.
