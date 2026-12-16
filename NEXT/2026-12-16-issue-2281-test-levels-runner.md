---
date: 2026-12-16
issue: 2281
refs: 2412
impact: patch
title: Generate the approved untrusted selector for test-level aggregates
---

Generated test-level aggregate jobs use the canonical untrusted runner selector, passing both public and private consumer policy without manual workflow edits. Public pull-request events retain their hosted landing, and the aggregate keeps its existing permissions and result checks.

Part of #2281 and #2412. Contract release and adopter regeneration remain delivery steps. ADR 0238 records the producer correction; this does not change secretless sandbox routing or authorize a self-hosted pool.
