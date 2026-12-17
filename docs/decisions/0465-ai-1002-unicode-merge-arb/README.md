# 0465 — Archive the AI PDF Unicode merge review (verjson-ai#1002)

- **Date:** 2026-12-16
- **Status:** Recorded source consensus; consumer delivery gates remain pending
- **Issue:** [verjson-ai#1000](https://github.com/verJSON/verjson-ai/issues/1000)
- **Source PR:** [verjson-ai#1002](https://github.com/verJSON/verjson-ai/pull/1002)
- **Related:** [ADR 0271](../0271-arb-consensus-is-approval-authority/README.md), [ADR 0309](../0309-standing-archive-only-admission-lane/README.md)

## Context

The PDF reader changed font-mapped compatibility characters and could lose binding between canonical text and native typography. PR1002 disables compatibility normalization consistently. Its exact source head is `95d24eae206511133781703e92255e4378471dbb`, against base `8b6c06eb91492c55c539a1de76d353b02af10d1c`.

## Decision

Archive the state-verified, unanimous merge-adjudication record at [arb-record.md](arb-record.md). The actual balloted ledger digest is `b823775a2a86999b75444b355c8a7fa01f962c373e7ddede5737e04af125153b`; the distinct canonical publication-fence digest is `938afc9f590edbacb36f1cf104154b779846f8b655e293235453ff01ca29337a` for run `arb-ai-1002-20261216`.

All three requested seats accepted. Grok has served-label metadata evidence; Agy and DeepSeek retain explicit identity gaps, and their unverified votes participate in the approval under the adopted ledger contract. No claim of three verified model identities or human approval is made. Three malformed responses were retained as failed calls and corrected only by their authors. The record preserves the complete effective responses and ledger so votes and operative conditions are losslessly reconstructable.

## Consequences

This archival change grants no independent deployment, release, or bypass authority. Before consumer merge, publish a source-bound citation and the canonical receipt last, refresh current-head platform approvals and all required checks/workflows, and require the fresh canonical merge assertion to pass. The remaining cases in issue1000 and broad issue973 stay open.

## Verification

Chair artifact whole-file SHA-256: `32ccbdcf02729368acb0c198fdc72d1e7075af8258fb72cf9fbd7b6b3b86ba8a`. The receipt reviewer must compare the archived bytes with the independently supplied chair artifact, not treat this publisher-written hash as provenance.

The adopted round engine and state-backed ledger validator report APPROVED, board_consensus=true, run_state_verified=true. The pinned canonical citation consumer parses this record and reproduces its run id and publication digest. Consumer CI was verified against five required status contexts and immutable Actions job bindings. This archive does not claim that live citation/receipt admission or consumer merge has already occurred.
