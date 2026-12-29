# Postal Backup and Change Control

## Canonical source
The canonical development postal register is `resource/bcgaming-map/data/postals.json` on `feature/full-san-andreas-map-foundation`. The geographic sector register is `resource/bcgaming-map/data/postal-sectors.json`.

## Required backup layers
1. **Git history:** every reviewed postal change is committed on the isolated feature branch.
2. **Dated immutable snapshots:** before a postal batch or schema/numbering change, copy the exact current register into `backups/postals/YYYY-MM-DD/postals.json`. Add a sequence suffix if multiple snapshots are created on the same date.
3. **Offline copy:** maintain a dated ZIP or folder copy outside the Git working directory on the development PC and a second trusted backup location. Do not treat the Git clone and its backup folder as two independent backups.

## Snapshot contents
Each snapshot folder must contain:
- Exact `postals.json` and `postal-sectors.json` bytes from the canonical registers at that point.
- A short `README.md` recording snapshot date, branch, source commit, author, reason and verification status.
- Optional validation report for the snapshot.

Never edit or replace historical snapshots. Create a new snapshot for every new checkpoint.

## Change procedure
1. Fetch and inspect the current feature-branch files.
2. Create a dated snapshot before editing.
3. Edit only the canonical postal/sector data and related documentation needed for the approved change.
4. Validate JSON syntax, four-digit string format, unique codes, unique stable IDs, valid region/sector references, coordinate bounds, provenance fields and verified-only promotion.
5. Test nearest-postal behavior against the candidate data in a local/staging environment.
6. Commit canonical data, snapshot and change note together.
7. Keep live server deployment and BC-MDT schema changes disabled unless separately and explicitly approved.

## Recovery
Restore only from a known snapshot or Git commit after confirming its provenance. Restore through a new reviewed commit on the feature branch; do not rewrite branch history or edit a live server file as a recovery shortcut.
