# Postal register backups

This directory contains immutable, dated snapshots of the BCGAMING postal register. Each snapshot preserves the exact canonical `resource/bcgaming-map/data/postals.json` content at a development checkpoint.

## Current baseline

- Current approved empty-register snapshot: `2026-12-29-r1/`.
- The earlier `2026-12-29/` snapshot is retained unchanged for historical audit. It contains the superseded draft numbering proposal and must not be used as the current baseline.
- No snapshot contains assigned postal codes or verified coordinates.

## Rules

- Create a new dated folder before each postal batch or schema/numbering change.
- Include the canonical JSON file and a short change note with date, branch, source commit, author and reason.
- Never edit or overwrite an earlier snapshot.
- Keep a second copy outside the Git working folder (development PC plus a separate trusted backup location).
- Restore only by copying a reviewed snapshot into the canonical data path on the development feature branch.
- Snapshots do not authorize live-server changes or deployment.
