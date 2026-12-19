# 0514 — Restore the terminal merge behind non-bypass admission

- **Date:** 2026-12-18
- **Status:** Accepted on Architecture Review Board approval (run `arb-dg2520-r1`). Its chair record is archived in this repository and cited at the merge head.
- **Issue:** [#1945](https://github.com/verJSON/.github/issues/1945), [verJSON/verjson-access#90](https://github.com/verJSON/verjson-access/issues/90)
- **Supersedes:** [ADR 0249](../0249-temporary-autonomous-merge-hold/README.md)
- **Extends:** [ADR 0269](../0269-retire-owner-admin-merge-bypass/README.md) Decision 2, [ADR 0202](../0202-bind-autonomous-merge-to-independent-review-receipt/README.md), [ADR 0271](../0271-arb-consensus-is-approval-authority/README.md)
- **Closes for this path:** [#2283](https://github.com/verJSON/.github/issues/2283) (archive reachability)
- **Category:** merge authorization (sensitive class)

## Context

ADR 0249 held the autonomous terminal merge "until a separately reviewed decision establishing non-bypass admission and its evidence". That evidence now exists:

- ADR 0269 Decision 2 allows autonomous merges through the merge App under ruleset bypass "only after `scripts/assert-mergeable-head.sh` prints `true` for the exact head (Gates A, W, B, C, and R where applicable) and ADR 0202 independent-review evidence is bound".
- #1945 closed on 2026-11-18, and the `merge-admission` producer and ruleset `27387670` are live (ADR 0260).

Nobody lifted the hold. On 2026-12-18 the owner ruled that the agent's owner-account token may not merge (verjson-access#90). From then on, every ARB-approved pull request has stopped at this step. Two runs that passed authorization and the receipt and failed only at the hold: toquorum run 50250817460 and verJSON/.github run 50326701605. The owner directed that the existing merge App and pipeline be used, not a new App.

## Decision

1. **Merge only after admission.** The terminal promotion mints the existing `merge-authorization` App token again (exact repository, Contents and Pull requests write) and merges with `gh pr merge --squash --match-head-commit`, with no admin flag. The step that revalidates the ADR 0202 receipt emits the authorization the mint depends on, and only once all three of these hold, in this order:
   1. `scripts/assert-mergeable-head.sh` exits 0 and its last line is `true` for the exact head.
   2. `scripts/ci-gate/terminal-rule-scope.sh` confirms that the base ref carries only rule kinds the assertion evaluates (`required_status_checks`, `workflows`) or kinds that constrain only pushes (`deletion`, `non_fast_forward`, `creation`, `required_linear_history`). A `required_status_checks` rule with `strict_required_status_checks_policy: true` (branch must be up to date) is out of scope too, because the assertion does not evaluate freshness against the base. An empty or malformed rules response is unanswered, never an empty rule list. The App bypasses rulesets, so a `pull_request`, `merge_queue`, `required_signatures`, `required_deployments`, `code_scanning`, commit-message or any other rule kind would be merged around without evaluation. The App therefore does not merge there.
   3. Every existing check still passes: the arm receipt, `ai-merge` authority, the App's exact-head approval, declared required checks, holds, the live base, and the receipt.
2. **An approving archive on `main`, about this pull request.** `arb-consensus-citation.sh` accepts a citation only when all of these hold:
   - **Approving status.** The archived slate's `status` is an approving board outcome: `APPROVED`, `APPROVED_WITH_CONSTRAINTS` or `ESCALATED_THEN_OWNER_APPROVED`.
   - **Known verdict fields agree.** `merge_decision` is `APPROVED` or `APPROVED_AT_EXACT_HEAD`, `ledger_status` and `board_status` are approving, `board_consensus`, `supermajority_met` and `run_state_verified` are `true`, `validator_status` is `APPROVED`, `kind_a_blocking` is empty, `next_action` leads to a merge, and no `subjects[]` entry records a refusing `merge_decision` or a `decision` other than `eligible` or `conditionally_eligible`. `delivery_conditions_clear` and `custody` describe delivery readiness after the merge, which an architecture approval does not establish, so they do not gate it. A slate can record `status: APPROVED` beside a verdict that refuses the merge, as `0343-verjson-cli-440-rotate-seal-delivery-arb` does.
   - **The subject is this pull request at this head.** Either `heads` maps `<owner>/<repo>#<n>` to the exact head, or `pr` is `<owner>/<repo>#<n>` and `head` is the exact head. Digest and run id only identify the record. Without this binding, any approving record on `main` could be replayed on an unrelated pull request.
   - **Reachable from `main`.** The archive commit is an ancestor of verJSON/.github `main`. The check resolves the branch tip through `git/ref/heads/main`, so a tag named `main` cannot stand in for it, and accepts `compare/<archive>...<tip>` when it is `ahead` or `identical`. The record must also be present with the same content at that tip. A record later corrected on `main` is refused. One that a merged branch added and then removed cannot be read there, which leaves Gate R unanswered and blocks the merge. Before this, a self-consistent record on any branch commit satisfied Gate R. That was harmless only while the hold stood.

   The merge-admission sweep fingerprint resolves the same branch tip and records each cited record's blob there, or its absence. A cited path outside `docs/decisions/<adr>/arb-record.md` is refused by the citation and left unfingerprinted. A record corrected, removed or newly landed on `main` therefore re-evaluates the head instead of keeping a stale verdict.

   A failed read is unanswered (exit 3), never a pass. Archived records that carry no approving `status` or no subject binding can no longer be cited (older slate formats lack them). A pull request that relied on one needs a new board. A verdict field this check does not know is not consulted. A new slate format that adds one needs this check extended before it can refuse through that field.
3. **Permissions.** The terminal job, the retry workflow's `promote` job and generated callers grant `statuses: read`, which the assertion reads. The mint still requests exactly Contents and Pull requests write.
4. **Adoption.** The arm's caller bootstrap (`gate-rearm.yml`) renders the privileged and retry callers in two epochs:
   - a `base` epoch, boundary `0bc98a81b6f42744d23ec1cc9af8e7053d324bf8`;
   - a `statuses` epoch, boundary `b83a131a644eaf6d352e121645527e5b4b5bc358`, the commit that changed the template.
   It chooses an epoch by whether the stale and contract revisions descend from those boundaries, so a stale caller can move to the new template. A revision that descends from neither is refused. The `statuses` boundary must stay an ancestor of `main`, so this change lands with a merge commit, not a squash. After a squash the re-pinned bootstrap would refuse every privileged-caller move: that fails closed, but blocks adoption. The bootstrap change takes effect when the owner re-pins ruleset `20722935` to the merged `gate-rearm.yml`.

## Accepted residual risks

- **Base race.** The terminal helper rereads the pull request and the live default-branch ref immediately before the merge, and refuses a base that moved after authorization (`terminal-base-race.test.py`). A move after that last read remains possible, because GitHub has no merge mutation that pins the base. This is the window ADR 0202 records. Required status checks are not strict, so the native path behaves the same way.
- **Check-state race.** The assertion is a snapshot. A required workflow re-run on the same head that turns red between the assertion and the merge is not re-read. The helper re-reads the pull request and the base, not the checks. The window is the token mint plus one read. Closing it would need a second assertion inside the helper, which this decision does not add.
- **Liveness.** A head whose non-required runs are still pending fails the assertion and the promotion job fails red. It does not merge. Recovery is to re-run the failed promotion job once those runs finish, or wait for the next `ai-promotion-retry` trigger. Nothing merges on a pending head.
- **Trust root.** Gate R proves that an approving chair record is archived on `main`. It does not prove that a board ran. The archive lane (ADR 0309) admits records on the receipt reviewer's check. Until receipts and archives are published by an identity other than the agent that runs the boards (verjson-access#90, #1964), the ARB process itself is the trust root.

## Known exposure outside this change

verJSON/verjson-ai pins the reusable workflows at `d112b30f` (2026-11-12), which is before ADR 0249's hold. Its `merge-app` environment holds `MERGE_APP_PRIVATE_KEY` (read live on 2026-12-19). At that pin the terminal step mints the merge App token and runs `gh pr merge --admin`. For a ready, unheld verjson-ai pull request at an exact head, it fires once all of these hold:

- the AI review authorises it under `ai-merge`, with the App's approval;
- its five declared required checks succeed;
- an ADR 0202 marker exists from a maintain/admin account. No ARB citation is needed, because that pin predates the citation check.

It then admin-merges, past Gates W, B and C.

This exposure existed before this change and is not closed by it. It closes when verjson-ai's callers are re-pinned to a revision containing this decision. Until then, the interim control is that the delivery agent posts no ADR 0202 receipt on a verjson-ai pull request. verjson-editor's pin (`f0e534af`) fails earlier, at its canonical-repository identity check.

## Not decided here

- **Archive-lane promotion.** ADR 0309 archive pull requests receive a neutral AI review authorization, so `dispatch-merge` never promotes them. The proposed shape is an exact-head deterministic authorization when the archive-only lane accepts the head, then this same terminal path. That would be a no-model authorization leading to an App merge, a sensitive-class change that needs its own ADR and board.
- Retiring the merge App's bypass-actor status (#1964).

## Verification

- `native-automerge.test.sh`: the merge is refused when admission refuses or does not end in `true`, accepted after leading warnings, and refused for an unmodelled rule kind. No merge call is made in any refusal.
- `terminal-merge-app-token.test.py`: the receipt step authorizes only after the receipt, the assertion and the rule-kind check, in that order. Mutations that authorize early or drop the rule-kind check are rejected.
- `terminal-rule-scope.test.sh`: admitted and refused rule kinds, malformed and unreadable rules, and branch encoding.
- `assert-mergeable-head.review-receipt.test.sh` refuses each of these:
  - a branch-only archive commit, an unreadable main tip or comparison, and a main tip that is not a commit;
  - a non-approving status, `merge_decision`, `ledger_status`, `board_consensus` or `kind_a_blocking`;
  - a slate about another head, another pull request, or no subject.

  It accepts the `pr`/`head` subject form.
- `terminal-base-race.test.py`, `review-caller-bootstrap.test.py` (both epochs render exactly the generator at each revision), `privileged-merge-caller-contract.test.sh`, `post-merge-cleanup.test.py`, `settable-value-guards.test.py`, `merge-admission-fingerprint.test.sh` (the comparison is declared monotone).
