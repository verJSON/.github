---
date: 2026-12-16
id: 20261216T222908Z
impact: patch
title: Archive the public Postgres acquisition merge review
---

Archive the four-seat source consensus for [PR #2464](https://github.com/verJSON/.github/pull/2464) in [ADR 0472](../docs/decisions/0472-pg-public-acquisition-merge-arb/README.md), preserving the original chair bytes and the outstanding protected delivery gates.

Archive delivery evidence: promotion cancelled draft run 49922018599; ready run 49922096581 succeeded on the same initial archive head. Canonical admission still refused cancelled hosted/matrix jobs whose ready replacements were skipped. Retain both runs and that refusal, record this correction on a new head while the PR remains ready, and require fresh exact-head CI, independent provenance and receipt-last admission.
