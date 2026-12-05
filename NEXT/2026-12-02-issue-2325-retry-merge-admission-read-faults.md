---
date: 2026-12-02
issue: 2325
impact: patch
title: Retry merge admission after failed review and rules reads
---

When merge admission cannot read the required review evidence or receives a
malformed rules response, it blocks admission and leaves the head eligible for
the next scheduled sweep.

Validate strict UTF-8 JSON, unique JSON members and consumed review field types before interpreting
a withdrawal, preserving legitimate nullable identity fields as readable refusals.
Local response-file cleanup failures also remain eligible for retry.
Malformed consumed branch-rule and ruleset-detail fields also leave admission
unanswered, while readable empty, changed and undated rules retain their refusals.
Wrong review-resource identities, citation execution failures and intermediate
staging failures also remain unanswered rather than becoming cached refusals.
Preserve exact, already-validated integral review IDs when reserializing decimal
or exponent spellings, so readable withdrawals remain conclusive refusals even
above the floating-point precision boundary.
Declare the unchanged raw-rule validator before branch-path encoding so the
existing static URI guard can see the encoding proof at the rules lookup.

Part of [#2325](https://github.com/verJSON/.github/issues/2325).
