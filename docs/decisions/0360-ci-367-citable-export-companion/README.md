# 0360 — Archive the lockfile board's citable companion export

- **Date:** 2026-12-02
- **Status:** Archived under [ADR 0309](../0309-standing-archive-only-admission-lane/README.md).
- **Source:** [Published companion chair record](https://github.com/verJSON/verjson-ci/pull/367#issuecomment-7336343032), published unedited at 2026-12-02T05:50:05Z.

This companion preserves the board archived in [ADR 0358](../0358-ci-367-lockfile-security-arb/README.md), which remains immutable. The [original chair record](https://github.com/verJSON/verjson-ci/pull/367#issuecomment-7335321525) used an operational review label without Gate R's required `arb-` prefix. This export corrects only the outer publication identifier and discloses the mapping; the original operational label is not an engine-assigned ID. The source publication hash, ledger, charter, saved review state, ballots, decision, and delivery conditions remain unchanged. No new provider calls, rounds, approvals, or ratification occurred. The original publication remains unedited.

The board approved the lockfile refresh at `bbb8541f74cd59a5791c6e1565fd09a331424081` with external delivery conditions. Renovate release-age admission, actual heavy hosted checks, source receipt and merge assertion remain required; a deferred or placeholder success is not qualification. The nested Zod remediation remains in held CI PR #372.

The archive adds no decision, release, credential, deployment, or hold-clearance authority.

The [chair record](arb-record.md) has whole-file SHA-256
`857142d69f75579122c2a4d9df69eecd8b4b50c2fccac7c3ff02fedbf9e6edfe`.
