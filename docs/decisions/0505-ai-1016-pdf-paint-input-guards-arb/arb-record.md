# ARB chair record — arb-ai1016-r1: PDF paint input guards (verjson-ai#1016)

- **Run ID:** `arb-ai1016-r1`.
- **Date:** 2026-12-18 (UTC)
- **Subject head:** verjson-ai#1016 at `7927cd9a240027d3c382927b6214f8a50c335a89` (base main `d27a9058401324957fd123d7550a10bf218eabb1`). No separate discovery round ran; two independent code-review passes (claude-opus-5-5) preceded the board, and every finding is resolved at the head.
- **Verdict: APPROVED.** verjson-ai#1016 may merge at exact head `7927cd9a240027d3c382927b6214f8a50c335a89`. All three verified members unanimously accepted every candidate on the slate.
- **Ledger slate digest:** `94501602133bd74af0fe98164e537c3fddab3beefdcacdbc43bcfa6d11b3256f` (ledger v3, revision 2, round 2 of 2 in this run).
- **Validator:** `validate_ledger.py ledger.json --state RUN.sqlite` exits 0 with `APPROVED`, `full_slate`, `next_action: NONE`, `run_state_verified: true`, `board_consensus: true`, `delivery_conditions_clear: true` and `errors: []`.

## ADR 0271 receipt citation

The consumer's input is the first `canonical-slate-json` fence below. Its body is one JSON line, and its SHA-256 is the **citation slate digest**.

```canonical-slate-json
{"heads":{"verJSON/verjson-ai#1016":"7927cd9a240027d3c382927b6214f8a50c335a89"},"items":["M-1","C-1","C-2","C-3","C-4","R-1"],"ledger_slate_sha256":"94501602133bd74af0fe98164e537c3fddab3beefdcacdbc43bcfa6d11b3256f","run_id":"arb-ai1016-r1","status":"APPROVED"}
```

- **Citation run id:** `arb-ai1016-r1`
- **Citation slate digest (SHA-256 of the fence body):** `5b3089d97eef3b87183c04d2bdaf253b7343e323b9ec442de2efc4cedb71453d`
- **Ledger slate digest:** `94501602133bd74af0fe98164e537c3fddab3beefdcacdbc43bcfa6d11b3256f`

## Charter and process

