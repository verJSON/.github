# 0386 — Adopt the explicit public event policy

- **Date:** 2026-12-06

Status: **Accepted** — effective only with ARB consensus under [ADR 0271](../0271-arb-consensus-is-approval-authority/README.md) at this record's merge head. Live application happens only within a window the owner approves under decision 3. Gate W cannot admit this record's own pull request until a policy set is applied. So the balloted head is the merge head: application under decisions 3–5 follows consensus at that head, and the merge follows application. This record adopts [ADR 0380](../0380-explicit-public-event-policy-candidate/README.md)'s candidate B as permanent repository policy and supersedes:
- ADR 0380's Proposed status;
- [ADR 0377](../0377-github-public-trusted-event-policy/README.md)'s two-policy construction;
- the receipt procedures of ADR 0377 and [ADR 0379](../0379-github-public-trusted-event-policy-delta/README.md) (ADR 0379's six-path and same-fragment receipt; ADR 0380 line 25).

None of those records is edited. Part of [#2359](https://github.com/verJSON/.github/issues/2359).

## Context

GitHub began enforcing its default public-repository block on `pull_request_target` on 2026-12-02. Ruleset 20722935 (`ai-authorization-arm-required`, organization level) requires `.github/workflows/gate-rearm.yml` on every repository whose `verjson-core-checks` property is `enforced`. That required run is sourced from `verJSON/.github` at pin `24db445f`. Two of those repositories are public, so the default policy applies to them:

| Repository | Effect since enforcement |
| --- | --- |
| `verJSON/.github` | Every required `gate-rearm` run fails at startup, so Gate W refuses every PR (e.g. run 47429227288; #2363–#2367 are queued). |
| `verJSON/verjson-git-runners` | `gate-rearm` and `merge-admission-trigger` have failed at startup since 2026-12-04T04:01Z, so Renovate PRs #276, #277 and #284 cannot be admitted. |

Private repositories are unaffected: the default applies only to public repositories.

Two owner-authorized temporary trials of candidate B ran on `verJSON/.github`. Each applied C, then G, then M. Each was rolled back M, G, C with HTTP 204 deletions, and the parent-inclusive inventory was verified empty afterwards.

| | Trial 1 (PR #2362), 2026-12-04 | Trial 2 (PR #2361), 2026-12-05 |
| --- | --- | --- |
| Policy IDs C, G, M | 23432, 23436, 23440 | 23647, 23649, 23650 |
| Present (UTC) | 20:40 – 20:58 | 00:13 – 00:23 |
| Required Gate W run | [47422809554](https://github.com/verJSON/.github/actions/runs/47422809554) `success` | [47453324765](https://github.com/verJSON/.github/actions/runs/47453324765) `success`; #2361 merged as `4174023` |
| Omitted path while C present | [47422096163](https://github.com/verJSON/.github/actions/runs/47422096163) (`ai-review-lifecycle-rearm.yml`, `edited`): `startup_failure`, zero jobs | not stimulated |

**Payload checks.** For each create, GitHub answered HTTP 201, and the SHA-256 of the request body equalled the payload hash. For C, the readback's conditions and rules deep-equalled the payload.

**Required-workflow match.** In both trials, the repository path condition matched the organization-required run of `gate-rearm.yml`.

**No omitted-path jobs.** No omitted-path `pull_request_target` workflow ran a job while the policies were present. All 157 runs between 2026-12-04T20:30Z and 2026-12-05T01:00Z were checked.

**Attribution of the denial to C.** Run 47422096163 was denied with "Event 'pull_request_target' is not allowed to trigger Actions workflows". That is the configured-policy wording. Runs with no policy present (e.g. 47454689494) show the default wording instead: "GitHub restricts `pull_request_target` on public repositories by default…".

The diagnostic names no policy ID, so attribution to C rests on elimination:
- At 20:44 the parent-inclusive inventory held exactly C, G and M.
- Of those three, only C's conditions cover the lifecycle path.
- In the earlier two-policy run 47394046983, G and M alone did not deny that path.

GitHub Support ticket #5102208 has no recorded reply.

## Decision

1. **Policies.** Each public repository under ruleset 20722935 carries exactly three repository Actions policies:
   - **G** — allow only `pull_request_target` and `workflow_call` for `.github/workflows/gate-rearm.yml`.
   - **M** — allow only `pull_request_target` and `pull_request_review` for `.github/workflows/merge-admission-trigger.yml`.
   - **C** — for every other workflow path (`~ALL` excluding the two paths above), allow the 35 documented events other than `pull_request_target`.

   G and M are the trial payloads byte for byte. C is the trial payload with only its `name` changed, from `CANDIDATE ONLY: explicit non-trusted-path event restriction` to `Explicit non-trusted-path event restriction`. Its conditions, rules, enforcement and event list are unchanged. The exact payloads and their SHA-256 values are in *Payloads* below. Each hash is over the raw file bytes: two-space JSON with one trailing LF.

2. **Scope.**
   - `verJSON/.github` goes first.
   - `verJSON/verjson-git-runners` follows only after `.github` is verified under decision 4. That happens in its own run of decisions 3–5, in the same approved window or a later one.
   - In `verjson-git-runners`, the required `gate-rearm` run is sourced from `verJSON/.github` at pin `24db445f`. Whether G matches that cross-repository required run is unproven until that repository's own verification passes. If verification fails, the repository stays rolled back.
   - Both repositories carry their own `merge-admission-trigger.yml` at the path M names.
   - Any repository that later becomes public and `enforced` follows decisions 3–5 in its own window, before or with that transition.
   - A repository that leaves scope keeps its policies until a reviewed removal.

3. **Application procedure.** This runs only within a window the owner approves. The approval names:
   - the repository;
   - the UTC window;
   - one exclusive operator, who is the only party allowed to write Actions policies during the window;
   - a distinct recovery owner, with rollback authority only;
   - the Administration credential used;
   - these payload hashes.

   Per repository:
   1. **Preflight.** Record a full preimage: the parent-inclusive inventory (`GET /repos/{owner}/{repo}/actions/policies?has_parents=true`), the general Actions permissions, ruleset 20722935, and the triggers of every `pull_request_target` workflow in the repository. Proceed only if the inventory is empty. Any other state stops the procedure with no writes and goes to the owner. Existing policies are neither adopted nor duplicated.
   2. **Create.** Create C, then G, then M, once each, and record each returned ID. Read each one back by ID and deep-compare its name, enforcement, conditions and rules with the payload.
   3. **Guarded rollback.** This runs on any failed, uncertain or mismatched create, and wherever this record calls for a rollback.
      - Make no further creates.
      - Delete the owned M, then the owned G, confirming HTTP 404 on a GET for each.
      - Re-read the inventory.
      - Delete the owned C only if C is then the only policy present and still matches its payload. Otherwise keep C and stop for the owner (ADR 0380 line 31).
      - Never retry, and never delete or adopt a policy by name.

4. **Verification.** A policy set stays only if all of the following hold within the window. They must come from one pull request at one exact head, and that head must receive a genuine `synchronize` commit, or an `opened` or `reopened` event. Body edits, empty commits, replays, labels and draft toggles do not count.
   - **Positive.** A successful required `gate-rearm` run on that head; record its `workflow_url` and source repository. A successful `merge-admission-trigger` run on that head. A merge-admission evaluation on that head that gets past Gate W.
   - **Negative witness.** A genuine, factual body edit (`edited`) starts `ai-review-lifecycle-rearm.yml`, which fails at startup with zero jobs and the configured-policy denial wording.
   - **Run inventory.** Every omitted-path `pull_request_target` run in the window is listed. If any of them ran a job, that is a stop condition.

   For `.github`, the verifying commit is the next factual update of an already queued PR. For `verjson-git-runners`, it is a Renovate update of a queued PR. A result still missing at the end of the window counts as failed, and the guarded rollback runs before the window closes.

5. **Stop conditions.** From the first create until verification completes, the operator or the recovery owner runs the guarded rollback immediately if:
   - any omitted-path `pull_request_target` workflow runs a job;
   - the inventory drifts from the three owned IDs, or a payload changes under an owned ID;
   - the operator is lost.

   After verification, the repository owner runs the same guarded rollback on any omitted-path job, or on drift in IDs or payloads. Spend is governed by the existing paid-arm disclosure, not by this list.

## Consequences

- **Gates restored.** Gate W and merge admission work again on both public repositories.
- **Evidence.** Each application's evidence is recorded in a new NEXT fragment with `refs: 2359`, on its own pull request. #2359 closes once both repositories are verified and that evidence has landed.
- **Other workflows stay blocked.** All other `pull_request_target` workflows in these two repositories remain blocked by C's conditions. Only `ai-review-lifecycle-rearm` was observed denied under C. `ai-review-label-rearm` and `ai-post-merge` were not exercised, so their denial follows from C's conditions, not from observation. This matches the default that GitHub now enforces. Restoring any of them needs its own decision.
- **Event list maintenance.** C allows a closed list of 35 events, so any event GitHub adds later is denied to every non-trusted workflow until the list changes. The same applies to the event lists of G and M.
  - The repository owner owns these lists. A change is a new reviewed payload under this record's procedure.
  - The lists are checked against GitHub's event documentation whenever a new event is documented, and at least each quarter.
  - Each preflight also re-checks that the two trusted workflows' triggers are still covered by G and M.
- **Drift.** The three IDs and hashes per repository are recorded at application. The repository owner runs a read-only comparison of the live inventory to those hashes each quarter, and after any Actions-policy or ruleset change. Automating this is follow-up work, not part of this decision.
- **Residual risks.**
  - Attribution of the denial to C rests on elimination and GitHub's documented precedence, not on a policy ID (see *Context*).
  - Behaviour in `verjson-git-runners` is untested until its own verification passes.
  - G restores the privileged required `gate-rearm` at the ruleset's pin `24db445f`, which is behind `main`.
  - Monitoring is not a spend cap.
- **Accounting.** The owner authorized this review on 2026-12-06 as a new decision with at most two ARB rounds. The round accounting for ADRs 0377, 0379 and 0380 stays closed and unchanged.

## Payloads

### G — SHA-256 `ff1ace02a34cccd46f2c4bffe693bbc451668cb5895e641bfd9168d60f69fa60`

```json
{
  "name": "Trusted base event exception: gate-rearm.yml",
  "enforcement": "active",
  "conditions": {
    "workflow_path": {
      "include": [
        ".github/workflows/gate-rearm.yml"
      ],
      "exclude": []
    }
  },
  "rules": [
    {
      "type": "restrict_action_events",
      "parameters": {
        "allowed_events": [
          "pull_request_target",
          "workflow_call"
        ]
      }
    }
  ]
}
```

### M — SHA-256 `517aff20edf530c348d90c08a35698188a4b07f94f9aa4fad9ce86fc7cc64cc9`

```json
{
  "name": "Trusted base event exception: merge-admission-trigger.yml",
  "enforcement": "active",
  "conditions": {
    "workflow_path": {
      "include": [
        ".github/workflows/merge-admission-trigger.yml"
      ],
      "exclude": []
    }
  },
  "rules": [
    {
      "type": "restrict_action_events",
      "parameters": {
        "allowed_events": [
          "pull_request_target",
          "pull_request_review"
        ]
      }
    }
  ]
}
```

### C — SHA-256 `eb289d933983891149599e4eff907dfcf4712b95f0d73ddbb8e528802b393379` (trial payload `d70489272bd08f1a51683b31eddc37dd45ab07d9ea0f6d38096b377e8de7baa3`)

```json
{
  "conditions": {
    "workflow_path": {
      "exclude": [
        ".github/workflows/gate-rearm.yml",
        ".github/workflows/merge-admission-trigger.yml"
      ],
      "include": [
        "~ALL"
      ]
    }
  },
  "enforcement": "active",
  "name": "Explicit non-trusted-path event restriction",
  "rules": [
    {
      "parameters": {
        "allowed_events": [
          "branch_protection_rule",
          "check_run",
          "check_suite",
          "create",
          "delete",
          "deployment",
          "deployment_status",
          "discussion",
          "discussion_comment",
          "fork",
          "gollum",
          "image_version",
          "issue_comment",
          "issues",
          "label",
          "merge_group",
          "milestone",
          "page_build",
          "project",
          "project_card",
          "project_column",
          "public",
          "pull_request",
          "pull_request_review",
          "pull_request_review_comment",
          "push",
          "registry_package",
          "release",
          "repository_dispatch",
          "schedule",
          "status",
          "watch",
          "workflow_call",
          "workflow_dispatch",
          "workflow_run"
        ]
      },
      "type": "restrict_action_events"
    }
  ]
}
```
