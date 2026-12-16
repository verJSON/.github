# 0471 — Archive the AI compatibility startup merge review

- **Date:** 2026-12-16
- **Status:** Recorded source consensus; delivery gates remain pending
- **Source PR:** [#2460](https://github.com/verJSON/.github/pull/2460)
- **Issue:** [verjson-ai#999](https://github.com/verJSON/verjson-ai/issues/999)
- **Related:** [ADR 0141](../0141-swap-verified-compatibility-packages-without-graph-resolution/README.md), [ADR 0271](../0271-arb-consensus-is-approval-authority/README.md), [ADR 0309](../0309-standing-archive-only-admission-lane/README.md)

## Context and record

Archive the state-verified unanimous recommendation at [arb-record.md](arb-record.md), preserving its ledger, exact source head, effective raw responses, failed attempts, prior reserved rounds and explicit bounded extension. All three required seats accepted source head `fcc1759b1321035544b2841c4bca2e319f596d49`. The actual balloted digest is `787020c3a5c8872e0b7e34cdf08f977f576682af61e3778ea3f540ce2b401432`; its distinct canonical publication-fence digest is `43a3888be026d6ae24cbee887a10b0e590d0d0ec8122890515fb8e96c7232837`. This wrapper adds no policy decision or merge authority.

Agy and DeepSeek retain explicit serving-identity gaps. Grok has serving-label metadata for grok-4.7, not cryptographic attestation. No claim of three verified models or human approval is made.

## Verification and delivery boundary

The separate private chair artifact has whole-file SHA-256 `50c82475319aeed1ae766e4d23f742df95427d7480832517f45b84b896e4453e`. This publisher-written value is only a consistency anchor. Before receipt, the independent archive reviewer must compare the bytes with the separately supplied private artifact and name that channel, hash, run id, fence digest and disposition in a review comment.

The final source actions-ci run 49893108629 completed successfully on the exact head, including the hosted AppArmor lane unavailable locally. Canonical source hash and deferred-lane fixture failures on the earlier head were corrected without weakening their checks. The unchanged record retains those failures and the bounded review-budget correction. The recurring zero-job lifecycle re-arm result is not claimed to be diagnosed or waived.

Source citation and receipt-last publication, fresh platform approvals and exact-head canonical merge admission remain mandatory. This archive changes no live rule, registry policy, package retention or consumer workflow. Issue #999 remains open for actual protected consumer enrollment and required-workflow provenance verification. No release or deployment is claimed.
