# 0388 — Archive the delta ARB chair record for .github ADR 0386 (run arb-0386-r2)

- **Date:** 2026-12-07
- **Status:** Recorded. This is an archive-only copy of an existing ARB chair record under ADR 0309. This README introduces no decision.
- **Source:** [verJSON/.github#2368](https://github.com/verJSON/.github/pull/2368), issue [#2359](https://github.com/verJSON/.github/issues/2359), head `938769ce1f32348717b82bc2327ff55416cb2a4e`.
- **ARB record:** [arb-record.md](./arb-record.md), copied byte-identically from the chair artifact.
- **Whole record file:** 9554 bytes; SHA-256 `ec94f839e90df0c819f5903666ed191d250ee1cccaaf074768433ea9ad1fe4fc`.
- **ADR 0271 canonical fence body SHA-256:** `112235912fc39d9bdeb8ba0fe34b674179faf003873e8caeeacd580f27660143` (the citation's `slate:` digest).
- **Native schema-3 slate SHA-256:** `c6be2d7b809d2abeb2478fe29a19ea2b560fe2577af70de3cf0c9a5e974cd268`.
- **Run id:** `arb-0386-r2`.

## Scope

This archive copies the scoped delta-round record that re-binds ADR 0386's `arb-0386-r1` approval (archived as ADR 0387) to #2368's corrected head, so the ARB consensus citation at `938769c` can name it. The head changed only through a base merge. It decides nothing, changes no `.github` policy, and grants no authority for any other target (ADR 0309: publishing, not authorizing).

The record shows `APPROVED` with `board_consensus: false`. The verified seat dismissed two unverified REVISE ballots under the `verified_supermajority` rule; that dissent is retained in the record.

## Provenance

The record's whole-file SHA-256 above was published before the archive work, in
[this comment on #2368](https://github.com/verJSON/.github/pull/2368#issuecomment-7469906189). That comment is an independent channel the receipt
reviewer checks byte for byte against the added `arb-record.md` (ADR 0309, Consequences).

## Standards grounding

- status: grounded; config_sha `10311c5e032784309b0dbd718f1e1abb74bc8f28`; manifest_sha256 `12360437a1ab7a9c2639384ffa0f1588498ecc600e6ed7de97fbdbc6036a8367`.
