---
date: 2026-12-06
id: 20261206T170000Z
refs: 2359
impact: patch
title: Adopt the explicit public event policy
---

Accept ADR 0386. It adopts ADR 0380's candidate B, three repository Actions policies, as permanent policy in the two public repositories under the required merge gate: `verJSON/.github` first, then `verJSON/verjson-git-runners`. The decision rests on the two owner-authorized trials.

The record does not change any settings itself. Live application happens only in an owner-approved window, using its preflight, guarded rollback, and positive and negative verification. Each application's evidence lands in its own NEXT fragment. Part of #2359.
