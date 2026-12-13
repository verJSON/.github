# ARB chair record — arb-ed-release-r1: verjson-editor release range pins (verjson-editor#544)

- **Run ID:** `arb-ed-release-r1` (one round of two reserved, no extension).
- **Date:** 2026-12-13 (UTC)
- **Subject head:** verjson-editor#544 at `f8f5f81249e94ee0e405f55f7218e595b4fac50f` (base main `632d53ee4270cb08f538e93633619de7e7f6c8ae`). Discovery ran at `efe9da8ee143ca65937a5e8e90daed0a0c70557d`.
- **Verdict: APPROVED.** verjson-editor#544 may merge at exact head `f8f5f81249e94ee0e405f55f7218e595b4fac50f`. All three verified members unanimously accepted every candidate on the slate.
- **Ledger slate digest:** `7c506a35d6e48094438a647cff74d29c5fbf6fda1e538594de1bf554df59b1d0` (ledger v3, revision 1, round 1 of 2).
- **Validator:** `validate_ledger.py ledger.json --state RUN.sqlite` exits 0 with `APPROVED`, `full_slate`, `next_action: NONE`, `run_state_verified: true`, `board_consensus: true`, `delivery_conditions_clear: true` and `errors: []`.

## ADR 0271 receipt citation

The consumer's input is the first `canonical-slate-json` fence below. Its body is one JSON line, and its SHA-256 is the **citation slate digest**.

```canonical-slate-json
{"heads":{"verJSON/verjson-editor#544":"f8f5f81249e94ee0e405f55f7218e595b4fac50f"},"items":["M-1","C-1","R-1","R-2","R-3","R-4","R-5","R-6","R-7","R-8","R-9","R-10","R-11","R-12"],"ledger_slate_sha256":"7c506a35d6e48094438a647cff74d29c5fbf6fda1e538594de1bf554df59b1d0","run_id":"arb-ed-release-r1","status":"APPROVED"}
```

- **Citation run id:** `arb-ed-release-r1`
- **Citation slate digest (SHA-256 of the fence body):** `b280ed0388c4e7922790322b399723bcf29990e52e68be737027010eee8d3b3d`
- **Ledger slate digest:** `7c506a35d6e48094438a647cff74d29c5fbf6fda1e538594de1bf554df59b1d0`

## Charter and process

- **Question:** under verJSON/.github ADR 0271, may verJSON/verjson-editor#544 merge at its exact head? #544 fixes #543 and records ADR 0060.
  - **Pins:** the root `@verjson/ai` development and peer ranges become `^14.0.0`, and `@verjson/tsconfig` becomes `^0.2.0`. These are the lines the lockfile resolves and CI tests.
  - **Private adapter and harness:** the import-pdf adapter takes the same AI peer range. The opt-in editor-family harness pins `@verjson/ai` `^14.0.0` and `@verjson/document-contracts` `^0.4.1`.
  - **Tests:** the manifest tests assert the pins, that the guard passes, and that the guard still refuses a floating manifest.
  - **Release:** the generated release caller (contract v5.0.0) then derives v1.0.0 from v0.1.0, because three `impact: major` fragments are pending and the engine has no 0.x rule. The caller packs and publishes with `--ignore-scripts`. The manifest tests therefore enforce the pins, in the pull-request lane and in the release `verify` job.
- **Decision owner:** Pouya (pyousefi). The team lead relayed the owner's task: "incorporate verjson-editor in toquorum and deploy to nonprod.toquorum.com for testing" (2026-12-13). This decision was made under the standing authority (portal, 2026-12-11): "Take this as standing authority to proceed with your recommendations as long as all options are documented along with the reason for your recommendation. Your recommendation should not necessarily be the most expedient but in line with our company ethos, principles. and software and AI engineering best practices and architecture."
- **Discovery** (`efe9da8`):
  - claude-opus-5-5: MERGE, with proposals P1-P4.
  - claude-sonnet-5-5: CHANGES. F1 is a defect: ADR 0060 said Accepted before approval. F2-F8 are proposals.
  - deepseek-v4-pro: CHANGES. D1 is a defect: the options table contradicted the ADR's own analysis of the guard's scope. P1-P3 are proposals.
