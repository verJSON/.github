# 0514 — Merge authority delegated to an ARB-gated merge app

- **Date:** 2026-12-18
- **Status:** Proposed. This changes merge-gate behaviour and App key custody (sensitive
  class), and its own files are Tier C under Decision 5, so it needs an ARB board and the
  owner's merge. Nothing here is live until the owner completes the one-time steps below.
- **Issue:** [verJSON/verjson-access#90](https://github.com/verJSON/verjson-access/issues/90)
- **Extends:** [ADR 0202](../0202-bind-autonomous-merge-to-independent-review-receipt/README.md),
  [ADR 0257](../0257-merge-admission-requires-the-exact-head-review-receipt/README.md),
  [ADR 0269](../0269-retire-owner-admin-merge-bypass/README.md),
  [ADR 0271](../0271-arb-consensus-is-approval-authority/README.md),
  [ADR 0309](../0309-standing-archive-only-admission-lane/README.md)
- **Follows:** [ADR 0120](../0120-bind-terminal-merge-to-repository-app-token/README.md) (read-only
  decision, then a single-repository merge token) and
  [ADR 0166](../0166-environment-only-app-private-keys/README.md) (environment-only App keys)
- **Related:** [#2283](https://github.com/verJSON/.github/issues/2283) (archive reachability),
  [#1964](https://github.com/verJSON/.github/issues/1964) (agent review identity),
  [#2511](https://github.com/verJSON/.github/issues/2511) (gate App rate limit)
- **Category:** merge authorization (sensitive class)

## Context

ADR 0271 made ARB consensus the approval authority for autonomous merges. The evidence
is already deterministic: Gate R checks an exact-head ADR 0202 receipt, recomputes the
cited slate digest over a chair record archived in this repository, and ADR 0309 admits
the archives themselves.

The last step is not deterministic. Every ARB-approved merge, the archive merges in this
repository included, has been performed by the agent Lightkeeper through a token for the
owner's personal account (`pyousefi`). On 2026-12-18 the owner ruled that this token may
push, open pull requests and comment, but may not merge or approve, and that nothing it
does counts as owner approval (verjson-access#90). Since then every ARB-approved pull
request waits for the owner to press merge, although the owner adds no evidence the gate
has not already checked.

Facts read live on 2026-12-18:

- The organization rulesets on `main` of verJSON/.github are `ai-authorization-arm-required`
  (`20722935`, a `workflows` rule), `core-checks-actions` (`20515822`, `shell-tests`) and
  `merge-admission-required` (`27387670`, `merge-admission` from App `4528902`). The
  served product repositories carry required status checks and the arm `workflows` rule.
  None of them requires an approving review: `main-protection` (`18098028`) stays
  suspended (ADR 0254).
- Every ruleset's bypass list is `OrganizationAdmin` plus Apps `2740`, `4583107` and
  `4693283` (the existing `merge-authorization` App), all `always`.
- The slate of every recent chair record binds `heads: {"<owner>/<repo>#<n>": "<sha>"}`
  and a `status`. Of the 230 archived records, 95 bind heads.

## Decision

1. **A dedicated merge App.** A new GitHub App, `verjson-merge-gate`, owned by the
   organization, merges ARB-approved pull requests. It is not the `merge-authorization`
   App: that App is a bypass actor on every ruleset, and this one must not be.
2. **No bypass, minimal permissions.** The App is on no ruleset's bypass list, so it can
   merge only what the rulesets already admit. Its permissions are exactly Contents
   write, Pull requests write, Checks read, Commit statuses read, Actions read and
   Metadata read. It has no Workflows, Administration, Secrets, Environments, Members or
   Organization permission, so GitHub itself refuses it any pull request that changes a
   workflow file.
3. **Key custody.** The private key lives only in the `merge-gate-app` environment of
   verJSON/.github, whose deployment-branch policy admits `main` alone
   (`config/app-key-roles.json`, role `merge-gate`, `organization_copy: absent`). No
   organization or repository secret, Infisical project, or agent-reachable store holds a
   copy. The owner creates the App and sets the key once; rotation is owner-mediated.
4. **The decision is the existing gates plus three.** `.github/workflows/arb-merge-gate.yml`
   runs `scripts/ci-gate/arb-merge-gate.sh` from a `.gate-trust` checkout of the executing
   workflow revision under a read-only installation token. It admits a head only when:
   - **P** the pull request is open, ready, from the same repository, based on the default
     branch, at the exact head, carries the `arb-merge-ready` request label, and carries
     no hold or DO NOT MERGE label or title;
   - **T** its complete file list, bound to the exact head, touches no Tier C path
     (Decision 5);
   - **M** `scripts/assert-mergeable-head.sh` prints `true` (Gates A, W, B, C and, on a
     promotion-enabled base, R);
   - **R** `scripts/ci-gate/independent-review-receipt.sh` passes, which includes the ADR
     0271 citation check or the ADR 0309 archive-only lane. The gate runs it itself when
     the assertion did not;
   - **L** the lane that admitted the head is one the repository is configured for, and,
     for a cited head, the archived slate binds this repository, pull request and exact
     head, its `status` is `APPROVED` or `ESCALATED_THEN_OWNER_APPROVED`, and the archive
     commit is reachable from verJSON/.github `main`. The last check enforces #2283 for
     this path: a branch commit cannot approve.

   The verification code is reused, not reimplemented. `arb-consensus-citation.sh` gains
   one output-only hook: when `ARB_CITATION_EVIDENCE` names a file, a pass writes which
   lane admitted the head and the verified slate. It changes nothing the script accepts.
5. **Tier C stays owner-merged.** The gate refuses any pull request whose changed or
   renamed-from paths match `tier_c_path_patterns` in `config/arb-merge-gate.json`:
   anything under `.github/` (workflows, actions, CODEOWNERS), composite `action.yml`
   files, rulesets and branch protection, trusted and allowed signers, secrets and
   environment files, Infisical, `.npmrc`, access control and IAM, billing, and release
   configuration. In verJSON/.github only the archive-only lane is served, so the gate
   code, this ADR and every other change to this repository stay owner-merged. Access,
   identity, infrastructure and VPN repositories are not served at all.
6. **Merge.** After the decision admits a head, the job mints a second token scoped to the
   one target repository with Contents and Pull requests write, re-reads the pull request
   for a push, draft or hold, and runs `gh pr merge --squash --match-head-commit <head>`.
   It never uses an admin bypass (ADR 0269) or auto-merge.
7. **Triggers and serialisation.** `arb-merge-gate.yml` is dispatch-only and evaluates one
   pull request at one head. `arb-merge-gate-sweep.yml` runs every fifteen minutes, reads
   each served repository's open, ready pull requests that carry the label (one request
   per repository), and dispatches the oldest candidate per repository, at most
   `max_candidates_per_sweep` in all, from a job that holds `actions: write` and nothing
   else (ADR 0037). Runs for one repository never overlap, so archive merges are
   serialised. A dispatch or label only asks; the gates decide, whoever asks.
8. **Archive index conflicts.** When an admitted archive-only pull request conflicts with
   `main`, the job merges `main` into its branch, requires the only conflict to be the
   generated `docs/decisions/README.md`, rewrites it with the canonical
   `scripts/gen-adr-index.sh`, checks it with `--check`, and pushes the merge commit as a
   fast-forward. It never force-pushes. The new head needs a new receipt, so that run does
   not merge it; a later sweep does.
9. **Rate budget.** The App has its own installation rate limit, separate from the AI
   review App's (#2511). The sweep costs about one request per served repository, and a
   full evaluation about 30 to 60. The job skips an evaluation when fewer than
   `min_rate_limit_remaining` requests are left, so a busy hour defers merges instead of
   starving the gate.

## Ruleset and permission findings

- **No ruleset change is needed.** No ruleset on a served repository requires an approving
  review, so a non-bypass App merges once every required check and required workflow has
  passed, which Gate M already demands. The App must stay off every bypass list.
- If `main-protection` or another reviewer ruleset is re-enabled with required approvals,
  the App can no longer merge there and fails closed. Re-enabling them needs its own
  decision on whether an `arb-consensus` receipt counts (ADR 0202 interim state).
- Repositories with a `pull_request` rule (verjson-docs, verjson-email) are left out of
  the served list until that rule is read against the App.
- `config/app-role-custody-inventory.json` follows the verjson-ci provisioning catalog's
  required role cohort and is not changed here; adding `merge-gate` to the catalog is a
  follow-up in verjson-ci.

## One-time owner steps

Each step is the owner's, because each creates an identity, a key or an environment.
None is done by an agent.

1. Create the App:
   <https://github.com/organizations/verJSON/settings/apps/new?name=verjson-merge-gate&description=ARB-gated%20merge%20(ADR%200514)&url=https%3A%2F%2Fgithub.com%2FverJSON%2F.github%2Ftree%2Fmain%2Fdocs%2Fdecisions&public=false&webhook_active=false&contents=write&pull_requests=write&checks=read&statuses=read&actions=read&metadata=read>
2. Generate a private key on the App's page, then install it at
   <https://github.com/apps/verjson-merge-gate/installations/new> on the served
   repositories only: verJSON/.github, toquorum, verjson-ai, verjson-cli,
   verjson-consent, verjson-editor and verjson-observability.
3. Create the main-only environment, store the key from the downloaded file through
   stdin, set the client ID shown on the App page, and delete the file. One command per
   line:

   ```sh
   gh api -X PUT repos/verJSON/.github/environments/merge-gate-app -F "deployment_branch_policy[protected_branches]=false" -F "deployment_branch_policy[custom_branch_policies]=true"
   gh api -X POST repos/verJSON/.github/environments/merge-gate-app/deployment-branch-policies -f name=main -f type=branch
   gh secret set MERGE_GATE_APP_PRIVATE_KEY --repo verJSON/.github --env merge-gate-app < ~/Downloads/verjson-merge-gate.*.private-key.pem
   gh variable set MERGE_GATE_CLIENT_ID --repo verJSON/.github --env merge-gate-app --body "<client ID from the App page>"
   rm ~/Downloads/verjson-merge-gate.*.private-key.pem
   ```

   The App must not be added to any ruleset's bypass list.

## Consequences

- ARB-approved, non-Tier-C pull requests merge without the owner and without any agent
  holding merge authority. The audit log names `verjson-merge-gate[bot]`, never the owner.
- **The ARB process becomes the trust root.** The gate checks that a chair record exists,
  is archived on `main`, and binds the exact head. It cannot check that a board really
  ran. Until ADR 0309 archives and ADR 0202 receipts are published by an identity other
  than the agent that runs the boards (verjson-access#90, #1964), an agent that fabricates
  a chair record and its archive could approve its own change. Tier C exclusion, the
  served-repository list, the missing Workflows permission and the per-merge audit trail
  bound that risk; seat-signed ledgers would remove it and are a follow-up.
- **Receipt publisher after verjson-access#90.** The receipt verifier admits only a
  maintain/admin `User`. When Lightkeeper moves to its own GitHub App identity, it can no
  longer publish a receipt that passes, so the gate fails closed until the publisher
  identity is decided (a machine user, or an amendment that admits a named App publisher).
- The owner keeps every Tier C merge and can stop the App at once by disabling the
  workflow, removing the environment secret or uninstalling the App.

## Non-goals

- Changing any ruleset, bypass list, CODEOWNERS file or reviewer ruleset.
- Changing what the receipt or citation verifiers accept.
- Merging Tier C changes, or anything in verJSON/.github beyond ADR 0309 archives.

## Verification

- `scripts/ci-gate/arb-merge-gate.test.sh` exercises every gate against stubs: each hold,
  Tier C path and rename, incomplete or foreign file lists, assertion refusal and fault,
  the receipt fallback, slate head, pull request and status binding, an archive commit
  off `main`, lane and repository mismatches, and the real citation verifier's evidence.
  It also fails if the workflow names an admin bypass or auto-merge.
- `scripts/ci-gate/app-client-id-policy.test.py`, `scripts/workflow-checkout-isolation.test.py`
  and `scripts/ci-gate/runner-routing-policy.test.sh` hold the two workflows to the
  repository's client-ID guard, scheduled-checkout and fixed-hosted-selector contracts.
- `scripts/ci-gate/app-key-environment.test.py` holds the new key to its main-only
  environment and the keyless policy preflight.
