---
date: 2026-12-02
id: 20261202T113306Z
refs: 2325
impact: patch
title: Validate exact admission IDs and preserve receipt fault status
---

Verify that each re-fetched independent-review receipt and citation has the
exact requested numeric ID. Check consumed branch-rule and ruleset IDs for
finite integer values before using them as evidence. Preserve the reviewer permission lookup
fault and invalid-argument usage status when their diagnostics cannot be written.

Part of [#2325](https://github.com/verJSON/.github/issues/2325).
