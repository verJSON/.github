# 0359 — Archive the Cosign 3.1.6 qualification board

- **Date:** 2026-12-02
- **Status:** Archived under [ADR 0309](../0309-standing-archive-only-admission-lane/README.md).
- **Source:** [Published chair record](https://github.com/verJSON/verjson-ci/pull/374#issuecomment-7335648748), published unedited at 2026-12-02T05:09:57Z.

The board accepted the two Cosign installer version pins and their patch fragment at `3b2678626ea6f52501803c8f9a2014b691081f9c`. The official binary digest, offline upstream signature controls, contract tests, and the accepted canonical/downstream publication boundary were verified. Exact-head hosted checks, archive, independent receipt, and merge admission remain required; the bot parent's stability result does not transfer.

The ADR 0062 entrypoint hold remains active. The pinned installer action runtime and production GitHub OIDC signing and verification require qualification before any separately authorized live activation. Offline upstream verification and temporary fixture-key signing do not establish production issuance or authorize external publication.

The archive adds no decision, release, credential, deployment, or hold-clearance authority.

The [chair record](arb-record.md) has whole-file SHA-256
`45dab1ebeb6185c58e0161464a5071b6b1c44e4fb5c6c6e2156ca2da5ccb8c8b`.
