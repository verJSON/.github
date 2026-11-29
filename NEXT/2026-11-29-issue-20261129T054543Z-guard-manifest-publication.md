---
date: 2026-11-29
id: 20261129T054543Z
refs: 1954
title: Guard snapshot manifest publication at the write boundary
impact: patch
---

Use a durable manifest store to test receipt freshness, policy generation,
and claim ownership in the same write that commits the publication. Part of #1954.
