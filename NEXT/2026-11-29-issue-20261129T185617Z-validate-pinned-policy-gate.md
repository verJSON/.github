---
date: 2026-11-29
id: 20261129T185617Z
refs: 1954
title: Validate the pinned policy step in generated caller contracts
impact: patch
---

Validate the new policy step directly so historical verification digests
remain independent of the contract pin. Keep off-shard fixture mutations
from obscuring caller diagnostics.
