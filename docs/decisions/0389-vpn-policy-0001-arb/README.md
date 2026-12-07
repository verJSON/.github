# 0389 — Archive the ARB chair record for verjson-vpn-policy ADR 0001 (run arb-vpn3-r4)

- **Date:** 2026-12-07
- **Status:** Recorded. This is an archive-only copy of an existing ARB chair record under ADR 0309. This README introduces no decision.
- **Source:** [verJSON/verjson-vpn-policy#3](https://github.com/verJSON/verjson-vpn-policy/pull/3), merge head `e7c045ad1420b19c41b323de58263792f44ecac9`.
- **ARB record:** [arb-record.md](./arb-record.md), copied byte for byte from the chair artifact.
- **Whole record file:** 19222 bytes; SHA-256 `127de3a610db6e76bc82cc47677652d55b71b44ba0b5681eaf087577ce85c2ba`.
- **ADR 0271 canonical fence body SHA-256:** `6d161ac4e77b1b9a745622d1d3102e32c37783fdd604d058692c6deeb0bf0141`, which is the citation's `slate:` digest.
- **Native schema-3 slate SHA-256:** `c5edcd1ed5d0196dfb6c240bafe7765ed12ead0872f2a43028011f8682f1f580`.
- **Run id:** `arb-vpn3-r4`.

## Scope

This archive copies the scoped delta-round record that binds the ADR 0001 decision of `verjson-vpn-policy` to #3's merge head, so that the ARB consensus citation at that head can name it. The ARB citation locator must name `verJSON/.github` (`scripts/ci-gate/arb-consensus-citation.sh`). Earlier rounds produced these results:
- `arb-vpn3-r1`, at `39bbfa8`: approved with blocking F1–F3.
- `arb-vpn3-r2`, at `a00c7a3`: F1–F3 met, and N1 raised.
- `arb-vpn3-r3`, at `8e57b8d`: N1 met, with unanimous endorsement.

This archive covers r4 only. The r3 record's hash is published in [comment 7470129962 on #3](https://github.com/verJSON/verjson-vpn-policy/pull/3#issuecomment-7470129962); the r1 and r2 records stay with the run artifacts and are not archived here. This archive decides nothing and grants no authority for any other target (ADR 0309: publishing, not authorizing).

The record shows `APPROVED`, `board_consensus: true`, `original_decision_concluded: true`, with all seats accepting in round 2.

## Provenance

The record's whole-file SHA-256 above was published before the archive work, in [this comment on #3](https://github.com/verJSON/verjson-vpn-policy/pull/3#issuecomment-7484328567). That comment is an independent channel the receipt reviewer checks byte for byte against the added `arb-record.md` (ADR 0309, Consequences).
