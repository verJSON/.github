---
date: 2026-12-16
id: a1999a01
impact: patch
title: Generate AI protected type-surface callers without changing Authn
---

The canonical protected caller generator gains an explicit AI profile using its Node 26 runtime, baseline package and internal dependency allowlist. The default Authn output remains identical. This is a prerequisite for [verjson-ai#999](https://github.com/verJSON/verjson-ai/issues/999); live credential isolation and workflow provenance remain pending until consumer rollout and ruleset verification.
