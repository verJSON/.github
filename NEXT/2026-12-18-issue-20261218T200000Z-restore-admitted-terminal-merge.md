---
date: 2026-12-18
id: 20261218T200000Z
title: Restore the terminal merge behind non-bypass admission
impact: minor
---

Restore the terminal merge App token and merge in `ai-privileged-merge.yml` (ADR 0521, superseding the ADR 0249 hold). The merge runs only after `scripts/assert-mergeable-head.sh` prints `true` for the exact head and the base ref carries only rule kinds that assertion evaluates, and it no longer passes an admin flag. Gate R now also requires the cited archive commit to be reachable from `main` and its slate to record an approving outcome (#2283). Regenerated callers grant `statuses: read`, and the arm bootstrap gains the matching caller template epoch. Refs #1945 and verJSON/verjson-access#90.

The `id` form is used because #1945 already has an unreleased fragment (the ADR 0249 hold), and two fragments for one issue share an identity.
