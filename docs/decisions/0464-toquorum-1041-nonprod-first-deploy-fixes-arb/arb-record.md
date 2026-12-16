# ARB chair record — arb-tq1041-r1: toquorum#1041 nonprod first-deploy fixes

- **Run ID:** `arb-tq1041-r1`. Discovery ran at `300b05ffd05d51a6ada7d5ec6ed4bd04e0c5b251`.
- **Date:** 2026-12-16 (UTC)
- **Subject head:** toquorum#1041 at `2a5cb92e318f9da319671581939b6358c60099aa`. Its base is main `8feea296ae4cf2b7bedd550e806b6451f45ee79f`.
- **Verdict: APPROVED.** toquorum#1041 may merge at exact head `2a5cb92e318f9da319671581939b6358c60099aa`, subject to the delivery conditions below. In round 2, all three verified members accepted every candidate unanimously.
- **Ledger slate digest:** `5ae4855197ffdd146ae73508f8d7d55c79733b6b87f45827a56a05ce66b071ac` (ledger v3, revision 2, round 2 of 2).
- **Validator:** `validate_ledger.py r2/ledger.json --state RUN.sqlite` exits 0 with these results:
  - `APPROVED`, scope `full_slate`, `next_action: NONE`;
  - `run_state_verified: true`, `board_consensus: true`;
  - `delivery_conditions_clear: true`;
  - `errors: []`.

## ADR 0271 receipt citation

The consumer's input is the first `canonical-slate-json` fence below. Its body is one JSON line, and its SHA-256 is the **citation slate digest**.

```canonical-slate-json
{"heads":{"verJSON/toquorum#1041":"2a5cb92e318f9da319671581939b6358c60099aa"},"items":["M-1","C-1","R-1","R-2","R-3","R-4","R-5","R-6","R-7"],"ledger_slate_sha256":"5ae4855197ffdd146ae73508f8d7d55c79733b6b87f45827a56a05ce66b071ac","run_id":"arb-tq1041-r1","status":"APPROVED"}
```

- **Citation run id:** `arb-tq1041-r1`
- **Citation slate digest (SHA-256 of the fence body):** `dd0f4c47006387c42dba694ee25a670097d9c54421ef2e5d427f5a5ecb63095f`
- **Ledger slate digest:** `5ae4855197ffdd146ae73508f8d7d55c79733b6b87f45827a56a05ce66b071ac`

## Charter and process

- **Question:** Merge adjudication under verJSON/.github ADR 0271: may verJSON/toquorum#1041 merge at exact head 2a5cb92e318f9da319671581939b6358c60099aa (base main 8feea296ae4cf2b7bedd550e806b6451f45ee79f)? It fixes nonprod's first run (toquorum#1009, #1012; D-203): deploy-dev.yml reads the nonprod staging bucket's owner as projectNumber from gcloud's raw bucket resource (the standardised view has no project number, so the first nonprod deploy, run 49844286520, refused its own bucket) and names an empty owner; scripts/nonprod-seed-and-smoke-identities.sh pins the VM's images by the deploy's 12-character tag for the reviewed SHA instead of a full-SHA tag no deploy produces, with a contract test tying the two widths; docs and fragments. Discovery at 300b05f by claude-opus-5-5 (MERGE: ARB-O1 to ARB-O3), claude-sonnet-5-5 (MERGE: P-1, P-2, A-1) and deepseek-v4-pro (MERGE: ARB-1 to ARB-4); the chair adopted or dispositioned each at the head, with independent code-review passes on every delta. Acceptance: every candidate accepted by every required member. Non-goals: running the deploy, the seed run, DNS, Cloudflare and Access settings.
- **Authority:** the cto decided the fixes (D-203) under the owner's standing authorities, quoted verbatim:
  - portal, 2026-12-11: "Take this as standing authority to proceed with your recommendations as long as all options are documented along with the reason for your recommendation. Your recommendation should not necessarily be the most expedient but in line with our company ethos, principles. and software and AI engineering best practices and architecture."
  - portal, 2026-12-14: "standing authority for you to go on every blocker that needs my approval to proceed: go 1006"
