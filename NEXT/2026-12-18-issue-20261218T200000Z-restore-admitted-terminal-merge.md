---
date: 2026-12-18
id: 20261218T200000Z
title: Restore the terminal merge behind non-bypass admission
impact: minor
---

Restore the terminal merge App token and merge in `ai-privileged-merge.yml`. The merge now runs only after `scripts/assert-mergeable-head.sh` prints `true` for the exact head (ADR 0269 Decision 2), and it no longer passes an admin flag. This lifts the ADR 0249 hold for callers that re-pin to this revision. Regenerated callers grant `statuses: read`. Refs #1945 and verJSON/verjson-access#90.
