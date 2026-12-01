# Architecture Review Board record for PR #2324

**Run** `arb-dotgithub-2324-delta-49626891-20261201`
**Exact head** `4962689110ee324ddaf4492482a2e1dce5420ab1`
**Standards and merge baseline** `ce7cbf30c57e7734fb4df3aa410370ab8f917dd5`
**Disposition** Ratified for merge at exactly this head; D-REN and D-ORD resolved.
**Ledger slate SHA-256** `6377be5c955f1095293a2b1259c81237b98eaef8916211905a36ffcc54a03ebf`
**Canonical archive slate SHA-256** `0d45964af8d4437d91170729d86a024b10a212a39a60e323846859c799b02f95`
**Verified citation packet SHA-256** `d0995d80ad89b351eec16c5b7aeebcb2e35f74593fa4d6f7c81f101c53799289`

## Published chair decision record

The chair published this record unedited on [#2324](https://github.com/verJSON/.github/pull/2324#issuecomment-7296111742). It is reproduced below without its title line.
- **Result: #2324 is ratified for merge at exactly `4962689110ee324ddaf4492482a2e1dce5420ab1`.** Any further commit voids this ratification.
- **Ballot run:** `APPROVED` on the full slate, revision 1. The validator (`validate_ledger.py --state RUN.sqlite`) exited 0, with `run_state_verified: true`, `board_consensus: true` and 0 errors. The citation packet check returned `ok` (18 snippets, packet `d0995d80…9289`).
- **Slate digest:** `6377be5c955f1095293a2b1259c81237b98eaef8916211905a36ffcc54a03ebf` (ledger v3, rule `unanimous`). Prior digests: `6888e97feed89c1c84f28c5e6407c55ffa59c5df885b362befff0a491bc479bd` ([earlier record](https://github.com/verJSON/.github/pull/2324#issuecomment-7295487408)) and `911c101f02d112fb0d32cba6e2b3a782bc60d3669fbadd4800314f11574130d0`.
- **Round budget:** this is a new run for the same decision, with `max_rounds` 2, the budget left after the earlier one-round run. It used 1 round, so 1 round remains.
- **Single-model caveat:** only one verified model counted (claude-opus-5-5, verified from probe and response metadata). The ratification therefore carries no multi-model independence. codex, cursor-agent and agy voted as advisers; none of them is identity-verified.
- **Standards grounding:** grounded, with no gaps. Manifest `9e2c31ed6b8ea92110d3f72170a111376119270d1da45bb57413379b9dff068a`; `verJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337` (full block in the earlier record).
- **Checkout check:** the shared `.github` checkout had no writer, no Git lock, and a stable HEAD over 20 s. All reads came from an isolated fetch through `git show` and `git archive`.

| ID | Finding at `4962689` | Counted | codex / cursor / agy |
| --- | --- | --- | --- |
| V-REN | **D-REN fixed.** §0 now accepts any Renovate hold that changes no ref, and it names the Mend portal toggle recorded on #1264. A committed configuration change does not count. The hold is still required before §2.2 (`gitlab-rehearsal-wave0.md:130-138`). | ACCEPT | A / A / A |
| V-ORD | **D-ORD fixed.** `<work>` is kept until the end of §12 (`:1328`). Revocation is the last GitLab call (`:1390-1395`). Workspace removal is now a final step, after the revoke block and the posted receipt (`:1433-1440`). The structural guard is at `gitlab-wave0-operator-token.test.sh:91-106`. | ACCEPT | R / A / A |
| V-RCPT | The deploy-key receipt write now stops §5 when it fails (`:684`). The `receipt-unwritable` test (`gitlab-wave0-mirror-identity.test.sh:59`, `:102`) covers it. | ACCEPT | A / A / A |
| V-TEXT | P-TEXT (i) and (v) are fixed in ADR 0258 (`:271`, `:284`). The other deferred items do not block the rehearsal. | ACCEPT | R / A / R |
| V-CI | The hosted `actions-ci` run on `4962689` succeeded. Its `docs` group ran 18 commands, all with status 0, including all 10 `gitlab-wave0` suites. The chair re-ran the 10 suites on the head tree, and all exited 0. The delta adds no private identifiers. | ACCEPT | A / A / A |
| V-GO | Ratified for merge at this exact head. §0–§8, §11 and §12 may proceed once these preconditions hold: (1) the hosted `docs` group passes on the merge commit before it is pinned as `WAVE0_RUNBOOK_COMMIT`; (2) the private Q3-A record confirms the approved token ID, and the operator compares it with the ID §2.1 recorded; (3) the Renovate hold is in place before §2.2. Live GitLab unknowns fail closed. §9–§10 stay blocked. | ACCEPT | A / A / A |

**Advisory dissent (unverified members, not counted), with chair verification:**
1. **V-TEXT (codex, agy): valid. This corrects a chair claim.** The PR body's checklist tracks P-TEXT (ii) and (vi), the seven pass-5 nits, legacy LFS pointers and two D-ORD guard notes. It does **not** track P-TEXT (iii) (record the logout and keyring outcome in the receipt) or (iv) (name the features §4 disables). It also does not track P-HARD (iii) (element-shape checks on listings), (iv) (§11 group listings that accept an empty body) or (v) (bind the §2.1 token ID to an owner-confirmed ID; this one is already a V-GO precondition). All are non-blocking. **Add them to the PR's deferred checklist or to #1264.** Editing the PR body does not change the head.
2. **V-ORD (codex): valid scope note.** The structural guard recognizes only the `rm` and `find -delete` forms its regex matches. `${WORK:?}` is a tracked gap. On the success path, revocation is proven by HTTP 401. Otherwise the receipt records "not revoked" and the token is revoked by hand before `<work>` is removed (`:1433-1436`).

**Verification boundaries:** live GitLab behavior is unchanged from the earlier record and still unverified: atomic push, the fields returned when the service account and deploy keys are created, self-revocation and glab's 401 text, and keyring logout. Whether the portal toggle stops rebases of existing branches is also unverified; §7 and §11 fail closed if it does not. The hosted pass on the merge commit is still owed.

**Process metrics:** 1 round and 4 ballot calls, all well-formed and bound to the digest. The counted ballot was recorded with `review_rounds.py record`. Elapsed time was about 20 minutes. Token and cost data are unknown. **Communication contract:** no new finding. As before, advisory ballots have no place in the ledger, so they appear only here.

No GitHub or GitLab write was made other than this comment.

## Canonical archive slate

```canonical-slate-json
{"approval_scope":"ratifies #2324 for merge at exactly this head; wave 0 sections 0-8, 11 and 12 may proceed once the V-GO preconditions hold and sections 9-10 stay blocked; grants no merge authority","base_sha":"ce7cbf30c57e7734fb4df3aa410370ab8f917dd5","board_status":"APPROVED","citation_packet_sha256":"d0995d80ad89b351eec16c5b7aeebcb2e35f74593fa4d6f7c81f101c53799289","decision_rule":"unanimous","head_sha":"4962689110ee324ddaf4492482a2e1dce5420ab1","ledger_schema_version":3,"ledger_slate_sha256":"6377be5c955f1095293a2b1259c81237b98eaef8916211905a36ffcc54a03ebf","policy_catalog_sha":"bb94a8c83eb48c4e84b46d4910a6394f598f2337","policy_source_shas":["15d91cb19be0b3889165b7a7ca7bb905afbcd831","7dc3fe98295b051896eef56ca5182410cd60ce14","bb94a8c83eb48c4e84b46d4910a6394f598f2337","ce7cbf30c57e7734fb4df3aa410370ab8f917dd5"],"required_members":["claude-opus"],"run_id":"arb-dotgithub-2324-delta-49626891-20261201","supersedes_review_head":"0a8f7f0d8a9d6be26d3d80022f9d503719168bf5","supersedes_review_ledger_slate_sha256":"6888e97feed89c1c84f28c5e6407c55ffa59c5df885b362befff0a491bc479bd","supersedes_review_slate_sha256":"bc931c7b157d8a0c5db3b284cf5ab7769bc52dc3f832f586b1a5959a9ea7cdc1","target":"verJSON/.github#2324","votes":{"claude-opus":"ACCEPT"}}
```
