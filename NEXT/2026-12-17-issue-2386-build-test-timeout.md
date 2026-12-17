---
date: 2026-12-17
issue: 2386
impact: minor
title: Allow an opt-in build-test-only job timeout
---

Add numeric `build-test-timeout-minutes` to Node CI. Its default zero preserves
the existing shared timeout; a bounded positive override affects only
`build-test` and stays bound to raw ArtifactSet runtime inputs. Keep setup and
release budgets unchanged. Browser callers can temporarily opt in per leg and
remove the override after hosted evidence confirms the underlying runtime fix.

Keep the deferral report first and run timeout validation only on the existing
eligible execution path, preserving report-only deferred CI.
Use literal ASCII digits in every locale and review the two new canonical and
protected guard inventory entries.
