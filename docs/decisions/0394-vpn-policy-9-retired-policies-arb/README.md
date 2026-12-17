# 0394 — Archive the ARB chair record for verjson-vpn-policy PR #9, retired policies and the OmniRoute rule (run arb-vpn9-r2)

- **Date:** 2026-12-07
- **Status:** Recorded. This is an archive-only copy of an existing ARB chair record under ADR 0309. This README introduces no decision.
- **Source:** [verJSON/verjson-vpn-policy#9](https://github.com/verJSON/verjson-vpn-policy/pull/9), merge head `2b965c4b834fe7a36e7740d7c27c10a0920a7953`.
- **ARB record:** [arb-record.md](./arb-record.md), copied byte for byte from the chair artifact.
- **Whole record file:** 19879 bytes; SHA-256 `ce9345d5b6a62587e457f7f7d2b93754523054f7f5cb04c617c8ffc8fad554c6`.
- **ADR 0271 canonical fence body SHA-256:** `305cd837f71ae76d10fb6bcc874d1b4c86b717222b438e1c722c17403e8b313e`, which is the citation's `slate:` digest.
- **Native schema-3 slate SHA-256:** `5d4311143ac369736ed9f8d7219ffcdd981fc40fb9ae5c91a066e6a69c97e178`.
- **Run id:** `arb-vpn9-r2`.

## Scope

This archive copies the scoped delta-round record that binds the decision on #9 of `verjson-vpn-policy` to that PR's merge head, so that the ARB consensus citation at that head can name it. The decision covers the ADR 0001 decision 8 amendment `retired_policies`, and enabling the group-addressed rule `omniroute-evaluation-20128` while retiring the console exception `omniroute-eval-20128-TEMP`. The ARB citation locator must name `verJSON/.github` (`scripts/ci-gate/arb-consensus-citation.sh`). An earlier run produced this result:
- `arb-vpn9-r1`, at `03f48d4`: the decision held, with blocking F1 part (a) and deferrable F1 (b), F2–F7, F9 and F10.

This archive covers r2 only. The r1 record (44907 bytes, SHA-256 `af918d9380e949d854863cd60903b58d71340b275684d2c4b708926270beb281`) is published in [comment 7496800068 on #9](https://github.com/verJSON/verjson-vpn-policy/pull/9#issuecomment-7496800068) and stays with the run artifacts; it is not archived here. This archive decides nothing and grants no authority for any other target (ADR 0309: publishing, not authorizing).

The record shows `APPROVED`, `board_consensus: true`, `original_decision_concluded: true`, with all seats accepting in round 1.

## Provenance

The record's whole-file SHA-256 above was published before the archive work, in [this comment](https://github.com/verJSON/verjson-vpn-policy/pull/9#issuecomment-7497136018) on #9. That comment is an independent channel the receipt reviewer checks byte for byte against the added `arb-record.md` (ADR 0309, Consequences).
