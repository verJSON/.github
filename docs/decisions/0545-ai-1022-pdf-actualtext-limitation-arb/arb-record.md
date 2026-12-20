# ARB chair record — arb-ai1022-r2: PDF /ActualText limitation (verjson-ai#1022)

- **Run ID:** `arb-ai1022-r2`.
- **Date:** 2026-12-20 (UTC)
- **Subject head:** verjson-ai#1022 at `a6b1ae5d1b0a344d1572455e5b118a75121868b8` (base main `8a7ce3a37f07ecbf9eaba1d6b0b4f04ca34ccb79`). Board discovery round arb-ai1022-r1 ran at `f23f849` (all three seats CHANGES; fixed in place), followed by an eight-round distinct-family Codex review. This run chains from arb-ai1022-r1, whose round 1 at `75f43d4` had one REVISE applied at this head.
- **Verdict: APPROVED.** verjson-ai#1022 may merge at exact head `a6b1ae5d1b0a344d1572455e5b118a75121868b8`. All three verified members unanimously accepted every candidate on the slate.
- **Ledger slate digest:** `d3bef19ec7e6570b06fc604fc0e022a921c5b575d7a77114e9977cfa80a2b4c5` (ledger v3, revision 1, round 1 of 2 in this run).
- **Validator:** `validate_ledger.py ledger.json --state RUN.sqlite` exits 0 with `APPROVED`, `full_slate`, `next_action: NONE`, `run_state_verified: true`, `board_consensus: true`, `delivery_conditions_clear: true` and `errors: []`.

## ADR 0271 receipt citation

The consumer's input is the first `canonical-slate-json` fence below. Its body is one JSON line, and its SHA-256 is the **citation slate digest**.

```canonical-slate-json
{"heads":{"verJSON/verjson-ai#1022":"a6b1ae5d1b0a344d1572455e5b118a75121868b8"},"items":["M-1","C-1","C-2","C-3"],"ledger_slate_sha256":"d3bef19ec7e6570b06fc604fc0e022a921c5b575d7a77114e9977cfa80a2b4c5","run_id":"arb-ai1022-r2","status":"APPROVED"}
```

- **Citation run id:** `arb-ai1022-r2`
- **Citation slate digest (SHA-256 of the fence body):** `d9b6c25b75d0390cbd5a69941fa2a39fa281b2f3bc9ae50dfd4a41e3f3a39cf7`
- **Ledger slate digest:** `d3bef19ec7e6570b06fc604fc0e022a921c5b575d7a77114e9977cfa80a2b4c5`

## Charter and process

- **Question:** under verJSON/.github ADR 0271, may verjson-ai#1022 merge at its exact head?
- **Change:** ADR 0180 step D, report only. The native PDF style pass scans the pages it read for `/ActualText` marked-content scopes and reports `native-actualtext-unsupported:<pages>`, `native-actualtext-detection-incomplete:<pages>` or `native-actualtext-detection-unavailable`; canonical text unchanged; PDF style sidecars move to `local-native-evidence-6`.
- **Review:** board discovery at `f23f849` (three CHANGES), fixed in place; Codex CLI, eight rounds (rounds 7-8 exhaustive `gpt-6.3-astra` sweeps), every finding fixed.
- **Threat model:** the owner's decision of 2026-12-20, recorded as an ADR 0180 amendment: clean for well-formed content as the scanner reads it, incomplete wherever ambiguity is detected, no promise against recovering readers on malformed input; residual on #1026.
- **Chained run:** arb-ai1022-r1 round 1 at `75f43d4`: deepseek REVISE on C-3 (the module doc's decision clause was broader than ADR 0180's amendment), fixed in place at this head.
- **Decision owner:** Pouya (pyousefi), under the standing authority (portal, 2026-12-11).
- **Chair checks at the head:** `scripts/changelog-contract.test.sh`; the canonical changelog engine at `d112b30f` (`check-pr`); the NEXT additions check. Chair run on verjson-dev-1: build, typecheck, eslint, full jest (7,329 tests).

