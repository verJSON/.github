# ARB chair record — arb-tq-renovate-r1: toquorum Renovate batch (toquorum#1046)

- **Run ID:** `arb-tq-renovate-r1` (two rounds of two reserved, no extension).
- **Date:** 2026-12-17 (UTC)
- **Subject head:** toquorum#1046 at `27b222b8eefeadb1e15b90f53669842964b91ab9` (base main `a1b5d26b0afa092f90d0d8bb191d1b3fc2a297b9`). Discovery ran at `27b222b8eefeadb1e15b90f53669842964b91ab9`.
- **Verdict: APPROVED.** toquorum#1046 may merge at exact head `27b222b8eefeadb1e15b90f53669842964b91ab9`. All three verified members unanimously accepted every candidate on the revision-2 slate; round 1 had six REVISE votes on two candidates (a miscount in C-1; a weaker-than-asked acceptance in R-1), all adopted at revision 2.
- **Ledger slate digest:** `21f11ff82441d668a8dd8f4490de467cc385d98145a368ccbddc15fc2faa7fa4` (ledger v3, revision 2, round 2 of 2).
- **Validator:** `validate_ledger.py ledger.json --state RUN.sqlite` exits 0 with `APPROVED`, `full_slate`, `next_action: NONE`, `run_state_verified: true`, `board_consensus: true`, `delivery_conditions_clear: true` and `errors: []`.

## ADR 0271 receipt citation

The consumer's input is the first `canonical-slate-json` fence below. Its body is one JSON line, and its SHA-256 is the **citation slate digest**.

```canonical-slate-json
{"heads":{"verJSON/toquorum#1046":"27b222b8eefeadb1e15b90f53669842964b91ab9"},"items":["M-1","C-1","R-1","R-2","R-3","R-4","R-5","R-6"],"ledger_slate_sha256":"21f11ff82441d668a8dd8f4490de467cc385d98145a368ccbddc15fc2faa7fa4","run_id":"arb-tq-renovate-r1","status":"APPROVED"}
```

- **Citation run id:** `arb-tq-renovate-r1`
- **Citation slate digest (SHA-256 of the fence body):** `b8a80e346b5306b14d20ec935c913aa744625783f7af422b562f84d7e17858f2`
- **Ledger slate digest:** `21f11ff82441d668a8dd8f4490de467cc385d98145a368ccbddc15fc2faa7fa4`

## Charter and process

