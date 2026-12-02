---
date: 2026-12-02
id: 20261202T032746Z
impact: patch
title: Retry merge admission after a failed receipt read
---

When merge admission cannot re-fetch the selected independent-review receipt,
it blocks admission and leaves the head eligible for the next scheduled sweep.

Part of [#2325](https://github.com/verJSON/.github/issues/2325).
