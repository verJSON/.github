# 0395 — Archive the ARB chair record for verjson-vpn-policy PR #10, the reviewed apply step ADR 0003 (run arb-vpn10-r2)

- **Date:** 2026-12-07
- **Status:** Recorded. This is an archive-only copy of an existing ARB chair record under ADR 0309. This README introduces no decision.
- **Source:** [verJSON/verjson-vpn-policy#10](https://github.com/verJSON/verjson-vpn-policy/pull/10), merge head `bde9bd816a0dd637b828e5826ab3060506117267`.
- **ARB record:** [arb-record.md](./arb-record.md), copied byte for byte from the chair artifact.
- **Whole record file:** 26797 bytes; SHA-256 `f129cb8b5bfaf3cb9f1ce19bf683c194c3a154a8bd1811cebe12d379f3df554e`.
- **ADR 0271 canonical fence body SHA-256:** `7d79dcc4ce5b35a5ed96beea80c67f5eeec87fa4cf3e381231620236b1bd6561`, which is the citation's `slate:` digest.
- **Native schema-3 slate SHA-256:** `dee2b1b97ea2b04551974b6901ff98d93640943f13a0c322f8d45abd4ceb223b`.
- **Run id:** `arb-vpn10-r2`.

## Scope

This archive copies the scoped delta-round record that binds the decision on #10 of `verjson-vpn-policy` to that PR's merge head, so that the ARB consensus citation at that head can name it. The decision covers ADR 0003, an operator-run, secret-manager-agnostic apply step for merged VPN policy, with the ADR 0001 Context edit and the README _Ownership_ apply-log account. The ARB citation locator must name `verJSON/.github` (`scripts/ci-gate/arb-consensus-citation.sh`). An earlier run produced this result:
- `arb-vpn10-r1`, at `b9844f6`: the decision held, with blocking B1–B4 and deferrable D1–D6.

This archive covers r2 only. The r1 record (43289 bytes, SHA-256 `ccee3aad743304239ef277d2602953f6e7a119092e5dc20f4be85718fd23a72b`) is published in [comment 7498031140 on #10](https://github.com/verJSON/verjson-vpn-policy/pull/10#issuecomment-7498031140) and stays with the run artifacts; it is not archived here. This archive decides nothing and grants no authority for any other target (ADR 0309: publishing, not authorizing).

The record shows `APPROVED`, `board_consensus: true`, `original_decision_concluded: true`, with all seats accepting in round 1.

## Provenance

The record's whole-file SHA-256 above was published before the archive work, in [this comment](https://github.com/verJSON/verjson-vpn-policy/pull/10#issuecomment-7498454228) on #10. That comment is an independent channel the receipt reviewer checks byte for byte against the added `arb-record.md` (ADR 0309, Consequences).
