# 0330 — Delivery ARB archive for verjson-cli#435 transit unsealer bundle

- **Date:** 2026-11-29
- **Status:** Accepted. The Architecture Review Board's outcome is `APPROVED_WITH_CONSTRAINTS` in the [ARB chair record][arb-record]; run `arb-verjson-cli-pr435-52ca61678a-20261129-01`; slate digest `c62a253cd1c044d11ccd8a6597c535c8d13baf83feda34eaf55ea51dbd0f0fe9`.
- **Related:** verJSON/verjson-cli#435, verJSON/verjson-cli#431, verJSON/verjson-cli#417, verJSON/verjson-cli#427, [ADR 0329](../0329-verjson-cli-434-openbao-service-delivery-arb/README.md)
- **Admission:** archive-only lane ([ADR 0309](../0309-standing-archive-only-admission-lane/README.md), [ADR 0310](../0310-verjson-dotgithub-2287-archive-lane-admission-arb/README.md))
- **Category:** autonomous delivery approval archive (sensitive class: secrets handling, key custody and ingress)
- **ARB:** [arb-record.md](./arb-record.md)

## Archived record

`arb-record.md` is the run-39 chair artifact, copied byte for byte. Its whole-file SHA-256 is `66c83eb26819e9ba0be5cc1c687ad3c7f5675a06bb2a56a6517f83a8f1ab4494`.
That value is a consistency anchor written by the publisher, not provenance (ADR 0309). The provenance channel predates this pull request: the chair's board-outcome comment on the source PR, verjson-cli#435 comment 7252117905, states the same hash, run id and fence digest.
This README restates the board's outcome and records no new decision (ADR 0271 Decision 1).

- **Decision:** the board approved merging verjson-cli#435 at exactly `52ca61678acd2dfa47ecb223aa9cdc3fa69e7666`, with `--match-head-commit` and never `--admin`. The design decision is verjson-cli ADR 0042, which implements verjson-docs ADR 0020 open decision 1.
- **History:** rounds 1 and 2, at two earlier heads, each met the decision rule. The chair adopted the advisory codex findings from both rounds rather than adjudicating them away; the round-2 fixes moved the head, so every member voted again in round 3, which approved this head. Every call was recorded on its first attempt.
- **Constraints:** the unsealer seals no production data until verjson-cli#431 slices B and C and #429 land. Residual risks are recorded with owners in verjson-cli ADR 0042.
- **Follow-ups:** kind (b) items and codex's final-round dissent are recorded on verjson-cli#431 (comment 7252114911); the main-stack Compose pinning is on verjson-cli#427, which gates any release that ships the scripts.
- **Dissent:** codex's round-3 dissent on KEYS, DOCS, TESTS and M1 is retained for the owner.

[arb-record]: ./arb-record.md