- **Chair dispositions** (`88f670d`, `f8f5f81`):
  - ADR 0060 is marked Proposed until this run approves. Option (a) and the "floating again" consequence are reworded.
  - The changelog engine rule is now cited. The chair ran `validate_release_bump` on this fragment set: an explicit v0.2.0 is refused, "selected fragments require a major bump from v0.1.0 to v1.0.0; requested v0.2.0", and v1.0.0 is accepted.
  - The release `verify` job is named as the second enforcement point, and the ADR notes that 14.0.0 is the tested version and later 14.x versions are trusted.
  - The #543 fragment states the net requirement and what 1.0.0 covers (the public API, not milestones M3–M5).
  - CONTRIBUTING's release steps now match the generated caller.
  - A test asserts that the root AI development range equals the peer range.
  - Follow-up #546 covers the guard accepting floating ranges other than `*`. #542 already tracks the stale `docs/editor-family-surfaces.md` line.
- **Review before push:** four independent claude-opus-5-5 code-reviewer passes ran.
  - Pass 1 found four issues, all fixed.
  - Pass 2 found none.
  - Pass 3's wording precision was applied.
  - Pass 4 found one docs inconsistency (the ADR export list), fixed.
  - The final one-line ADR consequence edit was pushed without a separate pass. It was in the circulated delta, and the ballots reviewed it.
- **arb-ed-release-r1, round 1** (revision 1, at `f8f5f81`): unanimous ACCEPT on all 14 candidates.
- **Chair checks at the head** (trusted runner, Node 26.13.1), with no blocking result from `prepare_review.py`:
  - the manifest tests and the publish guard;
  - the changelog contract test, `gen-adr-index.test.sh`, `render-next.sh` and `git diff --check`;
  - the NEXT base-to-head check;
  - the editor-family clean install.
  - At `efe9da8`, the full chain (`npm ci`, build, `npm test`, lint) passed, and `npm publish --dry-run` ran `prepublishOnly` with the guard passing.
