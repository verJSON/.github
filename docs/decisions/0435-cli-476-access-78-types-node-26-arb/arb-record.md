# ARB chair record — arb-tn26-r1: verjson-cli and verjson-access on the Node 26 LTS types (verjson-cli#476, verjson-access#78)

- **Run ID:** `arb-tn26-r1` (two rounds of two reserved, no extension).
- **Date:** 2026-12-14 (UTC)
- **Subject heads:**
  - verjson-cli#476 at `58cb3144b2852d5908bca1fd7996bc7da85ddb84` (base main `c847a35ef06f3f645ed708ce18746ad68f005ec4`).
  - verjson-access#78 at `0805ffc3b6b06369ea1523600b21459fbd016104` (base main `50dcfd0001b1f9af663820eb1054ae8930ee21da`).
  - Discovery ran at verjson-cli `dca95cb226321b3832f93ddc9812844b6a4ed1c1` / verjson-access `c0e5627c43b443a128474c93c60520f506a1ccd2`.
- **Verdict: APPROVED.** verjson-cli#476 may merge at exact head `58cb3144b2852d5908bca1fd7996bc7da85ddb84`, and verjson-access#78 at exact head `0805ffc3b6b06369ea1523600b21459fbd016104`. All three verified members unanimously accepted every candidate on the revision-2 slate.
- **Ledger slate digest:** `01e57ef38b26de1c0e414c9702471b46836c595938d50ed2e73efb1234b53768` (ledger v3, revision 2, round 2 of 2).
- **Validator:** `validate_ledger.py ledger.json --state RUN.sqlite` exits 0 with these results:
  - `APPROVED`, scope `full_slate`, `next_action: NONE`;
  - `run_state_verified: true`, `board_consensus: true`;
  - `delivery_conditions_clear: true`;
  - `errors: []`.

## ADR 0271 receipt citation

The consumer's input is the first `canonical-slate-json` fence below. Its body is one JSON line, and its SHA-256 is the **citation slate digest**.

```canonical-slate-json
{"heads":{"verJSON/verjson-access#78":"0805ffc3b6b06369ea1523600b21459fbd016104","verJSON/verjson-cli#476":"58cb3144b2852d5908bca1fd7996bc7da85ddb84"},"items":["M-1","C-1","R-1","R-2","R-3","R-4","R-5","R-6","R-7","R-8"],"ledger_slate_sha256":"01e57ef38b26de1c0e414c9702471b46836c595938d50ed2e73efb1234b53768","run_id":"arb-tn26-r1","status":"APPROVED"}
```

- **Citation run id:** `arb-tn26-r1`
- **Citation slate digest (SHA-256 of the fence body):** `6092486cefb68bd4a8343ef8612b4d688cb538492577573efe33455f4f28c3b7`
- **Ledger slate digest:** `01e57ef38b26de1c0e414c9702471b46836c595938d50ed2e73efb1234b53768`

## Charter and process

- **Question:** under verJSON/.github ADR 0271, two pull requests are up for merge at their exact heads:
  - may verJSON/verjson-cli#476 merge? It fixes verjson-cli#474.
  - may verJSON/verjson-access#78 merge? It fixes verjson-access#77.
- **Owner direction** (Pouya, relayed by the team lead, 2026-12-14): "all verjson library dependencies to the most recent versions including node to 26 LTS". Node 26 ("Lithium") has been Active LTS since 2026-10-28, per nodejs.org `index.json` and nodejs/Release `schedule.json`. Its latest patch is 26.15.0 (2026-12-07).
- **Change, the same in both repositories:**
  - `@types/node` moves from ^24.19.2 to ^26.6.12, the newest published Node 26 types and `dist-tags.latest`. The types trail Node's minor, so no 26.13 types exist.
  - The lockfile changes only `@types/node` 26.6.12 and its `undici-types` 8.9.0. In verjson-access both are dev-only. In verjson-cli, runtime dependencies also require `@types/node`, so the production tree changes only in these two type-declaration packages.
  - A NEXT fragment in each repository.
  - **Not changed:** `engines.node >=26.13.1` and both `ci-levels.json` levels on 26.13.1 were already on Node 26 LTS.
