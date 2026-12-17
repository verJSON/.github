# ARB chair record — arb-ed546-r1: second verjson-editor Renovate batch (verjson-editor#570)

- **Run ID:** `arb-ed546-r1` (one round of two reserved, no extension).
- **Date:** 2026-12-17 (UTC)
- **Subject head:** verjson-editor#570 at `8a86db8eb33d1a659d642ff8fedd5c1a0d290539` (base main `4ff1d73832300cb5175d7a9d3ace360e9edd8cd9`). Discovery ran at `5924c24a3540da7bf65dce33c3aef7267bd14be8`.
- **Verdict: APPROVED.** verjson-editor#570 may merge at exact head `8a86db8eb33d1a659d642ff8fedd5c1a0d290539`. All three verified members unanimously accepted every candidate on the revision-2 slate; round 1 had one REVISE (claude-opus, R-4, an evidence citation), adopted at revision 2.
- **Ledger slate digest:** `53aa7017a6bae395ee387ce150cd6f12a7a45841da9369780ff7075ac670a217` (ledger v3, revision 1, round 1 of 2).
- **Validator:** `validate_ledger.py ledger.json --state RUN.sqlite` exits 0 with `APPROVED`, `full_slate`, `next_action: NONE`, `run_state_verified: true`, `board_consensus: true`, `delivery_conditions_clear: true` and `errors: []`.

## ADR 0271 receipt citation

The consumer's input is the first `canonical-slate-json` fence below. Its body is one JSON line, and its SHA-256 is the **citation slate digest**.

```canonical-slate-json
{"heads":{"verJSON/verjson-editor#570":"8a86db8eb33d1a659d642ff8fedd5c1a0d290539"},"items":["M-1","C-1","R-1","R-2","R-3","R-4","R-5"],"ledger_slate_sha256":"53aa7017a6bae395ee387ce150cd6f12a7a45841da9369780ff7075ac670a217","run_id":"arb-ed546-r1","status":"APPROVED"}
```

- **Citation run id:** `arb-ed546-r1`
- **Citation slate digest (SHA-256 of the fence body):** `28c47b8fa3e3767edd4fefd505eb5310d3b35dbc17eb65838cff4f4244f40190`
- **Ledger slate digest:** `53aa7017a6bae395ee387ce150cd6f12a7a45841da9369780ff7075ac670a217`

## Charter and process

- **Question:** under verJSON/.github ADR 0271, may verJSON/verjson-editor#576 merge at its exact head? #576 closes four items from the 2026-12-17 triage (#539):
  - **#546:** `scripts/check-verjson-publish-ranges.mjs` accepts for a root `@verjson/*` range only an exact version or `^`/`~` on a full MAJOR.MINOR.PATCH (prerelease/build allowed), refusing every floating, comparator, hyphen, dual-major, dist-tag and URL/git/file/npm/workspace shape, each with a test; a dated amendment to ADR 0060 and the guard's header comment document the grammar.
  - **#550:** the selection-toolbar browser spec flaked because prosemirror-view before 1.44 re-applies the editor's selection 20 ms after focus while the tests pressed Home/Shift+End at once; setup-only callers now select through the editor and one dedicated test keeps proving a browser-made selection opens the toolbar (polling an own 20 ms timer queued behind the resync); toolbar source unchanged; proof: a stall-injecting probe 2/100 → 0/100, the spec ×10 clean on 1.42.8 and 1.44.4.
  - **#549:** export-pdf gains the maximum-column-dimension capacity test, asserting today's refusal (`ExportLayoutMismatchError`), pinned until #575 decides the wide-table policy.
  - **#542:** docs name the current `@verjson/ai` 14, vitest 5.1.2 and vite 8.4.2. Four NEXT fragments, all patch. No editor behaviour change; lockfile unchanged.
