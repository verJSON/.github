# ARB chair record — arb-tq1006-r1: toquorum production dependency advisories (toquorum#1008)

- **Run ID:** `arb-tq1006-r1`
- **Date:** 2026-12-14 (UTC)
- **Subject head:** toquorum#1008 at `8bbd07f6bdf90d24ebcf1875bdd23338aea9f1be` (base main `93a5dd70ca37945fa1b416714d6354349c9a3235`). Discovery ran at `05fdfebc1b9f2a046149b001125d773eba6f7b24`.
- **Verdict: APPROVED.** toquorum#1008 may merge at exact head `8bbd07f6bdf90d24ebcf1875bdd23338aea9f1be`. All three verified members unanimously accepted every candidate on the slate.
- **Ledger slate digest:** `e1994f232339f7b8bc045e6bad2537f30f4e9819d281428aa9eb72a1e60e139f` (ledger v3, revision 2, round 2 of 2).
- **Validator:** `validate_ledger.py ledger.json --state RUN.sqlite` exits 0 with these results:
  - `APPROVED`, scope `full_slate`, `next_action: NONE`;
  - `run_state_verified: true`, `board_consensus: true`;
  - `delivery_conditions_clear: true`;
  - `errors: []`.

## ADR 0271 receipt citation

The consumer's input is the first `canonical-slate-json` fence below. Its body is one JSON line, and its SHA-256 is the **citation slate digest**.

```canonical-slate-json
{"heads":{"verJSON/toquorum#1008":"8bbd07f6bdf90d24ebcf1875bdd23338aea9f1be"},"items":["M-1","C-1","R-1","R-2","R-3","R-4","R-5","R-6","R-7","R-8"],"ledger_slate_sha256":"e1994f232339f7b8bc045e6bad2537f30f4e9819d281428aa9eb72a1e60e139f","run_id":"arb-tq1006-r1","status":"APPROVED"}
```

- **Citation run id:** `arb-tq1006-r1`
- **Citation slate digest (SHA-256 of the fence body):** `caabc7c0d441a28480b9f1af3aef747f7c4a2f099ce92ae8c1fd6555c9070277`
- **Ledger slate digest:** `e1994f232339f7b8bc045e6bad2537f30f4e9819d281428aa9eb72a1e60e139f`

## Charter and process

- **Question:** under verJSON/.github ADR 0271, may verJSON/toquorum#1008 merge at its exact head?
- **Owner approval** (portal, 2026-12-14), relayed by the team lead, verbatim: "standing authority for you to go on every blocker that needs my approval to proceed: go 1006". The owner's 2026-12-11 standing authority, verbatim: "Take this as standing authority to proceed with your recommendations as long as all options are documented along with the reason for your recommendation. Your recommendation should not necessarily be the most expedient but in line with our company ethos, principles. and software and AI engineering best practices and architecture." D-187 documents every option and the reason for the choice.
- **#1008** (closes toquorum#1006):
  - **Audit:** `npm audit --omit=dev` goes from 37 (3 critical, 13 high, 21 moderate) to 5 moderate, with 0 high and 0 critical.
  - **In-range updates:** `next` ^16.5.1 patches the unauthenticated RCE and App Router DoS (GHSA-2464-fhr4-w9xw and eight others), with `eslint-config-next` 16.5.1. `shadcn` ^4.24.1 replaces the Express-based `@modelcontextprotocol/sdk` (`body-parser`, `hono`) with `@modelcontextprotocol/server` 2.5.0 and drops the nested `zod` 3.25.76. `nodemailer` ^10.6.7, with the `@auth/core` override that must equal it. Lockfile updates cover `cross-spawn`, `websocket-driver`, `undici`, `re2js`, `systeminformation`, `qs`, `fast-xml-parser` and the gaxios chain (`gcp-metadata` 8.1.2 and `googleapis-common` 8.0.1, the newest in-range releases outside the advisory ranges).
  - **Scoped overrides:** `effect` 3.22.6 under `@prisma/config`, which pins 3.21.0 exactly (ReDoS GHSA-7589-6fvf-x4pw). `unzipper` 0.12.5 under `exceljs`, outside its `^0.10.11` (Zip Slip GHSA-2756-j7rr-9464); toquorum never reaches unzipper, which only the streaming `WorkbookReader` requires.
  - **Accepted moderates:** `archiver` 5, `archiver-utils`, `glob` 7, `zip-stream` and `exceljs`. In exceljs 4.4.0, `archiver` is required only by the streaming `WorkbookWriter`, which toquorum never calls. toquorum#1011 tracks clearing them.
  - **Guard:** `src/test/security-overrides.test.ts` fails when either override's parent range changes, when either stops resolving to one copy, or when app code uses the exceljs write or streaming paths or imports `unzipper`, `archiver`, `archiver-utils`, `zip-stream` or `exceljs/lib/stream`.
  - **Records:** D-187, refreshed CLAUDE.md security notes, CHANGELOG, UPDATELOG and NEXT fragments, and a regenerated TEST_RESULTS (2595 tests).
