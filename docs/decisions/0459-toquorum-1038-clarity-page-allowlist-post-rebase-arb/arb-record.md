# ARB chair record — arb-tq1033-r4: toquorum Clarity page allowlist post-rebase delta (toquorum#1038)

- **Run ID:** `arb-tq1033-r4`, chained from `arb-tq1033-r3`, `arb-tq1033-r2` and `arb-tq1033-r1`.
- **Date:** 2026-12-15 (UTC)
- **Subject head:** toquorum#1038 at `93c3b105ebfab4d52f9d7dcefcd22c5fb9089d6e` (base main `2c47195f695f852cc3b70e2903637b8fa2d238cd`). Discovery ran at `aaf2a5efabc49645f1dfb6fdf1b246022d4dd74c`.
- **Verdict: APPROVED.** toquorum#1038 may merge at exact head `93c3b105ebfab4d52f9d7dcefcd22c5fb9089d6e`. All three verified members unanimously accepted every candidate on the slate.
- **Ledger slate digest:** `f2c12ce81d1b49eb73eea462e7bcf8967466d6b0831127e3df3beba9c915f2c4` (ledger v3, revision 1, round 1 of 1 in this run).
- **Validator:** `validate_ledger.py ledger.json --state RUN.sqlite` exits 0 with these results:
  - `APPROVED`, scope `full_slate`, `next_action: NONE`;
  - `run_state_verified: true`, `board_consensus: true`;
  - `delivery_conditions_clear: true`;
  - `errors: []`.

## ADR 0271 receipt citation

The consumer's input is the first `canonical-slate-json` fence below. Its body is one JSON line, and its SHA-256 is the **citation slate digest**.

```canonical-slate-json
{"heads":{"verJSON/toquorum#1038":"93c3b105ebfab4d52f9d7dcefcd22c5fb9089d6e"},"items":["M-1","C-1","R-1","R-2","R-3","R-4","R-5","R-6","R-7","R-8","R-9","R-10"],"ledger_slate_sha256":"f2c12ce81d1b49eb73eea462e7bcf8967466d6b0831127e3df3beba9c915f2c4","run_id":"arb-tq1033-r4","status":"APPROVED"}
```

- **Citation run id:** `arb-tq1033-r4`
- **Citation slate digest (SHA-256 of the fence body):** `bea00b83033e4dc1578f32e78b4d9336f328ada28db39f92eb2e1eb16383f0ff`
- **Ledger slate digest:** `f2c12ce81d1b49eb73eea462e7bcf8967466d6b0831127e3df3beba9c915f2c4`

## Charter and process

- **Question:** under verJSON/.github ADR 0271, may verJSON/toquorum#1038 merge at its exact head? It fixes toquorum#1033 and moves toquorum to @verjson/consent 0.3.0.
- **Direction:** the team lead decided "redact; data minimisation wins", preferring the upstream fix, and keeping Clarity off those routes if Clarity cannot rewrite the recorded URL. Decided under the owner's standing authorities, quoted verbatim:
  - Pouya, portal, 2026-12-11: "Take this as standing authority to proceed with your recommendations as long as all options are documented along with the reason for your recommendation. Your recommendation should not necessarily be the most expedient but in line with our company ethos, principles. and software and AI engineering best practices and architecture."
  - Pouya, portal, 2026-12-14: "standing authority for you to go on every blocker that needs my approval to proceed: go 1006"
- **Why redaction is impossible:** Clarity records each page's URL, referrer, title and content, link targets included, as they are. It offers no page API to rewrite them (Microsoft Learn client API; clarity-js `metadata.ts`, `scrub.ts`). The decision (D-200; allocated as D-199 before the rebase) is page exclusion, not redaction.
- **Change:**
  - Clarity records only `/`, `/privacy` and `/terms`, with no query or fragment, never a page consent does not run on, and never a document whose same-origin referrer is refused. This goes through the package's `recordUrl`, behind a one-argument wrapper.
  - ConsentMount drops what 0.3.0 now covers: the configuration probe, its history, link-click and popstate guard, and its own `clarity` calls.
  - A withdrawal reloads. Any other stop reloads only when the document has been at a recorded address and nothing unsaved is on the page.
  - Tripwires fail on computed page titles and on direct Clarity calls.
  - D-200 and the docs fragments record all of this.
