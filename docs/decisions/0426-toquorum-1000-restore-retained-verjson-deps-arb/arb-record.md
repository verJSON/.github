# ARB chair record — arb-tq-deps-r1: toquorum retained @verjson dependencies on Node 26.13.1 (toquorum#1000)

- **Run ID:** `arb-tq-deps-r1` (two rounds, no extension).
- **Date:** 2026-12-13 (UTC)
- **Subject head:** toquorum#1000 at `7b139016ead21ffec6e8843b869d0c017922b3ce` (base main `f2fd220e08286e9c324cf3e7f49e22967e527f0f`). Discovery ran at `b0895d62367f85a4a97ca21c1ca002071ac046c5`.
- **Verdict: APPROVED.** toquorum#1000 may merge at exact head `7b139016ead21ffec6e8843b869d0c017922b3ce`. All three verified members unanimously accepted every candidate on the slate.
- **Ledger slate digest:** `c546d524cde24253b6f8bc5b38281426fbcd128076accadc574be5f55666011c` (ledger v3, revision 2, round 2 of 2).
- **Validator:** `validate_ledger.py ledger.json --state RUN.sqlite` exits 0 with `APPROVED`, `full_slate`, `next_action: NONE`, `run_state_verified: true`, `board_consensus: true`, `delivery_conditions_clear: true` and `errors: []`.

## ADR 0271 receipt citation

The consumer's input is the first `canonical-slate-json` fence below. Its body is one JSON line, and its SHA-256 is the **citation slate digest**.

```canonical-slate-json
{"heads":{"verJSON/toquorum#1000":"7b139016ead21ffec6e8843b869d0c017922b3ce"},"items":["M-1","C-1","R-1","R-2","R-3","R-4","R-5","R-6","R-7","R-8","R-9","R-10","R-11"],"ledger_slate_sha256":"c546d524cde24253b6f8bc5b38281426fbcd128076accadc574be5f55666011c","run_id":"arb-tq-deps-r1","status":"APPROVED"}
```

- **Citation run id:** `arb-tq-deps-r1`
- **Citation slate digest (SHA-256 of the fence body):** `40da65d6233f89d098a9ed779c5f00b40bdf4df9e3f9f209759f6030bc97ede4`
- **Ledger slate digest:** `c546d524cde24253b6f8bc5b38281426fbcd128076accadc574be5f55666011c`

## Charter and process