- **Production deploy path** (the chair's finding, verified by all three members):
  - Merging to `main` deploys nothing. No deploy workflow runs on push to `main`.
  - `deploy.yml` (production rsync) runs only through `workflow_call` or `workflow_dispatch` and is gated by `vars.DEPLOY_ENABLED`, which is unset.
  - `deploy-on-release.yml` runs on `release: published` and calls `deploy-dev.yml`, gated by `vars.DEPLOY_DEV_ENABLED`. A read-only API read on 2026-12-14 returned `true`. Its VM's nginx serves `server_name toquorum.com`, and its keyless GCP auth has failed since 2026-10-06.
  - The latest release is v0.10.1 (2026-09-15). Production keeps its current build until a release is cut and deployed; toquorum#1010 tracks that, with an Alpine image build first.
- **Discovery** (at `05fdfeb`):
  - claude-opus-5-5: MERGE, with P1-P4. P1: the release path's VM serves toquorum.com. P2: CLAUDE.md is stale. P3: the effect override reaches production through `prisma migrate deploy`. P4: the overrides have no drift guard.
  - claude-sonnet-5-5: MERGE, with F1-F8. F1: production is not remediated by the merge. F2, F3 and F5: the unzipper override's rationale, drift guard and residual exit. F4: CLAUDE.md. F6: the musl image build. F7: the Google lockfile moves. F8: wording.
  - deepseek-v4-pro: CHANGES. ARB-1008-001 is a defect: the record quoted only the pre-change forced-fix target. 002 (a read-only guard) and 003 (`npm ls` of the overrides) are proposals.
- **Chair dispositions** (at `8bbd07f`):
  - the guard test, mutation-tested;
  - CLAUDE.md security notes with both overrides and their removal conditions;
  - D-187, NEXT and UPDATELOG wording for the forced-fix proposals before and after, the real location of `archiver` and `unzipper`, the unzipper override safe by non-use, and the Google moves accepted as risk;
  - follow-ups toquorum#1010 (production release and deploy) and #1011 (exceljs moderates);
  - PR body corrections for the release path and "no deploy workflow". P3 is covered by the hosted Integration & E2E job (`test:db` and the migrate step), which passed at both heads.
- **Review before push** (toquorum CLAUDE.md):
  - An independent claude-opus-5-5 pass before the first push found three documentation inaccuracies, all fixed.
  - Three passes on the board-fix delta found guard gaps and wording issues, each fixed. Every behavioural gap has a mutation that fails the guard, including `.cjs` and `.jsx` files. A `.spec.ts` file passes, by design. The clean tree passes 7/7.
- **Chair checks at the head** (Node 26.15.0), all passed with no blocking result from `prepare_review.py`:
  - typecheck and lint;
  - every `scripts/*.test.mjs` contract test, the changelog contract test and the render `--check` scripts;
  - the guard, nodemailer and parse suites;
  - `npm audit --omit=dev` with no critical or high;
  - the NEXT base-to-head check;
  - `test:results:check` (2595/2595).
  - At discovery, the full local CI mirror passed, including `npm ci`, db:generate and `next build`.
- **Not verified:** a Docker image build (there is no Docker on the chair host) and any production deploy. Both are toquorum#1010.
- **Round 1** (revision 1):
  - deepseek-v4-pro: ACCEPT ×10.
  - claude-sonnet: ACCEPT ×9, REVISE R-1. The title overstated what CLAUDE.md records.
  - claude-opus: ACCEPT ×7, REVISE R-1 (same point), R-2 ("currently true" lacked evidence) and R-8 (no file-extension mutation).
  - The chair adopted all four corrections in revision 2 as slate wording, with no repository change. It cited the variable read, and ran `.cjs` and `.jsx` mutations, both of which fail the guard. It also corrected the round-1 ballot's inaccurate claim that the CHANGELOG fragment had been reworded.
- **Round 2** (revision 2): unanimous ACCEPT on all 10 candidates.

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
| claude-opus | `claude` | claude-opus-5-5 (probe 2026-12-14T12:20:02.720724+00:00; every call's `modelUsage`) | yes |
| claude-sonnet | `claude` | claude-sonnet-5-5 (probe 2026-12-14T12:20:07.714914+00:00; every call's `modelUsage`) | yes |
| deepseek | `deepseek_member.py` (verjson-agents ADR 0047) | deepseek-v4-pro (probe 2026-12-14T12:20:10.215816+00:00; every call's API response `model` and `system_fingerprint`, kept as JSON output) | yes |

The counted members come from two providers: Anthropic (two Claude models) and DeepSeek.

## Slate

- **M-1:** Merge verdict: verJSON/toquorum#1008 MAY merge at exact head 8bbd07f6bdf90d24ebcf1875bdd23338aea9f1be. Every discovery finding (claude-opus P1-P4; claude-sonnet F1-F8; deepseek-v4-pro ARB-1008-001..003), recorded at 05fdfeb, is resolved or dispositioned as C-1 and R-1..R-8 state, and the change 05fdfeb..8bbd07f introduces no new defect
- **C-1:** Direction (all three confirmed the security outcome; claude-opus and claude-sonnet MERGE): npm audit --omit=dev goes from 37 (3 critical, 13 high, 21 moderate) to 5 moderate with no critical or high; next ^16.5.1 is in range and patches the RCE (GHSA-2464-fhr4-w9xw and eight others); next.config.ts uses none of the 16.4/16.5 removals and src has no next/image; both overrides are scoped under their single parent and each resolves to one lockfile copy (npm ls unzipper effect shows one overridden copy each); the @auth/core nodemailer override equals the direct ^10.6.7 as src/test/nodemailer-override.test.ts requires; hosted CI including Integration & E2E (test:db and the migrate step) passed at the discovery head
- **R-1:** Forced-fix record (deepseek-v4-pro ARB-1008-001 defect): the PR body and D-187 quoted only npm's pre-change forced-fix proposal (exceljs 1.7.0); now D-187 records npm audit's forced exceljs downgrade as 1.7.0 before this change and 0.3.0 after it, the PR body records exceljs 1.7.0 and prisma 6.12.0 before and exceljs 0.3.0 after, and CLAUDE.md records the current target (4.4.0 → 0.3.0 as of 2026-12-14) with the stale 3.4.0 removed; after the change npm proposes no prisma downgrade
- **R-2:** Release path target (claude-opus P1; claude-sonnet F8): deploy-on-release.yml -> deploy-dev.yml (gated by vars.DEPLOY_DEV_ENABLED at deploy-dev.yml:39; a read-only GitHub API read of the repository variable on 2026-12-14 returned true, last updated 2026-07-15) targets a VM whose nginx serves server_name toquorum.com (deploy/nginx.gcp-dev.conf), not only a dev box; the PR body now says so, and that no deploy workflow (rather than no workflow) runs on push to main; the conclusion is unchanged: merging deploys nothing
- **R-3:** Production remediation (claude-sonnet F1; claude-opus P1; claude-sonnet F6 image build): merging leaves production on its current build (latest release v0.10.1, 2026-09-15); toquorum#1010 tracks confirming which path serves toquorum.com, cutting a release, an Alpine docker build with next 16.5.1 and its linux-x64-musl native packages before deploying, and a read-only post-deploy check; #1006 closes on the repository acceptance (audit) it states, with #1010 linked from the PR, NEXT and D-187
- **R-4:** Override drift and read-only guard (claude-opus P4; claude-sonnet F2, F3, F5; deepseek-v4-pro ARB-1008-002): src/test/security-overrides.test.ts fails when either parent's declared range changes (@prisma/config effect 3.21.0; exceljs unzipper ^0.10.11), when either override stops resolving to one copy, or when app code under src uses the exceljs write or streaming (WorkbookWriter/WorkbookReader) paths or imports unzipper, archiver, archiver-utils, zip-stream or exceljs/lib/stream; CLAUDE.md lists both overrides with removal conditions; D-187 says the unzipper override is safe by non-use; the chair's mutations (override value, wrapped, optional, non-null and bracket write calls, side-effect, subpath and require imports, deep stream import) each fail it, and aliasing, template-literal specifiers and files outside src are recorded limits
- **R-5:** Residual moderates (claude-sonnet F5; claude-opus; deepseek-v4-pro): the 5 moderates are archiver 5, archiver-utils, glob 7, zip-stream and exceljs; in exceljs 4.4.0 archiver is required only by lib/stream/xlsx/workbook-writer.js and unzipper only by lib/stream/xlsx/workbook-reader.js, while xlsx.load uses JSZip; toquorum only calls xlsx.load in src/server/infra/parse.ts; exceljs 4.4.0 is the latest release and declares archiver ^5.0.0; toquorum#1011 tracks replacing exceljs or moving to a release that accepts archiver 7+
- **R-6:** CLAUDE.md security notes (claude-opus P2; claude-sonnet F4): the stale '0 vulnerabilities', the exceljs 3.4.0 forced-fix target and the nodemailer ^9.x override example are replaced with the 2026-12-14 state (5 accepted moderates, #1011), both overrides with removal conditions, and ^10.6.7
- **R-7:** Lockfile moves and accepted risk (claude-opus P3; claude-sonnet F7; deepseek-v4-pro ARB-1008-003): gcp-metadata 8.1.2 and googleapis-common 8.0.1 are the newest in-range releases outside the advisory ranges (8.1.3-8.1.4 and 8.0.2-9.0.1 pull gaxios 7.1.3), npm ls reports no invalid range, and D-187 accepts that the Google paths are mocked in tests; effect 3.22.6 runs in production through prisma migrate deploy, and the hosted Integration & E2E job (test:db and the migrate step) passed at the discovery head; npm ls unzipper effect shows one overridden copy each
- **R-8:** Review before push (toquorum CLAUDE.md code-reviewer rule): an independent claude-opus-5-5 pass before the first push found three documentation inaccuracies (fixed); three passes on the board-fix delta found guard gaps (missing WorkbookReader, side-effect, subpath and deep stream imports, wrapped, optional, non-null and bracket write calls, file extensions, archiver-utils and zip-stream) and wording issues (archiver's real location, NEXT trigger wording), each fixed; every behavioural gap is mutation-tested, including .cjs and .jsx files under src, and the .spec exclusion was checked (a .spec.ts file with a write call passes); the round-1 ballot's claim that the CHANGELOG fragment was reworded was inaccurate: it is unchanged since discovery and needed no change

## Ballots

- **Round 1** (revision 1, slate `1844eee3be038c9da2ce59d6c547acae01539402a9e30bba913de2dba878f828`):
  - deepseek: ACCEPT ×10.
  - claude-sonnet: ACCEPT ×9, REVISE R-1.
  - claude-opus: ACCEPT ×7, REVISE R-1, R-2 and R-8.
  - Recorded response SHA-256: claude-opus `6865e57736f396e5e1a284cefacda62cbfc849d0096ebfa421c7d3f0dac0a50c`, claude-sonnet `272afe27c52ed75c38f9319c45af5a49b52138eeed9cac833a0f12129fae6e45`, deepseek `5d3ffa63c9932e0714c95a8c9b7961df5b7dd91ef014a94287f627872a8f06af`.
- **Retained dissent:** 4 REVISE votes, each disposed `adopted` at revision 2 by the chair, recorded in RUN.sqlite and carried in the ledger's `retained_dissent`.
- **Round 2** (revision 2, slate `e1994f232339f7b8bc045e6bad2537f30f4e9819d281428aa9eb72a1e60e139f`): claude-opus ACCEPT ×10, claude-sonnet ACCEPT ×10, deepseek ACCEPT ×10.
  - Recorded response SHA-256: claude-opus `ceb6af350afc41abf84e3f2b4ddc9eef7b53f42582a57e12855734a6afcb044b`, claude-sonnet `835df4574a4bb19abe560ae12522f4ad238a8e1a87d0aafac4ece12a0c9cc25d`, deepseek `328fa7fc369cc70f426b2302b2ca2ca38015dcc5d870bacc0213dece643726de`.

## Process accounting

The decision's log covers the run:
- 9 substantive calls by counted members, 0 of them failed;
- 2,564,051 input and 119,098 output tokens, as reported by the providers;
- 1,308 s of accounted call time;
- 19 actionable findings;
- no `extend` entry; both reserved rounds were used.

The log does not include the four independent code-reviewer passes or the provider probes. Cost was not computed, because no pricing was supplied.

## Communication-contract assessment

This board indicates no schema change. The Claude seats read a read-only snapshot, and DeepSeek received the same material inline. DeepSeek's discovery defect was a concrete, checkable record error, and every round-1 REVISE carried an exact correction that revision 2 adopted as slate wording. The head did not change, so the same run concluded within its reserved two rounds. One process note: the round-1 ballot prompt overstated the chair's changes (it said the CHANGELOG fragment had been reworded; it had not). claude-opus caught this, and the record corrects it under R-8.

## Files (`/home/aiciv/arb-runs/cto-editor/tq1006-board/`, private)

- Providers: `providers-*.json`
- Run inputs and accounting: `grounding.md`, `context.json`, `accounting.jsonl`, `accounting-summary.json`
- Discovery and reviewer passes: discovery envelopes and the code-reviewer reports (`cr*-report.md`)
- Ledgers and packets: `draft*.json`, `ledger-r1.json`, `retained-r1.json`, `r2/ledger.json`, `packet.json`, `packet-r2.json`
- Checks and prompts: `checks*.json`, `prepare*.json`, prompts, ballots
- Results: `submit-r1.json`, `submit-r2.json`, `r2/validate.json`, `RUN.sqlite`, `citation-digest.txt`
- This record.
