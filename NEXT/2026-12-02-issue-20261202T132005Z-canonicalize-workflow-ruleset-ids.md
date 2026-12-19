---
date: 2026-12-02
id: 20261202T132005Z
impact: patch
title: Use canonical ruleset IDs in merge admission
---

Send validated integral workflow ruleset IDs as decimal digits in metadata requests and use the same ID in the detail inventory. This allows jq 1.7.1 to evaluate rules returned with decimal or exponent spellings.

See PR #2345 and ADR 0257.
