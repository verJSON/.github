# ARB chair record — arb-consent19-r2: verjson-consent host integration (stop, reasons, unconfigured, recorded URLs) (verjson-consent#20)

- **Run ID:** `arb-consent19-r2`, chained from `arb-consent19-r1`.
- **Date:** 2026-12-15 (UTC)
- **Subject head:** verjson-consent#20 at `d214f536225525e03d1e72f7e09ca7d80f244193` (base main `5203c42c8d4ae5b859cedd1044fe55beb926347c`). Discovery ran at `b4d1ada86b93ef33d9d51a3e2d4bae216bba5067`.
- **Verdict: APPROVED.** verjson-consent#20 may merge at exact head `d214f536225525e03d1e72f7e09ca7d80f244193`. All three verified members unanimously accepted every candidate on the slate.
- **Ledger slate digest:** `6359169bf99874ed8bc1c1b633fe263746d47d4a35082cfb7e8d34ed933fa24a` (ledger v3, revision 1, round 1 of 1 in this run).
- **Validator:** `validate_ledger.py ledger.json --state RUN.sqlite` exits 0 with these results:
  - `APPROVED`, scope `full_slate`, `next_action: NONE`;
  - `run_state_verified: true`, `board_consensus: true`;
  - `delivery_conditions_clear: true`;
  - `errors: []`.

## ADR 0271 receipt citation

The consumer's input is the first `canonical-slate-json` fence below. Its body is one JSON line, and its SHA-256 is the **citation slate digest**.

```canonical-slate-json
{"heads":{"verJSON/verjson-consent#20":"d214f536225525e03d1e72f7e09ca7d80f244193"},"items":["M-1","C-1","R-1","R-2","R-3","R-4","R-5","R-6","R-7","R-8","R-9","R-10","R-11"],"ledger_slate_sha256":"6359169bf99874ed8bc1c1b633fe263746d47d4a35082cfb7e8d34ed933fa24a","run_id":"arb-consent19-r2","status":"APPROVED"}
```

- **Citation run id:** `arb-consent19-r2`
- **Citation slate digest (SHA-256 of the fence body):** `7b14c447170f14c1078870dfc56ab3d5b1aa3f096ff3b816354a3dee32a0c68e`
- **Ledger slate digest:** `6359169bf99874ed8bc1c1b633fe263746d47d4a35082cfb7e8d34ed933fa24a`

## Charter and process

- **Question:** under verJSON/.github ADR 0271, may verJSON/verjson-consent#20 merge at its exact head? It fixes verjson-consent#19, the five host integration gaps toquorum#1034 found in 0.2.0, for minor release 0.3.0 (ADR 0004).
- **Direction:** the team lead decided under the owner's standing authorities, quoted verbatim, with the owner's request that @verjson/consent be kept up to date as needed:
  - Pouya, portal, 2026-12-11: "Take this as standing authority to proceed with your recommendations as long as all options are documented along with the reason for your recommendation. Your recommendation should not necessarily be the most expedient but in line with our company ethos, principles. and software and AI engineering best practices and architecture."
  - Pouya, portal, 2026-12-14: "standing authority for you to go on every blocker that needs my approval to proceed: go 1006"
- **Change:**
  - Every stop denies consent and calls `clarity("stop")`.
  - The stop is repeated:
    - after a late script load;
    - every 50 ms to 600 ms and then every 250 ms to 10 s, because clarity-js restarts itself after a page change it saw;
    - on every later page move.
  - The stop is latched per document.
  - `navigate(url, reason)` receives the stop reason.
  - Without a host `navigate`, only a withdrawal reloads. This is a documented behaviour change.
  - A withdrawal of any grant made in the document leaves the deny marker, and a new grant re-arms it.
  - `unconfigured: 'absent'` mounts nothing for a 404 or 204.
  - `recordUrl` gates recording by route. Clarity cannot rewrite the URL, referrer or title it records (Microsoft Learn client API; clarity-js `queue.ts`, `metadata.ts`, `scrub.ts`, `core/history.ts`).
  - Also: README, ADR 0004 (options A–D), a NEXT fragment (`impact: minor`) and 54 host-integration tests.