- **@verjson dependencies** were already at their latest GitHub Packages releases, so none changes:
  - verjson-cli: `ci` 3.0.0, `cli-cloud` 2.2.0, `cli-projects` 2.0.0, `eslint-config` 1.0.1, `tsconfig` 0.2.0, and the transitive `infra` 0.20.1;
  - verjson-access: `email` 0.8.0, `observability-adapters` 3.3.0, `eslint-config` 1.0.1, `tsconfig` 0.2.0.
- **`npm audit --omit=dev`:** verjson-access 0 before and 0 after. verjson-cli 6 before and the same 6 after (1 critical, 2 high, 3 moderate). They are pre-existing and filed as verjson-cli#475.
- **Precedent:** the same change in verjson-editor#558 (ADR 0432) and toquorum#1007 / toquorum-infra#26 (ADR 0433).
- **Decision owner:** Pouya (pyousefi), on the direction above, under the standing authority (portal, 2026-12-11).
- **Discovery** (cli `dca95cb` / access `c0e5627`):
  - claude-opus-5-5: cli CHANGES (C1, missing `npm test` evidence, classified as an evidence defect), access MERGE. Proposals C2 and C3; alignment A1 and A2.
  - claude-sonnet-5-5: MERGE both. Proposals F1, F3 and F5; alignment F2 and F4.
  - deepseek-v4-pro: MERGE both, with two proposals.
