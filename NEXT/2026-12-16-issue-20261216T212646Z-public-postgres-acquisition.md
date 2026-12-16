---
date: 2026-12-16
id: 20261216T212646Z
impact: patch
title: Acquire the fixed public Postgres image with an isolated anonymous client
---

Postgres sandbox profiles explicitly acquire their reviewed public image with an empty private Docker configuration, then run the same immutable reference without implicit pulls. All profile control and cleanup commands use the same local hosted daemon.

Part of [PR #2464](https://github.com/verJSON/.github/pull/2464), investigating the CI blocker on [#2281](https://github.com/verJSON/.github/issues/2281). ADR 0238 records the narrow acquisition refinement. Hosted observations retain cache, order and provider timing uncertainty; exact-head hosted acceptance and affected adopter CI remain delivery evidence.

Generic database/cache service images retain their existing behavior in this slice. Their explicit anonymous opt-in contract is separate work within the public-image acquisition change.
