---
date: 2026-12-17
issue: 2473
impact: patch
title: Finalize owned namespace fixtures after failures and expose method timings
---

Namespace identity fixtures register exact-child reaping, worker shutdown and
complete tool/pwsh ownership restoration before failure can bypass cleanup.
Probe finalizers also close both captured output pipes when communication fails.
Product cleanup observations remain separate from fixture fallback. The hosted
suite reports per-method durations; isolation assertions, observation waits and
job budgets remain unchanged. No parallel execution or timing saving is claimed.

Ownership restoration attempts every registered root and groups failures,
including interruption. Fixture fallback reaps its exact owned child handles;
the existing product assertions continue to verify descendant cleanup.
