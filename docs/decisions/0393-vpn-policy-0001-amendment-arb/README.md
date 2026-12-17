# 0393 — Archive the ARB chair record for the verjson-vpn-policy ADR 0001 amendment (run arb-vpn8-r2)

- **Date:** 2026-12-07
- **Status:** Recorded. This is an archive-only copy of an existing ARB chair record under ADR 0309. This README introduces no decision.
- **Source:** [verJSON/verjson-vpn-policy#8](https://github.com/verJSON/verjson-vpn-policy/pull/8), merge head `8c16eb06795bb2d007801f625fe2b26c14d77da0`.
- **ARB record:** [arb-record.md](./arb-record.md), copied byte for byte from the chair artifact.
- **Whole record file:** 20658 bytes; SHA-256 `d4026deec6633e7a7c8bb8d2ed18d11b8722f9aa14ef3ff718860e3baa08649b`.
- **ADR 0271 canonical fence body SHA-256:** `1a452be946a5c3d920f267af2fe929448c5710a66170320e42f4ab3a0fb37ecb`, which is the citation's `slate:` digest.
- **Native schema-3 slate SHA-256:** `03741bdf37f9eddaad837c627c0620cae2eaa3747ca576cb28f7cd75a34cd995`.
- **Run id:** `arb-vpn8-r2`.

## Scope

This archive copies the scoped delta-round record that binds the ADR 0001 amendment of `verjson-vpn-policy` (destination-group membership declared as code) to #8's merge head, so that the ARB consensus citation at that head can name it. The ARB citation locator must name `verJSON/.github` (`scripts/ci-gate/arb-consensus-citation.sh`). An earlier run produced this result:
- `arb-vpn8-r1`, at `8c0f7f6`: the amendment's decision held, with blocking F1 and F2 and deferrable F3–F7.

This archive covers r2 only. The r1 record (31066 bytes, SHA-256 `ce20962afda2b2d0c043faf7c35f1b1eaea5d3af481b20b9e8febb3ae9d500f9`) is published in [comment 7488704253 on #8](https://github.com/verJSON/verjson-vpn-policy/pull/8#issuecomment-7488704253) and stays with the run artifacts; it is not archived here. This archive decides nothing and grants no authority for any other target (ADR 0309: publishing, not authorizing).

The record shows `APPROVED`, `board_consensus: true`, `original_decision_concluded: true`, with all seats accepting in round 1.

## Provenance

The record's whole-file SHA-256 above was published before the archive work, in [this comment](https://github.com/verJSON/verjson-vpn-policy/pull/8#issuecomment-7489082874) on #8. That comment is an independent channel the receipt reviewer checks byte for byte against the added `arb-record.md` (ADR 0309, Consequences).
