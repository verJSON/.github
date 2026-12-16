---
date: 2026-12-16
issue: 2315
impact: patch
title: Distinguish compatibility package-plan failures without exposing package data
---

Compatibility sandbox acquisition reports fixed reason codes for dpkg status drift, failed apt simulation, removal plans, excessive installs, and invalid plan encoding. Existing rejection rules and secretless diagnostic boundaries remain enforced.

Part of [#2315](https://github.com/verJSON/.github/issues/2315). ADR 0146 records the diagnostic refinement. The original outage recovered on the same pin; these diagnostics improve future retained evidence and do not establish its historical cause.
