# 0332 — Delivery ARB archive for verjson-cli#437 unsealer initialization

- **Date:** 2026-11-29
- **Status:** Accepted. The Architecture Review Board's outcome is `APPROVED_WITH_CONSTRAINTS` in the [ARB chair record][arb-record]; run `arb-verjson-cli-pr437-f567c01dc1-20261129-01`; slate digest `1a5b17404936e5033818fd50e1b60387cd8185bc8287b6d0f4d1fa9a176db79d`.
- **Related:** verJSON/verjson-cli#437, verJSON/verjson-cli#431, verJSON/verjson-cli#417, verJSON/verjson-cli#427, [ADR 0331](../0331-verjson-cli-436-unsealer-ca-trust-delivery-arb/README.md)
- **Admission:** archive-only lane ([ADR 0309](../0309-standing-archive-only-admission-lane/README.md), [ADR 0310](../0310-verjson-dotgithub-2287-archive-lane-admission-arb/README.md))
- **Category:** autonomous delivery approval archive (sensitive class: unseal-key custody)
- **ARB:** [arb-record.md](./arb-record.md)

## Archived record

`arb-record.md` is the run-43 chair artifact, copied byte for byte. Its whole-file SHA-256 is `c5f7864bc409949a6b9fe69ccafd7858c7411a3339f3e40818a484b6153af97d`.
That value is a consistency anchor written by the publisher, not provenance (ADR 0309). The provenance channel predates this pull request: the chair's board-outcome comment on the source PR, verjson-cli#437 comment 7263436977, states the same hash, run id and fence digest.
This README restates the board's outcome and records no new decision (ADR 0271 Decision 1).

- **Decision:** the board approved merging verjson-cli#437 at exactly `f567c01dc101f47cc547ed9f093d8526c0b658f7`, with `--match-head-commit` and never `--admin`. The design decision is verjson-cli ADR 0044, which amends verjson-cli ADR 0042.
- **History:** round 1 did not meet the decision rule; rounds 2 and 3 did. The chair adopted the members' round-1 and round-2 findings rather than adjudicating them away, so the head moved and every member voted again in rounds 2 and 3; round 3 approved this head. Every call was recorded on its first attempt.
- **Constraints:** no OpenBao holds production data until verjson-cli#431 slices C2 to C4 and #429 land. Residual risks are recorded with owners in verjson-cli ADR 0044.
- **Follow-ups:** kind (b) items, the live-host checks and codex's final-round dissent are recorded on verjson-cli#431 (comment 7263434111); verjson-cli#427 gates any release that ships the scripts.
- **Dissent:** codex's round-3 dissent on INIT, START, DOCS, TESTS and M1 is retained for the owner.

[arb-record]: ./arb-record.md
