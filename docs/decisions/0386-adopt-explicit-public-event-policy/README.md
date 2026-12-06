# 0386 — Adopt the explicit public event policy

- **Date:** 2026-12-06

Status: **Proposed** — pending ARB consensus under [ADR 0271](../0271-arb-consensus-is-approval-authority/README.md) and the owner's separate approval of a concrete application window. On acceptance, this record adopts [ADR 0380](../0380-explicit-public-event-policy-candidate/README.md)'s candidate B as permanent repository policy and supersedes ADR 0380's Proposed status and [ADR 0377](../0377-github-public-trusted-event-policy/README.md)'s two-policy construction. Neither earlier record is edited. Part of [#2359](https://github.com/verJSON/.github/issues/2359).

## Context

GitHub began enforcing its default public-repository block on `pull_request_target` on 2026-12-02. Ruleset 20722935 (`ai-authorization-arm-required`, organization level) requires `.github/workflows/gate-rearm.yml` on every repository whose `verjson-core-checks` property is `enforced`. Two of those repositories are public, so the default policy applies to them:

| Repository | Effect since enforcement |
| --- | --- |
| `verJSON/.github` | Every required `gate-rearm` run fails at startup; Gate W refuses every PR (e.g. run 47429227288, and #2363–#2367 queued). |
| `verJSON/verjson-git-runners` | `gate-rearm` and `merge-admission-trigger` fail at startup since 2026-12-04T04:01Z; Renovate PRs #276, #277 and #284 cannot be admitted. |

Private repositories are unaffected: the default applies only to public repositories.

Two owner-authorized temporary trials of candidate B ran on `verJSON/.github`. Each applied C, then G, then M; each was rolled back M, G, C with HTTP 204 deletions and a verified empty parent-inclusive inventory.

| | Trial 1 (PR #2362), 2026-12-04 | Trial 2 (PR #2361), 2026-12-05 |
| --- | --- | --- |
| Policy IDs C, G, M | 23432, 23436, 23440 | 23647, 23649, 23650 |
| Present (UTC) | 20:40 – 20:58 | 00:13 – 00:23 |
| Required Gate W run | [47422809554](https://github.com/verJSON/.github/actions/runs/47422809554) `success` | [47453324765](https://github.com/verJSON/.github/actions/runs/47453324765) `success`; #2361 merged as `4174023` |
| Omitted path while C present | [47422096163](https://github.com/verJSON/.github/actions/runs/47422096163) (`ai-review-lifecycle-rearm.yml`, `edited`): `startup_failure`, zero jobs | not stimulated |

GitHub accepted each payload with HTTP 201 and served it back byte-for-byte. The repository path condition matched the organization-required run of `gate-rearm.yml` in both trials. No omitted-path `pull_request_target` workflow ran a job while the policies were present (all 157 runs between 2026-12-04T20:30Z and 2026-12-05T01:00Z checked).

The denial of run 47422096163 reads "Event 'pull_request_target' is not allowed to trigger Actions workflows". That is the configured-policy wording, not the default-policy wording ("GitHub restricts `pull_request_target` on public repositories by default…") seen on runs with no policy present (e.g. 47454689494). GitHub documents that the default does not apply where a configured policy applies. The diagnostic names no policy ID, so attribution to C rather than another configured policy rests on that one observation; GitHub Support ticket #5102208 has no recorded reply.

## Decision

1. **Policies.** Each public repository under ruleset 20722935 carries exactly three repository Actions policies:
   - **G** — allow only `pull_request_target` and `workflow_call` for `.github/workflows/gate-rearm.yml`.
   - **M** — allow only `pull_request_target` and `pull_request_review` for `.github/workflows/merge-admission-trigger.yml`.
   - **C** — for every other workflow path (`~ALL` excluding the two paths above), allow the 35 documented events other than `pull_request_target`.

   G and M are the trial payloads byte for byte. C is the trial payload with only its `name` changed from `CANDIDATE ONLY: explicit non-trusted-path event restriction` to `Explicit non-trusted-path event restriction`; its conditions, rules, enforcement and event list are unchanged. Exact payloads and SHA-256 values (raw file bytes, two-space JSON, one trailing LF) are in *Payloads* below.

2. **Scope.** `verJSON/.github` first. `verJSON/verjson-git-runners` only after `.github` is verified under decision 4, in a separate step of the same approved window or a later one. Both repositories carry their own `gate-rearm.yml` and `merge-admission-trigger.yml` at the paths G and M name. Any repository that later becomes public and `enforced` gets the same three policies before, or in the same change as, that transition.

3. **Application procedure.** Only within a window the owner approves, naming the operator, the UTC window and these payload hashes. Per repository:
   1. Fresh preflight. Record the parent-inclusive inventory (`GET /repos/{owner}/{repo}/actions/policies?has_parents=true`), general Actions permissions, and ruleset 20722935. Proceed only if the inventory is empty or holds exactly these three payloads.
   2. Create C, then G, then M, once each. Record each returned ID. Read each back by ID and compare it to the payload. No retry after an uncertain response, and no adoption of an existing policy by name.
   3. On any mismatch or ambiguity, roll back M, G, C by owned ID only.

4. **Verification.** A policy set stays only after a genuine pull-request event (a real commit or factual body update, not an empty commit, replay, label or draft toggle) produces:
   - a successful required `gate-rearm` run on that head;
   - a successful `merge-admission-trigger` run;
   - a merge-admission evaluation that reaches past Gate W.

   For `.github` the event is the next factual update of an already queued PR. For `verjson-git-runners` it is a Renovate update of a queued PR. A failed or absent verification rolls back that repository.

5. **Stop conditions (immediate rollback).**
   - Any omitted-path `pull_request_target` workflow runs a job.
   - Inventory drift from the three owned IDs.
   - Unexpected spend on a provider or model.
   - Loss of the operator.

## Consequences

- Gate W and merge admission work again on both public repositories. #2359 closes once both repositories are verified and the evidence is archived.
- All other `pull_request_target` workflows in these two repositories stay blocked, including `ai-review-label-rearm`, `ai-review-lifecycle-rearm` and `ai-post-merge`. That matches the default the provider now enforces. Restoring any of them needs its own decision.
- **Event list maintenance.** C allows a closed list of 35 events, so an event GitHub adds later is denied to every non-trusted workflow until the list changes. The repository owner owns the list. A change is a new reviewed payload under this record's procedure. The list is checked against GitHub's event documentation when a newly documented event is announced, and at least each quarter.
- **Drift.** The three IDs and hashes per repository are recorded at application. A read-only comparison of the live inventory to those hashes is the drift check. Automating it is follow-up work, not part of this decision.
- **Residual risks.**
  - Attribution of the non-default denial to C is inferred from one observation and GitHub's documented precedence, not proven by policy ID.
  - Behaviour in `verjson-git-runners` is untested until its own verification.
  - Monitoring is not a spend cap.
- **Accounting.** The owner authorized this review on 2026-12-06 as a new decision with at most two ARB rounds. The ADR 0377/0379/0380 round accounting stays closed and unchanged.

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