- **Question:** under verJSON/.github ADR 0271, may verJSON/toquorum#1000 merge at its exact head?
  - Package retention deleted `@verjson/ai` 11.1.1, `@verjson/email` 0.5.0 and `@verjson/observability` 2.0.0, so `npm ci` failed with E404 (#999).
  - #1000 moves to ai `^14.0.0`, email `^0.8.0` and observability `^3.3.0`, with the OpenTelemetry peers re-resolved.
  - It moves Node to 26.13.1 in CI (both the node-ci input and setup-node), the Dockerfile, the e2e and guard workflows, and `package.json` engines.
  - It regenerates the release caller and the changelog contract test at their pin `23bfafdd` with `--node-version 26.13.1`.
  - It removes the local Resend bridge, because verjson-email#56 shipped in 0.6.0, and runs Vitest with `--no-experimental-webstorage`.
  - Docs: D-185, plus CHANGELOG, UPDATELOG and NEXT fragments.
- **Decision owner:** Pouya (pyousefi).
  - The owner's task, relayed by the team lead on 2026-12-13, is "incorporate verjson-editor in toquorum and deploy to nonprod.toquorum.com for testing". This restore is its prerequisite.
  - The standing authority (portal, 2026-12-11) covers the review.
- **Discovery** at `b0895d6`. All three members returned MERGE:
  - claude-opus-5-5: P-1..P-5.
  - claude-sonnet-5-5: F1-F6.
  - deepseek-v4-pro: ARB-1..ARB-4.
- **Chair dispositions** at `7b13901`:
  - `engines.node` is `>=26.13.1`, and `docs/DEPLOYMENT.md` names `node:26.13.1-alpine`.
  - The telemetry comment states observability 3.0's signal change instead of promising a drain. Verifying the flush is follow-up #1001.
  - The PR body and #999 now say that `ci.yml` moves from 24.19.0.
  - The chair checked these without changing anything:
    - `typeof localStorage` is `undefined` on Node 26.13.1;
    - the Docker Hub tag exists for amd64 and arm64;
    - the contract-test default fixture is generator output;
    - the D-185 slug is the generator's 60-character truncation.
- **e2e dispatch** (run 49162921400; e2e is dispatch-only and last passed 2026-08-27):
  - Attempt 1 failed in `Build the app` with "Failed to type check." and no diagnostic after 13.6 min. The same build type-checks in 21.5 s locally.
  - After one documented rerun, attempt 2 passed 21 of 23 specs.
  - Its two failures assert UI wording that changed in bad1af3 and d9fe3c4. Both predate this change and are follow-up #1002.
- **Review before push** (toquorum CLAUDE.md):
  - Three independent claude-opus-5-5 code-reviewer passes ran before the pushes. Their accepted findings were fixed.
  - One claim was rejected: a Node 24 publish job, which a release-snapshot caller does not have.
  - The third pass, on the board-fix delta, found no defects.
- **Chair checks at the head** (trusted runner, Node 26.13.1; `prepare_review.py` reported nothing blocking):
  - typecheck and lint;
  - the notify and config unit suites;
  - the changelog contract test and the render `--check` scripts;
  - the NEXT base-to-head check.
  - Earlier, at `b0895d6`, the full local mirror of CI passed, including `test:results:check` (2588 tests) and `next build`.
- **Hosted CI at the head:** all required checks succeeded (`ci / build-test`, `ci / eligibility`, `check`, `integration`, `changelog / validate`, `changelog-contract`), and `mergeStateStatus` is CLEAN.
- **Not verified:**
  - a Docker build of the Alpine image (no Docker on the chair host; it is first observed at deploy);
  - the telemetry flush under `next start` (#1001).
- **Round 1** (revision 1, slate `d7eb5858…`):
  - claude-sonnet and deepseek accepted all 13 candidates.
  - claude-opus accepted 12 and asked to REVISE R-10, whose title omitted code-review pass-1 item 4 (Vitest `execArgv` under a threads pool). The chair adopted the correction verbatim; `vitest.config.ts` sets no pool.
  - claude-opus also corrected #1002's dating, which the chair fixed.
- **Round 2** (revision 2; only R-10's title changed): unanimous ACCEPT on all 13.
  - The ballot-format line in the round-2 prompt still showed `"revision": 1`. All three members echoed revision 2 from the slate, and the run state recorded each ballot.

- **Decision rule:** `unanimous`, quorum 3, all members required, `discover_verify_escalate`.
- **CI:** this board does not attest CI. The merge gate's exact-head checks apply separately.

## Standards grounding
- status: complete_ungrounded
- reason: explicit_origin
- config_origin: explicit
- config_provenance: null
- source: verJSON/verjson-docs:governance/architecture-review-context.json@main
- config_sha: 99922ec9c26a86324c4907f51af1ea17f306c3e2
- manifest_sha256: c364c1fa8a7b5ebbf177614c9d62f82e9aba38c0f5cb3d35ce0779c25c4cf6f3 (resolver-manifest-v1)
- binding_sha256: a06e8ba0c7820dae27d1e4d033bd8c359a3577844c606bf4ab7f6f16e36f39a5 (resolver-binding-v1)
- canonical_complete: true
- sources:
  - engineering-standards VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:CANON.md [git_commit, available]
  - code-style VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:agents/code-style/README.md [git_commit, available]
  - ci-tiers VerJSON/.github@db7b26b23a3c42a7988c86c45d0de3ce53f6f747:docs/ci-workflow-tiers.md [git_commit, available]
  - node-workflows VerJSON/.github@db7b26b23a3c42a7988c86c45d0de3ce53f6f747:docs/node-workflows.md [git_commit, available]
  - protected-reviews VerJSON/.github@db7b26b23a3c42a7988c86c45d0de3ce53f6f747:docs/ruleset-conformance.md [git_commit, available]
  - merge-admission-decision VerJSON/.github@db7b26b23a3c42a7988c86c45d0de3ce53f6f747:docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt/README.md [git_commit, available]
  - merge-admission-runbook VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:agents/merge-admission/README.md [git_commit, available]
  - delivery-workflow VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/workflow.md [git_commit, available]
  - infrastructure-overview VerJSON/.github@db7b26b23a3c42a7988c86c45d0de3ce53f6f747:docs/infrastructure/README.md [git_commit, available]
  - runner-routing VerJSON/.github@db7b26b23a3c42a7988c86c45d0de3ce53f6f747:docs/runner-routing.md [git_commit, available]
  - runner-lanes-decision VerJSON/.github@db7b26b23a3c42a7988c86c45d0de3ce53f6f747:docs/decisions/0040-runner-lanes-and-admission-axes/README.md [git_commit, available]
  - platform-composition VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:architecture/platform-composition/README.md [git_commit, available]
  - capability-catalog VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:catalog/packages/README.md [git_commit, available]
  - security-practices VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/security.md [git_commit, available]
  - security-policy VerJSON/.github@db7b26b23a3c42a7988c86c45d0de3ce53f6f747:SECURITY.md [git_commit, available]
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
| claude-opus | `claude` | claude-opus-5-5 (probe 2026-12-13T20:38:55.721892+00:00; every call's `modelUsage`) | yes |
| claude-sonnet | `claude` | claude-sonnet-5-5 (probe 2026-12-13T20:38:59.576199+00:00; every call's `modelUsage`) | yes |
| deepseek | `deepseek_member.py` (verjson-agents ADR 0047) | deepseek-v4-pro (probe 2026-12-13T20:39:02.038446+00:00; every call's API response `model` and `system_fingerprint`, kept as JSON output) | yes |

Counted members come from two providers: Anthropic (two Claude models) and DeepSeek.

## Slate

- **M-1:** Merge verdict: verJSON/toquorum#1000 MAY merge at exact head 7b139016ead21ffec6e8843b869d0c017922b3ce. Every discovery finding (claude-opus P-1..P-5; claude-sonnet F1-F6; deepseek-v4-pro ARB-1..ARB-4), recorded at b0895d6, is resolved or dispositioned as C-1 and R-1..R-11 state, and the change b0895d6..7b13901 introduces no new defect
- **C-1:** Direction (all three MERGE): the lockfile resolves only retained @verjson releases (ai 14.0.0, email 0.8.0, observability 3.3.0; every other @verjson dependency unchanged and retained); one Node floor of 26.13.1 across the node-ci input and setup-node in ci.yml, the Dockerfile base image (tag verified on Docker Hub for amd64 and arm64), e2e and guard workflows, package.json engines and the release caller; release.yml and changelog-contract.test.sh are generator output at pin 23bfafdd with --node-version 26.13.1, the default regeneration having been byte-identical first; hosted required checks are green and mergeStateStatus CLEAN
- **R-1:** Record accuracy (claude-opus P-3): the PR body and issue #999 said ci.yml was already on 26.13.1, but the diff moves its node-ci input and setup-node step from 24.19.0; both texts are corrected, and the chair confirms the diff was computed against base f2fd220
- **R-2:** Project-level Node floor (claude-opus P-4, deepseek-v4-pro ARB-1): package.json declares engines.node >=26.13.1 (lockfile root synced), and docs/DEPLOYMENT.md names node:26.13.1-alpine instead of the stale node:22-alpine
- **R-3:** Telemetry shutdown (claude-opus P-1, claude-sonnet F1, deepseek-v4-pro ARB-2): observability 3.0 no longer forces a successful exit on signal, and next start installs its own handlers, so the last-batch flush under docker stop is unverified; the telemetry.ts comment now states that instead of promising a drain, autoShutdown stays true, and verification or an explicit host shutdown hook is follow-up #1001 (integration constraint: telemetry is opt-in on OTEL_EXPORTER_OTLP_ENDPOINT); toquorum does not import the 3.x logger, so its new redaction defaults do not reach it
- **R-4:** Node 26 web storage in production (claude-opus P-2): the chair ran Node 26.13.1 without flags and `typeof localStorage` is 'undefined' (with an ExperimentalWarning), so a library's typeof check still treats storage as absent on the server; the Vitest flag only stops Node's global shadowing jsdom's in unit tests; no runtime NODE_OPTIONS change is made; the dispatched e2e run on the branch (R-11) ran 21 of 23 specs green against next start on Node 26.13.1
- **R-5:** Container and e2e paths (claude-sonnet F2, deepseek-v4-pro ARB-3): hosted CI does not build the image and e2e skips on pull requests; the chair verified node:26.13.1-alpine exists for amd64 and arm64 and dispatched e2e.yml on the branch (R-11); a docker build of the Alpine image (native modules under musl) is unverified here (no Docker on the chair host) and is an integration constraint for the first deploy, which builds on the host and keeps the old container on failure
- **R-6:** Contract-test fixture (claude-sonnet F3): scripts/changelog-contract.test.sh keeps '--node-version': '24' as the default inside the generator-provenance parser, which reads the header's --node-version 26.13.1; it is generator output and the contract test passes at the head
- **R-7:** D-185 file slug (deepseek-v4-pro ARB-4): scripts/new-decision-fragment.sh truncates slugs to 60 characters, so the ...-retained-v name is the generator's canonical output and render-decisionlog.sh --check passes
- **R-8:** Observability adapters (claude-opus P-5): src/server/domain/customer-lifecycle.ts still imports @verjson/observability/customer-lifecycle, which resolves in 3.3; moving to @verjson/observability-adapters once retained is recorded in #1001
- **R-9:** Notes without change (claude-sonnet F4-F6): NEXT impact minor is right for an application that publishes no library API; the Resend provider test asserts replyTo and contentType reach an SDK-typed client and its comment says the type alone does not prove the shape; the historical Node 24 comment in assistant actions is accurate
- **R-10:** Review before push (toquorum CLAUDE.md code-reviewer rule): three independent claude-opus-5-5 code-reviewer passes ran before each push; accepted findings (issue citation, test comment, D-185 wording, cross-repository #56 reference, telemetry comment wording) were fixed, and a claimed Node 24 publish job was rejected because a release-snapshot caller has none and the contract test passes; pass-1 item 4 (execArgv under a threads pool) needs no change, because the unit config uses Vitest's default forks pool and the 2588-test run passed with the flag
- **R-11:** e2e dispatch (follows F2, ARB-3): e2e.yml runs only on workflow_dispatch and last passed 2026-08-27; on this head run 49162921400 attempt 1 failed in 'Build the app' with 'Failed to type check.' and no diagnostic after 13.6 min on gha-general-7 (the same build type-checks in 21.5 s locally and the PR CI build passed), so one documented rerun was made; attempt 2 passed 21 of 23 specs and failed two whose assertions predate this change: lifecycle.spec.ts:73 expects /PROPOSED/ on the sign page, relabelled 'Open' by bad1af3 (#769, 2026-08-31), and re-evaluation-loop.spec.ts:105 expects 'Save changes', relabelled by d9fe3c4 (#843, 2026-09-08); both are follow-up toquorum#1002, and e2e is not a required check

## Ballots

- **Round 1** (revision 1, slate `d7eb5858810f24cb50b6db0b5de1706b333f625c1a2e5c8d9096fd389d8bb633`, head `7b13901`):
  - claude-sonnet and deepseek: ACCEPT ×13.
  - claude-opus: ACCEPT ×12 and REVISE R-10. The chair adopted the correction verbatim in revision 2 (disposition recorded in RUN.sqlite).
  - Recorded response SHA-256: claude-opus `0e2ae9766c13fc4cbdd5827508cf418a06d0f580cf01444a5567f81032c69ec9`, claude-sonnet `5c6ca34cdc5a51f73f54871bf313c1e8d4d7fd409e2a93202d2f376f1c27e435`, deepseek `bbb25cc5308d0f1b2da43104c58fd452fcffad0465c85b92f3bf7ebd30256dc6`.
- **Round 2** (revision 2, slate `c546d524cde24253b6f8bc5b38281426fbcd128076accadc574be5f55666011c`): claude-opus ACCEPT ×13, claude-sonnet ACCEPT ×13, deepseek ACCEPT ×13.
  - Recorded response SHA-256: claude-opus `f1683d0f3ed676816d5a4d22ee1e479248bf2bd290c7a57faeaf728b8a68901a`, claude-sonnet `efd75a94c4248426a40950716afb33fa3fdfefff9ea43cedab69e769d65b5544`, deepseek `d1e2d30256b8b79779f4d6197d5429868624ef86ea1610d5483ca6aa48c8c61d`.

## Process accounting

The decision's log covers the run:
- 9 substantive calls by counted members, 0 of them failed;
- 3,798,546 input and 93,793 output tokens, as reported by the providers;
- 806 s of accounted call time;
- 16 actionable findings;
- no extension; both reserved rounds were used.

The three independent code-reviewer passes and the provider probes are not in the log. Cost was not computed, because no pricing was supplied.

## Communication-contract assessment

This board indicates no schema change. The Claude seats read a read-only snapshot and DeepSeek the same material inline; all three discovery reports converged on the same telemetry, container and engines findings. One prompt defect is recorded: the round-2 ballot-format line still showed revision 1, and every member echoed revision 2 from the slate, so the run state is consistent; future ballot prompts should template the revision.

## Files (`/home/aiciv/arb-runs/cto-editor/tqb/`, private)

- Providers: `providers-*.json`
- Run inputs and accounting: `grounding.md`, `accounting.jsonl`, `accounting-summary.json`, `context.json`
- Discovery and reviewer passes: discovery envelopes, the code-reviewer envelopes (`cr*.envelope.json`)
- Ledger drafts and packet: `draft*.json`, `ledger*.json`, `packet.json`
- Checks and prompts: `checks.json`, `prepare*.json`, prompts, ballots
- Results: `submit*.json`, `validate.json`, `RUN.sqlite`, `citation-digest.txt`
- This record.