- **Decision rule:** `unanimous`, quorum 3, all members required, `discover_verify_escalate`.
- **CI:** this board does not attest CI. The merge gate's exact-head checks apply separately.

## Standards grounding
- status: complete_ungrounded
- reason: explicit_origin
- config_origin: explicit
- config_provenance: null
- source: verJSON/verjson-docs:governance/architecture-review-context.json@main
- config_sha: 7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead
- manifest_sha256: 3754b204f5ec044f21c97d3eaa6d5cbefb16d3a13be3716ebb097a93faee76e9 (resolver-manifest-v1)
- binding_sha256: 5e0174fd388b50c02a8e7514e4ac4a58b19c4bebbdb50a5860bd6a9701dd2fe9 (resolver-binding-v1)
- canonical_complete: true
- sources:
  - engineering-standards VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:CANON.md [git_commit, available]
  - code-style VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:agents/code-style/README.md [git_commit, available]
  - ci-tiers VerJSON/.github@17c9c2a4fa26486cfa5be5f8a0919ea4e4966622:docs/ci-workflow-tiers.md [git_commit, available]
  - node-workflows VerJSON/.github@17c9c2a4fa26486cfa5be5f8a0919ea4e4966622:docs/node-workflows.md [git_commit, available]
  - protected-reviews VerJSON/.github@17c9c2a4fa26486cfa5be5f8a0919ea4e4966622:docs/ruleset-conformance.md [git_commit, available]
  - merge-admission-decision VerJSON/.github@17c9c2a4fa26486cfa5be5f8a0919ea4e4966622:docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt/README.md [git_commit, available]
  - merge-admission-runbook VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:agents/merge-admission/README.md [git_commit, available]
  - delivery-workflow VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/workflow.md [git_commit, available]
  - infrastructure-overview VerJSON/.github@17c9c2a4fa26486cfa5be5f8a0919ea4e4966622:docs/infrastructure/README.md [git_commit, available]
  - runner-routing VerJSON/.github@17c9c2a4fa26486cfa5be5f8a0919ea4e4966622:docs/runner-routing.md [git_commit, available]
  - runner-lanes-decision VerJSON/.github@17c9c2a4fa26486cfa5be5f8a0919ea4e4966622:docs/decisions/0040-runner-lanes-and-admission-axes/README.md [git_commit, available]
  - platform-composition VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:architecture/platform-composition/README.md [git_commit, available]
  - capability-catalog VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:catalog/packages/README.md [git_commit, available]
  - security-practices VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/security.md [git_commit, available]
  - security-policy VerJSON/.github@17c9c2a4fa26486cfa5be5f8a0919ea4e4966622:SECURITY.md [git_commit, available]
  - dependency-principles VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:architecture/dependency-principles/README.md [git_commit, available]
  - ownership-boundaries VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:architecture/ownership-boundaries/README.md [git_commit, available]
  - decision-placement VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:governance/decision-placement/README.md [git_commit, available]
  - agent-message-contracts-decision VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:docs/decisions/0036-versioned-schema-contracts-for-agent-messages/README.md [git_commit, available]
  - agent-message-contracts-adoption VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:contracts/agent-messages/adoption.json [git_commit, available]
  - agile-ai-manifesto VerJSON/agile-ai-manifesto@15d91cb19be0b3889165b7a7ca7bb905afbcd831:public/index.html [git_commit, available]
  - tda-review-guide VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:governance/technical-design-authority/README.md [git_commit, available]
- gaps: none

Organization standards: complete_ungrounded (explicit_origin; verJSON/verjson-docs:governance/architecture-review-context.json@main). This work was not checked against published organization standards; it makes no standards-compliance or methodological-independence claim.

## Members and identity

