# PR #460 — ADR 0055 OpenBao removal script: ARB consensus at `72720e2`

[PR #460](https://github.com/verJSON/verjson-cli/pull/460), part of issue [#430](https://github.com/verJSON/verjson-cli/issues/430). The decision is `arb-cli-460-adr0055`. The sensitive class is a destructive operation with seal-token custody. Round 1 (run `arb-cli-460-adr0055-d46a11f-r1`) reviewed head `d46a11fb587ec57956c136849a21509677acdb2d` and requested changes. Round 2 (run `arb-cli-460-adr0055-72720e2-r2`) verified the fixes at head `72720e27379f15140938b0d3627c3325c05adb87` (tree `ad5ab7bf0b7c9aa60a3024652468d391b3a9cb17`, merge base `dac40ba5bc37bd0975149a965ca1b625e7230bf1`) and approved. Round-1 ballots are bound to `d46a11f` and are not carried.

## Decision

**APPROVED at `72720e27379f15140938b0d3627c3325c05adb87`.** `validate_ledger.py --state run-r2.sqlite ledger.json` passes (status `APPROVED`, scope `full_slate`, next_action `NONE`, run_state_verified true).

- **Rule:** `verified_supermajority` with `unverified_min_accept` 2. claude is the only verified member; codex, agy and cursor-agent are advisory, and their identity is unverified.
- **Votes:** claude, agy and cursor-agent accepted. codex voted REVISE, and claude dismissed that dissent in a ballot that names its raw digest. So `board_consensus` is false, while the charter's condition (claude plus 2 of 3) is met.
- **Slate:** `918a8d4574f8201f72fd2c62440bce4a6f5cda5b511083e06e36278cc5509643`, revision 2, with one candidate, `ADR55-DECISION`.

This record supplies the ARB consensus that Gate R requires for this head. It grants no merge, release, deployment or live-removal authority. The repository owner remains the decision owner for ADR 0055 ratification, and ratification is not deployment readiness.

## Round 1 — exhaustive discovery at `d46a11f` (run `arb-cli-460-adr0055-d46a11f-r1`)

All four members ran independent failure-path discovery. The chair verified and deduplicated their findings into R1–R7 and refuted one: agy's claim that signals skip cleanup. A GNU bash 5.2.15 experiment showed that the EXIT trap runs on SIGINT, SIGHUP and SIGTERM.

- **R1 (kind a, upheld):** a matching OpenBao container that was restarting, or had exited without a record, was refused as an identity mismatch or told to `docker start`. The README no longer gave a manual finish. That left a reachable state with no scripted or documented finish.
- **R2:** no test covered the nested-denial or non-2-exit near misses.
- **R3:** Docker and Compose environment pinning.
- **R4:** symlinked or FIFO token paths, and an empty or malformed record.
- **R5:** command-line arguments were ignored.
- **R6:** a grep error counted as "no openbao".
- **R7:** wording.

Slate `776a21a22e21ae59cf326dae78efa962da04c6bb2e863908c20a30d66f19bbf5`. Every ballot was REVISE (claude REVISE, codex REVISE, agy REVISE, cursor-agent REVISE). claude upheld the dissents of codex, agy and cursor-agent on R1 as kind (a), and the outcome was `CHANGES_REQUESTED`. The member responses and digests are in `ledger-r1.json`.

## Round 2 — verify-only at `72720e27379f15140938b0d3627c3325c05adb87` (run `arb-cli-460-adr0055-72720e2-r2`)

The source pin changed, so a new run state was opened under the cross-run rule. It counts against the original budget: 2 of 3 rounds reserved, 1 left. The delta `d46a11f..72720e2` made these changes:
- **R1:** bad8455 (code) and 104e9f4 (docs). Identity is now checked apart from state. A matching container that is restarting or paused, or exited or created without a record, is refused by id and state with a four-step manual finish. The script, ADR 0055:78-99 and the rendered README now agree on that finish.
- **R2:** bb89809 adds the near-miss denial tests.
- **R4:** 4a77a64 reads the token and the record only as regular, non-symlink files, and requires the record to be `<64 hex> <64 hex>`.
- **R5:** 3dd8dde refuses any argument before taking a lock.
- **R6:** 3d023c7 fails closed when grep exits 2 or higher.
- **Other:** a5cf4d7 changes `NEXT/` only (an id-keyed fragment with `refs: 430`); 72720e2 is wording.
- **Deferred:** R3 and R7 go to #430 as non-blocking.

| Member | Identity | Round 1 at `d46a11f` | Round 2 at `72720e2` |
| --- | --- | --- | --- |
| claude | verified: claude-opus-5-5 (noncryptographic) | REVISE; upheld 3 dissents on R1 | ACCEPT; dismissed codex's dissent |
| codex | unverified (requested gpt-6-luna; none reported) | REVISE | REVISE |
| agy | unverified (requested gemini-4-neon-xhigh; none reported) | REVISE | ACCEPT |
| cursor-agent | unverified (default model; none reported) | REVISE | ACCEPT |

- **claude:** R1 resolved: openbao-remove-script.ts:45-50 matches the exact identity prefix apart from the state field. At :54-57, restarting, paused and every other state are refused by id and state, and :168 refuses an unrecorded exited or created container. Both refusals give manual_finish (:62-64). ADR 0055:78-99 and render.ts:968,973 state the same four steps. Tests check the message and that a restarting container is not stopped, removed or exec'd and keeps its token. R2 resolved: :77 is unchanged, and tests now cover the nested denial and a non-2 exit. R4 resolved: :104-118 reads only regular, non-symlink files, checks the record format, and runs before the redirect at :76. R5 resolved at :125, before any lock. R6 resolved at :136-139. R3 and R7 are acceptably deferred to #430. No regression: the single-container check, exact-403 gate, pre-stop record, volumes and audit log are all intact.
- **agy:** R1 is resolved: matched_container checks identity separately from .State.Status and refuses restarting, paused, other non-resumable, and unrecorded exited or created containers by id and state with the four-step manual finish across the script, ADR 0055, rendered README (including post-recovery orphan text), and tests. R2 is resolved: tests now cover nested narrowed-policy 403 output and non-2 exit status with exact denial text. R4 is resolved: require_regular and read_record reject symlinks, FIFOs, non-regular files, and empty or malformed records (enforcing 64-hex container and digest format) before reads or comparisons (non-blocking nit: require_regular checks only the leaf, not ancestor symlinks). R5 is resolved: any argument fails before locks or Docker calls. R6 is resolved: grep status >1 fails closed. R3 and R7 are acceptably deferred to verjson-cli#430. No regressions to identity, exact-403 gating, pre-stop recording, or volume and audit preservation.
- **cursor-agent:** R1 resolved: openbao-remove-script.ts:45-56 checks identity apart from state; restarting, paused, and other non-resumable states are refused by id and state with manual_finish (:62-64), and unrecorded exited/created at :168 names the same finish (accessor confirm, stop --time 300, rm without -v, delete token). ADR 0055:78-99 and the rendered README, including the post-recovery sentence, agree. Tests cover the restarting message and that an unrecorded restarting container is not stopped, removed, or exec'd and keeps its token. R2 resolved: :77 still requires status 2 and the exact denial; tests cover nested denial and non-2 status. R4 resolved: :104 reads only regular non-symlink files; :117 requires '<64 hex> <64 hex>'. R5 resolved: :125 rejects arguments before locks. R6 resolved: :137-138 fails closed on grep status above 1. R3 and R7 are deferred to #430. No regression of single-container identity, the exact-403 gate, the pre-stop record, or volume and audit-log preservation.
- **codex's dissent** (response `50cfb7be9e6258550b2d738ec3f5405ec7e8306f374b87e8dc3ae99a0e378f03`): R1 is not fully resolved: the ADR says removal refuses unless the container is running, but the script resumes an exited or created container when its record matches. That contradiction could mislead operators about the documented resume path. R2 is resolved by tests for nested denial text and non-2 status. R4 is resolved by regular-file checks and strict record validation. R5 is resolved by rejecting arguments before locks or Docker calls. R6 is resolved by failing closed on grep errors. R3 and R7 are acceptably deferred. I found no fix regression to the stated safety properties.
- **Verified adjudication** (claude, response `0ab37a53756d6ae840227b9ca0119f29f3d94f1be1329ff8674b40a55d175082`): dismissed. Kind (b). ADR 0055:34-37 ('and be running') was already present at d46a11f and this delta did not change it. The ADR's own Resuming section (:62-76), which was also present before, qualifies it explicitly. The text is stricter than what the script does, so it cannot lead to an unsafe act or a dead end, and it is not materially false about any safety property. The R1 criterion (3) points, the finish steps and the rendered README, are met: render.ts:973 now says 'or has exited after an interrupted run whose record names it'. Aligning ADR :34-37 to say that a new removal needs a running container while resume needs the record is a wording fix for R7 under #430.
- **Chair check:** the dissented text, ADR 0055:34-37 ("and be running"), is unchanged since `d46a11f`, and the Resuming section qualifies it. render.ts:973 states the resume exception. The finding is tracked with R7 under #430.
- **Re-request:** codex's first round-2 ballot was refused as `invalid_ballot` because it carried an empty `correction` with ACCEPT. It was not repaired. codex was re-asked with a format note and then voted REVISE, and that recorded response is the one counted.

## Retained conditions and boundaries

- **Pending rehearsal** (ADR 0055, "Remaining qualification"), not cleared by this board:
  - the exact flat 403 through the unsealer's TLS listener and Traefik;
  - an initialized, unsealed Raft node stopping within `docker stop --time 300`;
  - the inspect identity of a Compose-created orphan on the target Docker and Compose versions.
- **Accepted gap (#430):** revoking the seal token by accessor, under a generate-root quorum token, is the operator's documented manual step. The script's exact-403 check shows only that the file's token cannot encrypt under the seal key.
- **Deferred, non-blocking (#430):** R3 (pinning `DOCKER_HOST`, `DOCKER_CONTEXT` and `COMPOSE_FILE` across the bundle's scripts) and R7 (wording, including the ADR 0055:34-37 alignment). agy also noted that `require_regular` checks only the leaf path, not symlinked ancestors; this is kind (b).

## Verification

- **Tests:** `node --import tsx --test tests/secrets-openbao-remove.test.ts tests/secrets-render.test.ts` on a `git archive` snapshot of `72720e2`: 320 tests, 320 pass, 0 fail. The count was 310 at `d46a11f`.
- **Preparation:** `prepare_review.py` at `72720e2` ran before any round-2 call, and its changelog fragment, `git diff --check`, `gen-adr-index.sh --check` and test checks all passed. In round 1 it completed about a minute after discovery began; the chair disclosed that.
- **Independent code review** (reported by the PR session): three rounds and approval at `d46a11f`, then approval at `72720e2` after defect-injection spot checks for R1, R2, R4 and R6.
- **Local pinned-image qualification:** `openbao/openbao:2.7.3@sha256:ba4b133e…`. A revoked or unknown token returns exit 2 with the exact flat 403. A token with a narrowed policy returns exit 2 with a nested denial. An unreachable unsealer returns exit 2 with a dial error. Every member saw the same captures inline.
- **Validator:** `validate_ledger.py --state run-r2.sqlite ledger.json` printed "ARB ledger valid". Digests: ledger `1e0e19906ab443186348904cbc5197883f31e1b00a638897782ffd284176c21c`, run state `b76e702fd3b12e265cfaf8f43f95739d21cfb08a17e25a74c516359485cb96c8`.
- **Fence check:** the Gate R `parse_slate_fence` copy, run on this record, outputs `d1abc01d3ae1505dee57e5e49896603f3b3f96ca4ad1be2e156a2f2df7290ffa\tarb-cli-460-adr0055-72720e2-r2`.
- **Accounting:** decision `arb-cli-460-adr0055`.
  - Calls: 12 substantive, 1 retry and 1 failed.
  - Tokens: 2811462 input and 212156 output, with 3 calls of unknown usage (cursor-agent).
  - Elapsed: 3315.3 s. No cost is computed, because no pricing was supplied.
  - Reconciliation notes: each run state allows more rounds than were reserved. This is intentional: rounds are reserved one at a time against the 3-round budget.

## Communication-contract assessment

Round 1's discovery packet carried the full source and evidence. Round 2's verify-only packet carried the round-1 synthesis, the upheld acceptance criterion, the full script and ADR at the new head, and the delta. Every member answered in bare JSON.

Two transport gaps appeared:
- cursor-agent's inline ballot is capped at MAX_ARG_STRLEN, so its round-1 packet had to be shortened; the omissions were disclosed in the prompt.
- An ACCEPT ballot with an empty `correction` is rejected as invalid. The ballot instructions should tell members to omit the key rather than send an empty one.

No change to the schema is indicated.

## Publication companion

```canonical-slate-json
{"actual_models_observed_noncryptographic":{"claude":"claude-opus-5-5"},"advisory_members":["codex","agy","cursor-agent"],"balloted_slate_sha256":"918a8d4574f8201f72fd2c62440bce4a6f5cda5b511083e06e36278cc5509643","baseline_main":"dac40ba5bc37bd0975149a965ca1b625e7230bf1","board_consensus":false,"candidates":["ADR55-DECISION"],"decision_id":"arb-cli-460-adr0055","decision_rule":"verified_supermajority","deferred_to_issue_430_nonblocking":["R3 Docker/Compose environment pinning across the bundle scripts","R7 wording nits, including ADR 0055:34-37 \"and be running\" against the resume path (codex round-2 dissent, dismissed)"],"delivery_conditions_clear":false,"head":"72720e27379f15140938b0d3627c3325c05adb87","identity_unverified":["codex","agy","cursor-agent"],"issue":430,"ledger_schema_version":3,"ledger_sha256":"1e0e19906ab443186348904cbc5197883f31e1b00a638897782ffd284176c21c","live_removal_clearance":false,"official_validator_status":"APPROVED","pending_rehearsal":["unsealer TLS listener and Traefik return the exact flat 403 for a revoked token","an initialized, unsealed Raft node stops within docker stop --time 300","inspect identity of a Compose-created orphan on the target Docker and Compose"],"pr":"verJSON/verjson-cli#460","raw_ballot_sha256":{"agy":"c1f37f878ca7b8675b79a14c7118d9e59bcb810d6f541dcbbe1a3e912e74f6ed","claude":"0ab37a53756d6ae840227b9ca0119f29f3d94f1be1329ff8674b40a55d175082","codex":"50cfb7be9e6258550b2d738ec3f5405ec7e8306f374b87e8dc3ae99a0e378f03","cursor-agent":"e6a602daa04307bf0a28c22f010a7f12c07346fb5dae33fce6d8a0e652884117"},"repository":"verJSON/verjson-cli","required_members":["claude","codex","agy","cursor-agent"],"round_1":{"balloted_head":"d46a11fb587ec57956c136849a21509677acdb2d","balloted_slate_sha256":"776a21a22e21ae59cf326dae78efa962da04c6bb2e863908c20a30d66f19bbf5","ledger_sha256":"0fee25855cbdde73f5db332257909f576dbf68e093781a4729fd7d44c8278b95","outcome":"CHANGES_REQUESTED","raw_ballot_sha256":{"agy":"d8a2bde8b5290ede453ea44db8fec7e135d0c72d4ad03843eadb6135bdeda464","claude":"2e2d07696d315a0f900bbd8bed2d5ddead74fc7519fb91d04333761e70b7822b","codex":"35a4abd9a4b9f383292119300390f9878fe5515c38c52a00857136d951aaf186","cursor-agent":"81d10fe8f52214f97e132f4bc9a4efad8cea41211153c6ac86f0451a23bc6a20"},"run_id":"arb-cli-460-adr0055-d46a11f-r1","state_sha256":"39d2fc220557977e7da0fc6f04888042f662c0fa54a47464c303a835bbe76a35","upheld_kind_a":["R1"],"verified_adjudications":[{"dissent_sha256":"35a4abd9a4b9f383292119300390f9878fe5515c38c52a00857136d951aaf186","member_id":"codex","outcome":"upheld"},{"dissent_sha256":"d8a2bde8b5290ede453ea44db8fec7e135d0c72d4ad03843eadb6135bdeda464","member_id":"agy","outcome":"upheld"},{"dissent_sha256":"81d10fe8f52214f97e132f4bc9a4efad8cea41211153c6ac86f0451a23bc6a20","member_id":"cursor-agent","outcome":"upheld"}],"votes":{"agy":"REVISE","claude":"REVISE","codex":"REVISE","cursor-agent":"REVISE"}},"rounds":{"budget":3,"reserved":2,"used":2},"run_id":"arb-cli-460-adr0055-72720e2-r2","state_sha256":"b76e702fd3b12e265cfaf8f43f95739d21cfb08a17e25a74c516359485cb96c8","status":"APPROVED","tree":"ad5ab7bf0b7c9aa60a3024652468d391b3a9cb17","unverified_min_accept":2,"verified_adjudication":{"disposition":"dismissed","dissent_member":"codex","dissent_sha256":"50cfb7be9e6258550b2d738ec3f5405ec7e8306f374b87e8dc3ae99a0e378f03","member":"claude","response_sha256":"0ab37a53756d6ae840227b9ca0119f29f3d94f1be1329ff8674b40a55d175082"},"votes":{"agy":"ACCEPT","claude":"ACCEPT","codex":"REVISE","cursor-agent":"ACCEPT"}}
```

## Standards grounding
- status: grounded
- reason: null
- config_origin: installed
- config_provenance: installer-default
- source: verJSON/verjson-docs:governance/architecture-review-context.json@main
- config_sha: 2b35dadef708edf3aa25eca1e1a44d734cf553cb
- manifest_sha256: b5ed4ca67423be86a2b6d418a6e2398cf7186e40868689afc8e9ad5ef5338339 (resolver-manifest-v1)
- binding_sha256: f24e8b168b4e7f6de18016376884ba0b04ffdaa94731a38f5a30f6dca7c70435 (resolver-binding-v1)
- canonical_complete: true
- sources:
  - engineering-standards VerJSON/verjson-agents@4282f38c82eebda4512a52f84bd2781fe5f96b26:CANON.md [git_commit, available]
  - code-style VerJSON/verjson-docs@2b35dadef708edf3aa25eca1e1a44d734cf553cb:agents/code-style/README.md [git_commit, available]
  - ci-tiers VerJSON/.github@7b483a585df651a8a704b2585213201a8f2f9e36:docs/ci-workflow-tiers.md [git_commit, available]
  - node-workflows VerJSON/.github@7b483a585df651a8a704b2585213201a8f2f9e36:docs/node-workflows.md [git_commit, available]
  - protected-reviews VerJSON/.github@7b483a585df651a8a704b2585213201a8f2f9e36:docs/ruleset-conformance.md [git_commit, available]
  - merge-admission-decision VerJSON/.github@7b483a585df651a8a704b2585213201a8f2f9e36:docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt/README.md [git_commit, available]
  - merge-admission-runbook VerJSON/verjson-docs@2b35dadef708edf3aa25eca1e1a44d734cf553cb:agents/merge-admission/README.md [git_commit, available]
  - delivery-workflow VerJSON/verjson-agents@4282f38c82eebda4512a52f84bd2781fe5f96b26:rules/workflow.md [git_commit, available]
  - infrastructure-overview VerJSON/.github@7b483a585df651a8a704b2585213201a8f2f9e36:docs/infrastructure/README.md [git_commit, available]
  - runner-routing VerJSON/.github@7b483a585df651a8a704b2585213201a8f2f9e36:docs/runner-routing.md [git_commit, available]
  - runner-lanes-decision VerJSON/.github@7b483a585df651a8a704b2585213201a8f2f9e36:docs/decisions/0040-runner-lanes-and-admission-axes/README.md [git_commit, available]
  - platform-composition VerJSON/verjson-docs@2b35dadef708edf3aa25eca1e1a44d734cf553cb:architecture/platform-composition/README.md [git_commit, available]
  - capability-catalog VerJSON/verjson-docs@2b35dadef708edf3aa25eca1e1a44d734cf553cb:catalog/packages/README.md [git_commit, available]
  - security-practices VerJSON/verjson-agents@4282f38c82eebda4512a52f84bd2781fe5f96b26:rules/security.md [git_commit, available]
  - security-policy VerJSON/.github@7b483a585df651a8a704b2585213201a8f2f9e36:SECURITY.md [git_commit, available]
  - dependency-principles VerJSON/verjson-docs@2b35dadef708edf3aa25eca1e1a44d734cf553cb:architecture/dependency-principles/README.md [git_commit, available]
  - ownership-boundaries VerJSON/verjson-docs@2b35dadef708edf3aa25eca1e1a44d734cf553cb:architecture/ownership-boundaries/README.md [git_commit, available]
  - decision-placement VerJSON/verjson-docs@2b35dadef708edf3aa25eca1e1a44d734cf553cb:governance/decision-placement/README.md [git_commit, available]
  - agent-message-contracts-decision VerJSON/verjson-agents@4282f38c82eebda4512a52f84bd2781fe5f96b26:docs/decisions/0036-versioned-schema-contracts-for-agent-messages/README.md [git_commit, available]
  - agent-message-contracts-adoption VerJSON/verjson-agents@4282f38c82eebda4512a52f84bd2781fe5f96b26:contracts/agent-messages/adoption.json [git_commit, available]
  - agile-ai-manifesto VerJSON/agile-ai-manifesto@15d91cb19be0b3889165b7a7ca7bb905afbcd831:public/index.html [git_commit, available]
  - tda-review-guide VerJSON/verjson-docs@2b35dadef708edf3aa25eca1e1a44d734cf553cb:governance/technical-design-authority/README.md [git_commit, available]
- gaps: none