- **Decision owner:** Pouya (pyousefi). The owner's clarification (2026-12-17, relayed by the team lead): review and resolve the outstanding verjson-editor PRs and issues, bugs first, through PRs with the normal process. Standing authority (portal, 2026-12-11): "Take this as standing authority to proceed with your recommendations as long as all options are documented along with the reason for your recommendation. Your recommendation should not necessarily be the most expedient but in line with our company ethos, principles. and software and AI engineering best practices and architecture."
- **Discovery** (`5924c24`):
  - claude-opus-5-5: MERGE. P1 (ADR 0060 still described the `*`-only guard), P2 (two accepted shapes untested), P3 (#549 test should cite #575; fragment presented the refusal as designed), P4 (550 fragment omitted the kept keyboard test).
  - claude-sonnet-5-5: MERGE. P1 (the keyboard test does not isolate the `selectionchange` listener), P2 (lockfile still 1.42.8; real-user race until #574), P3 (#575 pointer).
  - deepseek-v4-pro: MERGE. AR-1 (document the accepted grammar), AR-2 (#575 pointer), AR-3 (`selectionchange` not isolated).
- **Chair dispositions** (`8a86db8`, one docs/test commit by the implementing agent and one fragment wording fix by the chair after a third independent code-review pass):
  - ADR 0060 gains a dated amendment with the accepted and refused grammar, the current error message and the dual-major note (original text untouched); the guard's header comment carries the same; `^14.1.0-rc.1` and `14.0.0+meta` are tested as accepted.
  - The #549 test comment and fragment point at #575 and call the refusal today's behaviour.
  - The 550 fragment names the kept keyboard test and says the 1.44 adoption is tracked in #574 (this tree still resolves 1.42.8); the test comment states it proves the browser-made-selection path end to end, not the `selectionchange` listener alone (a native selection in the focused editor always dispatches a transaction; the pointer-activation test already sets a native selection).
- **Review before push:** implemented by an agent session; three independent claude-opus-5-5 code-review passes (pass 1: the #550 change had lost the browser-made-selection coverage, fixed in e8c05dc; pass 2: the new test's wait was elapsed time, fixed in 5924c24; pass 3 on the ARB-proposals commit: one fragment over-claimed the 1.44 adoption, fixed by the chair with the reviewer's wording in 8a86db8).
- **arb-ed546-r1, round 1** (revision 1, at `8a86db8`): unanimous ACCEPT on all 7 candidates (claude-opus, claude-sonnet, deepseek-v4-pro); validator APPROVED, full_slate, run_state_verified. (A first circulation of this ballot was stopped before any response was recorded because the chair's template header named the wrong PR number; the recorded ballots are the corrected circulation.)
- **Chair checks at the head** (trusted runner, Node 26.15.0), with no blocking result from `prepare_review.py`:
  - build, `npm test`, lint and `npm ls --all` (receipt ed-suite); the changelog contract test, `render-next.sh` and `git diff --check` (ed-contract); the NEXT base-to-head check (ed-next);
  - at 5924c24 (the head minus docs and comments): functional browser project 166/166 (2 workers); the selection-toolbar spec ×10 on one worker, 150/150.
- **Hosted CI at the head:** CI run 50064764122 (`ci / build-test`, `ci / eligibility`, `ci-node-floor`, `test-levels`), changelog contract (50064763218), generated artifacts (50064763732) and AI review authorization arm (50064758192) succeeded at the first attempt; mergeStateStatus CLEAN.
- **Not verified:**
  - the PDF wide-table policy (#575);
  - the real-user focus-resync race, fixed by prosemirror-view 1.44 in #574, not here.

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
| claude-opus | `claude` | claude-opus-5-5 (probe 2026-12-17T12:49:29.179976+00:00; every call's `modelUsage`) | yes |
| claude-sonnet | `claude` | claude-sonnet-5-5 (probe 2026-12-17T12:49:32.855520+00:00; every call's `modelUsage`) | yes |
| deepseek | `deepseek_member.py` (verjson-agents ADR 0047) | deepseek-v4-pro (probe 2026-12-17T12:49:35.218226+00:00; every call's API response `model` and `system_fingerprint`, kept as JSON output) | yes |

Counted members come from two providers: Anthropic (two Claude models) and DeepSeek.

## Slate

- **M-1:** Merge verdict: verJSON/verjson-editor#576 MAY merge at exact head 8a86db8eb33d1a659d642ff8fedd5c1a0d290539. Every discovery finding (claude-opus P1-P4; claude-sonnet P1-P3; deepseek-v4-pro AR-1..AR-3), recorded at 5924c24, is resolved or dispositioned as C-1 and R-1..R-5 state, and the change 5924c24..8a86db8 (docs, test comments, two accepted-shape test cases, one fragment wording fix) introduces no new defect
- **C-1:** Direction (all three seats): four small, independent fixes in one PR with one fragment each and no editor behaviour change; the guard change is tooling that only runs at publish (and the release caller publishes with --ignore-scripts, so the manifest tests are the enforcement, as ADR 0060 records); the real root manifest (^14.0.0, ^0.2.0) passes; the lockfile is unchanged (prosemirror-view stays 1.42.8 on this branch); impact patch on all four fragments is right
- **R-1:** Guard grammar (claude-opus P1, P2; deepseek-v4-pro AR-1): the accepted grammar (exact, or ^/~ on a full MAJOR.MINOR.PATCH with optional prerelease/build) and the shapes refused on purpose (comparator sets, hyphen ranges, || dual-major, ^14, 14.x, dist-tags, URL/git/file/npm/workspace specs) are documented in the guard's header comment and in a dated amendment appended to ADR 0060 (original text untouched) that quotes the current error message and says a future dual-major peer range needs the guard changed first; ^14.1.0-rc.1 and 14.0.0+meta are now tested as accepted; v14.0.0 and =14.0.0 are refused though equivalent to accepted forms (acceptable)
- **R-2:** #550 diagnosis and coverage (claude-opus P4, claude-sonnet P1, P2; deepseek-v4-pro AR-3): the race is prosemirror-view <1.44 re-applying the editor's selection 20 ms after focus; the toolbar source is not at fault and is unchanged; the fix is in the spec (setup-only callers select through the editor; one dedicated test keeps proving a browser-made Home/Shift+End selection opens the toolbar, waiting on an own 20 ms timer queued behind the resync rather than elapsed time); proof: a stall-injecting probe failed 2/100 with the old steps and 0/100 with the helper, the spec ran x10 clean on 1.42.8 and 1.44.4; the test comment states it proves the browser-selection path end to end, not the selectionchange listener in isolation (a native selection inside the focused editor always dispatches a transaction, so isolating it is not cheap; the existing pointer-activation test already sets a native selection); the 550 fragment names the kept test and says prosemirror-view 1.44 no longer resyncs a moved selection, adoption tracked in #574 (this tree still resolves 1.42.8)
- **R-3:** #549 pinned refusal (claude-opus P3, claude-sonnet P3, deepseek-v4-pro AR-2): asserting today's behaviour (ExportLayoutMismatchError, blockId p-0) keeps the 10,000-cell path under the #548 budget instead of skipping it; the test comment says it is pinned until #575 decides between fitting wide tables and a typed capacity error, and the 549 fragment says the refusal is today's behaviour, not the designed outcome; #575 is open with the policy options
- **R-4:** Docs (#542, all seats no finding): import-pdf README ai 7 -> 14 (the document-evidence/validation import still exists in 14), docs/editor-family-surfaces.md no longer names 7.1.0 and records the GGUF peer conflict against 14.0.0, THIRD_PARTY.md vitest 5.1.2 and vite 8.4.2 match the lockfile; scripts/editor-family/README.md already said 14.0.0; CHANGELOG/ADR history untouched
- **R-5:** Review before push (disclosure): implemented by an agent session; three independent claude-opus-5-5 code-review passes: pass 1 one defect (the #550 change had lost browser-made-selection coverage) and the #575 ask; pass 2 one (the new test's wait was elapsed time, a sleep in disguise); pass 3 on the ARB-proposals commit one wording defect (the 550 fragment claimed the 1.44 adoption had landed here), fixed by the chair with the reviewer's wording in the head commit

## Ballots

- **Round 1** (revision 1, slate `53aa7017a6bae395ee387ce150cd6f12a7a45841da9369780ff7075ac670a217`, head `8a86db8`): claude-opus ACCEPT ×7, claude-sonnet ACCEPT ×7, deepseek ACCEPT ×7.
  - Recorded response SHA-256: claude-opus `662905b6c02f1a97113a7a53f05b2be5fd2712d11bbdc3b0080aabc11eefc0ec`, claude-sonnet `a4b77aa1df506959097f0d7501b2093d00822ad015f7c70f80c75a5887301aea`, deepseek `3009ee7eb4e9b00643ab99746e7c3fcf1f097578869b1b9f4e7bf469824c0fb3`.
  - A first circulation of the same revision was stopped before any member response was recorded, because the chair's ballot header named the wrong pull request (a template copy error); the recorded ballots are from the corrected circulation.

## Process accounting

The decision's log covers the run:
- 6 substantive calls by counted members, 0 of them failed;
- 1,743,668 input and 46,021 output tokens, as reported by the providers;
- 581 s of accounted call time;
- 10 actionable findings;
- no extension; both reserved rounds were used (round 2 adopted one evidence-citation correction).

The independent code-reviewer pass, the provider probes and the hosted CI runs are not in the log. Cost was not computed, because no pricing was supplied.

## Communication-contract assessment

This board indicates no schema change. The Claude seats read a read-only snapshot and DeepSeek the same material inline. All three discovery reports converged (MERGE with proposals), and the chair answered every proposal with a documented change (a dated ADR amendment rather than a rewrite, test cases, pointers to the open #575, exact wording about what the kept keyboard test proves). One chair process error is recorded: the first ballot circulation carried a wrong PR number in its header and was stopped before any response was recorded; the corrected circulation is the one counted. Every member echoed the revision and digest.

## Files (`/home/aiciv/arb-runs/cto-editor/b546/`, private)

- Providers: `providers-*.json`
- Run inputs and accounting: `grounding.md`, `accounting.jsonl`, `accounting-summary.json`, `context.json`
- Discovery and reviewer passes: discovery envelopes and reports (`disc-*`), the four code-reviewer envelopes (`cr*.envelope.json`)
- Ledger drafts and packet: `draft*.json`, `ledger*.json`, `packet.json`
- Checks and prompts: `checks.json`, `prepare*.json`, prompts, ballots
- Results: `submit*.json`, `validate.json`, `RUN.sqlite`, `citation-digest.txt`
- This record.
