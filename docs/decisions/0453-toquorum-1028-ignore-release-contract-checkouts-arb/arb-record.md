# ARB chair record — arb-tq1028-r2: toquorum release contract-checkout ignores (toquorum#1028)

- **Run ID:** `arb-tq1028-r2`, chained from `arb-tq1028-r1`.
- **Date:** 2026-12-14 (UTC)
- **Subject head:** toquorum#1028 at `8568f9130b76637e3015cabb428290dbac093ff4`, base main `d720418cf9402ab0c06ddbfae4fb4c176b630f80`. Discovery ran at `ea3064dd279b4a96731ca2b6ab50015fc873c493`.
- **Verdict: APPROVED.** toquorum#1028 may merge at exact head `8568f9130b76637e3015cabb428290dbac093ff4`. All three verified members unanimously accepted every candidate on the slate.
- **Ledger slate digest:** `378d3b13325b528950208dcf2d34b5db74bc3b9ad40879c693c48fe75fd0078b` (ledger v3, revision 1, round 1 of 1 in this run).
- **Validator:** `validate_ledger.py ledger.json --state RUN.sqlite` exits 0 with:
  - `APPROVED`, scope `full_slate`, `next_action: NONE`;
  - `run_state_verified: true`, `board_consensus: true`, `delivery_conditions_clear: true`;
  - `errors: []`.

## ADR 0271 receipt citation

The consumer's input is the first `canonical-slate-json` fence below. Its body is one JSON line, and its SHA-256 is the **citation slate digest**.

```canonical-slate-json
{"heads":{"verJSON/toquorum#1028":"8568f9130b76637e3015cabb428290dbac093ff4"},"items":["M-1","C-1","R-1","R-2","R-3","R-4","R-5"],"ledger_slate_sha256":"378d3b13325b528950208dcf2d34b5db74bc3b9ad40879c693c48fe75fd0078b","run_id":"arb-tq1028-r2","status":"APPROVED"}
```

- **Citation run id:** `arb-tq1028-r2`
- **Citation slate digest (SHA-256 of the fence body):** `a67ab85771f2e5d5fbc3ae7e182cffe9f92e29f81bdb273d0d5598620a97a22b`
- **Ledger slate digest:** `378d3b13325b528950208dcf2d34b5db74bc3b9ad40879c693c48fe75fd0078b`

## Charter and process

- **The decision this implements.** The team lead made it under the owner's authority. Both statements, verbatim:
  - "standing authority for you to go on every blocker that needs my approval to proceed: go 1006" (portal, 2026-12-14);
  - "Take this as standing authority to proceed with your recommendations as long as all options are documented along with the reason for your recommendation. Your recommendation should not necessarily be the most expedient but in line with our company ethos, principles. and software and AI engineering best practices and architecture." (portal, 2026-12-11).
