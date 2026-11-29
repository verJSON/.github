# 0331 — Delivery ARB archive for verjson-cli#436 unsealer CA trust

- **Date:** 2026-11-29
- **Status:** Accepted. The Architecture Review Board's outcome is `APPROVED_WITH_CONSTRAINTS` in the [ARB chair record][arb-record]; run `arb-verjson-cli-pr436-b821aae304-20261129-01`; slate digest `d140721b2cd612e409d95ff9fde3dbcc942f35680578816ad59252a23a6fad77`.
- **Related:** verJSON/verjson-cli#436, verJSON/verjson-cli#431, verJSON/verjson-cli#417, verJSON/verjson-cli#427, [ADR 0330](../0330-verjson-cli-435-transit-unsealer-delivery-arb/README.md)
- **Admission:** archive-only lane ([ADR 0309](../0309-standing-archive-only-admission-lane/README.md), [ADR 0310](../0310-verjson-dotgithub-2287-archive-lane-admission-arb/README.md))
- **Category:** autonomous delivery approval archive (sensitive class: secrets handling, TLS trust on the unseal path)
- **ARB:** [arb-record.md](./arb-record.md)

## Archived record

`arb-record.md` is the run-42 chair artifact, copied byte for byte. Its whole-file SHA-256 is `9bf403b1d269533b626cbb29b2a194072839a8a0dc4f19cb2d4985cf91970003`.
That value is a consistency anchor written by the publisher, not provenance (ADR 0309). The provenance channel predates this pull request: the chair's board-outcome comment on the source PR, verjson-cli#436 comment 7260562895, states the same hash, run id and fence digest.
This README restates the board's outcome and records no new decision (ADR 0271 Decision 1).

- **Decision:** the board approved merging verjson-cli#436 at exactly `b821aae30435f8c6a7eea791b9cee404b311d035`, with `--match-head-commit` and never `--admin`. The design decision is verjson-cli ADR 0043, which amends verjson-cli ADR 0041.
- **History:** runs 40 and 41 were initialized at earlier heads and abandoned before any member call, after the chair found a trust gap and a test gap. In run 42, rounds 1 and 2 each met the decision rule. The chair adopted codex's findings from both rounds rather than adjudicating them away, so the head moved and every member voted again in round 3, which approved this head. Every call was recorded on its first attempt.
- **Constraints:** no OpenBao holds production data until verjson-cli#431 slice C and #429 land. Residual risks are recorded with owners in verjson-cli ADR 0043.
- **Follow-ups:** kind (b) items, the two-host post-deployment checks and codex's final-round dissent are recorded on verjson-cli#431 (comment 7260559815); verjson-cli#427 gates any release that ships the scripts.
- **Dissent:** codex's round-3 dissent on DOCS and M1 is retained for the owner.

[arb-record]: ./arb-record.md
