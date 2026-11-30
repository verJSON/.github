---
date: 2026-11-30
id: 20261130T023635Z
refs: 1954
title: Isolate Nexus snapshot tag commitment
impact: patch
---

Add a single-route OCI pilot that makes a Nexus-backed tag visible only after
the publication authority commits its guarded mapping. Preserve a separate
continuity witness for recovery and hold stale restored databases.
