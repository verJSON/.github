---
date: 2026-11-30
id: 20261130T114701Z
refs: 1954
title: Require authenticated gateway completion before GitHub Release
impact: patch
---

Require a short-lived signed gateway commit attestation and current protected
policy before publishing a managed snapshot. Verify the tagged Git objects
against the attestation before enabling the GitHub Release write.
