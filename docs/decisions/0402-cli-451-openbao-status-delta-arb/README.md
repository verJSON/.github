# 0402 — Archive the ARB chair record for verjson-cli PR #451, local OpenBao seal status (run arb-cli-451-delta-d08b8cf)

- **Date:** 2026-12-09
- **Status:** Recorded. This is an archive-only copy of an existing ARB chair record under ADR 0309. This README introduces no decision.
- **Source:** [verJSON/verjson-cli#451](https://github.com/verJSON/verjson-cli/pull/451), merge head `d08b8cf7e36c8e4aeb2760c7d97485320164b8c7`.
- **ARB record:** [arb-record.md](./arb-record.md), copied byte for byte from the [published chair record](https://github.com/verJSON/verjson-cli/pull/451#issuecomment-7563632123).
- **Whole record file:** 20780 bytes; SHA-256 `f57993319367af229f554648fea49388ecb11ba8b777981e92a1a326b909d4a7`.
- **ADR 0271 canonical fence body SHA-256:** `ee17827b5a02d4ba1f3aeddcdceb634f23293511ebb13d1e8cba3b88aa9bec27`. This is the citation's `slate:` digest.
- **Balloted schema-3 slate SHA-256 (original board):** `c2f09e7452b88f5726893f7842bd7aa199beb23913a9f122fab760e2e543ad82`.
- **Run id:** `arb-cli-451-delta-d08b8cf`.

## Scope

This archive lets the ARB consensus citation on PR #451 of `verjson-cli` name the record that approved that PR's merge head.

The PR renders a tested local `openbao-status.sh` into the main and transit-unsealer bundles (verjson-cli ADR 0052).

The original board reached `APPROVED_WITH_CONSTRAINTS` on candidate B451-1 at head `f71c3b37`. That record was published on the PR and proposed for archive in the still-open .github#2358. A local runtime qualification against the exact pinned image then found that the status script rejected a bundle reached through a symlinked parent directory. The fix and the ADR 0052 notes were classed as an implementation correction. In this exact-head delta to `d08b8cf`, claude (verified), agy and cursor-agent endorsed the original decision, which meets `verified_supermajority`. The verified seat dismissed the dissent of codex, which is unverified; codex's proposal is kept as a nonblocking follow-up under verjson-cli#430. The delivery conditions stay pending with #430.

This archive decides nothing and grants no authority for any other target (ADR 0309). In particular, it grants no live-host, custody, deployment or credential authority.

## Provenance

The record's whole-file SHA-256 above was published before the archive work, in [this comment](https://github.com/verJSON/verjson-cli/pull/451#issuecomment-7563636080) on #451. That comment is an independent channel the receipt reviewer checks byte for byte against the added `arb-record.md` (ADR 0309, Consequences).
