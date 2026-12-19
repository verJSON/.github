---
date: 2026-12-17
issue: 2471
impact: minor
title: Add anonymous acquisition for generic service images
---

Allow secretless hosted Linux callers to opt database and cache images into anonymous acquisition with fixed-daemon lifecycle control. Keep the existing private-image Docker context as the default and qualify both service families through explicit hosted acceptance.

Typed level inputs and existing ArtifactSet authorization bind the mode. Both modes stage immutable public helpers for shared environment validation; this adds source acquisition to legacy service startup. Service-free paths stage nothing. The opt-in uses acquired image identities, pull-never startup, private empty Docker configuration and bounded cleanup, with no authenticated or cached-tag fallback. Preserve the existing workflow size limits.

Preserve the selected workflow Bash for legacy validation instead of imposing
a new absolute Bash location. Pass that interpreter explicitly from the parent
shell; database/cache data cannot choose it. Anonymous hosted validation keeps
its fixed trusted interpreter and boundary. Keep the validator literal and
the precise controlled interpreter choice covered by static source binding.

Exercise the emitted lifecycle steps, real registry pulls, acquired image identities, private client cleanup and allocated service ports. Missing hosted fixtures or unexpected failure reasons fail loudly; local contracts are not hosted qualification. Keep the extracted Bash validator in the locale inventory through explicit static literal and source binding checks, including unsupported symbol rebinding and decorators.

Part of #2471 and [verjson-ai#999](https://github.com/verJSON/verjson-ai/issues/999). See ADR 0238 and the dated ADR 0220 refinement. This fragment consolidates the feature, hosted acceptance and scanner correction.
