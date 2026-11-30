---
date: 2026-11-30
id: 20261130T015115Z
refs: 1954
title: Use the named nonproduction snapshot broker
impact: patch
---

Serve the broker at nonprod.snapshot.verjson.com and add a hosted demo policy
client that keeps the scoped GitHub token in the policy process and revokes
it when the policy read finishes.
