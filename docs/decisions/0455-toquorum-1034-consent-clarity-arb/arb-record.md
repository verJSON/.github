# ARB chair record — arb-tq-consent-r3: toquorum consent and Microsoft Clarity (toquorum#1034)

- **Run ID:** `arb-tq-consent-r3`, chained from `arb-tq-consent-r2` and `arb-tq-consent-r1`.
- **Date:** 2026-12-15 (UTC)
- **Subject head:** toquorum#1034 at `87f65d16fc19900a70ae47d3d13e1ef0fc58c329` (base main `37cbf1675c9ce3e3bf82593b82ccc0e80c800750`). Discovery ran at `faccc1bace2b28785439e804720af508c8daf25e`, before a rebase onto #1015.
- **Verdict: APPROVED.** toquorum#1034 may merge at exact head `87f65d16fc19900a70ae47d3d13e1ef0fc58c329`. All three verified members unanimously accepted every candidate on the slate.
- **Ledger slate digest:** `8a1a15bb3b905b806efcf4baf3743ffae23700b03cd5ecfe2c2ddf84e58da3a4` (ledger v3, revision 1, round 1 of 1 in this run).
- **Validator:** `validate_ledger.py ledger.json --state RUN.sqlite` exits 0 with these results:
  - `APPROVED`, scope `full_slate`, `next_action: NONE`;
  - `run_state_verified: true`, `board_consensus: true`;
  - `delivery_conditions_clear: true`;
  - `errors: []`.

## ADR 0271 receipt citation

The consumer's input is the first `canonical-slate-json` fence below. Its body is one JSON line, and its SHA-256 is the **citation slate digest**.

```canonical-slate-json
{"heads":{"verJSON/toquorum#1034":"87f65d16fc19900a70ae47d3d13e1ef0fc58c329"},"items":["M-1","C-1","R-1","R-2","R-3","R-4","R-5","R-6","R-7","R-8","R-9","R-10","R-11","R-12","R-13","R-14"],"ledger_slate_sha256":"8a1a15bb3b905b806efcf4baf3743ffae23700b03cd5ecfe2c2ddf84e58da3a4","run_id":"arb-tq-consent-r3","status":"APPROVED"}
```

- **Citation run id:** `arb-tq-consent-r3`
- **Citation slate digest (SHA-256 of the fence body):** `2d5d49096f5db61ed9d0e6a3fe7c26e011e1062eb80c4c4a63674c61590b9ddf`
- **Ledger slate digest:** `8a1a15bb3b905b806efcf4baf3743ffae23700b03cd5ecfe2c2ddf84e58da3a4`

## Charter and process

- **Question:** under verJSON/.github ADR 0271, may verJSON/toquorum#1034 merge at its exact head? It closes toquorum#1032 by adding @verjson/consent 0.2.0 with Microsoft Clarity.
- **Decision owner:** Pouya (pyousefi).
  - The owner's direction, verbatim (portal, 2026-12-14): "add verjson-consent to the repo (Microsoft Clarity) and use the following project IDs: Nonprod - zszpzx6f8c Prod - zszrfp46pd".
  - The standing authorities, verbatim:
    - (portal, 2026-12-11) "Take this as standing authority to proceed with your recommendations as long as all options are documented along with the reason for your recommendation. Your recommendation should not necessarily be the most expedient but in line with our company ethos, principles. and software and AI engineering best practices and architecture."
    - (portal, 2026-12-14) "standing authority for you to go on every blocker that needs my approval to proceed: go 1006".
- **Discovery** (`arb-tq-consent-r1`, at `faccc1b`):
  - claude-opus-5-5: CHANGES. D1 and D2 are defects; P1-P5 are proposals.
  - claude-sonnet-5-5: CHANGES. F1 and F2 are defects; F3-F7 are proposals.
  - deepseek-v4-pro: CHANGES. ARB-1 is a defect; ARB-2 and ARB-3 are proposals.
  - The two serious findings, which two members raised independently:
    - Capability tokens (`/sign/<token>`, invitations) and emails in URLs would reach Clarity.
    - A consent reload would lose unsaved text outside the repository Markdown editor. The package also reloads by itself for suspended and forgotten stops.