- **Hosted CI at the head:** run 49179767734 (ci / eligibility, ci / build-test, ci-node-floor / build-test, test-levels), plus changelog contract and generated artifacts, all succeeded.
- **Not verified:**
  - the release dispatch and publication, which follow the merge;
  - the editor-family interop test: no published GGUF peers AI 14 (verjson-ai-gguf#157).

- **Decision rule:** `unanimous`, quorum 3, all members required, `discover_verify_escalate`.
- **CI:** this board does not attest CI. The merge gate's exact-head checks apply separately.

## Standards grounding
- status: complete_ungrounded
- reason: explicit_origin
- config_origin: explicit
- config_provenance: null
- source: verJSON/verjson-docs:governance/architecture-review-context.json@main
- config_sha: 99922ec9c26a86324c4907f51af1ea17f306c3e2
- manifest_sha256: 5223b3daff2230926014ea0d18337215660429d8b64775f6ed422b664d07eaa5 (resolver-manifest-v1)
- binding_sha256: b6c5006b504ae54e634e81e958133d8d3d9e7ea99d729ebcba3fa02aa35cdac1 (resolver-binding-v1)
- canonical_complete: true
- sources:
  - engineering-standards VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:CANON.md [git_commit, available]
  - code-style VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:agents/code-style/README.md [git_commit, available]
  - ci-tiers VerJSON/.github@a38b0396228f6d88bb0e893b539df248c7b9d9f7:docs/ci-workflow-tiers.md [git_commit, available]
  - node-workflows VerJSON/.github@a38b0396228f6d88bb0e893b539df248c7b9d9f7:docs/node-workflows.md [git_commit, available]
  - protected-reviews VerJSON/.github@a38b0396228f6d88bb0e893b539df248c7b9d9f7:docs/ruleset-conformance.md [git_commit, available]
  - merge-admission-decision VerJSON/.github@a38b0396228f6d88bb0e893b539df248c7b9d9f7:docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt/README.md [git_commit, available]
  - merge-admission-runbook VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:agents/merge-admission/README.md [git_commit, available]
  - delivery-workflow VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/workflow.md [git_commit, available]
  - infrastructure-overview VerJSON/.github@a38b0396228f6d88bb0e893b539df248c7b9d9f7:docs/infrastructure/README.md [git_commit, available]
  - runner-routing VerJSON/.github@a38b0396228f6d88bb0e893b539df248c7b9d9f7:docs/runner-routing.md [git_commit, available]
  - runner-lanes-decision VerJSON/.github@a38b0396228f6d88bb0e893b539df248c7b9d9f7:docs/decisions/0040-runner-lanes-and-admission-axes/README.md [git_commit, available]
  - platform-composition VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:architecture/platform-composition/README.md [git_commit, available]
  - capability-catalog VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:catalog/packages/README.md [git_commit, available]
  - security-practices VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/security.md [git_commit, available]
  - security-policy VerJSON/.github@a38b0396228f6d88bb0e893b539df248c7b9d9f7:SECURITY.md [git_commit, available]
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
| claude-opus | `claude` | claude-opus-5-5 (probe 2026-12-13T23:17:10.419752+00:00; every call's `modelUsage`) | yes |
| claude-sonnet | `claude` | claude-sonnet-5-5 (probe 2026-12-13T23:17:15.030953+00:00; every call's `modelUsage`) | yes |
| deepseek | `deepseek_member.py` (verjson-agents ADR 0047) | deepseek-v4-pro (probe 2026-12-13T23:17:17.201393+00:00; every call's API response `model` and `system_fingerprint`, kept as JSON output) | yes |

Counted members come from two providers: Anthropic (two Claude models) and DeepSeek.

## Slate

- **M-1:** Merge verdict: verJSON/verjson-editor#544 MAY merge at exact head f8f5f81249e94ee0e405f55f7218e595b4fac50f. Every discovery finding (claude-opus P1-P4; claude-sonnet F1-F8; deepseek-v4-pro D1, P1-P3), recorded at efe9da8, and every code-reviewer finding is resolved or dispositioned as C-1 and R-1..R-12 state, and the change efe9da8..f8f5f81 introduces no new defect
- **C-1:** Direction (all three agree): pinning to the tested lines is the right fix; ^14.0.0 is the right width (not *, which claimed every AI major; not exact, which would force a release per AI patch; the host toquorum runs ^14.0.0); the root peer, the import-pdf peer and the editor-family harness are coherent and the lockfile mirrors match the manifests with resolved versions unchanged (ai 14.0.0, tsconfig 0.2.0, document-contracts 0.4.1); the tarball is self-contained (src imports only @tiptap/*, react and @verjson/ai subpaths; files dist/README/LICENSE; './styles.css' and './server' exports; react peer ^19.0.0; engines >=26.13.1); the guard resolves its manifest relative to itself, so the temp-dir regression test is meaningful
- **R-1:** ADR status (claude-sonnet F1 defect): ADR 0060 said Accepted before the board approved; it now reads 'Proposed in verJSON/verjson-editor#544. It takes effect when ARB run arb-ed-release-r1 (or a run chained from it) approves', matching ADR 0059's precedent
- **R-2:** Option (a) consistency (deepseek-v4-pro D1 defect): the options table said floating ranges meant no release could be published, contradicting the ADR's own finding that the release caller skips the guard; option (a) now says a direct npm publish is refused but the generated caller would publish peer @verjson/ai: *, an untested claim of compatibility with every AI major, so no acceptable registry release exists; the 'floating again' consequence now names what re-floating trips (manifest tests in the PR lane and release verify job, and a direct publish)
- **R-3:** Version derivation is cited, not inferred (claude-sonnet F2): ADR 0060 cites derived_release_bump in Verjson/.github v5.0.0 scripts/changelog.py (highest impact major maps to previous major + 1); the chair ran validate_release_bump on this fragment set: explicit v0.2.0 is refused ('selected fragments require a major bump from v0.1.0 to v1.0.0; requested v0.2.0') and v1.0.0 accepted; releasing only the non-major fragments as 0.x is rejected because the code under release contains the Node floor and the AI peer change; a prerelease cannot be published by the caller (npm needs --tag, the caller passes none)
- **R-4:** 1.0.0 scope and the changelog's AI requirements (claude-opus P1, claude-sonnet F3): the #543 fragment, which becomes part of CHANGELOG/v1.0.0.md, states that the release requires @verjson/ai ^14.0.0 and Node >=26.13.1, that this supersedes the earlier ^7.1.0 (#214) and floating (#538) notes, and that 1.0.0 states the public API (DocumentEditor, createSession, ./server, ./styles.css), not that milestones M3-M5 are complete; ADR 0060 names the same four exports
- **R-5:** Enforcement points (claude-opus P2, claude-sonnet F4): ADR 0060 names both places the manifest tests run, the required ci / build-test check on every pull request and the release caller's verify job on the dispatch commit before tag or publish (run_clean npm test), and notes that an executable scripts/release-verify.sh would replace that default suite and must keep the workspace tests
- **R-6:** Guard scope (claude-opus P3, claude-sonnet F5): the guard refuses only the literal *, which predates this PR; the exact-string manifest test is the enforcement today; widening the guard or documenting it as advisory is follow-up verjson-editor#546
- **R-7:** Release instructions (claude-opus P4, deepseek-v4-pro P1): CONTRIBUTING's Releases section now says to dispatch from main with a blank version and expected_head set to the authorized main commit, and that an explicit tag is validated against the same rule and refused if it does not match
- **R-8:** Test design (claude-sonnet F6, deepseek-v4-pro P2): a new assertion requires the root @verjson/ai development range to equal the peer range; the exact-string range snapshot is kept on purpose, so any range change (including a new @verjson dependency or an AI major from Renovate) fails until a deliberate edit, which ADR 0060 wants; moving the assertions out of the import-pdf package is not done (they predate this PR there)
- **R-9:** Tested version vs range (claude-sonnet F7): ADR 0060 states @verjson/ai 14.0.0 is the version tested and ^14.0.0 trusts later 14.x minors under SemVer; a latest-14 lane is not added
- **R-10:** Other stale AI version text (claude-sonnet F8): docs/editor-family-surfaces.md:29 ('AI 7.1.0') is already tracked by verjson-editor#542, which lists that line; this PR corrects only the editor-family README it touches
- **R-11:** Editor-family lockfile (deepseek-v4-pro P3): the chair ran `npm --prefix scripts/editor-family ci --omit=peer` at the head and it installs cleanly from the updated lockfile; the interop test needs a GGUF artifact whose peer admits AI 14, and no published GGUF does (newest 4.0.0 peers >=11 <12, verjson-ai-gguf#157), so it is not run, as before this PR
- **R-12:** Review before push: four independent claude-opus-5-5 code-reviewer passes ran before each push (first: four findings fixed; second: none; third: wording precision applied; fourth, on the discovery-fix delta: one docs inconsistency, the ADR export list, fixed); the final one-line ADR consequence fix (R-2) was pushed without a separate pass and is in the circulated delta

## Ballots

- **Round 1** (revision 1, slate `7c506a35d6e48094438a647cff74d29c5fbf6fda1e538594de1bf554df59b1d0`, head `f8f5f81`): claude-opus ACCEPT ×14, claude-sonnet ACCEPT ×14, deepseek ACCEPT ×14.
  - Recorded response SHA-256: claude-opus `c01b035edea00def8c7dacee13bb9dc28a5d853fa2ad709efb38937b4c3e33bc`, claude-sonnet `d1130303f68108965060298963fff245ffb30bfd4e55b0a80dfb919bb6a5261d`, deepseek `36852c98298b40656ea8c8f15a8ef07de0d9af94e00f123f8ba50e6e43a911fe`.

## Process accounting

The decision's log covers the run:
- 6 substantive calls by counted members, 0 of them failed;
- 2,549,984 input and 80,465 output tokens, as reported by the providers;
- 656 s of accounted call time;
- 16 actionable findings;
- no extension; one of the two reserved rounds was used.

The four independent code-reviewer passes, the provider probes and the hosted CI runs are not in the log. Cost was not computed, because no pricing was supplied.

## Communication-contract assessment

This board indicates no schema change. The Claude seats read a read-only snapshot and DeepSeek the same material inline. The two discovery defects came from different seats: claude-sonnet found the ADR status and deepseek found the options-table contradiction. Each was found by one seat and missed by the others, which supports keeping three distinct seats. Every member echoed revision 1 and the digest.

## Files (`/home/aiciv/arb-runs/cto-editor/brel/`, private)

- Providers: `providers-*.json`
- Run inputs and accounting: `grounding.md`, `accounting.jsonl`, `accounting-summary.json`, `context.json`
- Discovery and reviewer passes: discovery envelopes, the code-reviewer envelopes (`cr*.envelope.json`)
- Ledger drafts and packet: `draft*.json`, `ledger*.json`, `packet.json`
- Checks and prompts: `checks.json`, `prepare*.json`, prompts, ballots
- Results: `submit*.json`, `validate.json`, `RUN.sqlite`, `citation-digest.txt`
- This record.
