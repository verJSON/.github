# 0396 — Archive the ARB chair record for verjson-agents PR #639, the session-retro capability-unaware lesson class (run arb-va639-r1)

- **Date:** 2026-12-08
- **Status:** Recorded. This is an archive-only copy of an existing ARB chair record under ADR 0309. This README introduces no decision.
- **Source:** [verJSON/verjson-agents#639](https://github.com/verJSON/verjson-agents/pull/639), merge head `e45406ec4ec7d3c264b080fccdbe84efbd9f0334`.
- **ARB record:** [arb-record.md](./arb-record.md), copied byte for byte from the chair artifact.
- **Whole record file:** 21121 bytes; SHA-256 `98014f07c238cb266d9386effad75910edb7b528d04da53dcdaed96aa6e861f8`.
- **ADR 0271 canonical fence body SHA-256:** `851e658bb68f73f2bb92372289754bb04d20b9e0dc41be333a4a2ef59c25866a`, which is the citation's `slate:` digest.
- **Native schema-3 slate SHA-256:** `a2a163e567d6e2f26c36bb9ef540a2e1aec3e59d4812a46c1387be0adb25e3d3`.
- **Run id:** `arb-va639-r1`.

## Scope

This archive lets the ARB consensus citation on PR #639 of `verjson-agents` name a record at that PR's merge head.

The decision under review is whether that head may merge. The head adds a `capability-unaware` lesson class to `skills/session-retro/scripts/promote.py`. A promotion candidate with that class carries a hint that points it at a capability-registry entry rather than a prose rule. The head also updates the matching docs and tests and adds a release-note fragment. It is part of verJSON/verjson-agents#635.

The record shows `APPROVED`, `board_consensus: true`, `run_state_verified: true`. Every seat accepted every candidate in round 1 of 2, and there is no dissent.

This archive decides nothing, and it grants no authority for any other target (ADR 0309).

## Provenance

The record's whole-file SHA-256 above was published before the archive work, in [this comment](https://github.com/verJSON/verjson-agents/pull/639#issuecomment-7527310795) on #639. That comment is an independent channel that the receipt reviewer checks byte for byte against the added `arb-record.md` (ADR 0309, Consequences).
