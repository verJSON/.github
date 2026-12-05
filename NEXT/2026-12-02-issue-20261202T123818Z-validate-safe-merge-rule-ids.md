---
date: 2026-12-02
id: 20261202T123818Z
impact: patch
title: Reject unsafe numeric merge-rule IDs
---

Reject branch-rule and ruleset-detail IDs outside jq's safe integer range before merge admission can use them in metadata requests or equality checks. The assertion reports an evaluation fault for unreadable rule evidence.

See PR #2345 and ADR 0257.