| Member | CLI | Served model (response metadata) | Counted |
| --- | --- | --- | --- |
| claude-opus | `claude` | claude-opus-5-5 (probe 2026-12-19T08:09:56.890438+00:00; every call's `modelUsage`) | yes |
| claude-sonnet | `claude` | claude-sonnet-5-5 (probe 2026-12-19T08:10:01.286233+00:00; every call's `modelUsage`) | yes |
| deepseek | `deepseek_member.py` (verjson-agents ADR 0047) | deepseek-v4-pro (probe 2026-12-19T08:10:03.863662+00:00; every call's API response `model` and `system_fingerprint`, kept as JSON output) | yes |

Counted members come from two providers: Anthropic (two Claude models) and DeepSeek.

## Slate

- **M-1:** Merge verdict: verJSON/verjson-ai#1022 MAY merge at exact head a6b1ae5d1b0a344d1572455e5b118a75121868b8: it adds a report-only /ActualText detection to native PDF style reads (native-actualtext-unsupported, -detection-incomplete, -detection-unavailable), leaves canonical text unchanged, and moves PDF style sidecars to local-native-evidence-6
- **C-1:** The detection finds /ActualText in well-formed content: inline property dictionaries and named properties resolved through the current stream's /Properties (BDC and DP), inside the Forms a page paints with Do or as a graphics state's soft-mask group, nested and repeated, with each Form's own or inherited resources; a scope seen before a later stop is still reported
- **C-2:** The scan is bounded and fails toward incomplete or unavailable, never toward clean, on everything it can detect: input and pre-load bounds on the object and cross-reference streams pdf-lib decodes on load; per-stream, per-request, operator, depth, name, token and page-tree bounds; the request deadline with a reserve; a nested worker whose crash, invalid, late or unconfirmed-termination outcome leaves the pages incomplete; a page is clean only when every stream was read whole, every join and inline image is unambiguous and the scan ended before its deadline
- **C-3:** The threat model is stated where callers and maintainers read it, and no claim overreaches it: clean for well-formed content as this scanner reads it, incomplete wherever the scan can tell its reading may differ, no promise of agreement with a reader that repairs malformed or adversarial input, and no access, safety or integrity decision may rest on a page being clean; the ADR 0180 amendment, the module doc, docs/document-evidence.md and the NEXT fragment say so; the reader-dependent residual is tracked in #1026

## Ballots

- **arb-ai1022-r2, round 1** (revision 1, slate `d3bef19ec7e6570b06fc604fc0e022a921c5b575d7a77114e9977cfa80a2b4c5`, head `a6b1ae5`): claude-opus ACCEPT x4, claude-sonnet ACCEPT x4, deepseek ACCEPT x4.
  - Recorded response SHA-256: claude-opus `ee4d03f764c9ca3c4dc97c0c8bfd26a31f3a68fe869410154f8cb626a710d445`, claude-sonnet `13d9d32f113a139c14aea043c5c0ebc176af51136eb61a0ff48fa8482226a931`, deepseek `380359ff37f3be92f055eb4a9f855a29ccbc04f302683a17f07dfd2bd09c6b7e`.

## Process accounting

The decision's log covers the run:
- 9 substantive calls by counted members, 0 of them failed;
- 4,234,116 input and 123,649 output tokens, as reported by the providers;
- 1,258 s of accounted call time;
- 30 actionable findings.

The distinct-family Codex review served as the code review; its eight rounds are inline to members. Cost was not computed, because no pricing was supplied.

## Communication-contract assessment

This board indicates three new limitation codes in native PDF style evidence and a transform version bump; no schema change. The two Claude members read the snapshot and deepseek-v4-pro the same material inline.

## Files (`/home/aiciv/arb-runs/vai-p4/b1022r2/`, private)

- Providers: `providers-*.json`
- Run inputs and accounting: `grounding.md`, `resolve.json`, `board.json`, `ctx/`, `accounting.jsonl`, `accounting-summary.json`
- Code review and discovery: `cr*.report.md`, `review-r1-*`
- Ledger drafts and packet: `charter.json`, `draft.json`, `ledger.json`, `packet.json`, `packet-check.json`
- Checks and prompts: `checks.json`, `prepare*.json`, `PROMPT-*.md`, `BALLOT*.md`, `ballot-*`
- Results: `submit.json`, `validate.json`, `RUN.sqlite`, `citation-digest.txt`
- This record.
