---
date: 2026-12-02
id: 20261202T103920Z
refs: 2325
impact: patch
title: Retry merge admission after receipt output I/O fails
---

When Gate R cannot open the verifier's output capture or write the verified
independent-review receipt result, it leaves the evaluation unanswered and
keeps the head eligible for a later sweep. An evaluation fault keeps the same
classification when its diagnostic cannot be written. This follows the
evaluation-fault boundary in [ADR 0257](https://github.com/verJSON/.github/tree/main/docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt).

Part of [#2325](https://github.com/verJSON/.github/issues/2325).