- **Chair fixes:**
  - No consent or Clarity on credential-bearing or personal-data addresses.
  - A navigation guard installed before the package loads stops Clarity before pushState, replaceState, a link click or Back/Forward reaches such an address. It is reference-counted.
  - `Referrer-Policy: strict-origin` on those pages (headers plus a meta tag).
  - A static test forbids in-app links to the capability routes from other pages.
  - The reload is held when other unsaved text is present.
  - Accept/Reject wording; caught package-load failures; pruning of expired stashes; a boot log of the resolved environment; Clarity mask value `True`; dialog accessibility; a naming note.
  - Package gaps reported upstream: verjson-consent#19.
  - The production release gate is recorded on #1031: the privacy notice, a #1033 decision, Strict masking on both Clarity projects, and a recorded nonprod check.
- **Review before push** (toquorum CLAUDE.md):
  - Seven claude-opus-5-5 code-review passes before discovery; the last reported no defects.
  - Five passes on the fix delta. They found:
    - an SPA navigation leak and query-only navigation;
    - an overpromising dialog;
    - a cancelled in-flight mount;
    - referrer leaks by path, query and casing;
    - overlapping guards;
    - `no-referrer` turning form posts' Origin to null;
    - Continue not stashing again.
  - Each was fixed with tests. One residual is accepted (R-12): the client meta tag applies only after hydration, for query-key casings outside the header list.
