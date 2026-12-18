# 0249 — Temporarily hold autonomous terminal merges

- **Date:** 2026-10-29
- **Status:** Accepted
- **Issue:** [#1945](https://github.com/verJSON/.github/issues/1945)
- **Category:** merge authorization and protected-branch authority

## Context

The existing terminal promotion uses an App with bypass authority. Removing the
`--admin` flag alone cannot establish that a merge respects the repository's
rulesets. Exact-head and local base checks also do not bind the eventual merge
to an unchanged base. Candidate admission and independently trusted agent
identity remain unresolved.

## Decision

Temporarily remove token minting and terminal merge from this canonical workflow;
its terminal step invokes a fail-closed helper from the immutable verifier checkout
without a merge credential. The legacy merge key remains in the confinement audit
for previously pinned callers. A promotion reports failure and cannot report
or clean up as a successful merge. Restore autonomous delivery only through a
separately reviewed decision establishing non-bypass admission and its evidence.

This change affects callers that adopt a contract revision containing it. It
does not alter previously pinned callers, existing App installations or bypass
permissions, ordinary GitHub merges, or live rulesets. It does not establish
candidate admission or claim that a merge queue or independent agent identity
is deployed. Deployment requires independently verified caller adoption and
ruleset and identity evidence.

## Amendment 2026-12-18 — Lift the hold behind non-bypass admission (verjson-access#90)

**Status of this amendment:** Proposed. It needs an ARB board and the owner's merge.

**What.** The terminal promotion again mints the existing `merge-authorization` App
token (exact repository, Contents and Pull requests write) and merges, but only after
`scripts/assert-mergeable-head.sh` prints `true` for the exact head. That assertion runs
in the same step that revalidates the ADR 0202 receipt, and before any token is minted.
The merge is `gh pr merge --squash --match-head-commit` with no admin flag. Every
existing check stays in place: the arm receipt, the `ai-merge` authority, the exact-head
App approval, required checks, holds, the live base, and the receipt with its ADR 0271
citation. The job adds `statuses: read`, which the assertion needs. The caller generator
and the retry workflow's `promote` job grant it, so an adopter re-pins by regenerating
its caller. The arm's caller bootstrap (`gate-rearm.yml`) gains a `statuses` template
epoch at `b83a131a644eaf6d352e121645527e5b4b5bc358`, the commit that changed the
template, so it recognises a stale caller moving to the new template. That boundary must
stay reachable from `main`: **land this change with a merge commit, not a squash.** The
bootstrap change takes effect when the owner re-pins ruleset `20722935` to the merged
`gate-rearm.yml`.

**Why.** This ADR held the path "until a separately reviewed decision establishing
non-bypass admission and its evidence". That decision now exists. ADR 0269 Decision 2
allows autonomous merges through the merge App under ruleset bypass "only after
`scripts/assert-mergeable-head.sh` prints `true` for the exact head (Gates A, W, B, C,
and R where applicable) and ADR 0202 independent-review evidence is bound". #1945 closed
on 2026-11-18, with the `merge-admission` producer and ruleset `27387670` live (ADR
0260). The hold was never lifted. Since the owner ruled on 2026-12-18 that the agent's
owner-account token may not merge (verjson-access#90), every ARB-approved pull request
reaches this step and stops. Live examples: toquorum run 50250817460 and verJSON/.github
run 50326701605 both passed authorization and failed only at the hold.

**Residual race.** This ADR's context noted that exact-head and local base checks
do not bind the eventual merge to an unchanged base. The terminal helper rereads the
pull request and the live default-branch ref immediately before the merge, and refuses
a base that moved after authorization (`terminal-base-race.test.py`). A base move after
that last read remains possible, because GitHub has no merge mutation that pins the
base. This is the residual window ADR 0202 already records. Required status checks
here are not strict, so the native merge path has the same property.

**Unchanged.** The App's bypass-actor status, every ruleset, and the receipt and citation
verifiers. Callers pinned before this amendment keep the behaviour of the revision they
pin.

**Known exposure this closes.** verJSON/verjson-ai pins the reusable workflows at
`d112b30f` (2026-11-12), before this ADR's hold. At that pin the terminal step still
mints the merge App token and runs `gh pr merge --admin`. It fires for a ready, unheld
verjson-ai pull request at an exact head once all of these hold:

- the AI review authorises it under `ai-merge`, with the App's approval at that head;
- the five declared required checks succeed (`ci / eligibility`, `ci / build-test`,
  `type-surface-contract`, `changelog-contract`, `changelog / validate`);
- an ADR 0202 receipt marker exists from a maintain/admin account. That pin predates
  the ADR 0271 citation check, so no ARB citation is needed.

It then admin-merges, past Gates W, B and C. Re-pinning verjson-ai's callers to this
revision closes that path. verjson-editor's pin (`f0e534af`, 2026-10-15) fails earlier,
at its canonical-repository identity check, and cannot merge.

**Archive lane.** ADR 0309 archive pull requests in this repository get a neutral AI
review authorization (the no-model lane), so `dispatch-merge` never starts their terminal
promotion. The proposed path, not built here, has two parts:

1. The trusted gate's classifier records an exact-head deterministic authorization when
   `arb-consensus-citation.sh`'s archive-only lane accepts the head.
2. Promotion then runs through this same terminal path: receipt, admission assertion and
   merge App.

A separate merge path would duplicate the credential and admission logic this pipeline
already holds.