- **The defect that started this:** the first nonprod deploy, [run 49844286520](https://github.com/verJSON/toquorum/actions/runs/49844286520) at `8feea29`, ended with `gs://toquorum-nonprod_cloudbuild belongs to project number '', not 262731751486`, before Cloud Build ran. The seed-run defect was found while reading the scripts before the first run.
- **Chair checks at the head** (`prepare_review.py`, re-run for revision 2, Node 26.15.0; `substantive_review_allowed: true`, nothing blocking):
  - the nonprod, deploy-safety, decision-log, features, fragment-arity, AI-workflow, Node-version and required-check contract tests;
  - `bash -n` on the seed script;
  - the four documentation renders and the secret scan of base..head;
  - the NEXT base-to-head check;
  - the canonical changelog engine (`.github@23bfafd`) validating base..head.
  - Hosted CI at the head is green: CI 49848465647, Integration & E2E 49848463796, changelog contract 49848463828 and generated artifacts 49848464890.
- **Independent claude-opus-5-5 code review:**
  - pass 1 at `55f37e4` found that nothing tied the two tag widths together, and a contract test was added (R-2);
  - pass 2 at `300b05f` returned NO DEFECTS;
  - pass 3, on the discovery delta, found the rollback wording overstated, and it was reworded (R-4);
  - pass 4 at `2a5cb92` returned NO DEFECTS.
- **Decision rule:** `unanimous`, quorum 3, all members required, round policy `discover_verify_escalate`.

## Standards grounding
- status: complete_ungrounded
- reason: explicit_origin
- config_origin: explicit
- config_provenance: null
- source: verJSON/verjson-docs:governance/architecture-review-context.json@main
- config_sha: 99922ec9c26a86324c4907f51af1ea17f306c3e2
- manifest_sha256: d100e2af07e692a694a346ab0ea4dec1414fdde4607c9ac4184eae857b9675e9 (resolver-manifest-v1)
- binding_sha256: 03c49475095928ada58ba1b2fd3b2ca4c9f3944a6b20e9853a68c1fa62c926e4 (resolver-binding-v1)
- canonical_complete: true
- sources:
  - engineering-standards VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:CANON.md [git_commit, available]
  - code-style VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:agents/code-style/README.md [git_commit, available]
  - ci-tiers VerJSON/.github@8d31834894b0c97b60b84fa27cdbef70f7395732:docs/ci-workflow-tiers.md [git_commit, available]
  - node-workflows VerJSON/.github@8d31834894b0c97b60b84fa27cdbef70f7395732:docs/node-workflows.md [git_commit, available]
  - protected-reviews VerJSON/.github@8d31834894b0c97b60b84fa27cdbef70f7395732:docs/ruleset-conformance.md [git_commit, available]
  - merge-admission-decision VerJSON/.github@8d31834894b0c97b60b84fa27cdbef70f7395732:docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt/README.md [git_commit, available]
  - merge-admission-runbook VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:agents/merge-admission/README.md [git_commit, available]
  - delivery-workflow VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/workflow.md [git_commit, available]
  - infrastructure-overview VerJSON/.github@8d31834894b0c97b60b84fa27cdbef70f7395732:docs/infrastructure/README.md [git_commit, available]
  - runner-routing VerJSON/.github@8d31834894b0c97b60b84fa27cdbef70f7395732:docs/runner-routing.md [git_commit, available]
  - runner-lanes-decision VerJSON/.github@8d31834894b0c97b60b84fa27cdbef70f7395732:docs/decisions/0040-runner-lanes-and-admission-axes/README.md [git_commit, available]
  - platform-composition VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:architecture/platform-composition/README.md [git_commit, available]
  - capability-catalog VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:catalog/packages/README.md [git_commit, available]
  - security-practices VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/security.md [git_commit, available]
  - security-policy VerJSON/.github@8d31834894b0c97b60b84fa27cdbef70f7395732:SECURITY.md [git_commit, available]
  - dependency-principles VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:architecture/dependency-principles/README.md [git_commit, available]
  - ownership-boundaries VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:architecture/ownership-boundaries/README.md [git_commit, available]
  - decision-placement VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:governance/decision-placement/README.md [git_commit, available]
  - agent-message-contracts-decision VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:docs/decisions/0036-versioned-schema-contracts-for-agent-messages/README.md [git_commit, available]
  - agent-message-contracts-adoption VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:contracts/agent-messages/adoption.json [git_commit, available]
  - agile-ai-manifesto VerJSON/agile-ai-manifesto@15d91cb19be0b3889165b7a7ca7bb905afbcd831:public/index.html [git_commit, available]
  - tda-review-guide VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:governance/technical-design-authority/README.md [git_commit, available]
- gaps: none

Organization standards: complete_ungrounded (explicit_origin; verJSON/verjson-docs:governance/architecture-review-context.json@main). This work was not checked against published organization standards; it makes no standards-compliance or methodological-independence claim.

## Members and identity

| Member | CLI | Served model (response metadata) | Counted |
| --- | --- | --- | --- |
| claude-opus | `claude` | claude-opus-5-5 (probe 2026-12-16T16:28:32.092143+00:00; every call's `modelUsage`) | yes |
| claude-sonnet | `claude` | claude-sonnet-5-5 (probe 2026-12-16T16:28:36.107262+00:00; every call's `modelUsage`) | yes |
| deepseek | `deepseek_member.py` (verjson-agents ADR 0047) | deepseek-v4-pro (probe 2026-12-16T16:28:30.460401+00:00; every call's API response `model`, kept as JSON output) | yes |

The deepseek member's discovery text self-reported "claude-sonnet-5-5". Its API response named `deepseek-v4-pro` as the served model, and identity follows the response metadata (R-7).

## Slate

- **M-1:** Merge verdict: verJSON/toquorum#1041 MAY merge at exact head 2a5cb92e318f9da319671581939b6358c60099aa. Every discovery finding (claude-opus ARB-O1 to ARB-O3; claude-sonnet P-1, P-2, A-1; deepseek-v4-pro ARB-1 to ARB-4), recorded at 300b05f, is resolved or dispositioned as C-1 and R-1..R-7 state, and the change 300b05f..2a5cb92 (empty-owner error and its test, tag wording in DEPLOY.md and the seed comment, two D-203 alternatives) introduces no new defect
- **C-1:** Direction (all three seats MERGE at discovery): fix nonprod's first run in place, keeping both safety checks. The staging-bucket owner check stays and reads the owner correctly; the seed run keeps its pin of the VM's build, now at the width the deploy actually tags; production builds and tags are unchanged (D-203)
- **R-1:** First nonprod deploy refused its own staging bucket (run 49844286520 at 8feea29: "belongs to project number '', not 262731751486"): gcloud's standardised bucket view has no project_number field. Resolved: `gcloud storage buckets describe "$staging" --raw --format='value(projectNumber)'`, and an empty owner now fails with its own error before the comparison (claude-opus ARB-O3 adopted); every empty, missing or mismatched value still fails closed
- **R-2:** The seed run (#1036) required app/builder images tagged with the full 40-hex SHA, but deploy-dev.yml tags TAG="${GITHUB_SHA::12}", so it would refuse every deployed VM. Resolved: expected_tag="${expected_sha:0:12}" for the app glob, the local image id, the builder image and IMAGE_TAG; the checkout is still pinned by the full SHA; a new contract test reads both files and fails if the widths drift (independent code review pass 1; changing the workflow to ::7 made it fail); a full-SHA VM image is refused
- **R-3:** D-203's buckets.list alternative gave the wrong reason (claude-opus ARB-O1): more IAM would not have filled the missing display field. Adopted: the alternative now reads as another gcloud surface (buckets list) needing project-wide storage.buckets.list, and says the empty owner was a missing display field, not a missing permission
- **R-4:** Tag wording (claude-opus ARB-O2, claude-sonnet P-2; a later code-review pass found the first rewording overstated): DEPLOY.md and the seed script's remote-command comment now say a build deploy tags the 12-character commit prefix, that the reviewed commit must first be deployed by a build dispatch with no tag input, and that the run checks which tag the VM runs, not how it was deployed (a rollback to any other tag is refused)
- **R-5:** Record the nonprod-only full-SHA tag option (deepseek-v4-pro ARB-4). Adopted as a rejected alternative in D-203: two tag widths for one workflow and its rollback input, for a pin the full-SHA checkout check and the 12-hex prefix already give; one width shared by the deploy, the seed run and the contract test instead
- **R-6:** The --raw fix is proven only by text match and gcloud source reading (claude-sonnet P-1; claude-opus noted the same limit). Delivery condition, not a code change: after merge, a nonprod build dispatch of main must pass "Build + push images (Cloud Build)", and its run id is recorded on toquorum#1009; if it fails, the fix is reopened
- **R-7:** No action, recorded: (a) a 12-hex prefix is a slightly weaker remote pin than the full SHA; a collision is impractical, the checkout stays full-SHA pinned and images were already selected by tag, not content (claude-sonnet A-1); (b) the NEXT fragment carries id + refs: 1009, 1012 because NEXT/2026-12-14-issue-1009-... already owns issue:1009 and the changelog engine allows one issue identity per issue; the hosted changelog contract passes (claude-opus, claude-sonnet); (c) deepseek-v4-pro's discovery text self-reported 'claude-sonnet-5-5' while its API response's served model is deepseek-v4-pro, and identity follows the response metadata

## Ballots

- **round 1, revision 1** (head `2a5cb92`, slate `cb109748928ff0609efeeaada74516fa1212047cd20f87aeab941d82aaa55ee2`): claude-opus ACCEPT ×9; claude-sonnet ACCEPT ×9; deepseek ACCEPT ×8, REVISE M-1. Outcome: CHANGES_REQUESTED (deepseek-v4-pro REVISE on M-1; the chair rejected the correction and made the wording exact in revision 2).
  - Response SHA-256: claude-opus `cb353f9bad4ab2ebdf32829d8e4537ac4edd56242187992cdc6ae7f7b3cb22e4`, claude-sonnet `ff6d0c64e069cd5f1ddd6c4944ebe134649c2105f359dfbbabdedf61062b35a7`, deepseek `544fcbbf433f8b52a54369b163f35860aa0dbacaebe9bd46d0627c5f4717d3ac`.
- **round 2, revision 2** (head `2a5cb92`, slate `5ae4855197ffdd146ae73508f8d7d55c79733b6b87f45827a56a05ce66b071ac`): claude-opus ACCEPT ×9; claude-sonnet ACCEPT ×9; deepseek ACCEPT ×9. Outcome: APPROVED.
  - Response SHA-256: claude-opus `ccc3819b63193242cf54f77840cbeee15e3e2a334eeeb353c304dfe94dc821f9`, claude-sonnet `04ae97eac2599088bd94c19252cd8a4f5846371b0c620cf3d37063f6e8280912`, deepseek `f9c4e25e6080bad667a7b0ab89d899db1573864cdd5a066f915e1379cd6aa5ba`.

- **Dissent:**
  - **Round 1:** deepseek-v4-pro voted REVISE on M-1, asking to replace "ADR 0202 receipt" with "ADR 0271 receipt" in the acceptance criterion.
  - **Chair disposition: `rejected`, recorded in the run state.** The merge needs both artifacts: the arb-consensus citation (ADR 0271) and the exact-head independent-review receipt (ADR 0202, with ADR 0257's exact-head admission). Revision 2 changed only M-1's acceptance text, which now names each artifact with its ADR.
  - **Round 2:** all three members accepted, deepseek-v4-pro included.
  - No dissent is open.

## Delivery conditions

1. **Before merging:** #1041 merges at `2a5cb92` only when its exact-head CI has succeeded, the PR is CLEAN, and both the ADR 0271 citation and the ADR 0202 receipt are posted.
2. **After merging (R-6):** a nonprod build dispatch of main must pass "Build + push images (Cloud Build)". Its run id is recorded on toquorum#1009; if it fails, the fix is reopened. Merging deploys nothing.
3. **Before the seed run:** the seed run (#1012) needs a build deploy of the merged SHA on the VM and must run before the nonprod DNS record exists, as `deploy/DEPLOY.md` says.

## Process accounting

- 9 substantive calls in one run (2 rounds reserved, both used).
- 2,045,946 input and 81,799 output tokens.
- 867 s of call time, with 8 actionable findings.
- Cost was not computed, because no pricing was supplied.

## Files (`/home/aiciv/arb-runs/cto-editor/np1009/board/`, private)

These are kept for audit:

- the build and ballot scripts, drafts, ledgers, the packet, the prepare outputs and checks;
- the discovery reports, the code-review prompts and reports, and the diffs;
- the ballot envelopes;
- `RUN.sqlite`, `r2/validate.json` and `accounting*`;
- `citation-digest.txt`;
- this record.