- **Question:** under verJSON/.github ADR 0271, may verjson-ai#1016 merge at its exact head?
- **Change** (closes #1008): a PDF paint request checks its input before loading the optional `pdf-lib` peer (not a `Uint8Array`, or no `%PDF-` header in the first 1,024 bytes: `invalid_request`; the 32 MiB budget unchanged); a stop during `pdf-lib` resolution wins over the missing peer; `parseDocumentWithEvidence` passes a `MissingOptionalPeerError` through unchanged only from the package's own evidence parsers, for a known peer, when the boundary would otherwise say `provider_failure`. Ported from the owner's stash `b92c9cd`. The provider paint validation stash `bb2292b` is not ported: since #996 the producer boundary accepts paint only from the built-in page-range parser.
- **Decision owner:** Pouya (pyousefi). The owner's 2026-12-17 request (verjson-ai#1006) covers carrying the preserved stashes into reviewed PRs; the standing authority (portal, 2026-12-11) lets independent adversarial review replace the owner's approval.
- **Code review** (claude-opus-5-5): pass 1 found two defects (the pass-through overrode an abort; any provider's error crossed the boundary) and three minor points; pass 2 found no defects and two notes. All applied, RED-first where code changed.
- **Chair checks at the head** (trusted runner, Node 26.13.1): build, typecheck and `eslint src`; Jest `src/document-evidence`, `src/document-parsing` and `optional-peer`; `scripts/changelog-contract.test.sh`; the NEXT additions check. The new guard tests failed 5 of 7 on main.
- **Round 1** (revision 1): claude-opus asked to revise C-4's title; adopted verbatim, head unchanged.
- **Round 2** (revision 2): all three members accepted every candidate.
- **Follow-up:** the NEXT fragment's and `hasPdfHeader` JSDoc's header-window wording (a header must start at byte 0 to 1,019) is corrected in the next verjson-ai pull request.

- **Decision rule:** `unanimous`, quorum 3, all members required, `discover_verify_escalate`.
- **CI:** this board does not attest CI. The merge gate's exact-head checks apply separately.

## Standards grounding
- status: complete_ungrounded
- reason: explicit_origin
- config_origin: explicit
- config_provenance: null
- source: verJSON/verjson-docs:governance/architecture-review-context.json@main
- config_sha: bac4fc78dadf5d5d875a485b649c670be85139f7
- manifest_sha256: 67654b9d002908b4cb6a8f3765724e37da2224026d02e27fcc3572a25eeef694 (resolver-manifest-v1)
- binding_sha256: 68c5f6889a3d760018bf4c0fabc7856744be365b0d683fb942d3c1e75af48a1e (resolver-binding-v1)
- canonical_complete: true
- sources:
  - engineering-standards VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:CANON.md [git_commit, available]
  - code-style VerJSON/verjson-docs@bac4fc78dadf5d5d875a485b649c670be85139f7:agents/code-style/README.md [git_commit, available]
  - ci-tiers VerJSON/.github@119a5f066ca50a31619696f1e778c35180d4c1b0:docs/ci-workflow-tiers.md [git_commit, available]
  - node-workflows VerJSON/.github@119a5f066ca50a31619696f1e778c35180d4c1b0:docs/node-workflows.md [git_commit, available]
  - protected-reviews VerJSON/.github@119a5f066ca50a31619696f1e778c35180d4c1b0:docs/ruleset-conformance.md [git_commit, available]
  - merge-admission-decision VerJSON/.github@119a5f066ca50a31619696f1e778c35180d4c1b0:docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt/README.md [git_commit, available]
  - merge-admission-runbook VerJSON/verjson-docs@bac4fc78dadf5d5d875a485b649c670be85139f7:agents/merge-admission/README.md [git_commit, available]
  - delivery-workflow VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/workflow.md [git_commit, available]
  - infrastructure-overview VerJSON/.github@119a5f066ca50a31619696f1e778c35180d4c1b0:docs/infrastructure/README.md [git_commit, available]
  - runner-routing VerJSON/.github@119a5f066ca50a31619696f1e778c35180d4c1b0:docs/runner-routing.md [git_commit, available]
  - runner-lanes-decision VerJSON/.github@119a5f066ca50a31619696f1e778c35180d4c1b0:docs/decisions/0040-runner-lanes-and-admission-axes/README.md [git_commit, available]
  - platform-composition VerJSON/verjson-docs@bac4fc78dadf5d5d875a485b649c670be85139f7:architecture/platform-composition/README.md [git_commit, available]
  - capability-catalog VerJSON/verjson-docs@bac4fc78dadf5d5d875a485b649c670be85139f7:catalog/packages/README.md [git_commit, available]
  - security-practices VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/security.md [git_commit, available]
  - security-policy VerJSON/.github@119a5f066ca50a31619696f1e778c35180d4c1b0:SECURITY.md [git_commit, available]
  - dependency-principles VerJSON/verjson-docs@bac4fc78dadf5d5d875a485b649c670be85139f7:architecture/dependency-principles/README.md [git_commit, available]
  - ownership-boundaries VerJSON/verjson-docs@bac4fc78dadf5d5d875a485b649c670be85139f7:architecture/ownership-boundaries/README.md [git_commit, available]
  - decision-placement VerJSON/verjson-docs@bac4fc78dadf5d5d875a485b649c670be85139f7:governance/decision-placement/README.md [git_commit, available]
  - agent-message-contracts-decision VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:docs/decisions/0036-versioned-schema-contracts-for-agent-messages/README.md [git_commit, available]
  - agent-message-contracts-adoption VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:contracts/agent-messages/adoption.json [git_commit, available]
  - agile-ai-manifesto VerJSON/agile-ai-manifesto@15d91cb19be0b3889165b7a7ca7bb905afbcd831:public/index.html [git_commit, available]
  - tda-review-guide VerJSON/verjson-docs@bac4fc78dadf5d5d875a485b649c670be85139f7:governance/technical-design-authority/README.md [git_commit, available]
- gaps: none

Organization standards: complete_ungrounded (explicit_origin; verJSON/verjson-docs:governance/architecture-review-context.json@main). This work was not checked against published organization standards; it makes no standards-compliance or methodological-independence claim.

## Members and identity

| Member | CLI | Served model (response metadata) | Counted |
| --- | --- | --- | --- |
| claude-opus | `claude` | claude-opus-5-5 (probe 2026-12-17T23:05:59.326705+00:00; every call's `modelUsage`) | yes |
| claude-sonnet | `claude` | claude-sonnet-5-5 (probe 2026-12-17T23:06:03.729634+00:00; every call's `modelUsage`) | yes |
| deepseek | `deepseek_member.py` (verjson-agents ADR 0047) | deepseek-v4-pro (probe 2026-12-17T23:06:05.921220+00:00; every call's API response `model` and `system_fingerprint`, kept as JSON output) | yes |

Counted members come from two providers: Anthropic (two Claude models) and DeepSeek.

## Slate

- **M-1:** Merge verdict: verJSON/verjson-ai#1016 MAY merge at exact head 7927cd9a240027d3c382927b6214f8a50c335a89. It closes #1008: PDF paint input is checked before pdf-lib loads, the pdf-lib install guidance survives parseDocumentWithEvidence from built-in parsers, and the provider-paint validation stash is correctly left unported because main's producer boundary already refuses provider paint; every code-review finding is resolved as R-1 states
- **C-1:** assertPdfPaintInput runs before requireOptionalPeer on every paint path (the page-range parser with includePdfPaint and the deprecated exportPdfReconstruction), in the order not-a-Uint8Array (invalid_request), size (RangeError, unchanged), no %PDF- header starting at bytes 0 to 1,019 (invalid_request)
- **C-2:** parseDocumentWithEvidence passes a MissingOptionalPeerError through only from a parse function created by exposeEvidenceParser, only for a known optional-peer name, and only when the boundary's error is provider_failure; an abort keeps the boundary's verdict, a parser deadline or signal during pdf-lib resolution is reported as the stop, and a third-party provider's error stays provider_failure
- **C-3:** The provider paint validation stash (bb2292b) is superseded: since #996 (65c8b75), parseDocumentWithEvidence accepts pdfPaint only from the exact parse function of a built-in page-range parser created with includePdfPaint, whose source and archive digests the package computes from its own snapshot, so no provider-made paint reaches a caller
- **C-4:** The docs table, the packaged-consumer fixture (both module systems) and the patch NEXT fragment describe the behaviour accurately per entry point, including that parseDocumentWithEvidence can now reject with MissingOptionalPeerError and that paint extraction now refuses input unless the whole %PDF- header lies within the first 1,024 bytes (starts at bytes 0 to 1,019). The NEXT fragment's 'starts after byte 1,024' and the hasPdfHeader JSDoc understate this, because starts at 1,020 to 1,023 are also newly refused. This is a non-blocking wording follow-up, not a behaviour defect.
- **R-1:** Every code-review finding (pass 1 defects 1-2 and minor 3-5; pass 2 notes N1-N2 and the DOCX registration note) is resolved at the head or dispositioned with a reason in _arb_context/dispositions.md

## Ballots

- **arb-ai1016-r1, round 1** (revision 1, slate `ba1e5a35dcccf806fab7c935ae2f75403c7ae7a3b6469861cd51912723c91181`, head `7927cd9`): claude-opus ACCEPT x5 and REVISE on C-4 (the header-window wording in the NEXT fragment and a JSDoc understates the change: starts 1,020 to 1,023 are also refused; non-blocking), claude-sonnet ACCEPT x6, deepseek ACCEPT x6. The chair adopted the corrected title verbatim in revision 2; the wording follow-up goes in the next verjson-ai pull request.
  - Recorded response SHA-256: claude-opus `331181454f8dff8d5cd152118aaf06f38c8aded59099d4a7b5953aa38417bd54`, claude-sonnet `5b9376dd357a5b7ca5d5e0109371cc4a8694415973446e1cf84ae3d026d46c45`, deepseek `e02c09cf1adaa64521d57fe9f20c26b65b9bc1c849576dd6f43ccc8c8fe14752`.
- **arb-ai1016-r1, round 2** (revision 2, slate `94501602133bd74af0fe98164e537c3fddab3beefdcacdbc43bcfa6d11b3256f`, head `7927cd9`): claude-opus ACCEPT x6, claude-sonnet ACCEPT x6, deepseek ACCEPT x6.
  - Recorded response SHA-256: claude-opus `425bc60aad4012dba69644086d2545895981bffe9566195bd2c90bdfeb33b95f`, claude-sonnet `9bd55a8e2b31217c95de46aa62a22c71d404281befa0ccebe69213639dc97500`, deepseek `6daad7d0b4b9de6098897d3d6d1b008f3e7b8afe42664a31dd5703dfec629d84`.

## Process accounting

The decision's log covers the run:
- 6 substantive calls by counted members, 0 of them failed;
- 1,742,015 input and 82,288 output tokens, as reported by the providers;
- 649 s of accounted call time;
- 1 actionable findings.

The two independent code-review passes before the board are not in the log. Cost was not computed, because no pricing was supplied.

## Communication-contract assessment

This board indicates no schema change. The two Claude members read the snapshot and deepseek-v4-pro the same material inline, with an explicit output budget beside the inline material.

## Files (`/home/aiciv/arb-runs/vai-p2/b1016/`, private)

- Providers: `providers-*.json`
- Run inputs and accounting: `grounding.md`, `resolve.json`, `board.json`, `ctx/`, `accounting.jsonl`, `accounting-summary.json`
- Code review and discovery: `cr*.report.md`, `review-r1-*`
- Ledger drafts and packet: `charter.json`, `draft.json`, `ledger.json`, `packet.json`, `packet-check.json`
- Checks and prompts: `checks.json`, `prepare*.json`, `PROMPT-*.md`, `BALLOT*.md`, `ballot-*`
- Results: `submit.json`, `validate.json`, `RUN.sqlite`, `citation-digest.txt`
- This record.
