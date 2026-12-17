# 0398 — Archive the ARB chair record for verjson-cli PR #456, the dedicated access host bundle (run arb-cli-adr0054-delta2)

- **Date:** 2026-12-09
- **Status:** Recorded. This is an archive-only copy of an existing ARB chair record under ADR 0309. This README introduces no decision.
- **Source:** [verJSON/verjson-cli#456](https://github.com/verJSON/verjson-cli/pull/456), merge head `441ec8b1fb6129d672593988f45479903b0ee651`.
- **ARB record:** [arb-record.md](./arb-record.md), copied byte for byte from the [published chair record](https://github.com/verJSON/verjson-cli/pull/456#issuecomment-7554371040).
- **Whole record file:** 10789 bytes; SHA-256 `e46666453b0a99c790a8e15ede7da7e8c93b748fcd7d80f6460016bb2cf83e76`.
- **ADR 0271 canonical fence body SHA-256:** `caf4dffa6535e7672feda0acc8ffd0a00c9938c4353591b38cc5d929d9fb6376`. This is the citation's `slate:` digest.
- **Native schema-3 slate SHA-256:** `8e8489f9fbdc981d79543855f110fa624e0c370b902407ec53b5417fc548a66a`.
- **Run id:** `arb-cli-adr0054-delta2`.

## Scope

This archive lets the ARB consensus citation on PR #456 of `verjson-cli` name the record that approved that PR's merge head.

The PR renders and tests the bundle that serves verjson-access from a dedicated accounts host (verjson-cli ADR 0054): ingress, credential references, host firewall, and the apply, rollback and recover-lock change scripts.

An earlier delta run, `arb-cli-adr0054-delta`, found four of the ten findings unmet at head `36d3c2d`. Its record stays with the run artifacts and is not archived here. The fixes and the owner's option (a) for I-RECOVER-LOCK-HEALTH were then reviewed in `arb-cli-adr0054-delta2`.

The record shows `APPROVED` under `verified_supermajority`, with `run_state_verified: true`, at head `7d8dad2`. The verified seat dismissed one unverified round-1 dissent. A documentation-only exact-head delta to `441ec8b` was classed as mechanical, and all four seats endorsed it. No dissent is retained. Two integration constraints, both depending on the live canary, stay with verjson-cli#414, and the ADR 0015 item also with verjson-access#6.

This archive decides nothing and grants no authority for any other target (ADR 0309).

## Provenance

The record's whole-file SHA-256 above was published before the archive work, in [this comment](https://github.com/verJSON/verjson-cli/pull/456#issuecomment-7554387527) on #456. That comment is an independent channel the receipt reviewer checks byte for byte against the added `arb-record.md` (ADR 0309, Consequences).