- **Why.** Release run 49420371928 (v0.11.0 at `d720418`, carrying the #1006 RCE fix) failed in "Verify the tree the snapshot will tag". The org release workflow checks its contracts out inside the workspace, and toquorum's `npm run lint` covered `.changelog-contract`: 10 `no-require-imports` errors in the contract's own CommonJS files. Nothing was tagged or deployed.
- **Decision (D-196): option 1.** toquorum's eslint global ignores (root-anchored) and `.gitignore` skip exactly `.changelog-contract` and `.verjson-npm-acquisition-contract`, and tsconfig excludes them as defence in depth. A regression test asserts that both are ignored and that toquorum's own source stays linted, including look-alike names and nested directories with the same name. Options:
  1. **Ignore them in toquorum:** chosen. Production still runs a known RCE (#1006), and this small, toquorum-local change is correct on its own merits: lint should never cover vendored tooling checkouts.
  2. **Check the contracts out under `$RUNNER_TEMP` in the shared `release.yml`:** this is the root-cause fix. It touches every adopter and needs its own owner and board, so it is filed as verJSON/.github#2441 and does not gate this release.
  3. **Skip lint in the release verify:** rejected, it weakens the gate.
  4. **Rewrite the contract's files:** rejected, they are not this repository's code.
- **Reproduction:** with both contracts at `23bfafdd` in the workspace, lint fails before the change and passes after. Typecheck, lint and the full vitest suite (2630 tests) pass with the contracts present. Removing the ignore fails the regression test.
- **Discovery** (at `ea3064d`): claude-opus, claude-sonnet and deepseek-v4-pro all voted MERGE, with proposals. They are dispositioned as R-1 to R-5. The code-reviewer pass cr37 found no defects.
- **arb-tq1028-r1, round 1** (at `8568f91`, slate `ad67bbb8763b9b24e11ae20b6e6e24500f02adc4590217283292d2beb0ba61d9`):
  - claude-sonnet and deepseek-v4-pro: ACCEPT ×7.
  - claude-opus: REVISE R-1 (which record says what). The wording was adopted verbatim and the head is unchanged. The run was chained with an `extend` entry quoting both authorities.
  - Recorded response SHA-256: claude-opus `5787628e01f6ee7dee3d824b2c638b0ac552299edc03208c7d782e88edc4f33f`, claude-sonnet `75b8a3f845dd3fe6132f659e3a567452687cd30561b45034fe89317b76b9e135`, deepseek `0f15bc2798e38f856af9a33b9d9b37c194ffa865e7152bc16c7b1e11ee7011a3`.
- **arb-tq1028-r2:** unanimous ACCEPT ×7. Recorded response SHA-256: claude-opus `d8ca02308df31743a7e973a41fc6f4eb913d90d873346b7219b833dff75c643b`, claude-sonnet `46455ed0734f60cf41a141d94ba6d5c4f4cdd65e498e438404d19dae80ed185f`, deepseek `ab851f806538eac742a925ef80cc6f6a26b6e55fc67be475425f787b35c8fda2`.
- **Hosted CI** succeeded at the head, and mergeStateStatus was CLEAN.
- **After merge:** re-run the #1010 preflight, re-cut the release with `expected_head` pinned, and verify production.
- **Decision rule:** `unanimous`, quorum 3, all members required, `discover_verify_escalate`.
- **CI:** this board does not attest CI. The merge gate's exact-head checks apply separately.

## Standards grounding
- status: complete_ungrounded
- reason: explicit_origin
- config_origin: explicit
- config_provenance: null
- source: verJSON/verjson-docs:governance/architecture-review-context.json@main
- config_sha: 99922ec9c26a86324c4907f51af1ea17f306c3e2
- manifest_sha256: 51c39dade6deb57ae88e82f666e2a82575147c2d3c4564bc2178d3adcf21ad24 (resolver-manifest-v1)
- binding_sha256: 583f6a6c3bf578b50f51d5a12d7e876f044559909d8519fa65d39bfbf87300a1 (resolver-binding-v1)
- canonical_complete: true
- sources:
  - engineering-standards VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:CANON.md [git_commit, available]
  - code-style VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:agents/code-style/README.md [git_commit, available]
  - ci-tiers VerJSON/.github@ec45c09ef386c4236bb4e20d0f6083b35c4bd4c2:docs/ci-workflow-tiers.md [git_commit, available]
  - node-workflows VerJSON/.github@ec45c09ef386c4236bb4e20d0f6083b35c4bd4c2:docs/node-workflows.md [git_commit, available]
  - protected-reviews VerJSON/.github@ec45c09ef386c4236bb4e20d0f6083b35c4bd4c2:docs/ruleset-conformance.md [git_commit, available]
  - merge-admission-decision VerJSON/.github@ec45c09ef386c4236bb4e20d0f6083b35c4bd4c2:docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt/README.md [git_commit, available]
  - merge-admission-runbook VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:agents/merge-admission/README.md [git_commit, available]
  - delivery-workflow VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/workflow.md [git_commit, available]
  - infrastructure-overview VerJSON/.github@ec45c09ef386c4236bb4e20d0f6083b35c4bd4c2:docs/infrastructure/README.md [git_commit, available]
  - runner-routing VerJSON/.github@ec45c09ef386c4236bb4e20d0f6083b35c4bd4c2:docs/runner-routing.md [git_commit, available]
  - runner-lanes-decision VerJSON/.github@ec45c09ef386c4236bb4e20d0f6083b35c4bd4c2:docs/decisions/0040-runner-lanes-and-admission-axes/README.md [git_commit, available]
  - platform-composition VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:architecture/platform-composition/README.md [git_commit, available]
  - capability-catalog VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:catalog/packages/README.md [git_commit, available]
  - security-practices VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/security.md [git_commit, available]
  - security-policy VerJSON/.github@ec45c09ef386c4236bb4e20d0f6083b35c4bd4c2:SECURITY.md [git_commit, available]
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
| claude-opus | `claude` | claude-opus-5-5 (probe 2026-12-14T14:38:42.984350+00:00; every call's `modelUsage`) | yes |
| claude-sonnet | `claude` | claude-sonnet-5-5 (probe 2026-12-14T14:38:47.326228+00:00; every call's `modelUsage`) | yes |
| deepseek | `deepseek_member.py` (verjson-agents ADR 0047) | deepseek-v4-pro (probe 2026-12-14T14:38:49.456898+00:00; every call's API response `model` and `system_fingerprint`) | yes |

## Slate

- **M-1:** Merge verdict: verJSON/toquorum#1028 MAY merge at exact head 8568f9130b76637e3015cabb428290dbac093ff4. Every discovery finding (claude-opus P-1..P-4; claude-sonnet F1-F6; deepseek-v4-pro F1-F3), recorded at ea3064d, is resolved or dispositioned as C-1 and R-1..R-5 (as revised after round 1 of arb-tq1028-r1) state, and the change ea3064d..8568f91 introduces no new defect. After merge: re-run the #1010 preflight, re-cut the release with expected_head pinned, and verify production
- **C-1:** Scope (all three verified): the eslint global ignores and .gitignore entries are anchored at the repository root and match exactly the two checkout directories, so no toquorum source is excluded; vitest collects only src/**/*.test.{ts,tsx}; next build and typecheck already passed in the failed run; the repository has no scripts/release-verify.sh, so the verify runs build, typecheck, lint and test; locally, with both contracts at 23bfafdd in the workspace, lint fails before the change and passes after, and typecheck, lint and the full vitest suite pass
- **R-1:** Records (claude-opus P-1, P-2; claude-sonnet F2-F4; deepseek-v4-pro F1): D-196 and the UPDATELOG call the tsconfig exclude defence in depth (tsc's ** skips dot-directories and nothing imports the contracts) and the acquisition-contract ignore pre-emptive (release.yml removes it before verify, line 445); the changelog and NEXT say the typecheck excludes them as a precaution; the eslint comment states both, and cites the workflow's refusal of both paths (release.yml lines 223 and 427)
- **R-2:** Root anchoring tested (claude-opus P-3; claude-sonnet F6): the regression test asserts that src/.changelog-contract/x.ts and src/.verjson-npm-acquisition-contract/x.ts stay linted, alongside the look-alike file and representative source
- **R-3:** After #2441 (claude-opus P-4; claude-sonnet F5): D-196 says the ignores stay as a harmless guard against vendored checkouts once verJSON/.github#2441 lands and may be removed by a reviewed change; a third contract path would need adding, which the shared-workflow fix removes the need for
- **R-4:** Test strength (deepseek-v4-pro F3; claude-sonnet F1): the tsconfig and .gitignore checks are string checks, acceptable because the tsconfig entry is defensive and the active protections are the eslint ignores (behaviour-tested with isPathIgnored) and that nothing imports the contracts; docs/TEST_RESULTS.md is regenerated and test:results:check passes at the head
- **R-5:** Review before push (toquorum CLAUDE.md): an independent claude-opus-5-5 pass (cr37) found no defects; its timeout nit is applied

## Process accounting

The decision log covers arb-tq1028-r1 and r2:
- 9 substantive calls, 0 failed;
- 615,482 input and 116,823 output tokens, as reported;
- 939 s of accounted call time;
- 14 actionable findings;
- one `extend` entry, quoting both authorities.

The log does not include the code-reviewer passes or the probes.

## Communication-contract assessment

No schema change is indicated. Discovery was unanimous MERGE with exact, checkable proposals. The only dissent concerned a record's own wording, and fresh ballots settled it.
