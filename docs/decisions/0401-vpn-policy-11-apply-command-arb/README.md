# 0401 — Archive the ARB chair record for verjson-vpn-policy PR #11, the operator-run apply command ADR 0003 (run arb-vpn11-r2)

- **Date:** 2026-12-09
- **Status:** Recorded. This is an archive-only copy of an existing ARB chair record under ADR 0309. This README introduces no decision.
- **Source:** [verJSON/verjson-vpn-policy#11](https://github.com/verJSON/verjson-vpn-policy/pull/11), merge head `0d6b3dbf7e20407c425d246133dce90e12a45731`.
- **ARB record:** [arb-record.md](./arb-record.md), copied byte for byte from the chair artifact.
- **Whole record file:** 33829 bytes; SHA-256 `b46a126dc82b6f76e4b2ce904acd85ed78ae2aaaccfa4456a295a8d9742eca0f`.
- **ADR 0271 canonical fence body SHA-256:** `2795ef22cddc430ead7cb08edd04570770829e508a7877d6a1b9ab3c5ce98453`, which is the citation's `slate:` digest.
- **Native schema-3 slate SHA-256:** `edf103f8adf35046919663b044ec62ae8fda01f3769cef2a05b76f41bfa91f1c`.
- **Run id:** `arb-vpn11-r2`.

## Scope

This archive copies the scoped delta-round record that binds the decision on #11 of `verjson-vpn-policy` to that PR's merge head, so that the ARB consensus citation at that head can name it. The decision covers the operator-run apply command implementing ADR 0003 (sensitive class: secrets handling and network access control, write-capable credential), ADR 0003's flip to Accepted, and its in-place amendments to invariants 2 and 11. The ARB citation locator must name `verJSON/.github` (`scripts/ci-gate/arb-consensus-citation.sh`). An earlier run produced this result:

- `arb-vpn11-r1`, at `e1a4b9f`: the merge condition was not met, with blocking B1–B4 and deferrable D1–D8.

This archive covers r2 only. The r1 record (28993 bytes, SHA-256 `2a19f96351a588fdacf5ae211efda3d7e22605876378ad1cf831d97095821b95`, fence body SHA-256 `f1584c9c0199c1559998e35116f95fc98b03159a6250798659812cb53a8672d9`) is published in [comment 7554424064 on #11](https://github.com/verJSON/verjson-vpn-policy/pull/11#issuecomment-7554424064) and stays with the run artifacts; it is not archived here. This archive decides nothing and grants no authority for any other target (ADR 0309: publishing, not authorizing).

The record shows `APPROVED`, `board_consensus: true`, `merge_condition_met: true`, `original_decision_concluded: true`, with all seats accepting in round 2 of 2.

The record's standards grounding cites the work-start anchor [comment 7490316644 on verjson-vpn-policy#2](https://github.com/verJSON/verjson-vpn-policy/issues/2#issuecomment-7490316644) (binding `56c74b934cb36cc3cedf8ad1d9e2307e0b01d6926d6752515d85bfb5c816a391`, catalog config `4c39bc9`), the same anchor ADR 0395's archived record cites, with review-time catalog config `a6153f47`. It also records that anchors 7499039674 and 7501549440 on #2 have no frozen baseline and are unverifiable, and that the anchor author `pyousefi` is a shared owner account, so the anchor proves publication timing, not which agent published it. The record states those facts; this archive does not re-attest them.

## Provenance

The record's whole-file SHA-256 above was published before the archive work, in [this comment](https://github.com/verJSON/verjson-vpn-policy/pull/11#issuecomment-7556548007) on #11. That comment is an independent channel the receipt reviewer checks byte for byte against the added `arb-record.md` (ADR 0309, Consequences).
