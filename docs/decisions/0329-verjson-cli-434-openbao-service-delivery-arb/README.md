# 0329 — Delivery ARB archive for verjson-cli#434 optional OpenBao service in the secrets-host stack

- **Date:** 2026-11-28
- **Status:** Accepted. The Architecture Review Board's outcome is `APPROVED_WITH_CONSTRAINTS` in the [ARB chair record][arb-record]; run `arb-verjson-cli-pr434-ed6ab154f4-20261128-01`; slate digest `8a950046da264e99fa502c8a648371ff17c146b058a569ef8beeed0656a6411d`.
- **Related:** verJSON/verjson-cli#434, verJSON/verjson-cli#432, verJSON/verjson-cli#417, verJSON/verjson-cli#427, [ADR 0328](../0328-verjson-cli-428-secrets-script-fixes-delivery-arb/README.md)
- **Admission:** archive-only lane ([ADR 0309](../0309-standing-archive-only-admission-lane/README.md), [ADR 0310](../0310-verjson-dotgithub-2287-archive-lane-admission-arb/README.md))
- **Category:** autonomous delivery approval archive (sensitive class: secrets handling, unseal-key custody and ingress)
- **ARB:** [arb-record.md](./arb-record.md)

## Archived record

`arb-record.md` is the run-38 chair artifact, copied byte for byte. Its whole-file SHA-256 is `67add2ec3b3fb0ef88538282e0426a71d4788e8e2a6a991d733c56d412519336`.
That value is a consistency anchor written by the publisher, not provenance (ADR 0309). The provenance channel predates this pull request: the chair's board-outcome comment on the source PR, verjson-cli#434 comment 7246833978, states the same hash, run id and fence digest.
This README restates the board's outcome and records no new decision (ADR 0271 Decision 1).

- **Decision:** the board approved merging verjson-cli#434 at exactly `ed6ab154f4eee08042458cc7cc41c027c5642a27`, with `--match-head-commit` and never `--admin`. The design decision is verjson-cli ADR 0041, which amends verjson-cli ADR 0035.
- **History:** round 1 at an earlier head was NOT APPROVED; its findings were fixed or classified kind (b) with owners, and verified in round 2 at a second head, which met the decision rule. Two documentation findings from round 2 were fixed, moving the head, so every member voted again in round 3, which approved this head. Every call was recorded on its first attempt.
- **Constraints:** OpenBao holds no data until verjson-cli#429 and #430 land and cannot start until the #431 unsealer serves its key. Residual risks are recorded with owners in verjson-cli ADR 0041; their hardening and codex's final-round dissent are recorded on verjson-cli#427, which gates any release that ships the scripts.
- **Follow-ups:** kind (b) items tracked on verjson-cli#427 or the issue each item names (#430, #431).
- **Dissent:** codex's round-3 dissent on LIFECYCLE, TESTS and M1 is retained for the owner.

[arb-record]: ./arb-record.md
