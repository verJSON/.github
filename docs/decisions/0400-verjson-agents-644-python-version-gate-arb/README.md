# 0400 — Archive the ARB chair record for verjson-agents PR #644, the Python version gate before the manifest parsers (run arb-va644-r2)

- **Date:** 2026-12-09
- **Status:** Recorded. This is an archive-only copy of an existing ARB chair record under ADR 0309. This README introduces no decision.
- **Source:** [verJSON/verjson-agents#644](https://github.com/verJSON/verjson-agents/pull/644), merge head `674ad845b3e1ffe838e6f1451f862b74a4a08e32`.
- **ARB record:** [arb-record.md](./arb-record.md), copied byte for byte from the chair artifact.
- **Whole record file:** 25944 bytes; SHA-256 `71dfea25d86799dce7fd0f8450e438e904fa8052e8b6db1bbf5b9b4d443ddc11`.
- **ADR 0271 canonical fence body SHA-256:** `cc9371515cb7fc4e8a81144de4a936cdc89cf99d138af5c870d4b94388d007f8`. This is the citation's `slate:` digest.
- **Native schema-3 slate SHA-256:** `503b23620624870d19d687f6e6e6df16988cead0adf6b3121c585fabe748e932`.
- **Run id:** `arb-va644-r2`, a scoped delta of `arb-va644-r1`.

## Scope

This archive lets the ARB consensus citation on PR #644 of `verjson-agents` name the record that approved that PR's merge head.

The PR makes the consumer's installer run its Python version gate before guidance composition and the manifest parsers, and refuse a python3 that cannot import json. `arb-va644-r1` returned `CHANGES_REQUESTED` at the earlier head `1172912c83c68ed5894456851628068a8cbf1c2a` over a fail-open (D1). The corrected head adds a refusal for that case, and `arb-va644-r2` reviewed it.

The record shows `APPROVED` under `verified_supermajority`, with `board_consensus: true` and `run_state_verified: true`. All four seats accepted all four candidates in round 1, and `change_impact.py conclude` found the original decision concluded at the corrected head. There is no dissent.

This archive decides nothing and grants no authority for any other target (ADR 0309).

## Provenance

The record's whole-file SHA-256 above is reported in this pull request's description. The archive-only lane expects that hash to also be published on #644 before the receipt reviewer checks it byte for byte against the added `arb-record.md` (ADR 0309, Consequences). The chair had no authority to comment on #644, so that independent-channel comment is still to be posted by an authorized actor.
