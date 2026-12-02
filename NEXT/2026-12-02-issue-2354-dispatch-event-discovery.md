---
date: 2026-12-02
issue: 2354
impact: patch
title: Repair dispatch event discovery
---

Discover direct-review dispatches through the workflow listing when GitHub's
event filter omits valid runs. Validate the listing's page and run containers
before requiring an exact, unique initial dispatch.
