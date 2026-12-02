# 0358 — Archive the lockfile security qualification board

- **Date:** 2026-12-02
- **Status:** Archived under [ADR 0309](../0309-standing-archive-only-admission-lane/README.md).
- **Source:** [Published chair record](https://github.com/verJSON/verjson-ci/pull/367#issuecomment-7335321525), published unedited at 2026-12-02T04:50:50Z.

The board approved the lockfile refresh at `bbb8541f74cd59a5791c6e1565fd09a331424081` with external delivery conditions. The candidate replaces vulnerable cross-spawn 7.0.6 with 7.1.1; public artifact integrity and isolated mirror/gateway checks passed. The nested Zod remediation remains in held CI PR #372. Renovate release-age admission, actual heavy hosted checks, source receipt and merge assertion remain required; a deferred or placeholder success is not qualification.

The archive adds no decision, release, credential, deployment, or hold-clearance authority.

The [chair record](arb-record.md) has whole-file SHA-256
`8d50ba63e1442e1925ecd61cc6f203e43e88ea4a161e4e9bca6efb969db8f9f4`.
