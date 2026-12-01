# Architecture Review Board record for PR verJSON/verjson-cli#440

**Run** `arb-verjson-cli-pr440-977169c8eb-20261201-02`
**Exact head** `977169c8eb6e61b0be13f31504afb9c33a6a550e`
**Standards and merge baseline** `ae3ec2a0aa9c92df85caec4c8dac7c5d64503b80`
**Disposition** Ratified for merge at exactly this head; CAKEY, HOLDREC and DOCS resolved.
**Ledger slate SHA-256** `d499d233f0e2f2c70b5b3b58b49ae76dc0a0b4415103f54f9d607dff2aa120a7`
**Canonical archive slate SHA-256** `789fe6515b2bf4cc7f286219a93de6605da96c7d24abe4f4b40078902e87431c`
**Verified citation packet SHA-256** `5862d31166a9f027e272887e693804a4622cebcb927982a57f65664d2fe6c4a2`

## Published chair decision record

The chair published this record unedited on [verjson-cli#440](https://github.com/verJSON/verjson-cli/pull/440#issuecomment-7297263595). It is reproduced below without its title line.

Run `arb-verjson-cli-pr440-977169c8eb-20261201-02`, board round 2 of 3: a new engine run (engine round 1, `max_rounds` 2 = the remaining budget) after run `arb-verjson-cli-pr440-aadc625767-20261201-01` consumed round 1 ([record](https://github.com/verJSON/verjson-cli/pull/440#issuecomment-7296735242)). **Status: APPROVED. Merge decision: #440 is ratified for merge at exactly `977169c8eb6e61b0be13f31504afb9c33a6a550e`**, subject to the gates below. It is one commit on `aadc625`; base and merge base are `main` `ae3ec2a0a`.

**Single-model caveat.** The counted board is a **single verified model**: `claude` (claude-opus-5-5, verified by `discover_providers.py probe` and the ballot envelope). codex, cursor-agent and agy are advisory and their served model is unverified. The chair is the same model family and does not vote. Under the owner's delegation (verjson-docs#52 comment 7289951251), this validated consensus counts as the owner's ratification. It does not satisfy the platform review guard, the required checks or `assert-mergeable-head.sh`.

ADR-style fence SHA-256 `789fe6515b2bf4cc7f286219a93de6605da96c7d24abe4f4b40078902e87431c`. Validator slate SHA-256 `d499d233f0e2f2c70b5b3b58b49ae76dc0a0b4415103f54f9d607dff2aa120a7` (ledger schema version 3, revision 2). Citation packet SHA-256 `5862d311…` (`check_review_packet.py`: ok, 35 snippets). Validator: `validate_ledger.py ledger-final.json --state RUN.sqlite` prints "ARB ledger valid" and exits 0. The JSON report says `APPROVED`, `scope: full_slate`, `run_state_verified: true`, `board_consensus: true`.

```canonical-slate-json
{"adjudications":[{"adjudicated_by":"claude","finding":"codex round-2 REVISE on ROLLBACK","outcome":"upheld as wording the record carries; candidate decision unchanged, no slate revision","reason":"codex's REVISE is upheld as wording the record can carry; it does not change what the candidate decides. The text 'apart from HOLDREC' dates from round 1. At 977169c the HOLDREC candidate separately confirms the same-inode recovery case is resolved, so checklist items 5 and 6 hold in full, including hold-record recovery. Nothing stays excepted or unresolved, and the kind (b) items and their C4 owner are unchanged. On substance: line 1304 routes escalate to hold, line 1307 leaves ingress open by design, line 1444 handles a file that was never replaced, and line 1473 removes the previous files only after a confirmed unseal.","round":2},{"adjudicated_by":"claude","finding":"codex round-2 REVISE on DOCS","outcome":"upheld as wording the record carries; candidate decision unchanged, no slate revision","reason":"codex's REVISE is upheld as wording the record can carry; it does not change what the candidate decides. The chair has now read NEXT/2026-11-30-issue-20261130T193034Z-rotate-seal.md lines 11-13, which state that --ca-fingerprint takes a copy of ca.crt that must be exactly one certificate, and that a file also carrying a key is refused before it is made readable. That closes the evidence gap codex raised. On substance, these ADR 0046 lines match the packet: 4 (Status Accepted, board run 45), 55 (leftovers beside a file it is about to replace), 93 (fingerprint printed only when the CA was rotated), 109 (outage) and 111 (held locks with ingress open). render.ts:941 scopes the README sentence to the files being replaced and states the one-certificate rule. Relabelling comment 7290858681 from 3348ec8 to 977169c is correctly kind (b), because its cited line numbers match 977169c. The ADR 0043 header stays optional.","round":2}],"advisory_dissent":[{"candidates":["ROLLBACK","DOCS"],"member_id":"codex","raw_response_sha256":"cbeadce0c40387de161a8062db6144cb0a6965ad0ed8ecc344776c16d14a973f","round":2}],"board_kind":"delivery","citation_packet_sha256":"5862d31166a9f027e272887e693804a4622cebcb927982a57f65664d2fe6c4a2","decision_rule":"Engine: unanimous over the single verified member claude (claude-opus-5-5), quorum 1. Owner charter (runs 18-44) also applied by the chair: each candidate needs claude ACCEPT and at least 2 of 3 advisory (unverified) ACCEPTs; advisory dissent ruled on by claude in its ballot.","defect_injection_final_head":{"P1 is_canonical_pem line removed":"CAUGHT","P2 chmod 0644 before is_canonical_pem":"CAUGHT","P3 restore_commands mv-only":"CAUGHT"},"delta":{"commits":1,"files":["NEXT/2026-11-30-issue-20261130T193034Z-rotate-seal.md","docs/decisions/0046-scripted-seal-rotation-on-the-secrets-host/README.md","src/secrets/change-scripts.ts","src/secrets/render.ts","tests/secrets-render.test.ts","tests/secrets-rotate-seal.test.ts"],"from":"aadc62576706aafab7cde0a66aa89cea930554ef","to":"977169c8eb6e61b0be13f31504afb9c33a6a550e"},"kind_a_blocking":[],"kind_a_disputed":[],"ledger_status":"APPROVED","max_rounds":3,"member_identity":{"agy":"unverified: no served-model metadata","claude":"verified: discover_providers probe 2026-12-01T00:14:39Z served_model claude-opus-5-5; ballot envelope modelUsage claude-opus-5-5","codex":"unverified: requested gpt-6.2-sol, no served-model metadata","cursor-agent":"unverified: no served-model metadata"},"merge_conditions":"Ratified for merge at exactly 977169c8eb6e61b0be13f31504afb9c33a6a550e only after: the PR is marked ready and every required check, the heavy tier included, is green on that exact head with the locale tests executed (skip count recorded); scripts/assert-mergeable-head.sh exits 0 for it; gh pr merge passes --match-head-commit 977169c8eb6e61b0be13f31504afb9c33a6a550e through ordinary protection, never --admin, with the platform review guard satisfied; run-45 kind (b) items and integration constraints recorded on #431. Any further commit voids this ratification.","merge_decision":"APPROVED_AT_EXACT_HEAD","next_action":"MERGE_GATES","prior_run":{"merge_decision":"NOT_AT_PINNED_HEAD","record":"https://github.com/verJSON/verjson-cli/pull/440#issuecomment-7296735242","rounds_consumed":1,"run_id":"arb-verjson-cli-pr440-aadc625767-20261201-01","slate_sha256":"e6d359d619baeee0430d73ec45f37462be4765d1b0857efe99b112c5e9853a30","status":"APPROVED"},"raw_response_sha256":{"agy":"53156723c7c52e6b550911209a60040e67b6262ddca0900406273e49ffe2789c","claude":"68f4b8b6b402af456fc46e58f42b1b01170d9d28fe39475043b5d0e39ed4c7ab","codex":"cbeadce0c40387de161a8062db6144cb0a6965ad0ed8ecc344776c16d14a973f","cursor-agent":"fc86b3197861cf053e48a1e8a5c987ecf11ae980eac3a5bc2fd7c67903537799"},"retained_dissent":[],"round_heads":{"r1":"aadc62576706aafab7cde0a66aa89cea930554ef","r2":"977169c8eb6e61b0be13f31504afb9c33a6a550e"},"round_slate_sha256":{"r1":"e6d359d619baeee0430d73ec45f37462be4765d1b0857efe99b112c5e9853a30","r2":"d499d233f0e2f2c70b5b3b58b49ae76dc0a0b4415103f54f9d607dff2aa120a7"},"rounds_used":2,"run_id":"arb-verjson-cli-pr440-977169c8eb-20261201-02","schema_version":3,"source_pins":[{"id":"pr440-head","ref":"feat/431-c3-rotate-seal","repo":"verJSON/verjson-cli","role":"primary","sha":"977169c8eb6e61b0be13f31504afb9c33a6a550e"},{"id":"main-baseline","ref":"main","repo":"verJSON/verjson-cli","role":"baseline","sha":"ae3ec2a0aa9c92df85caec4c8dac7c5d64503b80"}],"status":"APPROVED","subjects":[{"base_sha":"ae3ec2a0aa9c92df85caec4c8dac7c5d64503b80","head_sha":"977169c8eb6e61b0be13f31504afb9c33a6a550e","issue":431,"merge_base_sha":"ae3ec2a0aa9c92df85caec4c8dac7c5d64503b80","merge_decision":"APPROVED_AT_EXACT_HEAD","pr":440,"repo":"verJSON/verjson-cli"}],"supermajority_met":true,"tally_final_round":{"ACTIVATE":{"advisory":{"agy":"ACCEPT","codex":"ACCEPT","cursor-agent":"ACCEPT"},"advisory_accepts":3,"claude":"ACCEPT","supermajority_met":true},"CAKEY":{"advisory":{"agy":"ACCEPT","codex":"ACCEPT","cursor-agent":"ACCEPT"},"advisory_accepts":3,"claude":"ACCEPT","supermajority_met":true},"DELTA":{"advisory":{"agy":"ACCEPT","codex":"ACCEPT","cursor-agent":"ACCEPT"},"advisory_accepts":3,"claude":"ACCEPT","supermajority_met":true},"DOCS":{"advisory":{"agy":"ACCEPT","codex":"REVISE","cursor-agent":"ACCEPT"},"advisory_accepts":2,"claude":"ACCEPT","supermajority_met":true},"HOLDREC":{"advisory":{"agy":"ACCEPT","codex":"ACCEPT","cursor-agent":"ACCEPT"},"advisory_accepts":3,"claude":"ACCEPT","supermajority_met":true},"LOCALE":{"advisory":{"agy":"ACCEPT","codex":"ACCEPT","cursor-agent":"ACCEPT"},"advisory_accepts":3,"claude":"ACCEPT","supermajority_met":true},"M1":{"advisory":{"agy":"ACCEPT","codex":"ACCEPT","cursor-agent":"ACCEPT"},"advisory_accepts":3,"claude":"ACCEPT","supermajority_met":true},"RISKS":{"advisory":{"agy":"ACCEPT","codex":"ACCEPT","cursor-agent":"ACCEPT"},"advisory_accepts":3,"claude":"ACCEPT","supermajority_met":true},"ROLLBACK":{"advisory":{"agy":"ACCEPT","codex":"REVISE","cursor-agent":"ACCEPT"},"advisory_accepts":2,"claude":"ACCEPT","supermajority_met":true},"TOKEN":{"advisory":{"agy":"ACCEPT","codex":"ACCEPT","cursor-agent":"ACCEPT"},"advisory_accepts":3,"claude":"ACCEPT","supermajority_met":true},"TRIAGE":{"advisory":{"agy":"ACCEPT","codex":"ACCEPT","cursor-agent":"ACCEPT"},"advisory_accepts":3,"claude":"ACCEPT","supermajority_met":true}},"validator_slate_sha256":"d499d233f0e2f2c70b5b3b58b49ae76dc0a0b4415103f54f9d607dff2aa120a7"}
```

## Does the slate cover these exact changes? Yes.
Candidate **DELTA** binds the slate to `aadc625..977169c`: one commit and six files (the NEXT rotate-seal fragment, ADR 0046, `src/secrets/change-scripts.ts` +7 −1, `src/secrets/render.ts`, `tests/secrets-render.test.ts` with one line, and `tests/secrets-rotate-seal.test.ts` with two new tests). Nothing else changed. All 4 members ACCEPTed DELTA. Each fix was checked at the pinned head:
- **CAKEY**: `src/secrets/change-scripts.ts:1355` runs `is_canonical_pem "$candidate" x509` before `chmod 0644` at `:1356`. Planted P1 (check removed) and P2 (`chmod` moved before the check) each fail exactly the new CA test (cert+key, key+cert, and a key after a second certificate) for its asserted reason.
- **HOLDREC**: `src/secrets/change-scripts.ts:1432-1433` records a guarded `rm -f` when the kept name `-ef` the installed file, and `mv -T -f` otherwise, mirroring `restore_previous` at `:1444`. Planted P3 (the old mv-only line) fails exactly the new hold test with GNU mv "are the same file", exit 1.
- **DOCS**: ADR 0046 `:4` is Accepted. `:55`, `:63`, `:88`, `:93` and `:109-111` match the code, as do `src/secrets/render.ts:941` and `NEXT/2026-11-30-issue-20261130T193034Z-rotate-seal.md:11-13`.
- Chair at `977169c` (git archive, read-only, exit codes unfiltered): the five secrets test files pass 765/765 with 0 skipped (en_US.UTF-8 installed). Typecheck and lint exit 0. Hosted CI shows 8 light checks green; the heavy tier is skipped because the PR is still a draft.

## Merge conditions (M1)
Ratified for merge at exactly 977169c8eb6e61b0be13f31504afb9c33a6a550e only after: the PR is marked ready and every required check, the heavy tier included, is green on that exact head with the locale tests executed (skip count recorded); scripts/assert-mergeable-head.sh exits 0 for it; gh pr merge passes --match-head-commit 977169c8eb6e61b0be13f31504afb9c33a6a550e through ordinary protection, never --admin, with the platform review guard satisfied; run-45 kind (b) items and integration constraints recorded on #431. Any further commit voids this ratification.

## Kind (b), non-blocking
- Checklist comment 7290858681 labels its paths with `3348ec8`, an earlier unpushed version of the fix commit (parent `aadc625`). It differs from `977169c` only in the rm guard and one README sentence, so its line numbers are right; relabel it `977169c`. The ADR 0043 `Amended by` header is still optional.
- Every run-45 round-1 kind (b) item and integration constraint stands, recorded on #431 (owner C4 or the restore rehearsal).

## Adjudications and dissent
- **codex (advisory) round-2 REVISE on ROLLBACK**: claude upheld it as wording the record carries; the candidate's decision is unchanged and no slate revision was needed. codex: The acceptance text still excepts HOLDREC even though the same-inode recovery case is resolved at this head. Correction: Checklist items 5 and 6 hold at 977169c, including the hold-record recovery covered by HOLDREC. Retain the listed kind (b) items and their C4 ownership.
- **codex (advisory) round-2 REVISE on DOCS**: claude upheld it as wording the record carries; the candidate's decision is unchanged and no slate revision was needed. codex: The pinned ADR and rendered README resolve the round-1 wording finding. The packet identifies the changed NEXT fragment but supplies no lines to verify its one-certificate wording. Correction: Keep the round-1 finding resolved and cite the exact pinned NEXT fragment line for the one-certificate claim. Keep the stale checklist SHA relabeling as kind (b) and the ADR 0043 header optional.
- The chair drafted a revision 3 with this wording. It was not circulated, because the counted member ruled in its ballot that no slate change was needed. The corrected wording is recorded here: ROLLBACK, checklist items 5 and 6 hold in full at 977169c, hold-record recovery included; DOCS, evidence includes `NEXT/2026-11-30-issue-20261130T193034Z-rotate-seal.md:12`.
- **Retained dissent: none.** The owner-charter supermajority is met on every candidate (ROLLBACK and DOCS 2/3 advisory ACCEPT, all others 3/3).

## Votes (board round 2, head `977169c`, revision 2)
| Candidate | claude (counted) | codex | cursor-agent | agy |
|---|---|---|---|---|
| TOKEN | ACCEPT | ACCEPT | ACCEPT | ACCEPT |
| CAKEY | ACCEPT | ACCEPT | ACCEPT | ACCEPT |
| HOLDREC | ACCEPT | ACCEPT | ACCEPT | ACCEPT |
| ACTIVATE | ACCEPT | ACCEPT | ACCEPT | ACCEPT |
| ROLLBACK | ACCEPT | REVISE | ACCEPT | ACCEPT |
| LOCALE | ACCEPT | ACCEPT | ACCEPT | ACCEPT |
| DOCS | ACCEPT | REVISE | ACCEPT | ACCEPT |
| RISKS | ACCEPT | ACCEPT | ACCEPT | ACCEPT |
| TRIAGE | ACCEPT | ACCEPT | ACCEPT | ACCEPT |
| M1 | ACCEPT | ACCEPT | ACCEPT | ACCEPT |
| DELTA | ACCEPT | ACCEPT | ACCEPT | ACCEPT |

Raw response SHA-256: claude `68f4b8b6b402…`, codex `cbeadce0c403…`, cursor-agent `fc86b3197861…`, agy `53156723c7c5…`. Every member got the same ballot prompt with the inline citation packet and the chair's FACTS. claude's prompt also carried the advisory ballots so it could rule on them. Raw transcripts are kept private.

## Standards grounding
- status: grounded
- reason: null
- config_origin: installed
- config_provenance: installer-default
- source: verJSON/verjson-docs:governance/architecture-review-context.json@main
- config_sha: bb94a8c83eb48c4e84b46d4910a6394f598f2337
- manifest_sha256: fd944ceaeadc121db2ae0bfdfbdbe628a7a1431ef4844093d45c4a6824d50e32 (resolver-manifest-v1)
- binding_sha256: 3abd3bb4dcb5295a05ca439f40dcec0b4c21254bba0d7f94cee50d697d3237e9 (resolver-binding-v1)
- canonical_complete: true
- sources:
  - engineering-standards VerJSON/verjson-agents@7dc3fe98295b051896eef56ca5182410cd60ce14:CANON.md [git_commit, available]
  - code-style VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:agents/code-style.md [git_commit, available]
  - ci-tiers VerJSON/.github@d0f0a0c19c14e82c7f0cdf9c797517272fa1ba70:docs/ci-workflow-tiers.md [git_commit, available]
  - node-workflows VerJSON/.github@d0f0a0c19c14e82c7f0cdf9c797517272fa1ba70:docs/node-workflows.md [git_commit, available]
  - protected-reviews VerJSON/.github@d0f0a0c19c14e82c7f0cdf9c797517272fa1ba70:docs/ruleset-conformance.md [git_commit, available]
  - merge-admission-decision VerJSON/.github@d0f0a0c19c14e82c7f0cdf9c797517272fa1ba70:docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt/README.md [git_commit, available]
  - merge-admission-runbook VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:agents/merge-admission.md [git_commit, available]
  - delivery-workflow VerJSON/verjson-agents@7dc3fe98295b051896eef56ca5182410cd60ce14:rules/workflow.md [git_commit, available]
  - infrastructure-overview VerJSON/.github@d0f0a0c19c14e82c7f0cdf9c797517272fa1ba70:docs/infrastructure/README.md [git_commit, available]
  - runner-routing VerJSON/.github@d0f0a0c19c14e82c7f0cdf9c797517272fa1ba70:docs/runner-routing.md [git_commit, available]
  - runner-lanes-decision VerJSON/.github@d0f0a0c19c14e82c7f0cdf9c797517272fa1ba70:docs/decisions/0040-runner-lanes-and-admission-axes/README.md [git_commit, available]
  - platform-composition VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:architecture/platform-composition.md [git_commit, available]
  - capability-catalog VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:catalog/packages.md [git_commit, available]
  - security-practices VerJSON/verjson-agents@7dc3fe98295b051896eef56ca5182410cd60ce14:rules/security.md [git_commit, available]
  - security-policy VerJSON/.github@d0f0a0c19c14e82c7f0cdf9c797517272fa1ba70:SECURITY.md [git_commit, available]
  - dependency-principles VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:architecture/dependency-principles.md [git_commit, available]
  - ownership-boundaries VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:architecture/ownership-boundaries.md [git_commit, available]
  - decision-placement VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:governance/decision-placement.md [git_commit, available]
  - agent-message-contracts-decision VerJSON/verjson-agents@7dc3fe98295b051896eef56ca5182410cd60ce14:docs/decisions/0036-versioned-schema-contracts-for-agent-messages/README.md [git_commit, available]
  - agent-message-contracts-adoption VerJSON/verjson-agents@7dc3fe98295b051896eef56ca5182410cd60ce14:contracts/agent-messages/adoption.json [git_commit, available]
  - agile-ai-manifesto VerJSON/agile-ai-manifesto@15d91cb19be0b3889165b7a7ca7bb905afbcd831:public/index.html [git_commit, available]
  - tda-review-guide VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:governance/technical-design-authority.md [git_commit, available]
- gaps: none

Posted by the board chair (run 45, delta). This comment is the board's only write.
