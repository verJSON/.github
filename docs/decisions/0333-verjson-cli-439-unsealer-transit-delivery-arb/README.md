# 0333 — Delivery ARB archive for verjson-cli#439 unsealer transit key and seal token

- **Date:** 2026-11-30
- **Status:** Accepted. The Architecture Review Board's outcome is `APPROVED_WITH_CONSTRAINTS` in the [ARB chair record][arb-record]; run `arb-verjson-cli-pr439-9ded18b1c8-20261130-01`; slate digest `70f0eb0d45e19de0a54fa46bd73e64d85b67549a3bc6bf32a2cae5734ecb4f2a`.
- **Related:** verJSON/verjson-cli#439, verJSON/verjson-cli#431, verJSON/verjson-cli#417, verJSON/verjson-cli#427, verJSON/.github#2315, [ADR 0332](../0332-verjson-cli-437-unsealer-initialization-delivery-arb/README.md)
- **Admission:** archive-only lane ([ADR 0309](../0309-standing-archive-only-admission-lane/README.md), [ADR 0310](../0310-verjson-dotgithub-2287-archive-lane-admission-arb/README.md))
- **Category:** autonomous delivery approval archive (sensitive class: secrets handling, seal key and seal token custody)
- **ARB:** [arb-record.md](./arb-record.md)

## Archived record

`arb-record.md` is the run-44 chair artifact, copied byte for byte. Its whole-file SHA-256 is `abfa5426e6eb97ae3a79b0c68fbb8f053b79427593e9d48dc5160b3c589658e3`.
That value is a consistency anchor written by the publisher, not provenance (ADR 0309). The provenance channel predates this pull request: the chair's board-outcome comment on the source PR, verjson-cli#439 comment 7280306032, states the same hash, run id and fence digest.
This README restates the board's outcome and records no new decision (ADR 0271 Decision 1).

- **Decision:** the board approved merging verjson-cli#439 at exactly `9ded18b1c8145e719205697859d2e5a8593c160a`, with `--match-head-commit` and never `--admin`. The design decision is verjson-cli ADR 0045, which amends verjson-cli ADR 0042 and ADR 0044.
- **History:** round 1 did not meet the decision rule; rounds 2 and 3 did. The chair adopted claude's round-1 finding and most of codex's round-1 and round-2 findings rather than adjudicating them away, so the head moved and every member voted again in rounds 2 and 3; round 3 approved this head. Every call was recorded on its first attempt.
- **Owner decision:** the board recommends keeping `update` on `auth/token/renew-self` in the seal policy and the 768-hour seal-token period (D1); ratification is pending and does not block delivery.
- **Constraints:** no OpenBao holds production data until verjson-cli#431 slices C3 and C4 and #429 land. Residual risks are recorded in verjson-cli ADR 0045.
- **Follow-ups:** kind (b) items, the live-host checks and codex's final-round dissent are recorded on verjson-cli#431 (comment 7280299755); verjson-cli#427 gates any release that ships the scripts.
- **Dissent:** codex's round-3 dissent on TOKEN, SECRET, ROOT, RERUN, DOCS, TESTS and M1 is retained for the owner.

[arb-record]: ./arb-record.md
