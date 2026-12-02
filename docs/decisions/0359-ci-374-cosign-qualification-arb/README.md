# 0359 — Archive the Cosign 3.1.6 qualification board

- **Date:** 2026-12-02
- **Status:** Archived under [ADR 0309](../0309-standing-archive-only-admission-lane/README.md).
- **Source:** [Published chair record](https://github.com/verJSON/verjson-ci/pull/374#issuecomment-7336340598), published unedited at 2026-12-02T05:49:56Z.

The board accepted the two Cosign installer version pins and their patch fragment at `3b2678626ea6f52501803c8f9a2014b691081f9c`. The official binary digest, offline upstream signature controls, contract tests, and the accepted canonical/downstream publication boundary were verified. Exact-head hosted checks, archive, independent receipt, and merge admission remain required; the bot parent's stability result does not transfer.

The ADR 0062 entrypoint hold remains active. The pinned installer action runtime and production GitHub OIDC signing and verification require qualification before any separately authorized live activation. Offline upstream verification and temporary fixture-key signing do not establish production issuance or authorize external publication.

This is the corrected publication export of the [original chair record](https://github.com/verJSON/verjson-ci/pull/374#issuecomment-7335648748). Only the outer publication identifier was prefixed with `arb-` to satisfy Gate R's citation grammar. The record preserves the original operational review label, source publication hash, ledger, charter, saved review state, ballots, decision, and delivery conditions. No new provider calls, rounds, approvals, or ratification occurred. The original publication remains unedited.

The archive adds no decision, release, credential, deployment, or hold-clearance authority.

The [chair record](arb-record.md) has whole-file SHA-256
`e3c258e7b1c8313c396543acf3bf40c2c28ce7afe10c5910ad700959199c9ef8`.