- **Question:** under verJSON/.github ADR 0271, may verJSON/toquorum#1046 merge at its exact head? #1046 closes #1045 and applies the ten open Renovate PRs in one batch, following the verjson-editor #553/#570 pattern (ADR 0431/0479):
  - runtime: @ai-sdk/groq ^4.0.55 (#981), @ai-sdk/google ^4.0.139 (#990), @ai-sdk/openai ^4.0.134 (#991), ai ^7.1.5 (#995), @xyflow/react ^12.12.1 (#994), react/react-dom 19.3.1 exact (#996);
  - dev: @types/react ^19.3.3 (#996), tailwindcss + @tailwindcss/postcss ^4.3.5 (#989), @playwright/test ^1.66.0 (#997), @vitejs/plugin-react ^6.3.1 (#998);
  - workflows: actions/setup-node digest 8fccf15 in the five workflows that pin it (#984);
  - one NEXT fragment per update (verJSON/.github ADR 0243 amendment, #2120), all `impact: patch`, and one `docs/UPDATELOG` row. `@verjson/editor` stays `^1.0.0`; `e2e/consent/*` untouched.
- **Decision owner:** Pouya (pyousefi). The team lead relayed the owner's task (2026-12-17): the toquorum dependency batch following the previous batch handling, with a nonprod refresh after merge and no production deploy. The one-batch choice (#1045) was decided under the standing authority (portal, 2026-12-11): "Take this as standing authority to proceed with your recommendations as long as all options are documented along with the reason for your recommendation. Your recommendation should not necessarily be the most expedient but in line with our company ethos, principles. and software and AI engineering best practices and architecture."
- **Discovery** (`27b222b`):
  - claude-opus-5-5: MERGE, with proposals P1 (ai 7.1 has no runtime test before production), P2 (transitive @vercel/oidc 6 and @vercel/cli-* are present but unused), P3 (setup-node digest not verified against the v7 tag).
  - claude-sonnet-5-5: MERGE, with proposals P1 (streamText/tool calling never executed against the new ai), P2 (the @vercel transitive surface).
  - deepseek-v4-pro: MERGE, with proposals F1 (same runtime gap), F2 (impact patch vs minor), F3 (same transitive surface).
- **Chair dispositions** (no head change):
  - **P1 / P1 / F1:** the chair ran the real `ai` 7.1.10 from the batch's `node_modules` against `MockLanguageModelV4` from `ai/test`: `streamText` streamed "Hello, world" with finishReason stop and 5 output tokens; a `generateText` tool-call round trip executed the tool (step 1 tool-call → `{id: 7, ok: true}`, step 2 "clause 7 is fine", finish stop). The real-provider round trip through the assistant route and the Google adapter is covered after merge by the nonprod deploy and the #1012 smoke; production is not deployed by this PR.
  - **P2 / P2 / F3:** toquorum never uses the AI Gateway (every call passes a provider model object), so the OIDC and CLI paths are unreachable; no install scripts, licences MIT/Apache-2.0, audit unchanged. Follow-up toquorum#1047 asks for a guard against a model string routing through the gateway.
  - **P3:** `refs/tags/v7` of actions/setup-node is exactly `8fccf151…` (v7.2.0); the replaced `820762786…` is v7.0.0 and release.yml's generated caller pins v7.1.0. Posted on #1046 (issuecomment-7803798799).
  - **F2:** rejected on precedent: `impact` describes toquorum's release, not the dependency's semver; toquorum's Renovate-authored fragments and the #1005/#1007 batch use patch.
- **Review before push:** four independent claude-opus-5-5 code-reviewer passes, every finding in the fragments' "exercised by" wording and none in the dependency changes (pass 1: three; pass 2: four in the rewrite, including an under-claim since `llm-endpoint.test.ts` loads the real provider packages; pass 3: three more; pass 4: no defects).
- **arb-tq-renovate-r1, round 1** (revision 1, at `27b222b`): claude-opus ACCEPT ×6 + REVISE C-1 (the removed nested `@ai-sdk/provider` pairs are four, not three) and R-1 (require the nonprod runtime checks before production, do not just list them); claude-sonnet ACCEPT ×7 + REVISE C-1 (same count); deepseek-v4-pro ACCEPT ×5 + REVISE M-1, C-1, R-1 (same two corrections). All adopted as revision 2; the chair also ran the structured-output smoke the correction asked about (`generateText` + `Output.object` over a `jsonSchema` returned `{title: 'Clause 7', risk: 'low'}`).
- **arb-tq-renovate-r1, round 2** (revision 2, at `27b222b`): unanimous ACCEPT on all 8 candidates; validator APPROVED, full_slate, run_state_verified.
- **Chair checks at the head** (trusted runner, Node 26.15.0), with no blocking result from `prepare_review.py`:
  - lint, typecheck, `test:results:check` (2,791 tests across 277 unit files), `next build`, `npm ls --all`;
  - the changelog contract test, `render-next.sh`, the four `render-*.sh --check`, `check-no-secrets.sh`, `git diff --check`;
  - the NEXT base-to-head check;
  - `npm audit --omit=dev`: 6 moderate before and after, the same six advisories.
- **Hosted CI at the head:** CI run 50036355864 (`ci / build-test` and its gates), Integration & E2E (50036355482), changelog contract (50036355376), generated artifacts (50036355964) and AI review authorization arm (50036355704) all succeeded at the first attempt, and mergeStateStatus is CLEAN.
- **Not verified:**
  - a real-provider `streamText` / tool round trip through the assistant route (nonprod smoke, #1012);
  - the e2e and consent browser suites (dispatch-only; #1002) and the Playwright 1.66 browser run;
  - a Docker build (no Docker on this host).

- **Decision rule:** `unanimous`, quorum 3, all members required, `discover_verify_escalate`.
- **CI:** this board does not attest CI. The merge gate's exact-head checks apply separately.

## Standards grounding
- status: complete_ungrounded
- reason: explicit_origin
- config_origin: explicit
- config_provenance: null
- source: verJSON/verjson-docs:governance/architecture-review-context.json@main
- config_sha: bac4fc78dadf5d5d875a485b649c670be85139f7
- manifest_sha256: 3d674d3defbef209b832d281e85a85d545ee8b5f6a17199f23dd4b51731ab32f (resolver-manifest-v1)
- binding_sha256: 6e7a81b0362211be4c22af3886a494d1faa38df68f04e543d886faf438454a66 (resolver-binding-v1)
- canonical_complete: true
- sources:
  - engineering-standards VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:CANON.md [git_commit, available]
  - code-style VerJSON/verjson-docs@bac4fc78dadf5d5d875a485b649c670be85139f7:agents/code-style/README.md [git_commit, available]
  - ci-tiers VerJSON/.github@41c9afa0f09e6462ae970178a117efe1891ab851:docs/ci-workflow-tiers.md [git_commit, available]
  - node-workflows VerJSON/.github@41c9afa0f09e6462ae970178a117efe1891ab851:docs/node-workflows.md [git_commit, available]
  - protected-reviews VerJSON/.github@41c9afa0f09e6462ae970178a117efe1891ab851:docs/ruleset-conformance.md [git_commit, available]
  - merge-admission-decision VerJSON/.github@41c9afa0f09e6462ae970178a117efe1891ab851:docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt/README.md [git_commit, available]
  - merge-admission-runbook VerJSON/verjson-docs@bac4fc78dadf5d5d875a485b649c670be85139f7:agents/merge-admission/README.md [git_commit, available]
  - delivery-workflow VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/workflow.md [git_commit, available]
  - infrastructure-overview VerJSON/.github@41c9afa0f09e6462ae970178a117efe1891ab851:docs/infrastructure/README.md [git_commit, available]
  - runner-routing VerJSON/.github@41c9afa0f09e6462ae970178a117efe1891ab851:docs/runner-routing.md [git_commit, available]
  - runner-lanes-decision VerJSON/.github@41c9afa0f09e6462ae970178a117efe1891ab851:docs/decisions/0040-runner-lanes-and-admission-axes/README.md [git_commit, available]
  - platform-composition VerJSON/verjson-docs@bac4fc78dadf5d5d875a485b649c670be85139f7:architecture/platform-composition/README.md [git_commit, available]
  - capability-catalog VerJSON/verjson-docs@bac4fc78dadf5d5d875a485b649c670be85139f7:catalog/packages/README.md [git_commit, available]
  - security-practices VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/security.md [git_commit, available]
  - security-policy VerJSON/.github@41c9afa0f09e6462ae970178a117efe1891ab851:SECURITY.md [git_commit, available]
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
| claude-opus | `claude` | claude-opus-5-5 (probe 2026-12-17T10:55:47.404600+00:00; every call's `modelUsage`) | yes |
| claude-sonnet | `claude` | claude-sonnet-5-5 (probe 2026-12-17T10:55:51.559971+00:00; every call's `modelUsage`) | yes |
| deepseek | `deepseek_member.py` (verjson-agents ADR 0047) | deepseek-v4-pro (probe 2026-12-17T10:55:53.898392+00:00; every call's API response `model` and `system_fingerprint`, kept as JSON output) | yes |

Counted members come from two providers: Anthropic (two Claude models) and DeepSeek.

## Slate

- **M-1:** Merge verdict: verJSON/toquorum#1046 MAY merge at exact head 27b222b8eefeadb1e15b90f53669842964b91ab9. Every discovery finding (claude-opus P1-P3; claude-sonnet P1-P2; deepseek-v4-pro F1-F3) is resolved or dispositioned as C-1 and R-1..R-6 state in revision 2 (C-1 counts the four removed nested @ai-sdk/provider / provider-utils pairs; R-1 adds the structured-output smoke and requires the three nonprod checks to be recorded before any production release); discovery and this ballot are at the same head
- **C-1:** Direction (all three seats): one batch PR (#1045 option b) is sound because nine of the ten Renovate PRs rewrite package-lock.json and the four AI SDK bumps fight over the shared @ai-sdk/provider, so serial merges would conflict and invalidate every head-bound approval; the manifests carry exactly the ranges Renovate proposed (npm's wider saves restored; react and react-dom stay exact 19.3.1; @types/react-dom unchanged); the lockfile, regenerated by npm 11.21.3 on Node 26.15.0, moves the named packages and their own dependencies (one @ai-sdk/provider 4.0.42 / provider-utils 5.0.94 pair: the four nested pairs under ai, @ai-sdk/gateway, @ai-sdk/google and @ai-sdk/openai are gone; ai 7.1.10 with @ai-sdk/gateway 4.0.172; lightningcss 1.33.0 deduplicated; @xyflow/system 0.0.84; playwright 1.66.0); react 19.3.1 is consistent with next 16.5.1's ^19 peer; each of the ten fragments has impact patch, issue = the Renovate PR and a filename agreeing with its front matter; the UPDATELOG row has the seven columns of its predecessors; npm ls --all reports no invalid entries; npm audit --omit=dev stays at the same six moderates
- **R-1:** ai 7.0 -> 7.1 runtime behaviour (claude-opus P1, claude-sonnet P1, deepseek-v4-pro F1): the vitest suites that reach streamText/generateText mock `ai`, so typecheck and next build prove only the API shapes. The chair therefore ran the real ai 7.1.10 from the batch's node_modules against the SDK's own MockLanguageModelV4 (ai/test): a streamText text stream yielded "Hello, world" with finishReason stop and usage 5 output tokens; a generateText tool-call round trip executed the tool (step 1 tool-call -> tool result {id: 7, ok: true}, step 2 text "clause 7 is fine", finish stop); and a generateText with Output.object over a jsonSchema returned the parsed object {title: 'Clause 7', risk: 'low'} with finish stop; recorded in the chair record (_arb_context/ai-smoke.txt). The remaining gap, a real-provider round trip, is tracked for execution before any production release, not merely listed: the post-merge nonprod deploy-dev run (HEAD) must succeed, and the nonprod smoke on #1012 must record an assistant chat stream, a tool-call turn and one structured Output/jsonSchema run through the Google adapter; a failure opens an issue and keeps the change out of production (this PR deploys nothing to production)
- **R-2:** Transitive @vercel/oidc 3.2.0 -> 6.0.3 and new @vercel/cli-config / cli-exec (claude-opus P2, claude-sonnet P2, deepseek-v4-pro F3): pulled by @ai-sdk/gateway, which `ai` imports statically; toquorum never uses the gateway (every call passes a provider model object from getModel() or google(model); no @ai-sdk/gateway import, no AI_GATEWAY/VERCEL_OIDC reference), so the OIDC fetch and CLI spawn paths are unreachable; none of the new packages has an install script, all are MIT/Apache-2.0, audit unchanged. The drift risk (a model string silently routing through the Vercel gateway) is filed as toquorum#1047 (lint rule or vitest tripwire); the dormant path is recorded in the #1045 closing note
- **R-3:** setup-node digest (claude-opus P3): the chair verified against GitHub that refs/tags/v7 of actions/setup-node points at 8fccf151e3ba8038c300f83b40c8fd1e94f9c5ce (lightweight tag; compare says identical, ahead 0, behind 0), that it is v7.2.0 (commit 'chore(deps): bump undici from 6.29.0 to 6.29.1 and Package version update (#1658)', 2026-12-02), that the replaced 820762786026 is v7.0.0 and release.yml's 949feb2413d6 is v7.1.0 (a generated caller with its own pin, left alone); posted on #1046 as issuecomment-7803798799; six references across the five workflows (e2e.yml has two jobs) and no old digest remains
- **R-4:** Fragment impact (deepseek-v4-pro F2, rejected on precedent): `impact` in the changelog contract (verJSON/.github ADR 0038/0243) describes the consuming repository's release, not the dependency's semver; toquorum's Renovate-authored fragments (e.g. NEXT/2026-10-08-issue-981-renovate-dependencies.md on #981's branch) and the #1005/#1007 batch all use patch for dependency moves that add no toquorum behaviour; ai 7.1, Playwright 1.66 and @vitejs/plugin-react 6.3 add nothing toquorum exposes, so patch stays; claude-opus and claude-sonnet accepted patch
- **R-5:** Coverage wording (four code-review passes, all before the first push; claude-sonnet asked for the llm-endpoint claim to be checked): every finding was in the fragments' 'exercised by' text, none in the dependency changes; at the head the AI SDK fragments say the packages are imported by llm.ts (and google-adapter.ts for google), exercised by typecheck, next build and the suites that load llm.ts unmocked, among them src/server/ai/llm-endpoint.test.ts, which calls getModel() for each provider; the ai fragment names the four runtime import sites and says streaming suites mock `ai`; the xyflow fragment says the memory map has no component test. The chair confirmed llm-endpoint.test.ts imports ./llm without mocks and calls getModel() for openai, compatible, groq and google
- **R-6:** After the merge (#1045 acceptance; all seats): each of #981, #984, #989, #990, #991, #994, #995, #996, #997 and #998 is closed with 'Applied in #1046, merged at <sha>'; deploy-dev.yml is dispatched with environment=nonprod and no tag (builds HEAD) and its success is recorded on #1045; production is not deployed; the nonprod runtime check (health, assistant chat, memory map) is tracked on #1012

## Ballots

- **Round 1** (revision 1, slate `42921640b24cfd6323c22eaff780a2653131ece3b3db2ec4113ec70c8ef99d8a`, head `27b222b`): claude-opus ACCEPT ×6 + REVISE C-1, R-1; claude-sonnet ACCEPT ×7 + REVISE C-1; deepseek ACCEPT ×5 + REVISE M-1, C-1, R-1. All six REVISE votes asked for the same two corrections (C-1 miscounted the removed nested `@ai-sdk/provider` pairs as three, not four; R-1 had to require the three nonprod runtime checks before any production release rather than list them) and were adopted at revision 2; dispositions recorded in the run state by the chair.
  - Recorded response SHA-256: claude-opus `ddb50e9ad2040756c3bc1b85a0f1c4e65bd7fbe73a122d710cc5c65ed009d275`, claude-sonnet `02a74e2e70be3f31f4647085d4bfd57e39dbe5e9483bc9bc90c35ddbe1cb443d`, deepseek `f2eaed65b05f72000c07c4c17c65a683a3e9939554ba5983a344c26b0483a813`.
- **Round 2** (revision 2, slate `21f11ff82441d668a8dd8f4490de467cc385d98145a368ccbddc15fc2faa7fa4`, head `27b222b`): claude-opus ACCEPT ×8, claude-sonnet ACCEPT ×8, deepseek ACCEPT ×8.
  - Recorded response SHA-256: claude-opus `be38a3637b51db2c70c883efb10a2db5eadc4bfeb3c081576c74af22314950cb`, claude-sonnet `99f10765b9a3ce404157b2f852c2c809a3c74c12316b64e2d849934789980c8f`, deepseek `75646d493d332283bb7dddd36fffb5ae4aa4d478278b1eeb96a0ef01d15d090e`.
- **Retained dissent** carried into revision 2: the six round-1 REVISE votes with their adopted dispositions (`retained_dissent` in the ledger).

## Process accounting

The decision's log covers the run:
- 9 substantive calls by counted members, 0 of them failed;
- 1,612,861 input and 68,707 output tokens, as reported by the providers;
- 783 s of accounted call time;
- 14 actionable findings;
- no extension; both reserved rounds were used (round 2 adopted two corrections asked for by all three seats).

The independent code-reviewer pass, the provider probes and the hosted CI runs are not in the log. Cost was not computed, because no pricing was supplied.

## Communication-contract assessment

This board indicates no schema change. The Claude seats read a read-only snapshot and DeepSeek the same material inline. All three discovery reports converged on the same three concerns (the untested `ai` runtime path, the dormant Vercel gateway surface and the unverified setup-node digest), and the chair answered each with evidence rather than argument (a real-SDK smoke, a GitHub tag comparison, a follow-up issue). Round 1 caught a chair error (a miscounted lockfile fact) and a weak acceptance criterion; all three seats asked for the same corrections, which were adopted verbatim in substance. One process note for the chair: the first trusted test receipt failed twice on timing flakes under host load and was split into its own receipt, which then passed; the receipts and the two failed attempts are kept. Every member echoed the circulated revision and digest in both rounds.

## Files (`/home/aiciv/arb-runs/cto-editor/tqdeps-board/`, private)

- Providers: `providers-*.json`
- Run inputs and accounting: `grounding.md`, `accounting.jsonl`, `accounting-summary.json`, `context.json`
- Discovery and reviewer passes: discovery envelopes and reports (`disc-*`), the four code-reviewer envelopes (`cr*.envelope.json`)
- Ledger drafts and packet: `draft*.json`, `ledger*.json`, `packet.json`
- Checks and prompts: `checks.json`, `prepare*.json`, prompts, ballots
- Results: `submit*.json`, `validate.json`, `RUN.sqlite`, `citation-digest.txt`
- This record.
