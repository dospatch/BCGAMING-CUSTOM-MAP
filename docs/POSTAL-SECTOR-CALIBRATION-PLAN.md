# BCGAMING San Andreas Sector Calibration and Boundary Plan

**Status:** Workflow approved; no sector geometry or postal coordinates have been assigned.
**Coordinate system:** GTA V world X/Y/Z.
**Canonical register:** `resource/bcgaming-map/data/postal-sectors.json`.

## 1. Purpose

This plan defines how BCGAMING will create original geographic sectors without guessing coordinates or importing unverified postal layouts. Geographic sectors organize coverage. Road-aware anchors inside those sectors become the actual postal locations.

## 2. Calibration must happen before sector drawing

A coordinate-aligned map image and a verified world-to-image transform are prerequisites. The project currently has neither a licensed/approved basemap nor a calibrated transform. Do not draw boundaries on an uncalibrated screenshot or use approximate real-world latitude/longitude.

When an original or properly licensed north-up basemap is ready:

1. Record the image dimensions and orientation.
2. Select at least five recognizable control points distributed across the map; use at least three non-collinear points to solve an affine transform.
3. Capture each control point in-game with `/bcmapcoords`; record its GTA X/Y/Z, visible landmark, street/cross street, and screenshot/reference.
4. Match each GTA-world control point to its pixel coordinate on the candidate image.
5. Solve and document the world-to-pixel transform, including axis direction, scale, offsets, and any rotation/shear terms.
6. Reserve separate control points as validation checks. Compare their predicted pixel locations with the observed positions and record residual error.
7. Reject or recalibrate the image if control points do not align consistently. Do not conceal a poor fit by manually nudging individual postal markers.

No image or control-point coordinates are pre-populated in this phase.

## 3. Coordinate capture utility

The development resource now provides `/bcmapcoords` on the client. It prints one JSON object to the F8 console containing:

- GTA world `x`, `y`, and `z` (rounded to three decimals).
- Player heading.
- Current street and crossing street, when available.
- GTA zone code.
- `captureType: candidate-only-not-verified`.

The command is read-only and local to the client. It does not write a file, create a postal, contact the server, or change any live data. Copy the F8 JSON line into a separate working notes file and attach a screenshot/reference. A capture is evidence for review, not proof that a postal is verified.

## 4. Region and sector hierarchy

The proposed region bands remain as recorded in `postals.json`. They are planning areas only; their exact boundaries remain unassigned.

After calibration:

1. Draft contiguous sector polygons in GTA world X/Y coordinates within each region.
2. Use stable sector IDs in the form `<region-id>-<two-digit-sector-number>` (for example, a format illustration only: `los-santos-core-01`).
3. Assign sector numbers in the approved south-to-north order, using west-to-east order within comparable bands.
4. Document coastlines, map edges, inaccessible terrain, overlaps, holes, and any non-contiguous exception.
5. Review sector coverage with the full map visible and inspect each boundary in-game.
6. Record boundary geometry or a versioned geometry reference, ordering rationale, evidence/source, reviewer, and review date.
7. Freeze published sector IDs. A boundary correction must be documented; never silently reuse a retired sector ID for a different area.

The two-digit sector number is metadata and is not embedded in the four-digit postal code. Postal anchor sequences remain region-wide and are allocated after sector order is approved.

## 5. Road-aware postal anchor capture

Within an approved sector, collect candidate anchors in this order:

1. Major highways and primary roads, including safe, accessible junctions and exits.
2. Named secondary roads and important intersections.
3. Public entrances, bridges, trailheads, and useful emergency-response access points.
4. Remote landmarks only where a road-based anchor would leave a meaningful navigation gap.

For each candidate, capture coordinates with `/bcmapcoords`, add a concise location label and field notes, and record a source/reference. Do not allocate a code until its sector and ordering position have been reviewed. Do not place a point in an inaccessible location merely because it is visually prominent on the map.

## 6. Review and verification gates

A sector can move from proposed to reviewed only after:
- Its geometry is based on the calibrated GTA-world coordinate frame.
- Coverage, overlaps, gaps, and boundary exceptions are documented.
- Its region assignment and ordering rationale are reviewed.
- The boundary has been checked in-game and has a named reviewer and date.

A postal anchor can move to verified only after:
- Its road/access description matches the in-game location.
- It is reachable and useful for navigation/dispatch.
- Nearby and adjacent-sector nearest-postal behavior is sensible.
- Duplicate code, duplicate ID, and near-duplicate location checks pass.
- Evidence, source reference, reviewer, notes, and verification date are recorded.

Only `verified: true` records may be returned by the runtime. Candidate captures and draft sectors must not appear as live postals.

## 7. Required sector record fields

Each sector record should contain:

- `id`: stable sector ID.
- `sectorNumber`: two-digit string.
- `label`: player/staff-facing name.
- `status`: proposed, draft, field-check-required, reviewed, or retired.
- `boundary` or `boundaryRef`: reviewed GTA-world X/Y geometry or versioned reference.
- `orderingRationale`: why it appears at that position in the region.
- `sourceRef`: map/control-point/source provenance.
- `reviewer` and `reviewedAt`: review accountability.
- Optional notes for edge cases and access restrictions.

Do not add placeholder coordinates or invented polygon vertices to the canonical register.

## 8. Current milestone and safety

- The canonical sector register intentionally has seven proposed regions with empty sector arrays.
- No sector boundaries, postal codes, or postal coordinates have been assigned.
- The `/bcmapcoords` command is a local read-only capture aid.
- Basemap selection and coordinate calibration remain blocked until map artwork rights and provenance are settled.
- All work stays on `feature/full-san-andreas-map-foundation`.
- No BC-MDT source/schema, live FiveM resource, database, or deployment is changed by this phase.
