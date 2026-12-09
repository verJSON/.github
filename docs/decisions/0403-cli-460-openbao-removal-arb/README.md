# 0403 — Archive the ARB chair record for verjson-cli PR #460, OpenBao removal script (run arb-cli-460-adr0055-72720e2-r2)

- **Date:** 2026-12-09
- **Status:** Recorded. This is an archive-only copy of an existing ARB chair record under ADR 0309. This README introduces no decision.
- **Source:** [verJSON/verjson-cli#460](https://github.com/verJSON/verjson-cli/pull/460), merge head `72720e27379f15140938b0d3627c3325c05adb87`.
- **ARB record:** [arb-record.md](./arb-record.md), copied byte for byte from the [published chair record](https://github.com/verJSON/verjson-cli/pull/460#issuecomment-7566687999).
- **Whole record file:** 20242 bytes; SHA-256 `ef9276b022873020aef40822e747a0d263812aabd1a06b55667d82a4b81693a7`.
- **ADR 0271 canonical fence body SHA-256:** `d1abc01d3ae1505dee57e5e49896603f3b3f96ca4ad1be2e156a2f2df7290ffa`. This is the citation's `slate:` digest.
- **Balloted schema-3 slate SHA-256 (round 2):** `918a8d4574f8201f72fd2c62440bce4a6f5cda5b511083e06e36278cc5509643`.
- **Run id:** `arb-cli-460-adr0055-72720e2-r2`.

## Scope

This archive lets the ARB consensus citation on PR #460 of `verjson-cli` name the record that approved that PR's merge head.

The PR renders a tested `openbao-remove.sh` into the main secrets-host bundle (verjson-cli ADR 0055, destructive class). It stops and removes the OpenBao container only after the unsealer refuses the seal token, and keeps the data and audit volumes and the fallback audit log.

In round 1 (run `arb-cli-460-adr0055-d46a11f-r1`, head `d46a11f`), all four members voted REVISE, and the verified seat upheld one blocking finding: R1, no finish for a restarting or self-exited container. Round 2, at `72720e2`, verified the fixes for R1, R2, R4, R5 and R6. claude (verified), agy and cursor-agent voted ACCEPT, which meets `verified_supermajority`. The verified seat dismissed the dissent of codex (unverified), an ADR wording nit; that nit, R3 and R7 are deferred as non-blocking to verjson-cli#430. The live rehearsal conditions stay pending with #430.

This archive decides nothing and grants no authority for any other target (ADR 0309). In particular, it grants no live-host, removal, custody, deployment or credential authority.

## Provenance

The record's whole-file SHA-256 above was published before the archive work, in [this comment](https://github.com/verJSON/verjson-cli/pull/460#issuecomment-7566691451) on #460. That comment is an independent channel the receipt reviewer checks byte for byte against the added `arb-record.md` (ADR 0309, Consequences).