- **Code review:** eight independent claude-opus-5-5 passes before discovery. They found the referrer leak, the `recordUrl` arity, the token rules and title-tripwire gaps; all were fixed.
- **Discovery** at `aaf2a5e`; all three verdicts were CHANGES:
  - claude-opus-5-5: ARB-O1 (ids through link targets on recorded dashboard pages), ARB-O2 (the unrecorded stop-command risk), ARB-O3, ARB-O4;
  - claude-sonnet-5-5: F1 to F7;
  - deepseek-v4-pro: ARB-1033-1 (encoded separators) and ARB-1033-2.
- **Chair dispositions** at `014b94a`:
  - the identifier denylist is replaced by the page allowlist;
  - the reload backstop is gated on a recorded address;
  - a real-package integration test and a draft test were added;
  - a tripwire against direct Clarity calls was added;
  - the decision record is regenerated with the options, the residual windows and the verjson-consent#18 dependency;
  - the strict-origin referrer proposal was not adopted, with the reason recorded.
  
  Four more code-review passes ran on the fix delta. They found the backstop gate, vacuous tests and note wording; all were fixed, and the last found no production-code defect.
- **arb-tq1033-r1, round 1** at `014b94a`:
  - claude-sonnet and deepseek: ACCEPT ×12.
  - claude-opus: REVISE on R-4 and M-1. NEXT still overstated the guarantee, and F-142 lacked the reload gate.
  - The dissent was adopted as written at `23e34d1`, a documentation-only change. The run was extended by one round under the standing authority and chained.
- **arb-tq1033-r2:** unanimous ACCEPT on all 12 candidates at `23e34d1`, archived as ADR 0458.
- **Rebase:** hosted CI then failed the decision-log contract, because #1036 took D-199 on main. The branch was rebased onto `2c47195`, the decision was reallocated as D-200 by the script, and TEST_RESULTS was regenerated, giving head `93c3b10`.
- **arb-tq1033-r3**, a scoped delta round: unanimous REVISE on two wording errors (M-1 and R-10), adopted verbatim under the standing authority.
- **arb-tq1033-r4:** unanimous ACCEPT on all 12 candidates at `93c3b10`.
- **Chair checks at the heads** (`prepare_review.py`, Node 26.15.0), with no blocking result:
  - `tsc` and lint (0 errors, 28 warnings, the same as main);
  - the contract and doc render checks;
  - the consent, repository and security-overrides suites;
  - `npm audit --omit=dev`, unchanged at 5 moderate;
  - the NEXT base-to-head check.
  
  At `93c3b10` the full suite passes, `test:results:check` with 2791 tests, and so does `decisionlog-contract.test.mjs`.
- **Not verified:**
  - a real browser against a running app;
  - live Clarity, including the stop command;
  - deployment. Merging deploys nothing, and production stays gated on #1031, whose privacy draft is toquorum#1035.

- **Decision rule:** `unanimous`, quorum 3, all members required, `discover_verify_escalate`.
- **CI:** this board does not attest CI. The merge gate's exact-head checks apply separately.

