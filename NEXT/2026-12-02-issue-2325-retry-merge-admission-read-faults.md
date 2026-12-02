---
date: 2026-12-02
issue: 2325
impact: patch
title: Retry merge admission after failed review and rules reads
---

When merge admission cannot read the required review evidence or receives a
malformed rules response, it blocks admission and leaves the head eligible for
the next scheduled sweep.

Validate strict UTF-8 JSON and consumed review field types before interpreting
a withdrawal, preserving legitimate nullable identity fields as readable refusals.
Local response-file cleanup failures also remain eligible for retry.

Part of [#2325](https://github.com/verJSON/.github/issues/2325).