- **Chair dispositions:**
  - **Fragment wording:** both fragments now say the types track the Node 26 major and trail its minor, and the cli fragment names the packages that require `@types/node`. Heads moved to cli `58cb314` / access `0805ffc`, with fragment-only deltas.
  - **C1:** the node:test suite gives an identical result on main and the head on the chair's host. Every failure is environmental. Hosted CI `test` at the exact head is the gate.
  - **C2:** filed as verjson-cli#477. The test-file typecheck reports the same 65 errors on main and the head.
  - **C3:** not adopted. The organization preset already holds majors on the Dependency Dashboard.
  - **Other findings:** the search for Node 24 pins found none, and the Renovate PRs (verjson-cli#433, verjson-access#33) are closed after merge.
- **arb-tn26-r1, round 1** (revision 1): claude-sonnet and deepseek ACCEPT ×10. claude-opus ACCEPT ×8, with REVISE on R-3 (the 11 tests neither passing nor failing were not accounted for) and R-5 (verjson-access's Renovate configuration source was not cited). The chair adopted both corrections as revision 2, which adds evidence only. The heads did not change.
- **Round 2** (revision 2, at the same heads): unanimous ACCEPT on all 10 candidates.
- **Chair checks at the heads** (trusted runner, Node 26.13.1), with no blocking result from `prepare_review.py` for either repository, at both revisions:
  - verjson-cli: build, typecheck, lint, `check:repo`, `test:release-prepare`, `test:release-cli-schema`, `test:release-candidate` and `test:cli-cloud-compat`; the changelog contract test, `test:changelog-render-empty` and `git diff --check`; the NEXT base-to-head check.
  - verjson-access: build, typecheck, lint, `format:check` and `test`; the changelog contract test and `git diff --check`; the NEXT base-to-head check.
  - At the discovery head: `package-smoke`, `test:cli-projects-compat` and `test:cli-projects-compat:contract` passed.
  - The verjson-cli node:test suite, on main and at the discovery head: 2462 tests each, with pass 2397, fail 54, skipped 11 and cancelled 0. The lists of failing and skipped tests are identical on both.
    - The failures are environmental: child processes started with a cleared environment cannot load the host's libatomic, and one Python kit runs offline.
    - The skips are locale tests, because en_US.UTF-8 is not installed.
- **Not verified:**
  - the verjson-cli node:test suite as a full pass on this host. Hosted CI runs it.
  - any deployment or release. None is part of this change.

- **Decision rule:** `unanimous`, quorum 3, all members required, `discover_verify_escalate`.
- **CI:** this board does not attest CI. The merge gate's exact-head checks apply separately.

## Standards grounding
- status: complete_ungrounded
- reason: explicit_origin
- config_origin: explicit
- config_provenance: null
- source: verJSON/verjson-docs:governance/architecture-review-context.json@main
- config_sha: 99922ec9c26a86324c4907f51af1ea17f306c3e2
- manifest_sha256: f9684401b0185a60acbd2c4f541491a2f29cfa301ca3a6c053cc47f6a68a6afe (resolver-manifest-v1)
- binding_sha256: a6d4b993ebc7437a2c2b3ba40617d2b1774c35686eb322b7aac6b383e70932c5 (resolver-binding-v1)
- canonical_complete: true
- sources:
  - engineering-standards VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:CANON.md [git_commit, available]
  - code-style VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:agents/code-style/README.md [git_commit, available]
  - ci-tiers VerJSON/.github@26d152ad200dd53108bc9dabae22e7c2dae0c5ec:docs/ci-workflow-tiers.md [git_commit, available]
  - node-workflows VerJSON/.github@26d152ad200dd53108bc9dabae22e7c2dae0c5ec:docs/node-workflows.md [git_commit, available]
  - protected-reviews VerJSON/.github@26d152ad200dd53108bc9dabae22e7c2dae0c5ec:docs/ruleset-conformance.md [git_commit, available]
  - merge-admission-decision VerJSON/.github@26d152ad200dd53108bc9dabae22e7c2dae0c5ec:docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt/README.md [git_commit, available]
  - merge-admission-runbook VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:agents/merge-admission/README.md [git_commit, available]
  - delivery-workflow VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/workflow.md [git_commit, available]
  - infrastructure-overview VerJSON/.github@26d152ad200dd53108bc9dabae22e7c2dae0c5ec:docs/infrastructure/README.md [git_commit, available]
  - runner-routing VerJSON/.github@26d152ad200dd53108bc9dabae22e7c2dae0c5ec:docs/runner-routing.md [git_commit, available]
  - runner-lanes-decision VerJSON/.github@26d152ad200dd53108bc9dabae22e7c2dae0c5ec:docs/decisions/0040-runner-lanes-and-admission-axes/README.md [git_commit, available]
  - platform-composition VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:architecture/platform-composition/README.md [git_commit, available]
  - capability-catalog VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:catalog/packages/README.md [git_commit, available]
  - security-practices VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/security.md [git_commit, available]
  - security-policy VerJSON/.github@26d152ad200dd53108bc9dabae22e7c2dae0c5ec:SECURITY.md [git_commit, available]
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

| Member | CLI | Served model | Counted |
| --- | --- | --- | --- |
| claude-opus | `claude` (probe); Claude Code general-purpose subagent with model `opus` (board calls) | claude-opus-5-5 (probe 2026-12-14T12:13:02.671541+00:00, response metadata; each board response also states its model id) | yes |
| claude-sonnet | `claude` (probe); Claude Code general-purpose subagent with model `sonnet` (board calls) | claude-sonnet-5-5 (probe 2026-12-14T12:13:07.100301+00:00, response metadata; each board response also states its model id) | yes |
| deepseek | `deepseek_member.py` (verjson-agents ADR 0047) | deepseek-v4-pro (probe 2026-12-14T12:13:01.939638+00:00; every call's API response `model` and `system_fingerprint`, kept as JSON output) | yes |

Counted members come from two providers: Anthropic (two Claude models) and DeepSeek.

## Slate (revision 2)

- **M-1:** Merge verdict: verJSON/verjson-cli#476 MAY merge at exact head 58cb3144b2852d5908bca1fd7996bc7da85ddb84 and verJSON/verjson-access#78 MAY merge at exact head 0805ffc3b6b06369ea1523600b21459fbd016104. Every discovery finding (claude-opus C1-C3, A1, A2; claude-sonnet F1-F5; deepseek-v4-pro findings 1-2), recorded at cli dca95cb / access c0e5627, is resolved or dispositioned as C-1 and R-1..R-8 state, and the fragment-only changes dca95cb..58cb314 and c0e5627..0805ffc introduce no new defect
- **C-1:** Direction (all three seats): Node 26 has been Active LTS since 2026-10-28 (first LTS v26.13.0, latest v26.15.0; Node 24 in maintenance since 2026-10-20, nodejs.org index.json and nodejs/Release schedule.json). Both repositories already declare engines >=26.13.1 (verjson-cli also in packages/cli-schema) and run both ci-levels.json levels on 26.13.1; neither changes, and neither keeps a .nvmrc. @types/node moves to ^26.6.12, which is the newest published Node 26 types and dist-tags.latest. Every @verjson dependency is already at its latest GitHub Packages release (cli: ci 3.0.0, cli-cloud 2.2.0, cli-projects 2.0.0, eslint-config 1.0.1, tsconfig 0.2.0, transitive infra 0.20.1; access: email 0.8.0, observability-adapters 3.3.0, eslint-config 1.0.1, tsconfig 0.2.0). Each lockfile changes only @types/node 26.6.12 and undici-types 8.9.0. npm audit --omit=dev: verjson-access 0 before and after; verjson-cli 6 before and the same 6 after
- **R-1:** Types trail the runtime minor (deepseek-v4-pro finding 1; claude-sonnet F2 and claude-opus A1 as alignment): no @types/node newer than 26.6.12 exists, so APIs added after Node 26.6 have no declarations. Both NEXT fragments no longer say the types 'match' the runtime; they say the types track the Node 26 major and trail its minor. Renovate picks up later 26.x types as non-major updates
- **R-2:** cli fragment names the requiring packages (claude-sonnet F1): the lockfile shows protobufjs (under @grpc/grpc-js) and the @types/express family (under @pulumi/gcp) require @types/node, which is why it is not dev-flagged in verjson-cli; the fragment now names them
- **R-3:** verjson-cli test evidence (claude-opus C1, filed as an evidence defect; arb-tn26-r1 claude-opus REVISE adopted): the chair ran the node:test suite on Node 26.13.1 on both main c847a35 and the discovery head dca95cb on this host. Both report tests 2462, pass 2397, fail 54, skipped 11, todo 0, cancelled 0. The sorted lists of failing tests and of skipped tests are each identical on main and head. Every failure is environmental: child processes started with a cleared environment cannot load this host's libatomic, and one Python kit runs offline. All 11 skips are locale tests that skip because en_US.UTF-8 is not installed. test:cli-schema passes all 48 tests, and its package-smoke step fails for the same libatomic reason on both. The authoritative evidence is the required hosted CI, whose script plan runs test, at each exact head; the merge gate requires it green
- **R-4:** verjson-cli test files are not type-checked (claude-opus C2): pre-existing and outside this change; filed as verjson-cli#477. The chair measured a typecheck that includes tests/**/*.ts: 65 errors on main and the same 65 at the discovery head, differing only in paths, so the @types/node 26 bump adds none
- **R-5:** Renovate rule capping @types/node at the runtime major (claude-opus C3): not adopted (arb-tn26-r1 claude-opus REVISE adopted: the configuration source is now cited for both repositories). verjson-cli's renovate.json extends local>Verjson/renovate-config. verjson-access has no renovate.json; it inherits Verjson/renovate-config@23c625d org-inherited-config.json, which extends the same local>Verjson/renovate-config preset with onboarding false and requireConfig optional. That preset's default.json holds every major update on the Dependency Dashboard with dependencyDashboardApproval and no PR until a human approves. verjson-access's own Dependency Dashboard (#8) shows it in effect, listing the typescript v7 and node v26 majors under Pending Approval. So an @types/node 27 bump cannot be proposed or merged unreviewed in either repository, and a repository-local allowedVersions rule would duplicate that gate
- **R-6:** Leftover Node 24 type pins (claude-sonnet F5, deepseek-v4-pro finding 2, claude-opus A2): the chair searched both trees outside lockfiles. packages/cli-schema declares no @types/node, has no lockfile and resolves the root types through its tsconfig. The only other mentions are verjson-cli ADR 0003's historical context ('@types/node ^24') and prose in renovate.json's TypeScript-hold description; neither is a pin, and ADRs are records, so neither is edited
- **R-7:** Superseded Renovate PRs (claude-sonnet F3): after each merge the chair closes verjson-cli#433 and verjson-access#33 with a link to the merged PR. Renovate's major-hold keeps any later @types/node major on the Dependency Dashboard
- **R-8:** Pre-existing verjson-cli advisories (non-goal): npm audit --omit=dev reports 6 (1 critical, 2 high, 3 moderate: @pulumi/kubernetes, @verjson/cli-cloud, cross-spawn, glob, minimatch, tar) on main and the same 6 at the head. This change neither causes nor fixes them; they are filed as verjson-cli#475

## Ballots

- **Round 1** (revision 1, slate `2cf98aabbed25cd1728109af85f642b096134b24db06ca69e13ea0c96878a5e0`):
  - claude-sonnet and deepseek: ACCEPT ×10.
  - claude-opus: ACCEPT ×8, and REVISE on R-3 and R-5. Both corrections asked for evidence only. The chair adopted them as revision 2.
  - Recorded response SHA-256: claude-opus `34f3f3d5b2a87098137aa1d702bba0c448d52d8e19dd3835e929715dcb20b874`, claude-sonnet `8d81e14d22ac2a4f0bed37820675c8d53af42d6e640c249bf00ac99cb3e725d1`, deepseek `ed149b35d778d458c7dd92bebcfe48501e16adf01697d1132f2f9c03b2bec74d`.
- **Round 2** (revision 2, slate `01e57ef38b26de1c0e414c9702471b46836c595938d50ed2e73efb1234b53768`, same heads): claude-opus ACCEPT ×10, claude-sonnet ACCEPT ×10, deepseek ACCEPT ×10.
  - Recorded response SHA-256: claude-opus `da3d291c440cf0762a48699f5aa7da0724c731eee24ab6380110e7851cd8709d`, claude-sonnet `fa2c6b50d8270b3041ca858f4421bf0c28ec0f144334467b5aa07cb657e5902b`, deepseek `f90ed2f64371630cb90fa1b0671e33e867611b38c663c56dfca174006a82797e`.
- **Retained dissent:** the two round-1 REVISE votes, which were adopted. None is unresolved.

## Process accounting

The decision's log covers the run:
- 9 substantive calls by counted members, 0 of them failed;
- 33,849 input and 42,376 output tokens, as reported by the DeepSeek API. The Claude subagent harness reports only a combined total per call, so 6 Claude calls carry no token split;
- 712 s of accounted call time;
- 10 actionable findings;
- both reserved rounds were used, with no extension.

The provider probes and the hosted CI runs are not in the log. Cost was not computed, because no pricing was supplied.

## Communication-contract assessment

This board indicates no schema change. The Claude seats read a read-only snapshot through the subagent's file tools, and DeepSeek got the same material inline. The discovery reports converged on proposals, plus one evidence gap. The one round of dissent was precise. It asked for exact counts and for a configuration source, and the evidence-only revision 2 answered both without moving any head. Every member echoed the revision and digest in both rounds.

## Files (`/home/aiciv/arb-runs/types-node-26/board/`, private)

- Providers: `providers-*.json`
- Run inputs and accounting: `grounding.md`, `context.json`, `accounting.jsonl`, `accounting-summary.json`
- Prompts and reports: `PROMPT-*.md`, `disc-*.md`, the DeepSeek envelopes, `BALLOT-inline.md`, `BALLOT2-inline.md`
- Ledger and evidence: `candidates.json`, `draft*.json`, `ledger-r1.json`, `ledger.json`, `packet.json`, `snapshot/chair-evidence.md`, `chair-addendum.md`
- Checks: `checks.json`, `prepare*.json`
- Results: `ballot*-*.response`, `submit*.json`, `retained-r2.json`, `validate.json`, `RUN.sqlite`, `citation-digest.txt`
- This record.
