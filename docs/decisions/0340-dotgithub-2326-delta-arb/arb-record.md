# Architecture Review Board record for PR #2326

**Run** `arb-dotgithub-2326-delta-6b4a76a1-20261130`
**Exact head** `6b4a76a16d12d3c0520ed24f17858136ff67bd61`
**Standards and merge baseline** `ce7cbf30c57e7734fb4df3aa410370ab8f917dd5`
**Disposition** Approved for merge at exactly this head with sweep skipping off.
**Ledger slate SHA-256** `3361cc0f4515114ffdf1cd7d6abf5278597a55fc9e7a3b8072a1f10ed53f3626`
**Canonical archive slate SHA-256** `8fe4035fd5188d47d493f642eaa51ba4c5f1ea024358aa2af334788f8672de33`
**Verified citation packet SHA-256** `64875742adbe0279d017d0404c84c294746a759dc194805559670ceca922f81a`

## Published chair decision record

The chair published this record unedited on [#2326](https://github.com/verJSON/.github/pull/2326#issuecomment-7295776573). It is reproduced below without its title line.
- **Date:** 2026-11-30 (UTC). **Chair:** Claude Code (claude-opus-5-5). **Route:** ARB. This change is sensitive-class: it touches merge gates and required checks.
- **Pinned head:** `6b4a76a16d12d3c0520ed24f17858136ff67bd61`. The head was re-read just before posting. The base is `main@ce7cbf30c57e7734fb4df3aa410370ab8f917dd5`.
- **Prior run:** [decision record](https://github.com/verJSON/.github/pull/2326#issuecomment-7295325574). It APPROVED revision 2 (slate `267c58a3…46bc`) at `902505a3`, in round 2 of 3. It required fixes Q1-B, Q2-A, Q2-B and Q3-B before merge. Because the head has changed, every prior ballot is void.
- **This run:** a new run under the cross-run budget rule, given the 1 round that remained. It used schema v3, the rule `unanimous` and the round policy `discover_verify_escalate`.
- **Outcome:** `APPROVED`, full slate, revision 1, round 1 of 1.
  - Validation: `validate_ledger.py --state RUN.sqlite` (this run's own state) exited 0 with `board_consensus: true`, `run_state_verified: true`, 0 errors and `approval_includes_unverified_votes: []`.
  - `check_review_packet.py`: `ok`, 35 snippets, packet SHA-256 `64875742adbe0279d017d0404c84c294746a759dc194805559670ceca922f81a`.
- **Slate digest:** `3361cc0f4515114ffdf1cd7d6abf5278597a55fc9e7a3b8072a1f10ed53f3626`.
- **Ratification:** the owner has delegated ratification to a validated ARB consensus ([verjson-docs#52 comment 7289951251](https://github.com/verJSON/verjson-docs/issues/52#issuecomment-7289951251)). Under that delegation, this consensus **ratifies the ADR 0260 amendment of 2026-11-30 and #2326 for merge at exactly `6b4a76a16d12d3c0520ed24f17858136ff67bd61`**.
  - **Any new push needs a new decision.**
  - **Single-model caveat:** the counted board was a single verified model (the `claude` CLI serving claude-opus-5-5). The approval therefore does not show that independent models agreed. The unverified advisory votes below are the only cross-model signal.
  - **Limits of this ratification:** it grants no merge authority and does not satisfy any platform review, receipt or merge gate. Skipping ships turned off. The activation gates in the ADR still apply.
- **Authority used:** this comment is the only GitHub write.

## Standards grounding
Unchanged from the prior record:
- status: `grounded`
- config `bb94a8c83eb48c4e84b46d4910a6394f598f2337`
- manifest `9e2c31ed6b8ea92110d3f72170a111376119270d1da45bb57413379b9dff068a`
- binding `618b9ff751cdb81efe6e8b3e87298eed74506e26344c46222fdc8f4405898fb8`
- `canonical_complete: true`
- gaps: none

## Chair verification of the fixes at `6b4a76a1`
- **Suites:** all five `merge-gate` suites pass at the head. The fingerprint, sweep-filter and producer suites all pass. The workflow suite runs 23 tests and the outage suite 29.
- **Defect injection** (in a scratch copy): restoring the old fingerprint predicate makes the new parity test fail on 8 rows. Removing the `total_count` comparison makes "a newer check the listing counts but omits" fail, because the head is skipped.
- **Switch variable:** no `MERGE_ADMISSION_SWEEP_SKIP` exists, at either repository or organization level. Merging therefore ships with skipping off.

| Fix | Commit | Verified at |
| --- | --- | --- |
| Q1-B (match the assertion's set-aside rule) | d8e2bd9a | `scripts/ci-gate/merge-admission-fingerprint.sh:116,126-128` matches `scripts/assert-mergeable-head.sh:709`. The test `merge-admission-fingerprint.test.sh:210,255` extracts the assertion's own programs and compares 16 status/conclusion rows. |
| Codex point: complete listing | 734ac29c | `scripts/ci-gate/merge-admission-sweep-filter.sh:54` (explicit `filter=latest`), `:58` (collected checks equal `total_count`), `:61` (otherwise no record, so the head is evaluated). Test at `merge-admission-sweep-filter.test.sh:133`. |
| Q1-C, the part done in this PR | 6feac2c8 | `scripts/ci-gate/merge-admission.sh:65`. |
| Q3-B (switch) | 69e304c2 | `.github/workflows/merge-admission.yml:90` (value passed through unevaluated) and `:96` (case-sensitive shell comparison on `schedule`). Tests at `merge-admission-workflow.test.py:415,424`. |
| Q2-A (ADR status) | 6b4a76a1 | ADR 0260 `README.md:763-774`. |
| Q2-B (ADR bounds) | 6b4a76a1 | ADR 0260 `README.md:815` (exclusion wording), `:897-913` (bounds table), `:918-922` (re-evaluation target, not an expiry), `:947` (Gate W exits 1), `:959-967` (rollback), `:978-1002` (activation gates). |

## Decision (revision 1; the counted member voted ACCEPT on every candidate)
| ID | Kind | Counted | Advisory codex / agy | Decision |
| --- | --- | --- | --- | --- |
| Q1-A | alignment | ACCEPT | REVISE / ACCEPT | No fail-open path is reachable at this head. Skipping is off by default and runs only on a schedule with the switch set to exactly `true`. |
| Q1-B | alignment | ACCEPT | ACCEPT / ACCEPT | Fixed. One residual remains: Gate B reads annotations on the set-aside bound-App checks from the raw inventory (`assert-mergeable-head.sh:1037`). It is reachable only if the bound App writes annotations, and the producer never does. The six-hour re-evaluation target bounds it. |
| Q1-C | proposal | ACCEPT | ACCEPT / ACCEPT | The comment fix in this PR is done. Hardening the drift guard (`merge-admission-fingerprint.test.sh:397`) is a non-blocking follow-up on #2325. |
| Q1-D | alignment | ACCEPT | REVISE / ACCEPT | The complete-listing fix is verified. |
| Q1-E | proposal | ACCEPT | ACCEPT / ACCEPT | **The open item from the implementer's reviewer is cost-only and does not block merge.** No test shows that a complete multi-page listing still skips. If that broke, the head would only be evaluated, never skipped or admitted wrongly. Add the test on #2325 before the canary cost measurement. |
| Q2-A | alignment | ACCEPT | ACCEPT / ACCEPT | Fixed. The ADR need not link to this record: adding the link would change the head. This comment confirms the decision for the exact head. |
| Q2-B | alignment | ACCEPT | ACCEPT / ACCEPT | Fixed. Advisory nit: the rollback text says "or delete it". That is safe only while no organization value exists, and Decision 5 forbids one before the canaries run. |
| Q3-A | proposal | ACCEPT | REVISE / ACCEPT | Merge at this head with skipping off. The activation gates (ADR `:978-1002`) govern every later enablement: the canaries on #2323, staged enablement at repository level, and the 7-day billing comparison before any savings are claimed. |
| Q3-B | alignment | ACCEPT | ACCEPT / ACCEPT | Fixed. |

## Dissent

**Retained dissent from the prior run (counted member):**
- Round 1, Q3-B, REVISE: Actions `==` ignores case, and an organization variable would defeat staging.
- Disposition: adopted in revision 2. This head implements it.

**Advisory codex dissent in this run (unverified, not counted).** Codex raised Q1-D, and its REVISE votes on Q1-A and Q3-A depend on it. Its claim: across pages, a duplicated check ID could offset an omitted newer check and keep the row count equal.

The chair checked the claim and **did not uphold it as blocking**:
1. With `check_name=merge-admission&filter=latest`, the listing holds about one row per producer. On a live head it was 1 of 232. A multi-page listing is not realistic.
2. A newer check from another App is a same-named input, and the fingerprint still covers it. That would change the digest, so the head would be evaluated.
3. A newer bound-App check is a concurrent evaluation. Its in-progress check is then the newest, and that check is what blocks admission. Skipping means only that no extra evaluation is started; it never admits anything.

Rejecting repeated IDs is cheap hardening, and it is recorded for #2325.

## Verification boundaries
- No canary or hosted run was executed.
- The behavior of `filter=latest` was observed on one head only.
- The activation gates are unmet by design.

## Process metrics
- This run: 1 round and 9 candidates.
- Ballot calls: 3 (1 counted, 2 advisory). All were well-formed, and none was re-requested. cursor-agent was not called, because it failed twice in the prior run.

## Communication contract assessment
No change is indicated. The ledger has no place for advisory ballots, as both earlier records noted.

## Canonical archive slate

```canonical-slate-json
{"approval_scope":"ratifies the ADR 0260 amendment and #2326 for merge at exactly this head with sweep skipping off; grants no merge authority","base_sha":"ce7cbf30c57e7734fb4df3aa410370ab8f917dd5","board_status":"APPROVED","citation_packet_sha256":"64875742adbe0279d017d0404c84c294746a759dc194805559670ceca922f81a","decision_rule":"unanimous","head_sha":"6b4a76a16d12d3c0520ed24f17858136ff67bd61","ledger_schema_version":3,"ledger_slate_sha256":"3361cc0f4515114ffdf1cd7d6abf5278597a55fc9e7a3b8072a1f10ed53f3626","policy_catalog_sha":"bb94a8c83eb48c4e84b46d4910a6394f598f2337","policy_source_shas":["15d91cb19be0b3889165b7a7ca7bb905afbcd831","7dc3fe98295b051896eef56ca5182410cd60ce14","bb94a8c83eb48c4e84b46d4910a6394f598f2337","ce7cbf30c57e7734fb4df3aa410370ab8f917dd5"],"required_members":["claude-opus"],"run_id":"arb-dotgithub-2326-delta-6b4a76a1-20261130","supersedes_review_head":"902505a369fa0155dea8c25b9bd3d460abb6771d","supersedes_review_ledger_slate_sha256":"267c58a3782652192502a00bfd1fa0523eeb33a7ceaf831eee80b6fa81e146bc","supersedes_review_slate_sha256":"045d4df229f2f44439b0320c1e858a8590a5e7281e621fd7fa0b07f05db697f9","target":"verJSON/.github#2326","votes":{"claude-opus":"ACCEPT"}}
```
