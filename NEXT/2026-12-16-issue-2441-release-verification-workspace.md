---
date: 2026-12-16
issue: 2441
impact: patch
title: Remove selection-contract sources before adopter release verification
---

Generated Node, artifact and snapshot release callers remove their selection checkout before the adopter's verification suite, so workspace-wide lint and typecheck no longer inspect contract-owned source fixtures. The optional required-CI assertion still consumes the pinned contract before cleanup.

Part of #2441. ADR 0220 records the correction. Preserve the existing acquisition cleanup, credential isolation and reserved-path guards. Source regression coverage executes the generated suites across hook/default, required-CI and resumed-checkout variants; consumer regeneration is a separate rollout step.
