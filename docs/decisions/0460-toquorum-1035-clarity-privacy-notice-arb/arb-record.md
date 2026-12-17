# ARB chair record — arb-tq1035-r2: toquorum Clarity privacy notice (toquorum#1035)

- **Run ID:** `arb-tq1035-r2`, chained from `arb-tq1035-r1`.
- **Date:** 2026-12-16 (UTC)
- **Subject head:** toquorum#1035 at `c3029cc357b87ab5449856d252f309cc51d42097` (base main `6f14a75d144cab06fbf137d61ca7709e75c26a3a`). Discovery ran at `c4eb1221e0e2cb07dc885c39a5ad2e9264d3f598`.
- **Verdict: APPROVED.** toquorum#1035 may merge at exact head `c3029cc357b87ab5449856d252f309cc51d42097`. All three verified members unanimously accepted every candidate on the slate.
- **Ledger slate digest:** `ec8b565ad2e1eae569f1986408d6629962e5c94a397854a6d66c4a316c0557c4` (ledger v3, revision 1, round 1 of 1 in this run).
- **Validator:** `validate_ledger.py ledger.json --state RUN-r2.sqlite` exits 0 with these results:
  - `APPROVED`, scope `full_slate`, `next_action: NONE`;
  - `run_state_verified: true`, `board_consensus: true`;
  - `delivery_conditions_clear: true`;
  - `errors: []`.

## ADR 0271 receipt citation

The consumer's input is the first `canonical-slate-json` fence below. Its body is one JSON line, and its SHA-256 is the **citation slate digest**.

```canonical-slate-json
{"heads":{"verJSON/toquorum#1035":"c3029cc357b87ab5449856d252f309cc51d42097"},"items":["M-1","C-1","R-1","R-2","R-3","R-4","R-5","R-6","R-7","R-8","R-9"],"ledger_slate_sha256":"ec8b565ad2e1eae569f1986408d6629962e5c94a397854a6d66c4a316c0557c4","run_id":"arb-tq1035-r2","status":"APPROVED"}
```

- **Citation run id:** `arb-tq1035-r2`
- **Citation slate digest (SHA-256 of the fence body):** `e88306e78abe5cf4ebea49a0e20158da001585ae85d709f8fec6ba5b5e0692f7`
- **Ledger slate digest:** `ec8b565ad2e1eae569f1986408d6629962e5c94a397854a6d66c4a316c0557c4`

## Charter and process

- **Question:** under verJSON/.github ADR 0271, may verJSON/toquorum#1035 merge at its exact head? It discloses optional Microsoft Clarity analytics in the toquorum privacy notice (#1031).
- **Direction:** the owner approved the wording together with Lightkeeper's suggested answers to the eight open questions. Pouya, portal, 2026-12-16, verbatim: "Approved." This is recorded on toquorum#1035. Answers 2 (the lawful basis per region) and 3 (the contracting Microsoft entity) were deferrals, to counsel and to the owner's check of the Clarity account terms, and D-201 records them that way.
- **Change** (sections 01, 02, 03, 05, 06, 07, 08 and new 09):
  - Microsoft is described as it describes itself, a data controller for Clarity data.
  - Clarity is limited to `/`, `/privacy` and `/terms`, as in D-200. The notice discloses D-200's residual windows and the undocumented stop command.
  - It lists the data categories Microsoft documents: interactions, page content, address, title and referrer, diagnostics, browser and device, and approximate location.
  - It gives retention as Microsoft states it, and quotes MUID's purpose and Microsoft's transfer safeguards.
  - It discloses the whole-project deletion limit and how to withdraw.
  - The notice is dated 16 December 2026, and `CONSENT_POLICY_VERSION` is 2026-12-16.
  - D-201 and the docs fragments record all of this.
- **Discovery** at `c4eb122`; all three verdicts were CHANGES:
  - claude-opus-5-5: OPUS-1 to OPUS-10;
  - claude-sonnet-5-5: eight findings;
  - deepseek-v4-pro: DS-1 to DS-6.
  
  The chair verified each finding against Microsoft's pages (fetched 2026-12-16) and the code, and resolved or dispositioned it at `e2b6226`.
- **arb-tq1035-r1, round 1** at `e2b6226`:
  - deepseek: ACCEPT ×11.
  - claude-opus: REJECT M-1, REVISE R-1 and R-6.
  - claude-sonnet: REVISE M-1 and R-1.
  - The dissent: "stop before the new address is recorded" contradicted D-200's residual windows, and "does not sell" lacked a quoted source.
  - Both corrections were adopted as written at `c3029cc`. The run was extended by one round under the standing authority and chained.
