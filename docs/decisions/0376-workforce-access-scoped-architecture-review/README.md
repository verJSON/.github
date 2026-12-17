# 0376 — Archive the scoped workforce access architecture review

- **Date:** 2026-12-02
- **Status:** Recorded — archive-only copy of an existing validated scoped board result; this README introduces no decision.
- **Category:** architecture review archive
- **ARB:** [arb-record.md](./arb-record.md)
- **Related external work:** [verjson-access32](https://github.com/verJSON/verjson-access/issues/32), [verjson-docs51](https://github.com/verJSON/verjson-docs/issues/51), [literal sourcePR36](https://github.com/verJSON/verjson-access/pull/36).
- **Archive contract:** [ADR0309](../0309-standing-archive-only-admission-lane/README.md), clarified by [ADR0310](../0310-verjson-dotgithub-2287-archive-lane-admission-arb/README.md). Citation compatibility follows [ADR0271](../0271-arb-consensus-is-approval-authority/README.md).

## Record scope only

This adds an immutable, byte-identical copy of the final authorized global4 workforce board outcome. It does not ratify new text, change the gate, implement the design, alter existing ADR0019/0006 statuses, approve other source heads or targets, or grant deployment/canary/credential/custody/network authority. All five complete candidates, three exact current formal ballots/reasons,29current delivery conditions,14prior conditions,6original source holds,12formal/8advisory original mappings and all preserved earlier failure/history are embedded losslessly in the record. Old votes never count as current votes.

- Whole chair artifact/arb-record file SHA256: `2fcc671640df854ce788ce84cf72531c9243dec3c93cf3a29bfc06cf57430c25`. This is a consistency anchor, not independent provenance by itself.
- ADR0271 canonical FENCE SHA256: `350f4e3bd60a34680f9303adc2c1a4e1204663b34ec82c925262f1be3d570c68`. Hash the entire first single-line canonical-slate-json object, not the actual balloted digest.
- Actual balloted schema3 slate SHA256: `8f553f681babf755d78540958636ccc9923b9f49fcb125ffc197eda9471fd4ed`.
- Publication locator: `arb-access32-pr36-ec9a90c9-20261202-global4`. The official schema3 ledger has no run_id; this is unballoted, non-authoritative publication metadata required by the archive reader.
- Board disposition: validator exit0, board_consensus true, run_state_verified true,15fresh ACCEPTs, next_action RUN_VERIFICATION.

## Pending delivery and retained holds

The literal PROFILE source at ec9a90c9854a9b1fe6891927064d46ee33aa0d04/tree26d3195db2b18a24376915025527f459e7f826a7 remains exact. Full ADR0019/0006 adoption, actual policy-chain inventory and all real identity/logout/audit/retention/browser/canary qualification remain unperformed. The stricter empty logout-event profile needs actual Keycloak compatibility proof; existing response/status/cookie publication integration remains future work. Both existing ADR files remain Proposed. There is no fifth board round or operational authority; production-agent issuance/contracts161/NoOldDispatch and credential/custody/cutover holds stay intact. Infisical remains source and OpenBao target until verified cutover.

## Provenance and later citation

The chair artifact's whole-file hash was published before this archive's first commit in [the independently readable source comment](https://github.com/verJSON/verjson-access/issues/32#issuecomment-7359229001), created and unedited at `2026-12-02T21:24:11Z` by the shared publisher `pyousefi`. That comment's body SHA256 is `9c707614dba002abd69ebac0379b26e4c9bb71f9fcd832a15b4f0a1d4682ea5f`; it names the complete artifact hash, byte length, distinct fence/ballot hashes, scoped ratification and every retained hold. The independent receipt reviewer re-fetches that separate channel, compares the complete artifact bytes/hash and names the channel, time, locator, fence hash and board disposition in a review comment. Shared-account publication time does not establish per-agent identity; no archive commit or native admission is claimed in advance.

Only the archive's added README/arb-record pair, added top-level NEXT fragment and canonically regenerated index belong to the later ADR0309 lane PR. Actual index generation and all repository preflight/review/native checks belong to root's later delivery, not this preparation. The lane removes only circular citation requirements; independent receipt and all other platform gates remain. Later downstream citations must name the appropriate landed-main archive commit under ADR0310, use the canonical fence hash and consist of the entire exact marker COMMENT body, with the ADR0202 receipt posted last. The native-CI/old-provider-metadata admission blocker on the separate source2355D work is not overridden or changed by this archive.
