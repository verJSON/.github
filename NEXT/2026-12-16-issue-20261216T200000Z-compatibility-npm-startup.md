---
date: 2026-12-16
id: 20261216T200000Z
impact: patch
title: Isolate compatibility npm startup and hand off verified artifact digests
---

Compatibility consumers start npm with an explicit environment allowlist, fixed Bash shell and isolated npm configuration. The artifact SHA-256 handoff is derived from the same verified snapshot used for installation, allowing protected AI compatibility checks to validate their baseline without registry credentials.

Part of [verjson-ai#999](https://github.com/verJSON/verjson-ai/issues/999). ADR 0141 records the shared boundary; consumer rollout, exact policy authorization and required-workflow provenance remain pending.

Refresh the canonical workflow's exact source-hash pin and regenerate its deferred-lane counterexample alongside the reserved-metadata guard. Both existing assertions remain enforced; the generated counterexample differs only by removal of the deferred job.
