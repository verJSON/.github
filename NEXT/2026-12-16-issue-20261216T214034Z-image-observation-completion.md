---
date: 2026-12-16
id: 20261216T214034Z
impact: patch
title: Reevaluate merge admission after public-image observations complete
---

Register the branch-scoped public-image observation workflow as a merge-admission completion trigger, so its reported pull-request check participates in the existing reevaluation contract.

Part of PR #2464. The existing derived coverage test first rejected the missing workflow name in hosted CI and locally, then passed after registration. ADR 0260 records the invariant correction; required checks and approval semantics remain unchanged.