- **Before discovery:** eight independent claude-opus-5-5 code-review passes. Every defect they found was fixed, and the eighth reported NO DEFECTS.
- **Discovery** at `b4d1ada`; all three seats returned CHANGES:
  - claude-opus-5-5: OPUS-1 to OPUS-6;
  - claude-sonnet-5-5: F1 to F7;
  - deepseek-v4-pro: VJC-20-001 to 003.
- **Chair dispositions** at `94157d2`:
  - a second withdrawal now re-arms the marker;
  - the stop latch is kept on the window;
  - cookies are cleared, and the latch set, on any stop of a grant deferred on a refused URL;
  - a late script load runs the full repeat schedule;
  - the schedule is denser and its bounds are documented;
  - Navigation API moves are listened for;
  - a host `navigate` error is rethrown asynchronously, so `destroy()` completes;
  - the README and ADR state the residual risks: the undocumented `stop` command and its opt-out, long project restart delays, saved history references, and absent mode being final for the page.
  
  Two more code-review passes ran on the fix delta. Pass 9's three findings were fixed; pass 10 reported NO DEFECTS. Every key guarantee was mutation-checked.
- **arb-consent19-r1, round 1** at `94157d2`:
  - claude-sonnet and deepseek: ACCEPT ×13.
  - claude-opus: REVISE M-1 and R-3, claiming the second series ends at 9750 ms.
  - The chair did not reproduce it. The series is `750 + 250·i` for `i = 0..37`, so it ends at 10 000 ms; a trace shows the last stops at 9250, 9500, 9750 and 10 000 ms. The code was unchanged.
  - The head `d214f53` adds only three tests, placing a vendor restart at 9.8, 9.9 and 9.99 s. A series ending at 9750 ms fails all three.
  - The head changed, so the run was extended by one round under the standing authority and chained.
- **arb-consent19-r2:** unanimous ACCEPT on all 13 candidates.
- **Chair checks at the heads** (`prepare_review.py`, Node 26.13.1), all passed with no blocking result:
  - typecheck, build and `npm test` (292 Vitest tests plus the changelog contract);
  - the changelog contract test, the ADR-index test and `git diff --check` base..head;
  - the NEXT base-to-head check.