## Standards grounding
- status: complete_ungrounded
- reason: explicit_origin
- config_origin: explicit
- config_provenance: null
- source: verJSON/verjson-docs:governance/architecture-review-context.json@main
- config_sha: 99922ec9c26a86324c4907f51af1ea17f306c3e2
- manifest_sha256: f1a80b801f46e1518fffb449b5e4180272bbdcbffe7652cc07e554fcf23a8954 (resolver-manifest-v1)
- binding_sha256: b0908566554b8c64318c5988a720b38f076bfc2795eb95612c06da318af82bba (resolver-binding-v1)
- canonical_complete: true
- sources:
  - engineering-standards VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:CANON.md [git_commit, available]
  - code-style VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:agents/code-style/README.md [git_commit, available]
  - ci-tiers VerJSON/.github@d8000ee3d3c3cf78c273dc2eafa65749a496561e:docs/ci-workflow-tiers.md [git_commit, available]
  - node-workflows VerJSON/.github@d8000ee3d3c3cf78c273dc2eafa65749a496561e:docs/node-workflows.md [git_commit, available]
  - protected-reviews VerJSON/.github@d8000ee3d3c3cf78c273dc2eafa65749a496561e:docs/ruleset-conformance.md [git_commit, available]
  - merge-admission-decision VerJSON/.github@d8000ee3d3c3cf78c273dc2eafa65749a496561e:docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt/README.md [git_commit, available]
  - merge-admission-runbook VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:agents/merge-admission/README.md [git_commit, available]
  - delivery-workflow VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/workflow.md [git_commit, available]
  - infrastructure-overview VerJSON/.github@d8000ee3d3c3cf78c273dc2eafa65749a496561e:docs/infrastructure/README.md [git_commit, available]
  - runner-routing VerJSON/.github@d8000ee3d3c3cf78c273dc2eafa65749a496561e:docs/runner-routing.md [git_commit, available]
  - runner-lanes-decision VerJSON/.github@d8000ee3d3c3cf78c273dc2eafa65749a496561e:docs/decisions/0040-runner-lanes-and-admission-axes/README.md [git_commit, available]
  - platform-composition VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:architecture/platform-composition/README.md [git_commit, available]
  - capability-catalog VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:catalog/packages/README.md [git_commit, available]
  - security-practices VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/security.md [git_commit, available]
  - security-policy VerJSON/.github@d8000ee3d3c3cf78c273dc2eafa65749a496561e:SECURITY.md [git_commit, available]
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
| claude-opus | `claude` | claude-opus-5-5 (probe 2026-12-15T22:09:54.298544+00:00; every call's `modelUsage`) | yes |
| claude-sonnet | `claude` | claude-sonnet-5-5 (probe 2026-12-15T22:09:58.316998+00:00; every call's `modelUsage`) | yes |
| deepseek | `deepseek_member.py` (verjson-agents ADR 0047) | deepseek-v4-pro (probe 2026-12-15T05:27:26.269103+00:00; every call's API response `model` and `system_fingerprint`, kept as JSON output) | yes |

The counted members come from two providers: Anthropic (two Claude models) and DeepSeek.

## Slate

- **M-1:** Merge verdict: verJSON/toquorum#1038 MAY merge at exact head 93c3b105ebfab4d52f9d7dcefcd22c5fb9089d6e. Every discovery finding (claude-opus ARB-O1 to ARB-O4; claude-sonnet F1 to F7; deepseek-v4-pro ARB-1033-1, ARB-1033-2), recorded at aaf2a5e, is resolved or dispositioned as C-1 and R-1..R-10 state, and the change aaf2a5e..93c3b10 (page allowlist, gated reload backstop, real-package tests, tripwires, D-200 and notes) introduces no new defect. Round 1's claude-opus REVISE on R-4 and M-1 (NEXT still overstated the guarantee; F-142 lacked the reload gate) is adopted: the change since round 1 rewrites NEXT to match D-200 and adds the gate to F-142, documentation only. Since round 2 approved 23e34d1, the branch was rebased onto main 2c47195 (#1036, which touches none of this PR's files; git range-diff shows every earlier commit unchanged) and, because #1036 took D-199, the decision was reallocated by the script as D-200 with its references renumbered and TEST_RESULTS regenerated
- **C-1:** Direction (all three seats): keep identifiers and file paths out of Microsoft Clarity by not recording pages, never by claiming redaction. Clarity records URL, referrer, title and page content (link targets included) as they are and offers no page API to rewrite them (Microsoft Learn client API; clarity-js metadata.ts, scrub.ts). toquorum moves to @verjson/consent 0.3.0 (verjson-consent#20, .github ADR 0456) and passes consentRecordsUrl as its recordUrl through a one-argument wrapper
- **R-1:** Ids through link targets and clicks on recorded dashboard pages (claude-opus ARB-O1, claude-sonnet F1): the identifier denylist recorded /dashboard and /dashboard/projects, whose project links carry ids that Clarity records as link targets and click targets. Resolved by an allowlist: Clarity records only /, /privacy and /terms with no query or fragment, never inside the signed-in app; the link-click capture removal is now justified because no recorded page lists project links
- **R-2:** Encoded separators and file-like segments (deepseek ARB-1033-1, ARB-1033-2) and slugs or short ids (claude-opus ARB-O3, claude-sonnet F4): resolved by the exact-path allowlist, under which /dashboard/projects%2Fp1/repository, /assistant%2Fa1, /pricing/notes.md, /%70rivacy and /Privacy are all refused and every new route is refused by default
- **R-3:** Dependence on Clarity's undocumented stop command (claude-opus ARB-O2, claude-sonnet F2): D-200 now records it (verjson-consent#18), including that route-gate stops on in-app moves have no reload behind them, and partly adopts the reload-for-every-stop option: a forgotten or suspended stop reloads when the document has been at a recorded address (noted from every address the package allows, hash-only moves and Back included) and nothing unsaved is on the page, and otherwise ends recording in place. F-142 and D-200 add a recorded nonprod check that Clarity's stop ends collection to the #1031 production gate
- **R-4:** D-200 and NEXT overstated the guarantee (claude-sonnet F3; fix reviews 9 and 10; round 1 claude-opus REVISE on R-4 and M-1, adopted): D-200 and NEXT now both say page exclusion, not redaction; that the package stops Clarity before pushState or replaceState commits another address and acts after the URL changes on Back, Forward, hash and Navigation API moves; that the guarantee holds provided Clarity's undocumented stop command works (verjson-consent#18); and they list the residual windows (a moment after a post-commit move, a failed stop on an in-app move with no reload behind it, about 50 ms or 250 ms for an already-scheduled vendor restart, capture before a late script load). CHANGELOG, UPDATELOG, NEXT and F-142 all state the reload gate as D-200 does
- **R-5:** Draft untouched by a non-withdrawal stop (claude-opus ARB-O4): a test renders the repository Markdown editor with an unsaved draft, sends a forgotten stop, and asserts no reload, no stash, no dialog and no inert page
- **R-6:** recordUrl tested only against a fake (claude-sonnet F5): a jsdom test mounts ConsentMount with the real @verjson/consent 0.3.0, accepts analytics on /, and asserts Clarity is told to stop while the address is still / when pushState moves to /dashboard, with no reload; a second test asserts a document opened from a dashboard address never loads Clarity, at the same settle point where the first test sees the script (fix reviews 10 and 11)
- **R-7:** Referrer-Policy strict-origin on refused pages (claude-sonnet F6): not adopted. consentRecordsUrl refuses any document whose same-origin referrer is not recordable, so a referrer can only cause over-refusal, never a leak, and a site-wide referrer-policy change reaches beyond Clarity; recorded in D-200
- **R-8:** Host Clarity API calls and computed titles (claude-sonnet F7): page-titles.test.ts is a source tripwire that fails if a title is computed from data (generateMetadata, document.title writes, title-element writes, JSX <title>{...}, head-component props) or if host code calls the Clarity API directly (clarity(...), window/globalThis/self.clarity); it scans src, app and pages, asserts the repository root and a non-trivial scan, and self-tests every pattern; it is documented as a tripwire, not a proof
- **R-9:** Removed workarounds are justified (all seats checked): the configuration probe (unconfigured: absent mounts nothing for the endpoint's 404 without an extra request), the history and popstate guard (the package's guard runs before Clarity's and is tested upstream), the link-click capture (no recorded page lists project links), and the host clarity consent/stop calls (the package stops Clarity before navigate and on destroy). The draft stash, held-reload dialog, consent-free credential pages and their strict-origin referrer policy, and the per-deployment configuration route stay
- **R-10:** Review before push and verification: twelve independent claude-opus-5-5 code-review passes (eight before discovery, four on the discovery-fix delta) found defects that are all fixed (referrer leak, recordUrl arity, token rules, title-tripwire gaps, backstop gate, vacuous tests); the last pass found no production-code defect and its test suggestion is adopted. tsc, lint (0 errors), test:results:check (2791 tests at 93c3b10 after the rebase onto 2c47195; 2782 before it), all rerun at 93c3b10 on Node 26.15.0 including decisionlog-contract.test.mjs; lint warnings 28 at 93c3b10, as on the rebased main, every scripts/*.test.mjs, the changelog contract and doc render checks pass; npm audit --omit=dev unchanged at 5 moderate. Not verified: a real browser against a running app, live Clarity, deployment (merging deploys nothing; production waits on #1031, whose privacy draft is toquorum#1035)

## Ballots

- **arb-tq1033-r1, round 1** (at `014b94a`):
  - claude-sonnet ACCEPT ×12; deepseek ACCEPT ×12.
  - claude-opus REVISE on R-4 and M-1: NEXT still overstated the guarantee, and F-142 lacked the reload gate. The correction was adopted as written at `23e34d1`, a documentation-only change.
- **arb-tq1033-r2** (at `23e34d1`): unanimous ACCEPT ×12. That chair record is archived as .github ADR 0458.
- **After r2, hosted CI failed the decision-log contract:** #1036 had taken D-199 on main. The branch was rebased onto main `2c47195`; `git range-diff` shows every reviewed commit identical. The decision was reallocated by the script as D-200, and TEST_RESULTS was regenerated (head `93c3b10`).
- **arb-tq1033-r3** (scoped delta at `93c3b10`): every member asked to revise M-1 (it said #1036 took D-200) and R-10 (it gave the pre-rebase test count). The round-limit escalation was decided under the standing authority: adopt both wording corrections verbatim and chain one round at the same head.
- **This run, round 1** (revision 1, slate `f2c12ce81d1b49eb73eea462e7bcf8967466d6b0831127e3df3beba9c915f2c4`): claude-opus ACCEPT ×12, claude-sonnet ACCEPT ×12, deepseek ACCEPT ×12.
  - Recorded response SHA-256: claude-opus `9c256e532aa4120a9acfa8aaf2a02834ebac80ed1f201ca70a0ae9abb8bc07cf`, claude-sonnet `f8f6dc44919816870e65816d99dbaeb92867a68fb7eb7962dd7956bf1466a850`, deepseek `249449630d0bfa23b8553d97be0467b395d6ba7260265c6ea0552bfa667728b9`.
- **Retained dissent:** none. Every dissent was resolved by the correction it asked for.

## Process accounting

The decision's log covers the run:
- 15 substantive calls by counted members, 0 of them failed;
- 2,340,966 input and 133,528 output tokens, as reported by the providers;
- 1,090 s of accounted call time;
- 21 actionable findings;
- three `extend` entries (for r2, r3 and r4), each quoting the owner's standing authority verbatim.

The log does not include the twelve independent code-reviewer passes or the provider probes. The first Claude probe returned no identity and was repeated before the board began. Cost was not computed, because no pricing was supplied.

## Communication-contract assessment

This board indicates no schema change.
- Discovery's three independent seats each found a different leak class: link targets, an unrecorded vendor dependency, and encoded separators. Twelve code-review passes before them had missed these. This supports keeping discovery independent of earlier reviews.
- The r1 dissent concerned a release note left behind by a code change. Ask members to check every prose artefact the slate cites against the decision record.

## Files (`/home/aiciv/arb-runs/cto-editor/b1033/`, private)

- Providers: `providers-*.json`
- Run inputs and accounting: `grounding.md`, `context.json`, `accounting.jsonl`, `accounting-summary.json`
- Discovery and reviewer passes: discovery envelopes and the code-reviewer reports (`cr*-report.md`)
- Ledgers and packets: `draft*.json`, `ledger.json`, `packet.json`
- Checks and prompts: `checks*.json`, `prepare*.json`, prompts, ballots
- Results: `submit-r1.json`, `validate.json`, `RUN.sqlite`, `citation-digest.txt`
- This record.
