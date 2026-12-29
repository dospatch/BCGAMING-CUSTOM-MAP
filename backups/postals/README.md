# Postal register backups

This directory contains immutable, dated snapshots of the BCGAMING postal register. Each snapshot preserves the exact canonical `resource/bcgaming-map/data/postals.json` content at a development checkpoint.

## Rules

- Create a new dated folder before each postal batch or schema/numbering change.
- Include the canonical JSON file and a short change note with date, branch, source commit, author and reason.
- Never edit or overwrite an earlier snapshot.
- Keep a second copy outside the Git working folder (development PC plus a separate trusted backup location).
- Restore only by copying a reviewed snapshot into the canonical data path on the development feature branch.
- Snapshots do not authorize live-server changes or deployment.

The dated folders are immutable checkpoints. The latest snapshot is identified in its folder README; an earlier snapshot is retained even if a later design revision supersedes it.
