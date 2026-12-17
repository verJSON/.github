# ARB chair record — arb-ed26-r1: verjson-editor Node 26 LTS baseline (verjson-editor#558)

- **Run ID:** `arb-ed26-r1` (one round of two reserved, no extension).
- **Date:** 2026-12-14 (UTC)
- **Subject head:** verjson-editor#558 at `facc60ce595373239e10143fa51c6de12616c606` (base main `6f4d1cc368648304a1f8f83f3e2eed7674046a41`). Discovery ran at `5833d355e7c5f786266ff8db93a563037643df77`.
- **Verdict: APPROVED.** verjson-editor#558 may merge at exact head `facc60ce595373239e10143fa51c6de12616c606`. All three verified members unanimously accepted every candidate on the slate.
- **Ledger slate digest:** `f5254da0b2760939ee25e0ebad9b47d2068c94bd81e5deea9b7bcf373b6fc5c4` (ledger v3, revision 1, round 1 of 2).
- **Validator:** `validate_ledger.py ledger.json --state RUN.sqlite` exits 0 with `APPROVED`, `full_slate`, `next_action: NONE`, `run_state_verified: true`, `board_consensus: true`, `delivery_conditions_clear: true` and `errors: []`.

## ADR 0271 receipt citation

The consumer's input is the first `canonical-slate-json` fence below. Its body is one JSON line, and its SHA-256 is the **citation slate digest**.

```canonical-slate-json
{"heads":{"verJSON/verjson-editor#558":"facc60ce595373239e10143fa51c6de12616c606"},"items":["M-1","C-1","R-1","R-2","R-3","R-4","R-5","R-6","R-7","R-8"],"ledger_slate_sha256":"f5254da0b2760939ee25e0ebad9b47d2068c94bd81e5deea9b7bcf373b6fc5c4","run_id":"arb-ed26-r1","status":"APPROVED"}
```

- **Citation run id:** `arb-ed26-r1`
- **Citation slate digest (SHA-256 of the fence body):** `b5af4138ed7a058a2bdd4549f8436d2572c261a772ba2433c45d24d739dbcfbd`
- **Ledger slate digest:** `f5254da0b2760939ee25e0ebad9b47d2068c94bd81e5deea9b7bcf373b6fc5c4`

## Charter and process

- **Question:** under verJSON/.github ADR 0271, may verJSON/verjson-editor#558 merge at its exact head? #558 fixes #557 and #541. The owner directed (2026-12-14, relayed by the team lead): "Also make sure the CTO updates all verjson library dependencies to the most recent versions including node to 26 LTS".
  - `@types/node` moves from ^24.19.2 to ^26.6.12, the newest Node 26 type definitions published.
  - ADR 0061 records Node 26 LTS as the runtime baseline: floor `>=26.13.1`, CI on the newest 26.x and on the floor, release verified on the floor, no `.nvmrc`. It lists three options.
  - `THIRD_PARTY.md`'s `@types/node` row, the ADR index and a NEXT fragment.
  - Every @verjson dependency is already at its latest GitHub Packages release: `@verjson/ai` 14.0.0, `@verjson/tsconfig` 0.2.0 and `@verjson/document-contracts` 0.4.1. Neither the organization Renovate preset nor the canonical Node CI needs a change.
- **Node facts** (nodejs.org `dist/index.json`, nodejs/Release `schedule.json`): Node 26 has been Active LTS since 2026-10-28, starting with v26.13.0. The latest patch is v26.15.0 (2026-12-07). Node 24 entered maintenance on 2026-10-20.
- **Decision owner:** Pouya (pyousefi), on the direction above. The runtime options were decided under the standing authority (portal, 2026-12-11): "Take this as standing authority to proceed with your recommendations as long as all options are documented along with the reason for your recommendation. Your recommendation should not necessarily be the most expedient but in line with our company ethos, principles. and software and AI engineering best practices and architecture."
- **Discovery** (`5833d35`):
  - claude-opus-5-5: MERGE, with proposals P1–P3.
  - claude-sonnet-5-5: MERGE, with proposals P1–P4.
  - deepseek-v4-pro: CHANGES, with F-01 (types version) classified as a defect and F-02 (ADR status) as a proposal.