- **Rebase:** onto main `37cbf16` (#1015). #1015 took D-197, so the script allocated D-198. TEST_RESULTS was regenerated.
- **arb-tq-consent-r1, round 1** at `ca30617`:
  - All three members accepted C-1 and R-1..R-13, and claude-sonnet accepted M-1.
  - claude-opus asked to REVISE M-1: a stale D-197 comment in next.config.ts and a test still titled for no-referrer.
  - deepseek-v4-pro asked to REVISE M-1: its title claimed no new defect despite the R-12 residual.
  - Fixed at `87f65d1`. The head changed, so the run was chained.
- **arb-tq-consent-r2** at `87f65d1`:
  - All three accepted C-1 and R-1..R-13.
  - All three asked to REVISE M-1 and R-14, because the chair's ledger had not applied the M-1 title change.
  - At the round limit this was escalated to the decision owner and chained under the standing authority.
- **arb-tq-consent-r3** at `87f65d1`, with M-1's title corrected: unanimous ACCEPT on all 15 candidates.
  - DeepSeek's first r3 call failed before reaching the model: the API key could not be fetched. It is recorded as a failed call and the call was repeated.
- **Chair checks at the head** (Node 26.15.0), with no blocking result from `prepare_review.py`:
  - `tsc` and lint;
  - every `scripts/*.test.mjs`, the changelog contract test and the render checks;
  - the consent, repository and security-overrides suites;
  - `npm audit --omit=dev`: 5 moderate, 0 high, 0 critical;
  - the NEXT base-to-head check;
  - `test:results:check` (2721 tests) and `next build`.
- **Not verified:**
  - a real browser against a running app;
  - Clarity's live behaviour;
  - any deployment.
- **Delivery boundary:** merging deploys nothing. Production use of Clarity is gated on #1031, #1033, Strict masking and the recorded nonprod check.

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
| claude-opus | `claude` | claude-opus-5-5 (probe 2026-12-15T02:20:14.043254+00:00; every call's `modelUsage`) | yes |
| claude-sonnet | `claude` | claude-sonnet-5-5 (probe 2026-12-15T02:20:18.196082+00:00; every call's `modelUsage`) | yes |
| deepseek | `deepseek_member.py` (verjson-agents ADR 0047) | deepseek-v4-pro (probe 2026-12-15T02:20:20.658659+00:00; every call's API response `model` and `system_fingerprint`, kept as JSON output) | yes |

The counted members come from two providers: Anthropic (two Claude models) and DeepSeek.

## Slate

- **M-1:** Merge verdict: verJSON/toquorum#1034 MAY merge at exact head 87f65d16fc19900a70ae47d3d13e1ef0fc58c329. Every discovery finding (claude-opus D1, D2, P1-P5; claude-sonnet F1-F7; deepseek-v4-pro ARB-1-ARB-3), recorded at faccc1b, is resolved or dispositioned as C-1 and R-1..R-14 state, and the change from faccc1b to 87f65d1 (rebased onto #1015) introduces no new unresolved defect apart from the accepted R-12 residual (the client referrer meta tag applies only after hydration, for query-key casings outside the header list)
- **C-1:** Direction (all three confirmed): @verjson/consent 0.2.0 (newest release; no peerDependencies, so the GitHub Packages peerDependenciesMeta bug does not apply; npm audit --omit=dev unchanged at 5 moderate) mounted from the root layout following extreme-operations-dot-ai's ConsentMount and route and unrwly's navigate override; the Clarity project is chosen per request from the exact https APP_URL host (toquorum.com and www to zszrfp46pd, nonprod.toquorum.com to zszpzx6f8c) so one image serves both; anything else answers 404 and mounts nothing, a schema failure answers 503; responses are no-store; the CSP is frame-ancestors only, so no allowlist entry is needed
- **R-1:** Credentials and personal data in URLs (claude-opus D1, claude-sonnet F2; confirmed: Clarity records page URLs and DOM masking does not cover them, and a /sign token alone can sign): consent and Clarity never run on /sign, /invite, /org-invite, /login, /signup or /verify, or on any address with a token, email, code or callback query (consentAllowedAt, case-insensitive keys); a guard installed before the package loads stops Clarity before pushState, replaceState, a link click or Back/Forward reaches such an address, and is reference-counted across overlapping mounts; moving onto one by path or query stops Clarity and tears the integration down, including a mount still in flight; those pages and query-excluded pages send Referrer-Policy strict-origin (headers after the catch-all for the routes and usual casings, a client meta tag for any casing; strict-origin, not no-referrer, keeps form posts' Origin header); a test forbids in-app links to the capability routes from other pages; D-198, F-142 and NEXT say so, and #1031 records it
- **R-2:** Unsaved text beyond the repository Markdown editor (claude-opus D2, claude-sonnet F1; the package also reloads for suspended and forgotten stops): repository Markdown drafts are stashed and restored; any other page with a non-empty editable textarea or contenteditable region outside a draft-guarded view holds the consent reload behind a dialog (Keep editing, which keeps the page usable and retires a now-stale stash; or Continue, which stashes again first); single-line inputs are not covered, which D-198 states; the 'never loses a draft' claim is narrowed in D-198, F-142, NEXT and the PR
- **R-3:** Wording (deepseek-v4-pro ARB-1; confirmed: schemaVersion 1 renders Accept analytics and Reject analytics, no Choose): NEXT and CHANGELOG now say Accept and Reject are equally available
- **R-4:** Package gaps reported upstream rather than patched (claude-opus P1, claude-sonnet F4): verjson-consent#19 lists the adapter's missing clarity('stop'), stops without a reason passed to navigate, no unconfigured mode (hence toquorum's probe), destroy() reloading once Clarity started, and no URL or title redaction; toquorum's stopClarity and probe are host-side belt and braces, recorded as such in D-198
- **R-5:** Masking and live verification (claude-opus P2, claude-sonnet F3): mask attributes use Clarity's documented value True (body masked; landing main and LegalShell unmasked); the next production release carrying Clarity is gated on #1031 (privacy notice), a decision on #1033 (dashboard URLs), Strict masking on both Clarity projects (owner, Clarity dashboard) and a recorded nonprod check (masked replay, real-browser withdrawal with a dirty draft, nonprod APP_URL exactly https://nonprod.toquorum.com), as recorded on #1031 and in D-198
- **R-6:** Probe test (claude-opus P3): the existing 404 test also asserts data-consent is never set; a package load failure leaves the page usable with Clarity off (deepseek-v4-pro ARB-2: loadMountConsent and mountConsent are inside try/catch)
- **R-7:** Silent fail-closed (claude-opus P4): instrumentation logs the resolved consent environment at boot (or that none is configured for this APP_URL), imported lazily
- **R-8:** Naming (claude-opus P5): constants.ts says analytics consent is not the e-signature consent in src/server/domain/consent.ts
- **R-9:** Stash lifetime (claude-sonnet F5): ConsentMount prunes stashes past their 10-minute age on mount; stashes are keyed by account and file, removed on save, discard, explicit sign-out, a failed write (including the failed key) and 'Discard draft and continue'
- **R-10:** Held dialog (deepseek-v4-pro ARB-3, claude-sonnet F6): alertdialog, focused; when a draft could not be kept the page behind is inert (aria-modal) so the copied text cannot change; Escape is deliberately not handled (closing would leave the reload pending), commented; buttons use the design-system variants
- **R-11:** Scope note (claude-sonnet F7): the leave-page prompt for full-page leaves of a dirty editor is new and documented; the CI allowlist entry is now in alphabetical order
- **R-12:** Review before push (toquorum CLAUDE.md code-reviewer rule): seven claude-opus-5-5 passes before discovery (last NO DEFECTS) and five on the fix delta; the delta passes found an SPA navigation leak, query-only navigation, an overpromising dialog, a cancelled in-flight mount, referrer leaks by path, query and casing, overlapping guards, no-referrer turning form posts' Origin to null, and Continue not stashing again; each was fixed with tests; the last pass's remaining point (the meta tag applies only after hydration, for query casings outside the header list) is accepted as residual
- **R-13:** Rebase and delivery boundary: the branch was rebased onto main 37cbf16 (#1015, which took D-197), the decision reallocated by the script as D-198, TEST_RESULTS regenerated (2721 tests) and every check rerun; merging deploys nothing (release chain #1029), and production use of Clarity waits for the R-5 gate
- **R-14:** Round 1 corrections (claude-opus M-1 REVISE; deepseek-v4-pro M-1 REVISE): after the rebase the next.config.ts comment above the Referrer-Policy rules still cited D-197, #1015's decision, and now cites D-198; the routes test is retitled for strict-origin; M-1's title now names the R-12 residual instead of claiming no new defect; fixed at 87f65d1 with CI rerun

## Ballots

- **arb-tq-consent-r1, round 1** (at `ca30617`):
  - claude-opus: REVISE M-1 (a stale D-197 comment; a test still titled for no-referrer).
  - claude-sonnet: ACCEPT ×14.
  - deepseek: REVISE M-1 (the title claimed no new defect despite the R-12 residual).
  - Every other candidate was accepted by all three.
- **arb-tq-consent-r2, round 1** (at `87f65d1`): all three asked to REVISE M-1 and R-14, because the chair's ledger had not applied the M-1 title change. That run escalated at its round limit.
- **This run, round 1** (revision 1, slate `8a1a15bb3b905b806efcf4baf3743ffae23700b03cd5ecfe2c2ddf84e58da3a4`): claude-opus ACCEPT ×16, claude-sonnet ACCEPT ×16, deepseek ACCEPT ×16.
  - Recorded response SHA-256: claude-opus `7669bce594e315d5ee19fe582be5080e6aa9f53a60cee55906775e1f929442ea`, claude-sonnet `9eacb16a33e75407a56f566fd2ad114d023fe0e124ad9ae4e448fff735770e2c`, deepseek `f54653e1e4a8e002a390fea1050d5f79ee9fb39fccb65103759dcfe58a8d5c71`.
- **Retained dissent:** none. Each earlier dissent was settled by the correction it asked for.

## Process accounting

The decision's log covers the run:
- 13 substantive calls by counted members, 1 of them failed;
- 3,815,797 input and 146,212 output tokens, as reported by the providers;
- 1,764 s of accounted call time;
- 25 actionable findings;
- two `extend` entries (r2 and r3), each quoting the owner's standing authority verbatim;
- DeepSeek's first r3 call failed before reaching the model, because its API key could not be fetched, and was repeated.

The log does not include the twelve independent code-reviewer passes or the provider probes. Cost was not computed, because no pricing was supplied.

## Communication-contract assessment

This board indicates no schema change.
- The Claude seats read a read-only snapshot of the head together with the package source, its README and the reference consumers; DeepSeek received the same material inline.
- Two members independently found the credential-in-URL exposure that seven code-review passes had missed. This supports keeping discovery independent of earlier reviews.
- The r2 dissent came from a chair ledger-building error, a title edit that silently failed to apply, not from the members' material. Assert that every intended slate edit applied before computing the digest.

## Files (`/home/aiciv/arb-runs/cto-editor/tqconsent-board/`, private)

- Providers: `providers-*.json`
- Run inputs and accounting: `grounding.md`, `context.json`, `accounting.jsonl`, `accounting-summary.json`
- Discovery and reviewer passes: discovery envelopes and the code-reviewer reports (`cr*-report.md`)
- Ledgers and packets: `draft*.json`, `ledger.json`, `packet.json`
- Checks and prompts: `checks*.json`, `prepare*.json`, prompts, ballots
- Results: `submit-r1.json`, `validate.json`, `RUN.sqlite`, `citation-digest.txt`
- This record.
