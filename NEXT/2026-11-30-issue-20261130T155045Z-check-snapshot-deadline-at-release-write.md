---
date: 2026-11-30
id: 20261130T155045Z
refs: 1954
title: Recheck the snapshot deadline at the GitHub Release write
impact: patch
---

Refuse to start a GitHub Release write if the completion expires while the
publisher looks up the existing Release.