- **Chair dispositions** (`facc60c`):
  - **F-01 is rejected on evidence.** `npm view @types/node versions` shows that 26.6.12 is the newest 26.x and `dist-tags.latest`. `@types/node` follows Node's major.minor but trails it, so no 26.13 types exist.
  - **ADR 0061 item 3** now says this, says which lane is the runtime backstop (the floor lane's tests, not typecheck), and adds the local-declaration rule.
  - **A Consequences bullet** covers triage of the floating primary lane.
  - **`THIRD_PARTY.md`** records 26.6.12.
  - **The ADR status** follows ADR 0060's precedent.
  - **verjson-cli and verjson-access** are still on `@types/node` ^24. Another agent owns those repositories, so the gap is reported to the team lead.
- **Review before push:**
  - An independent claude-opus-5-5 code-reviewer pass on the first push found three ADR wording defects, all fixed.
  - A pass on the fix delta found three more (types versioning direction, backstop, triage advice), all fixed.
  - A repeat pass found no defects.
- **arb-ed26-r1, round 1** (revision 1, at `facc60c`): unanimous ACCEPT on all 10 candidates.
- **Chair checks at the head** (trusted runner, Node 26.13.1), with no blocking result from `prepare_review.py`:
  - build, `npm test` and lint;
  - the changelog contract test, the ADR index test, `render-next.sh` and `git diff --check`;
  - the NEXT base-to-head check.
  - At the discovery head on Node 26.15.0: `npm ci`, build, test, lint, the contract tests and `check-browser-ci.mjs`.
  - `npm audit --omit=dev`: 0 before and after.
- **Not verified:**
  - the editor release, which is blocked on an owner secret;
  - the browser suite and keystroke benchmark locally, because no runtime dependency changed (hosted CI runs the functional browser project);
  - verjson-ai ADR 0175's text, cited by number.

- **Decision rule:** `unanimous`, quorum 3, all members required, `discover_verify_escalate`.
- **CI:** this board does not attest CI. The merge gate's exact-head checks apply separately.

## Standards grounding
- status: complete_ungrounded
- reason: explicit_origin
- config_origin: explicit
- config_provenance: null
- source: verJSON/verjson-docs:governance/architecture-review-context.json@main
- config_sha: 99922ec9c26a86324c4907f51af1ea17f306c3e2
- manifest_sha256: bfed81dfc8a0c4f50f25d3c3c5dda87ddeba30cbcdb39855af2a746eb58dbc12 (resolver-manifest-v1)
- binding_sha256: cafb2da0d330fb20b97f1ba120feee22307af3400804531542dd7e39afb856bd (resolver-binding-v1)
- canonical_complete: true
- sources:
  - engineering-standards VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:CANON.md [git_commit, available]
  - code-style VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:agents/code-style/README.md [git_commit, available]
  - ci-tiers VerJSON/.github@c774312957d6f904d3dc10ed288ed2c201de4157:docs/ci-workflow-tiers.md [git_commit, available]
  - node-workflows VerJSON/.github@c774312957d6f904d3dc10ed288ed2c201de4157:docs/node-workflows.md [git_commit, available]
  - protected-reviews VerJSON/.github@c774312957d6f904d3dc10ed288ed2c201de4157:docs/ruleset-conformance.md [git_commit, available]
  - merge-admission-decision VerJSON/.github@c774312957d6f904d3dc10ed288ed2c201de4157:docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt/README.md [git_commit, available]
  - merge-admission-runbook VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:agents/merge-admission/README.md [git_commit, available]
  - delivery-workflow VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/workflow.md [git_commit, available]
  - infrastructure-overview VerJSON/.github@c774312957d6f904d3dc10ed288ed2c201de4157:docs/infrastructure/README.md [git_commit, available]
  - runner-routing VerJSON/.github@c774312957d6f904d3dc10ed288ed2c201de4157:docs/runner-routing.md [git_commit, available]
  - runner-lanes-decision VerJSON/.github@c774312957d6f904d3dc10ed288ed2c201de4157:docs/decisions/0040-runner-lanes-and-admission-axes/README.md [git_commit, available]
  - platform-composition VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:architecture/platform-composition/README.md [git_commit, available]
  - capability-catalog VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:catalog/packages/README.md [git_commit, available]
  - security-practices VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/security.md [git_commit, available]
  - security-policy VerJSON/.github@c774312957d6f904d3dc10ed288ed2c201de4157:SECURITY.md [git_commit, available]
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
| claude-opus | `claude` | claude-opus-5-5 (probe 2026-12-14T02:07:55.008457+00:00; every call's `modelUsage`) | yes |
| claude-sonnet | `claude` | claude-sonnet-5-5 (probe 2026-12-14T02:07:59.261183+00:00; every call's `modelUsage`) | yes |
| deepseek | `deepseek_member.py` (verjson-agents ADR 0047) | deepseek-v4-pro (probe 2026-12-14T02:08:01.456671+00:00; every call's API response `model` and `system_fingerprint`, kept as JSON output) | yes |

Counted members come from two providers: Anthropic (two Claude models) and DeepSeek.

## Slate

- **M-1:** Merge verdict: verJSON/verjson-editor#558 MAY merge at exact head facc60ce595373239e10143fa51c6de12616c606. Every discovery finding (claude-opus P1-P3; claude-sonnet P1-P4; deepseek-v4-pro F-01, F-02), recorded at 5833d35, is resolved or dispositioned as C-1 and R-1..R-8 state, and the change 5833d35..facc60c (ADR 0061 item 3 and Consequences, THIRD_PARTY.md row) introduces no new defect
- **C-1:** Direction (all three seats): Node 26 has been Active LTS since 2026-10-28 (first LTS v26.13.0, latest v26.15.0; Node 24 in maintenance since 2026-10-20, nodejs.org index.json and nodejs/Release schedule.json); the floor >=26.13.1 is the lowest Node 26 LTS patch every dependency accepts (@verjson/ai 14.0.0 requires it) and is unchanged in the root, every workspace and both harnesses; CI runs the primary lane on '26' and the floor lane on 26.13.1, and the generated release caller verifies on 26.13.1 like verjson-ai's; no .nvmrc or .node-version, following verjson-ai, verjson-cli and verjson-access; every @verjson dependency is already at its latest GitHub Packages release (ai 14.0.0, tsconfig 0.2.0, document-contracts 0.4.1) and the editor installs no @verjson/observability or @opentelemetry package; the organization Renovate preset pins no Node 24 and the canonical Node CI already runs the 26 lanes green, so neither needs a central change; npm audit --omit=dev is 0 before and after
- **R-1:** @types/node version (deepseek-v4-pro F-01, filed as a defect and rejected on evidence; claude-opus P2): no @types/node 26.13 or 26.15 exists. `npm view @types/node versions` lists 24 releases in the 26.x line, the newest 26.6.12, which is dist-tags.latest. @types/node follows Node's major.minor but trails it. ^26.6.12 is the newest possible Node 26 range, and ADR 0061 item 3 now says so, with the check date
- **R-2:** Types versus the runtime floor (claude-opus P1, claude-sonnet coherence note): the caret range is kept, and ADR 0061 item 3 records the gap in both directions. APIs added in Node 26.7 through 26.13 may be untyped, and a change that needs one adds a local declaration. The floor lane's tests on 26.13.1 are the runtime backstop. Typecheck uses the same @types/node in both lanes, so it is not a backstop. A change that uses a Node API must check that the API exists in 26.13.1. verjson-ai's tilde range is noted, and the range style is left to each repository
- **R-3:** Floating primary lane (claude-sonnet P3): a Consequences bullet now says that a red primary lane while the floor lane is green points to a Node patch regression, or to the browser suite, which only the primary lane runs, and that it is triaged, not pinned
- **R-4:** THIRD_PARTY.md (claude-sonnet P1): the @types/node row moves to 26.6.12, the version the lockfile resolves. The file's other version rows are older than the lockfile and are outside this change
- **R-5:** Unverified ADR claim (claude-sonnet P4): GitHub Packages shows that @verjson/observability's retained releases (3.1.0, 3.2.0, 3.3.0) and @verjson/observability-adapters 3.3.0 all declare engines >=26.13.1, which supports Option 1's rejection. That rejection also stands on @verjson/ai 14 alone
- **R-6:** ADR status (deepseek-v4-pro F-02): 'Proposed. It takes effect when ARB run arb-ed26-r1 (or a run chained from it) approves' follows ADR 0060's merged precedent on main. The archived chair record is the acceptance event, and the status line is kept
- **R-7:** Sibling repositories (claude-opus P3, claude-sonnet P2): verjson-cli and verjson-access still declare @types/node ^24.19.2 with engines >=26.13.1. Another agent is working in those repositories under the owner's task split, so this board files nothing there. The chair reports the gap to the team lead for that agent
- **R-8:** Review before push: an independent claude-opus-5-5 code-reviewer pass on the first push found three ADR wording defects, all fixed before push. A pass on the fix delta found three more: the types versioning wording, the backstop direction and the triage advice. All were fixed, and a repeat pass found no defects

## Ballots

- **Round 1** (revision 1, slate `f5254da0b2760939ee25e0ebad9b47d2068c94bd81e5deea9b7bcf373b6fc5c4`, head `facc60c`): claude-opus ACCEPT ×10, claude-sonnet ACCEPT ×10, deepseek ACCEPT ×10.
  - Recorded response SHA-256: claude-opus `5aa9ab271698a616df96ba9cdbe35ac30b6f1b63440b2fe0dcf763484caa3c1b`, claude-sonnet `8d991fcda996092cb7e4563d1a9b019bcda1af5d87056adceaff4c4087ab56a2`, deepseek `c6f8e642e00667e86dbfcd84934342ecd2c88875d439fb725c3b6997b8131b7c`.

## Process accounting

The decision's log covers the run:
- 6 substantive calls by counted members, 0 of them failed;
- 1,514,880 input and 59,889 output tokens, as reported by the providers;
- 690 s of accounted call time;
- 9 actionable findings;
- no extension; one of the two reserved rounds was used.

The independent code-reviewer pass, the provider probes and the hosted CI runs are not in the log. Cost was not computed, because no pricing was supplied.

## Communication-contract assessment

This board indicates no schema change. The Claude seats read a read-only snapshot, and DeepSeek got the same material inline. The one disagreement was over facts, not severity. deepseek-v4-pro filed the `@types/node` version as a defect, assuming the definitions track Node's minor. The chair answered with registry evidence (26.6.12 is the newest published), and all three seats accepted the disposition. Every member echoed revision 1 and the digest.

## Files (`/home/aiciv/arb-runs/cto-editor/b26/`, private)

- Providers: `providers-*.json`
- Run inputs and accounting: `grounding.md`, `accounting.jsonl`, `accounting-summary.json`, `context.json`
- Discovery and reviewer passes: discovery envelopes, the code-reviewer envelopes (`cr*.envelope.json`)
- Ledger drafts and packet: `draft*.json`, `ledger*.json`, `packet.json`
- Checks and prompts: `checks.json`, `prepare*.json`, prompts, ballots
- Results: `submit*.json`, `validate.json`, `RUN.sqlite`, `citation-digest.txt`
- This record.
