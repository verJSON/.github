# Architecture Review Board record for PR #2326

**Run** `arb-dotgithub-2326-delivery-902505a3-20261130`
**Exact head** `902505a369fa0155dea8c25b9bd3d460abb6771d`
**Standards and merge baseline** `ce7cbf30c57e7734fb4df3aa410370ab8f917dd5`
**Disposition** Design approved; merge held until Q1-B, Q2-A, Q2-B and Q3-B land.
**Ledger slate SHA-256** `267c58a3782652192502a00bfd1fa0523eeb33a7ceaf831eee80b6fa81e146bc`
**Canonical archive slate SHA-256** `045d4df229f2f44439b0320c1e858a8590a5e7281e621fd7fa0b07f05db697f9`
**Verified citation packet SHA-256** `1f0826242c300922c3a4efe94db95e575c7681f10beb8acabc935e7e1c2986c1`

## Published chair decision record

The chair published this record unedited on [#2326](https://github.com/verJSON/.github/pull/2326#issuecomment-7295325574). It is reproduced below without its title line.
- **Date:** 2026-11-30 (UTC), 23:15 to 23:37. **Chair:** Claude Code (claude-opus-5-5), acting for the PM. **Route:** ARB, sensitive class (merge gates and required checks).
- **Subject:** draft PR #2326, pinned head `902505a369fa0155dea8c25b9bd3d460abb6771d` (`fix/2323-merge-admission-sweep-cost`), base `main@ce7cbf30c57e7734fb4df3aa410370ab8f917dd5`. Part of #2323.
- **Outcome:** `APPROVED`, full slate, revision 2, round 2 of 3. `validate_ledger.py --state RUN.sqlite` exited 0 with `board_consensus: true`, `run_state_verified: true`, 0 errors and `approval_includes_unverified_votes: []`.
- **Slate digest:** `267c58a3782652192502a00bfd1fa0523eeb33a7ceaf831eee80b6fa81e146bc` (ledger schema v3, rule `unanimous`, round policy `discover_verify_escalate`).
- **Verdict:** **Approve the design. Do not merge yet.** Four changes in this PR (Q1-B, Q2-A, Q2-B, Q3-B) must land first. Merge with skipping off by default, then turn it on in stages behind canaries (Q3-A).
- **Ratification:** the owner has delegated ratification to a validated ARB consensus ([verjson-docs#52 comment 7289951251](https://github.com/verJSON/verjson-docs/issues/52#issuecomment-7289951251)). This validated consensus therefore ratifies the ADR 0260 amendment of 2026-11-30, **as corrected by Q1-B, Q2-B and Q3-B**. It does not ratify the text at `902505a3` unchanged. **The counted board was a single verified model**, claude-opus-5-5, so this approval does not show that independent models agreed. The unverified advisory members' dissent below is the only cross-model signal.
- **Authority used:** this comment is the only GitHub write. Nothing was reviewed, approved, labeled, pushed or merged, and no receipt was posted. The board grants no merge authority.

## Standards grounding
- status: grounded
- reason: null
- config_origin: installed
- config_provenance: installer-default
- source: verJSON/verjson-docs:governance/architecture-review-context.json@main
- config_sha: bb94a8c83eb48c4e84b46d4910a6394f598f2337
- manifest_sha256: 9e2c31ed6b8ea92110d3f72170a111376119270d1da45bb57413379b9dff068a (resolver-manifest-v1)
- binding_sha256: 618b9ff751cdb81efe6e8b3e87298eed74506e26344c46222fdc8f4405898fb8 (resolver-binding-v1)
- canonical_complete: true
- sources:
  - engineering-standards VerJSON/verjson-agents@7dc3fe98295b051896eef56ca5182410cd60ce14:CANON.md [git_commit, available]
  - code-style VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:agents/code-style.md [git_commit, available]
  - ci-tiers VerJSON/.github@ce7cbf30c57e7734fb4df3aa410370ab8f917dd5:docs/ci-workflow-tiers.md [git_commit, available]
  - node-workflows VerJSON/.github@ce7cbf30c57e7734fb4df3aa410370ab8f917dd5:docs/node-workflows.md [git_commit, available]
  - protected-reviews VerJSON/.github@ce7cbf30c57e7734fb4df3aa410370ab8f917dd5:docs/ruleset-conformance.md [git_commit, available]
  - merge-admission-decision VerJSON/.github@ce7cbf30c57e7734fb4df3aa410370ab8f917dd5:docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt/README.md [git_commit, available]
  - merge-admission-runbook VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:agents/merge-admission.md [git_commit, available]
  - delivery-workflow VerJSON/verjson-agents@7dc3fe98295b051896eef56ca5182410cd60ce14:rules/workflow.md [git_commit, available]
  - infrastructure-overview VerJSON/.github@ce7cbf30c57e7734fb4df3aa410370ab8f917dd5:docs/infrastructure/README.md [git_commit, available]
  - runner-routing VerJSON/.github@ce7cbf30c57e7734fb4df3aa410370ab8f917dd5:docs/runner-routing.md [git_commit, available]
  - runner-lanes-decision VerJSON/.github@ce7cbf30c57e7734fb4df3aa410370ab8f917dd5:docs/decisions/0040-runner-lanes-and-admission-axes/README.md [git_commit, available]
  - platform-composition VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:architecture/platform-composition.md [git_commit, available]
  - capability-catalog VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:catalog/packages.md [git_commit, available]
  - security-practices VerJSON/verjson-agents@7dc3fe98295b051896eef56ca5182410cd60ce14:rules/security.md [git_commit, available]
  - security-policy VerJSON/.github@ce7cbf30c57e7734fb4df3aa410370ab8f917dd5:SECURITY.md [git_commit, available]
  - dependency-principles VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:architecture/dependency-principles.md [git_commit, available]
  - ownership-boundaries VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:architecture/ownership-boundaries.md [git_commit, available]
  - decision-placement VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:governance/decision-placement.md [git_commit, available]
  - agent-message-contracts-decision VerJSON/verjson-agents@7dc3fe98295b051896eef56ca5182410cd60ce14:docs/decisions/0036-versioned-schema-contracts-for-agent-messages/README.md [git_commit, available]
  - agent-message-contracts-adoption VerJSON/verjson-agents@7dc3fe98295b051896eef56ca5182410cd60ce14:contracts/agent-messages/adoption.json [git_commit, available]
  - agile-ai-manifesto VerJSON/agile-ai-manifesto@15d91cb19be0b3889165b7a7ca7bb905afbcd831:public/index.html [git_commit, available]
  - tda-review-guide VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:governance/technical-design-authority.md [git_commit, available]
- gaps: none
- hydrated for this board: engineering-standards, ci-tiers, protected-reviews, merge-admission-decision, merge-admission-runbook, delivery-workflow

## Charter
- **Business objective:** cut the largest single GitHub Actions cost, the 15-minute merge-admission sweep (#2323), without weakening the required `merge-admission` check.
- **Questions:** (Q1) Does the implementation follow the wave-0 board's advisory direction with no path that fails open? (Q2) Is the ADR 0260 amendment accurate, and is it enough as the durable record? (Q3) Are the open risks the PR lists acceptable to ship now, or do they block it?
- **Prior direction (advisory):** wave-0 board item Q4-A, slate `911c101f…`. The sweep must keep covering sweep-only inputs every 15 minutes. It may skip a head only when the head's full admission inputs match a completed evaluation, that evaluation's merge-admission check is still current, and nothing time-based expires before the next sweep. The required check and the event path must not be weakened.
- **Non-goals:** redesigning the sweep, style nits, and CI changes outside the producer.
- **Evidence:** the chair read the code at the pinned head. The five implementer suites in the `merge-gate` group pass at the head: fingerprint (59 checks), sweep-filter (42), producer (45), workflow (21 tests) and outage (29 tests), all exit 0. Read-only GitHub queries are listed under FACTS. The citation packet check returned `ok` for 38 snippets (packet SHA-256 `1f0826242c300922c3a4efe94db95e575c7681f10beb8acabc935e7e1c2986c1`).
- **FACTS (chair-verified):**
  - On a live verjson-ci head (`67dc7ae8`), GitHub's default `filter=latest` returned 1 merge-admission check run, while `filter=all` returned 232.
  - A failed Gate W ruleset GET goes through `permission_fault` and exits 1 (`assert-mergeable-head.sh:921`). ADR line 881 says exit 3.
  - The generated callers already grant the plan job's new read scopes, and they pin a contract SHA (`gen-merge-admission-caller.sh:92,123-128`).
  - No `MERGE_ADMISSION_SWEEP_SKIP` variable exists today, at either the repository or the organization level.
  - #2323 and #2325 are open.

## Members and identity evidence
| Member | Counted | CLI | Served model | Evidence |
| --- | --- | --- | --- | --- |
| claude-opus | **yes (required)** | claude 2.1.333 | claude-opus-5-5 | `discover_providers.py probe` 2026-11-30T23:16:07Z. Every review and ballot envelope reported `modelUsage` = claude-opus-5-5. |
| codex | advisory | codex-cli 0.172.0 (requested gpt-6.2-sol) | unverified | The probe succeeded but returned no served-model metadata. |
| agy | advisory | 1.5.20 | unverified | The probe succeeded. The first review was denied a tool (headless mode). The re-run without shell access completed after the ballots, so this member reviewed but did not vote. |
| cursor-agent | advisory, **failed** | 2026.11.22 | unverified | Both review calls failed: `resource_exhausted`, then connection retries that were stopped. |
| opencode | unavailable | — | — | The probe returned `provider_error`. |

## Decision (revision 2; the counted member voted ACCEPT on every candidate)
| ID | Kind | Gate | Decision |
| --- | --- | --- | --- |
| Q1-A | alignment | — | Apart from Q1-B and the residuals that Q2-B states, the skip follows the direction and has no path that fails open. A head is dropped only when three conditions hold: (a) a complete fingerprint, read twice with the same result around the verdict, equals the recorded one; (b) the newest visible merge-admission check is the bound App's record, in the state the record claims; (c) the record is younger than 5 h 15 min. Every unreadable, truncated, timed-out or malformed read keeps the head. A filter failure keeps the whole plan. Event-driven runs and manual dispatch never skip. A recorded refusal stays in progress. The heartbeat marker appears only for a non-empty plan that was fully verified. A changed head whose evaluation fails still raises an alert (`merge-admission-sweep-filter.sh:51,61,66,71,83`; `merge-admission.yml:88,96`; `merge-admission.sh:76,91`; `merge-admission-outage.py:140,206`; `assert-mergeable-head.sh:850` uses the clock for display only). |
| Q1-B | defect | **before merge** | The fingerprint drops every bound-App merge-admission check, whatever its state (`merge-admission-fingerprint.sh:122`). The assertion sets aside only checks in progress, success or stale (`assert-mergeable-head.sh:707-709`), and the comment at `fingerprint.sh:116` wrongly says the two match. The mismatch is latent: on the observed head it is hidden by `filter=latest` (1 of 232 listed), but nothing shows it is hidden on every head. Align the fingerprint to the assertion's exact predicate and add a test: a bound-App check with a non-producer conclusion changes the digest, and the producer's own in_progress→success transition does not. Fix the comment and ADR line 805. |
| Q1-C | proposal | follow-up (#2325) | The drift guard strips query strings and compares endpoints only (`merge-admission-fingerprint.test.sh:343,345`). Make it also fail on changed query parameters and on reads of fields the fingerprint deletes (`fingerprint.sh:127`). Also fix the comment at `merge-admission.sh:63` in this PR: it overstates what the second fingerprint read catches. |
| Q2-A | defect | **before merge** | The ADR's Status lines (763 and 772) contradict the owner's delegation. Set the amendment to Accepted under the delegation, citing this comment, the slate digest, the validator result, the counted member and model, and the single-model limitation. Retitle line 907 "activation gates". |
| Q2-B | defect | **before merge** | Make the ADR exact, and give a bound for each input. (i) **Per-input table:** a visible change to a fingerprinted sweep-only input is caught by the next successful sweep (15-minute target). A record stops being eligible for a skip at 5 h 15 min, which leaves 45 minutes of margin before the 6 h re-evaluation target. That target also bounds two other cases. One is inputs the fingerprint does not observe: whether a cited ARB archive at an immutable SHA is still available (`arb-consensus-citation.sh:61`), and runner tool drift. The other is a change made and reverted between the two reads, which may leave no evidence. A recorded refusal, or an outage while every head is unchanged, is caught at the next evaluation attempt or the next monitor run, with no admission exposure. (ii) The ceiling is a re-evaluation target that only a running sweep enforces. It does not make SUCCESS expire, and the C1 gap stays. (iii) A failed Gate W ruleset read exits 1, not 3 (line 881). (iv) Change Decision 1's wording to match Q1-B. (v) Add a rollback for pinned consumers (Q3-B). |
| Q3-A | proposal | ship condition | None of the listed risks blocks the merge once Q1-B, Q2-A, Q2-B and Q3-B land, with skipping **off by default**. Before skipping is turned on in the canary repository, show two things: a late filter timeout still emits the full plan within the 5-minute plan job (`merge-admission.yml:35,96`), and a failed plan job raises an alert. Then run the canaries and record them on #2323 before any other repository turns skipping on. The canaries cover a lost or cancelled evaluation, a non-Actions check, a permission change, a ruleset edit, the ceiling, a scheduler delay, an App-key outage followed by an input change that must alert, and confirmation that no head is admitted on a stale or missing check. Record the plan-job p95 duration and filter timeouts per N with them. Post the 7-day billing comparison before claiming any savings. Keep #2325 open for the residuals. |
| Q3-B | proposal | **before merge** | Add a fail-safe switch. Pass `vars.MERGE_ADMISSION_SWEEP_SKIP` through env unevaluated. Skip only when `[ "$GITHUB_EVENT_NAME" = schedule ] && [ "$MERGE_ADMISSION_SWEEP_SKIP" = true ]`, a case-sensitive shell test. Do not use `${{ }}` equality, because Actions expression equality ignores case. Tests: unset, empty, `false`, `TRUE`, `True` and ` true` never skip, and event-driven and manual runs never skip. Turn the switch on at repository level, starting with verJSON/.github. Set no organization-level value before the canaries are recorded. Roll back by setting the repository value to `false`. |

## Dissent
**Retained dissent (counted member), from `review_rounds.py retained-dissent`:**
| Round | Candidate | Vote | Disposition | Decided by |
| --- | --- | --- | --- | --- |
| 1 | Q3-B | REVISE: Actions `==` ignores case, and an organization-level variable defeats staging | adopted (revision 2) | ARB chair (common slate revision 2) |

**Advisory (unverified, not counted) codex votes on revision 2:** ACCEPT on Q1-B and Q1-C. REVISE on Q1-A, Q2-A, Q2-B, Q3-A and Q3-B. The chair checked each point:
1. **Q1-A: valid hardening.** The current-check lookup (`merge-admission-sweep-filter.sh:51`) does not reconcile `total_count`. Under `filter=latest`, a short read can only drop the record, which forces an evaluation, but no API contract guarantees this. **Recommendation:** fold it into the Q1-B fix. Pass `filter=latest` explicitly, keep the head unless the listing is complete, and add a test in which a newer check is omitted.
2. **Q2-A: resolved by this record.** It asked for a validated consensus before the status changes to Accepted, and this record supplies one.
3. **Q2-B: partly valid wording.** A change made and reverted between the reads may never be *detected*. However, the wrong verdict is still recomputed at the re-evaluation target while the sweep runs. State both.
4. **Q3-A: consistent** with the approved conditions.
5. **Q3-B: valid.** Add a positive test that exactly `true` enables filtering on a schedule. Before merge, confirm that no repository or inherited organization value exists (the chair confirmed none exists today).

**agy (advisory, review only, no ballot):** agy agreed with Q1, Q2 (status line) and Q3. It also proposed digesting `merge-admission-sweep-filter.sh` as part of the contract. **The chair did not uphold this:** the filter does not affect what a verdict answers for, so digesting it would only force re-evaluations when the filter changes.

## Answers to the three questions
1. **Q1, fail-open paths:** none reachable at the head. Partial listings, read failures, timeouts, the ceiling and the heartbeat all fail safe (Q1-A). The one coverage mismatch (Q1-B) is latent but must be fixed before merge. Gaps in the drift guard are a tracked follow-up (Q1-C).
2. **Q2, the ADR:** it is accurate except for the status line, the Gate W exit code, the exclusion wording and the wording that suggests the ceiling is an expiry. It is not yet sufficient. It still needs the per-input bound table, a rollback for pinned consumers and the switch (Q2-A, Q2-B, Q3-B).
3. **Q3, open risks:** none blocks shipping once the conditions above are met. Turning skipping on is gated on the canaries, the timing evidence and staged repository-level opt-in. Any savings claim is gated on the 7-day billing comparison (Q3-A).

## Verification boundaries
- **Not executed:** no canary, no hosted run and no measurement of plan-job duration. No real GitHub behavior was checked for ruleset `updated_at` bumps, the `filter=latest` semantics on other heads, or the runner's parsing of workflow commands on stderr.
- **Observed on one head only:** the `filter=latest` observation.
- **Unknown:** cost figures come from #2323 and the ADR; the chair did not read billing data.
- **Audit of `discover_verify_escalate`:** every candidate was introduced in round 1. Revision 2 changed wording and acceptance only, with the same IDs and evidence. There was no `critical_security` late finding.

## Process metrics
- Rounds 2 of 3, revisions 2, candidates 7.
- **Independent reviews:** 4 members. agy's first attempt failed on a tool denial; its re-run succeeded. Both cursor-agent attempts failed.
- **Ballot calls:** 4 (2 counted, 2 advisory), all well-formed. No counted ballot was re-requested.
- Elapsed time was about 22 minutes. Token and cost data: unknown.

## Communication contract assessment
- The v3 ledger, the citation packet and the bare-JSON ballots preserved the evidence, the identity limits and the dissent.
- The gap from the wave-0 board recurs: advisory ballots from unverified members have no place in the ledger outside the digest, so they appear only in this record.
- **No new change is proposed.** The earlier proposal stands, to add an `advisory_ballots` array outside the digest or to charter unverified members under `verified_supermajority`.

Private artifacts are kept in the chair's run directory: ledger, `RUN.sqlite`, validation report, packet, raw responses and their SHA-256 digests.

## Canonical archive slate

```canonical-slate-json
{"approval_scope":"design approval of the ADR 0260 amendment as corrected by Q1-B, Q2-A, Q2-B and Q3-B; not a merge approval for this head","base_sha":"ce7cbf30c57e7734fb4df3aa410370ab8f917dd5","board_status":"APPROVED","citation_packet_sha256":"1f0826242c300922c3a4efe94db95e575c7681f10beb8acabc935e7e1c2986c1","decision_rule":"unanimous","head_sha":"902505a369fa0155dea8c25b9bd3d460abb6771d","ledger_schema_version":3,"ledger_slate_sha256":"267c58a3782652192502a00bfd1fa0523eeb33a7ceaf831eee80b6fa81e146bc","policy_catalog_sha":"bb94a8c83eb48c4e84b46d4910a6394f598f2337","policy_source_shas":["15d91cb19be0b3889165b7a7ca7bb905afbcd831","7dc3fe98295b051896eef56ca5182410cd60ce14","bb94a8c83eb48c4e84b46d4910a6394f598f2337","ce7cbf30c57e7734fb4df3aa410370ab8f917dd5"],"required_members":["claude-opus"],"run_id":"arb-dotgithub-2326-delivery-902505a3-20261130","target":"verJSON/.github#2326","votes":{"claude-opus":"ACCEPT"}}
```