- **arb-tq1035-r2:** unanimous ACCEPT on all 11 candidates at `c3029cc`.
- **Chair checks at the head** (`prepare_review.py`, Node 26.15.0), with no blocking result:
  - `tsc` and eslint;
  - every `scripts/*.test.mjs`;
  - the four doc render checks;
  - the secret scan;
  - the NEXT base-to-head check;
  - the full vitest suite, 2791 tests, run with `--maxWorkers=6`. Two earlier full runs at `e2b6226`, under host load average about 35, timed out in unrelated tests.
- **Not verified:**
  - a real browser;
  - live Clarity;
  - deployment. Merging deploys nothing, and production stays gated on #1031's recorded nonprod check that a withdrawal stops Clarity.

- **Decision rule:** `unanimous`, quorum 3, all members required, `discover_verify_escalate`.
- **CI:** this board does not attest CI. The merge gate's exact-head checks apply separately.

## Standards grounding
- status: complete_ungrounded
- reason: explicit_origin
- config_origin: explicit
- config_provenance: null
- source: verJSON/verjson-docs:governance/architecture-review-context.json@main
- config_sha: 99922ec9c26a86324c4907f51af1ea17f306c3e2
- manifest_sha256: a617d096e45d1038cf63a080e69138d7abac694d380c1f70ac393c8c37bee219 (resolver-manifest-v1)
- binding_sha256: 47558193937772d5c47b81e35346a0faab1a6f0abf88166898600e45be95ef15 (resolver-binding-v1)
- canonical_complete: true
- sources:
  - engineering-standards VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:CANON.md [git_commit, available]
  - code-style VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:agents/code-style/README.md [git_commit, available]
  - ci-tiers VerJSON/.github@5874501e8fd1ebec2d220899161f4babaa591858:docs/ci-workflow-tiers.md [git_commit, available]
  - node-workflows VerJSON/.github@5874501e8fd1ebec2d220899161f4babaa591858:docs/node-workflows.md [git_commit, available]
  - protected-reviews VerJSON/.github@5874501e8fd1ebec2d220899161f4babaa591858:docs/ruleset-conformance.md [git_commit, available]
  - merge-admission-decision VerJSON/.github@5874501e8fd1ebec2d220899161f4babaa591858:docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt/README.md [git_commit, available]
  - merge-admission-runbook VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:agents/merge-admission/README.md [git_commit, available]
  - delivery-workflow VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/workflow.md [git_commit, available]
  - infrastructure-overview VerJSON/.github@5874501e8fd1ebec2d220899161f4babaa591858:docs/infrastructure/README.md [git_commit, available]
  - runner-routing VerJSON/.github@5874501e8fd1ebec2d220899161f4babaa591858:docs/runner-routing.md [git_commit, available]
  - runner-lanes-decision VerJSON/.github@5874501e8fd1ebec2d220899161f4babaa591858:docs/decisions/0040-runner-lanes-and-admission-axes/README.md [git_commit, available]
  - platform-composition VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:architecture/platform-composition/README.md [git_commit, available]
  - capability-catalog VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:catalog/packages/README.md [git_commit, available]
  - security-practices VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/security.md [git_commit, available]
  - security-policy VerJSON/.github@5874501e8fd1ebec2d220899161f4babaa591858:SECURITY.md [git_commit, available]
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
| claude-opus | `claude` | claude-opus-5-5 (probe 2026-12-16T08:30:48.607636+00:00; every call's `modelUsage`) | yes |
| claude-sonnet | `claude` | claude-sonnet-5-5 (probe 2026-12-16T08:30:52.631234+00:00; every call's `modelUsage`) | yes |
| deepseek | `deepseek_member.py` (verjson-agents ADR 0047) | deepseek-v4-pro (probe 2026-12-16T08:30:54.772458+00:00; every call's API response `model` and `system_fingerprint`, kept as JSON output) | yes |

The counted members come from two providers: Anthropic (two Claude models) and DeepSeek.

## Slate

- **M-1:** Merge verdict: verJSON/toquorum#1035 MAY merge at exact head c3029cc357b87ab5449856d252f309cc51d42097. It implements the owner's approval of 2026-12-16, every discovery finding recorded at c4eb122 (claude-opus OPUS-1 to OPUS-10; claude-sonnet's eight findings; deepseek-v4-pro DS-1 to DS-6) is resolved or dispositioned as C-1 and R-1 to R-9 state, and the change c4eb122..c3029cc introduces no new inaccuracy or defect. Round 1 (revision 1, at e2b6226) had claude-opus REJECT M-1 and REVISE R-1 and R-6, and claude-sonnet REVISE M-1 and R-1; both corrections are adopted as written in e2b6226..c3029cc, which changes only section 09's stop wording and D-201
- **C-1:** Direction (owner-approved, all three seats): the notice states only what Microsoft's own documentation (Clarity cookies, data collection, FAQ, masking; Microsoft Privacy Statement) and the code (D-198, D-200, @verjson/consent 0.3.0) support, applies the owner's approval of 2026-12-16 ('Approved.', wording plus Lightkeeper's suggested answers to the eight open questions), and leaves to counsel and the owner what the suggested answers deferred: the lawful basis per region (answer 2) and the contracting Microsoft entity (answer 3). D-201 records each answer and the rejected alternatives
- **R-1:** Absolute page-scope promise (claude-opus OPUS-3, claude-sonnet OPUS-1, deepseek DS-1, DS-2): the notice said Clarity 'never runs inside the signed-in app' and is stopped on moving 'to any other page'. Resolved: section 09 says Clarity is limited to /, /privacy and /terms at plain addresses, is not started in the signed-in app or on signing, invitation, sign-in, sign-up or deed-verification pages, is told to stop when you move to a page we do not record, and discloses each residual window D-200 lists (a moment after Back, Forward or in-page moves, when the stop runs just after the address changes; up to about a quarter of a second if Clarity had already scheduled its own restart; capture before a late script load processes the stop) and that stopping relies on Clarity's undocumented stop command (verjson-consent#18), with what a failed stop would mean. Round 1's claude-opus and claude-sonnet REVISE on R-1 (the phrase 'before the new address is recorded' contradicted D-200) is adopted as written: the phrase is removed and the windows are disclosed. NEXT, CHANGELOG and UPDATELOG say 'limited to'
- **R-2:** Incomplete data categories (claude-opus OPUS-2, claude-sonnet OPUS-2): resolved. On the recorded pages the notice now lists interactions (clicks, scrolling, mouse movement, text selection, window resizing), the page content as displayed (those pages are unmasked by data-clarity-unmask, which Microsoft says overrides the masking mode, Strict included), the address, title and referrer including other websites, page and diagnostic events, browser, operating system and device type, and approximate location from the IP address, each traced to Microsoft's data-collection page and FAQ
- **R-3:** Sections 01, 02, 03 and 05 described a service without analytics (claude-opus OPUS-4, claude-sonnet SONNET-1): resolved. 01 adds optional analytics data, 02 adds the consent-based analytics purpose, 03's lead-in reads 'only as needed to run toquorum, or with your consent', and 05 points to section 09's retention; the fragments list the sections actually changed
- **R-4:** Lawful basis and D-201 (claude-opus OPUS-1, claude-sonnet OPUS-3): the sentence 'Your consent is the only basis on which we use Clarity' is removed, leaving the approved wording that Clarity runs only with the visitor's permission; D-201 records answer 2 (lawful basis per region) as left to counsel and answer 3 (contracting entity) as left to the owner's check of the Clarity account terms
- **R-5:** International transfer wording untraced (claude-opus OPUS-5, claude-sonnet SONNET-2, deepseek DS-5): resolved. Section 07 now says Clarity data is stored in Microsoft Azure (Clarity FAQ) and quotes the Microsoft Privacy Statement's 'Where we store and process personal data' section: data may be stored and processed in the visitor's region, in the United States and wherever Microsoft or its service providers operate, with safeguards such as standard contractual clauses; the cross-reference now says the statement is linked in section 09. No contracting entity is named (C-1, R-4)
- **R-6:** Untraced statements (claude-opus OPUS-6, claude-sonnet SONNET-3, deepseek DS-6): resolved. MUID's purpose is quoted verbatim from Microsoft's Clarity cookies page ('used for advertising, site analytics, and other operational purposes'); the consent choice in local storage is confirmed in @verjson/consent 0.3.0 (dist/browser.js uses localStorage); the heatmap sentence now says Microsoft's Clarity documentation states no separate period, rather than that Microsoft publishes none. Round 1's claude-opus REVISE on R-6 is adopted: 'Microsoft states that it does not sell Clarity data' is kept because the Clarity FAQ says, under 'Do you sell my data?', "Clarity doesn't sell data"; that quote is now in the chair-verified sources
- **R-7:** Draft preservation stated as a guarantee (claude-opus OPUS-7, deepseek DS-3): resolved. Section 09 says unsaved Markdown drafts are kept 'where your browser allows; otherwise we show them for you to copy before the page reloads', matching consent-mount.tsx's held-navigation copy-and-discard path and F-142
- **R-8:** Dispositions not adopted or verified without change: (a) renumbering (claude-opus OPUS-8): a search of src finds no numbered link into the notice other than /privacy#04, which is unchanged; (b) material-change notice (claude-opus OPUS-9): D-201 records that the CONSENT_POLICY_VERSION bump re-asks every visitor on every page where consent runs, signed-in pages included, as this change's in-app notice; (c) format and fragments (claude-opus OPUS-10, claude-sonnet DS-1): the repository has no formatter, the new long line is reflowed, the CHANGELOG category and UPDATELOG area are different columns, and fragment dates record when each entry began; (d) @verjson/consent 0.3.0 re-trace (claude-sonnet SONNET-4): its README states that a withdrawal denies consent, clears Clarity's cookies and reloads, and 'cannot retract information already sent to Microsoft', matching section 09; (e) stale version (claude-sonnet DS-2): no test or fixture hardcodes the old CONSENT_POLICY_VERSION; (f) trailing slash (deepseek DS-4): not adopted here; routes.ts normalising '/privacy/' to '/privacy' records the same public page with no identifier, the notice says 'plain addresses', and any change to routes.ts belongs to its own PR
- **R-9:** Verification at the head (rerun at the round 2 head) on Node 26.15.0 (prepare_review.py, substantive_review_allowed true): tsc --noEmit; eslint on the changed files; the changelog, update-log, decision-log and features render checks; every scripts/*.test.mjs, including the test-results inventory tests; the secret scan of main..head; the NEXT base-to-head check; and the full vitest suite, 2791 tests in 277 files, run with --maxWorkers=6 because two earlier full runs under host load average about 35 timed out in unrelated tests. test:results:check passed at c4eb122 (2791 tests, inventory current), and no test file changed after it. The changelog contract and git diff --check pass. Not verified: a real browser, live Clarity, deployment. Merging deploys nothing; production still waits on #1031's recorded nonprod check that a withdrawal stops Clarity

## Ballots

- **arb-tq1035-r1, round 1** (at `e2b6226`):
  - deepseek ACCEPT ×11.
  - claude-opus REJECT M-1, REVISE R-1 and R-6; claude-sonnet REVISE M-1 and R-1. Section 09's "stop before the new address is recorded" contradicted D-200's residual windows, and "does not sell" lacked a quoted source. Both corrections were adopted as written at `c3029cc`.
- **This run, round 1** (revision 1, slate `ec8b565ad2e1eae569f1986408d6629962e5c94a397854a6d66c4a316c0557c4`): claude-opus ACCEPT ×11, claude-sonnet ACCEPT ×11, deepseek ACCEPT ×11.
  - Recorded response SHA-256: claude-opus `e4510ecd893e5e981e868e3592e254bf64f83f95e2df2a4f13a73cfb560a91c5`, claude-sonnet `6a538ba32f14aed99d1ed8e33f0d3a087f8b8995d2312e57f72d8d1e5d5bff12`, deepseek `c0276ec7db90c27cc5748ccb0a1de4d2c63bd7851f21bf02d4757eff88a6f722`.
- **Retained dissent:** none. Every dissent was resolved by the correction it asked for.

## Process accounting

The decision's log covers both runs:
- 9 substantive calls by counted members, 0 of them failed;
- 748,375 input and 117,288 output tokens, as reported by the providers;
- 1,542 s of accounted call time;
- 27 actionable findings;
- one `extend` entry (for r2), quoting the owner's standing authority verbatim.

The provider probes are not in the log. Cost was not computed, because no pricing was supplied.

## Communication-contract assessment

This board indicates no schema change.
- Every seat in discovery found the same overstated page-scope promise. Each one also found a distinct gap: claude-opus the uncovered sections 01, 02 and 05; claude-sonnet the @verjson/consent version drift; deepseek-v4-pro the scope of the stop sentence.
- Round 1 caught a new overstatement that the chair introduced while fixing an earlier finding. Ask members to re-check every rewritten sentence against the decision record it paraphrases.
- For prose that must trace to vendor documentation, the chair should give members verbatim vendor quotes. A missing quote led to one REVISE on a true statement.

## Files (`/home/aiciv/arb-runs/privacy1035/board/`, private)

- Providers: `providers-*.json`
- Run inputs and accounting: `grounding.md`, `context.json`, `accounting.jsonl`, `accounting-summary.json`, `extend.json`
- Discovery: `DISC.md`, discovery envelopes and reports
- Ledgers and packets: `draft*.json`, `ledger-r1.json`, `ledger.json`, `packet.json`
- Checks and prompts: `checks.json`, `prepare*.json`, `BALLOT*.md`, `msft-quotes.md`, ballots in `r1/` and `r2/`
- Results: `submit-r1.json`, `submit-r2.json`, `validate.json`, `RUN.sqlite`, `RUN-r2.sqlite`, `citation-digest.txt`
- This record.
