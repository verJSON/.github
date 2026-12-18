---
date: 2026-12-18
id: 20261218T190000Z
title: Propose the ARB-gated merge App
impact: minor
---

Propose ADR 0514: a dedicated, non-bypass `verjson-merge-gate` App squash-merges ARB-approved pull requests at their exact head once every existing gate passes, the archived slate binds that head and is reachable from `main`, and no Tier C path changes. Its key lives only in this repository's main-only `merge-gate-app` environment. Inert until the owner creates the App and the environment (verJSON/verjson-access#90).

`arb-consensus-citation.sh` gains an output-only evidence file; `app-key-environment.yml` and the inline copy in `gate-rearm.yml` accept the `merge-gate` role.
