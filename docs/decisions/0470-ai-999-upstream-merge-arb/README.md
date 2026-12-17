# 0470 — Archive the AI CI prerequisite merge review (.github#2455 and #2456)

- **Date:** 2026-12-16
- **Status:** Recorded source consensus; consumer delivery gates remain pending
- **Source PR:** [reviewed delivery](https://github.com/verJSON/.github/pull/2455)
- **Issues:** [.github#1933](https://github.com/verJSON/.github/issues/1933), [AI#999](https://github.com/verJSON/verjson-ai/issues/999)
- **Additional source PR:** [#2456](https://github.com/verJSON/.github/pull/2456)
- **Related:** [ADR 0271](../0271-arb-consensus-is-approval-authority/README.md), [ADR 0309](../0309-standing-archive-only-admission-lane/README.md)

## Context and record

Archive the state-verified unanimous recommendation at [arb-record.md](arb-record.md), preserving the full ledger, effective raw responses, source heads, actual balloted digest, failed-attempt disclosures and operative conditions. Its distinct canonical publication-fence digest is `531693ec866aca2e7962cb6fa422c7ae104850192f035e94a67ff35d7bde2b28`. This wrapper adds no policy decision or merge authority.

All three user-required seats accepted. Agy and DeepSeek retain explicit model-identity gaps; Grok has serving-label metadata, not cryptographic attestation. No claim of three verified model identities, human approval or methodological independence is made.

## Verification and delivery boundary

Chair artifact whole-file SHA-256: `17053af91921d6333d0c6bbd7bf0799f7e40e1b75bc00dbb0eedc3a88edf68bd`. This publisher-written value is a consistency anchor; before receipt, the independent archive reviewer must compare the bytes with the separately supplied private chair artifact and name that channel, hash, run id, fence digest and disposition in a review comment.

The round engine and state-backed validator report APPROVED, board_consensus=true and run_state_verified=true. Actual source heads and every delivery requirement remain in the unchanged record. Required hosted source checks are verified separately before publication; live citation/receipt-last, platform approvals, canonical exact-head admission and source merge are still mandatory. The archive establishes no release, deployment, rule-change or issue-closure result.

PR2456 must land before PR2455, with their separately bound heads. This does not restore main-protection, declare disabled protection safe, close issue1933 or complete verjson-ai#999.