- **Hosted CI at `d214f53`:** CI, changelog contract and generated artifacts all succeeded.
- **Not verified:**
  - a live Clarity session, including the `stop` command's behaviour;
  - real-browser ordering of the history wrappers (jsdom only).
  
  The README discloses both.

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
| claude-opus | `claude` | claude-opus-5-5 (probe 2026-12-15T04:12:52.903013+00:00; every call's `modelUsage`) | yes |
| claude-sonnet | `claude` | claude-sonnet-5-5 (probe 2026-12-15T04:12:56.969848+00:00; every call's `modelUsage`) | yes |
| deepseek | `deepseek_member.py` (verjson-agents ADR 0047) | deepseek-v4-pro (probe 2026-12-15T04:12:58.776368+00:00; every call's API response `model` and `system_fingerprint`, kept as JSON output) | yes |

The counted members come from two providers: Anthropic (two Claude models) and DeepSeek.

## Slate

- **M-1:** Merge verdict: verJSON/verjson-consent#20 MAY merge at exact head d214f536225525e03d1e72f7e09ca7d80f244193. Every discovery finding (claude-opus OPUS-1 to OPUS-6; claude-sonnet F1 to F7; deepseek-v4-pro VJC-20-001 to 003), recorded at b4d1ada, is resolved or dispositioned as C-1 and R-1..R-11 state, and the change b4d1ada..d214f53 (re-armed marker, window latch, cookie clearing and latch for deferred grants, repeat schedule, Navigation API listener, async navigate errors, documentation) introduces no new defect. Round 1's claude-opus REVISE (a schedule ending at 9750 ms) is not reproduced: the series ends at 10 000 ms, and the change since round 1 adds only tests that pin it
- **C-1:** Direction (all three seats): option B of ADR 0004 is sound. Every consent stop denies consent and calls clarity("stop") before cookies, script removal and navigation; navigate(url, reason) receives withdrawn, forgotten or suspended; without a host navigate only a withdrawal reloads (the documented 0.3.0 behaviour change); unconfigured: 'absent' mounts nothing for 404 or 204 and keeps the fail-closed Retry panel by default; recordUrl gates recording by route because Clarity cannot rewrite the URL, referrer or title it records (chair evidence: Microsoft Learn client API table; clarity-js queue.ts, metadata.ts, scrub.ts). Options A (keep reloading), C (redact, impossible) and D (stop reloading on withdrawal) are rejected with reasons
- **R-1:** Second withdrawal (claude-opus OPUS-1, claude-sonnet F2): after a withdrawal whose reload the host held, a new grant left withdrawnMarked set, so its withdrawal wrote no marker and did not navigate. start() now re-arms withdrawnMarked when it records a grant (other stops stay done); a test pins grant, withdraw, grant, withdraw with a held navigate
- **R-2:** Dependence on clarity("stop") (claude-opus OPUS-2): stop is dispatched by name and not in Microsoft's documented API table, and it is not verified against live Clarity (#18). The README and ADR 0004 now state plainly that if it stopped working, forgotten, suspended, destroy() and route-gate stops would leave the runtime collecting under denied consent until unload, while a withdrawal still reloads with the deny marker, and that a host can restore 0.2.0's behaviour by passing a navigate that reloads for every reason. Keeping the default reload for forgotten and suspended until #18 verifies stop is recorded in ADR 0004 as the considered alternative and rejected, because #19 and host integration need stops the host can defer
- **R-3:** Restart window (claude-sonnet F1, claude-opus OPUS-3; fix-review pass 9): clarity-js's own restart (core/history.ts) could collect for up to about 300 ms, and for seconds under longer project delays, more than the README admitted. The stop is now repeated every 50 ms to 600 ms, then every 250 ms to 10 s, and on every later page move; the README and ADR bound a scheduled restart to about 50 ms under the default delay and about 250 ms for delays up to 10 s, and say that a longer delay collects until the next page move, and after destroy() until unload. Tests sample the vendor-restart pattern at 250 ms and 2 s. Round 1: claude-opus asked to revise R-3 and M-1, computing the last repeat as 750 + 37*250 = 9750 ms. Not reproduced: the second series is 750 + 250*i for i = 0..37, so 37 steps after 750 ms its last repeat is 750 + 37*250 = 10 000 ms (the code is unchanged). Three tests now place a vendor restart at 9.8, 9.9 and 9.99 s and assert a run of at most 250 ms; a series that ends at 9750 ms fails all three
- **R-4:** Remount in the same document (claude-opus OPUS-4, claude-sonnet F7, deepseek VJC-20-001): "never started again in a document" held per provider, so a later mountConsent could restart Clarity, and the old provider's repeats could hit the new session. The stop latch now lives on the window (Symbol.for('@verjson/consent:clarity-stopped')), so no later mount in the document starts Clarity; the README says so and that the listener ordering holds only when this adapter loads Clarity first. Tests reset the latch only where they simulate a reload (a new document)
- **R-5:** Navigation API and saved history references (claude-opus OPUS-5, claude-sonnet F4): moves that bypass pushState/replaceState/popstate are now caught after the URL commits through the Navigation API's currententrychange where the browser has it; the README lists that such moves (and saved pushState references) are seen only after the address changes, and not at all until the next move where the API is absent
- **R-6:** Absent mode can hide a misrouted endpoint (claude-opus OPUS-6, claude-sonnet F6): the README now says absent mode is final for the page and that a misrouted 404 gives visitors no consent controls there, and recommends 204 as the deliberate signal and monitoring of configured. A console diagnostic is not added, to keep the package silent in production; a denied marker is kept in absent mode so a later configured load honours it
- **R-7:** Repeat after a late script load (claude-sonnet F3): the load handler now runs the full repeat schedule, not one stop
- **R-8:** Throwing host navigate aborted destroy() (claude-sonnet F5): a navigate error is now rethrown asynchronously with queueMicrotask after Clarity has stopped, so destroy() removes the panel and the history guard; the README says so
- **R-9:** Cookies on stops of a deferred grant (deepseek VJC-20-002; fix-review pass 9): a withdrawal, forgotten or suspended stop of a grant deferred on a refused URL left _clck/_clsk from an earlier page. Every such stop now clears them
- **R-10:** Deferred grant started after a stop (deepseek VJC-20-003): a forgotten or suspended stop of a grant deferred on a refused URL did not latch, so a later move to an allowed URL could start Clarity in that document. It now latches; repeated suspended stops of a grant that still stands navigate only once (fix-review pass 9)
- **R-11:** Review before push: eight independent claude-opus-5-5 code-review passes ran before the first push and two on the discovery-fix delta; every defect they found is fixed and the last pass of each series reported NO DEFECTS. Every key guarantee was mutation-checked (each mutation fails at least one test); one equivalent mutation (moving granted = true after the stoppedHere check) is recorded. Not verified: a live Clarity session and real-browser ordering of the vendor's history wrapper (jsdom only)

## Ballots

- **arb-consent19-r1, round 1** (at `94157d2`, revision 1, slate `f1d11ef6…`):
  - claude-sonnet ACCEPT ×13; deepseek ACCEPT ×13.
  - claude-opus REVISE on M-1 and R-3: it said the repeat schedule's second series ended at 9750 ms. The chair did not reproduce this, because the series ends at 10 000 ms. New tests pin it, and the run was chained.
  - Recorded response SHA-256: claude-opus `360e1cd4…`, claude-sonnet `d8fbfd9f…`, deepseek `fec33619…`.
- **This run, round 1** (revision 1, slate `6359169bf99874ed8bc1c1b633fe263746d47d4a35082cfb7e8d34ed933fa24a`): claude-opus ACCEPT ×13, claude-sonnet ACCEPT ×13, deepseek ACCEPT ×13.
  - Recorded response SHA-256: claude-opus `0bda4daa5345363d47bfbe17a3151ad90983eee671256891ab73ba2c26aa3913`, claude-sonnet `663c702d5a232379eabb3c8f875dcb73989ed8208d9296fb70caa47e735368ee`, deepseek `88b4820c2f6897727048c31ff4954f50092a7a940d8b3e966e1ac030eef80c2f`.
- **Retained dissent:** none. The r1 dissent was refuted with evidence that its own member then accepted.

## Process accounting

The decision's log covers the run:
- 9 substantive calls by counted members, 0 of them failed;
- 1,634,762 input and 122,602 output tokens, as reported by the providers;
- 1,242 s of accounted call time;
- 18 actionable findings;
- one `extend` entry (for r2), quoting the owner's standing authority verbatim.

The log does not include the ten independent code-reviewer passes or the provider probes. Cost was not computed, because no pricing was supplied.

## Communication-contract assessment

This board indicates no schema change.
- All three seats received the same material: the Claude seats as a read-only snapshot at discovery and inline at the ballots, DeepSeek inline throughout.
- The round-1 dissent was a mistake in counting the schedule's last repeat. Inline evidence of the exact array expression, plus a trace, settled it in one chained round. This supports giving members executable or traced evidence rather than prose alone.

## Files (`/home/aiciv/arb-runs/cto-editor/b19/`, private)

- Providers: `providers-*.json`
- Run inputs and accounting: `grounding.md`, `context.json`, `accounting.jsonl`, `accounting-summary.json`
- Discovery and reviewer passes: discovery envelopes and the code-reviewer reports (`cr*-report.md`)
- Ledgers and packets: `draft*.json`, `ledger.json`, `packet.json`
- Checks and prompts: `checks*.json`, `prepare*.json`, prompts, ballots
- Results: `submit-r1.json`, `validate.json`, `RUN.sqlite`, `citation-digest.txt`
- This record.
