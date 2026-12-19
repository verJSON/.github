# Verjson/.github — repo working notes

Org-level `.github`: the merge gate (`ai-review-merge.yml`), reusable workflows
(`helm-ci`/`pulumi-ci`/`ui-ci`), composite actions, and decision records. These
conventions augment the workspace and global `~/.claude` rules; where they
conflict, the more local one wins.

## Running log — add a NEXT/ fragment, never edit a shared file

This repo does **not** keep a prepend-only `NEXT.md`. In the same commit as a
change that affects behaviour, pins, docs, or config, add a **new** file
`NEXT/YYYY-MM-DD-issue-<issue-number>-<slug>.md` (see `NEXT/README.md` for
metadata and the issue-less exception).
Because no two PRs touch the same file, the log can't produce merge conflicts —
which is the whole point. Read the log with `scripts/render-next.sh`. `NEXT.md` is
a static pointer; don't add entries to it. Since v3.0.0 (2026-09-27) the repository also
tracks `CHANGELOG/<version>.md` snapshots and the aggregate `CHANGELOG.md` that the
dispatched release writes (`.github/workflows/release.yml`); no PR edits either — a
correction is a later release.

## ADRs — add a directory, let the index generate

Decisions live at `docs/decisions/NNNN-<slug>/README.md` with a `# NNNN — Title`
H1 and a `- **Date:** YYYY-MM-DD` line. **Do not hand-edit the index table** in
`docs/decisions/README.md` — run `scripts/gen-adr-index.sh` to regenerate it from
the ADR directories, and commit that. `actions-ci` runs `gen-adr-index.sh --check`
and fails if the committed table is stale. On a rebase, re-run the generator
instead of hand-merging table rows. Sensitive-class changes (auth/RBAC, rulesets,
runner topology, IAM/OIDC, secrets, merge-gate behaviour) still require an ADR.
For a bug fix that restores an invariant already recorded in an ADR, amend that
controlling ADR with the dated rationale and evidence; reserve a new ADR number
for a new or superseding decision. “Restoring intended behaviour” is not an
exemption from decision-record coverage.

## CI-gate tests

Gate shell tests execute the current named workflow steps against stubbed
dependencies or exercise checked-in helpers directly. Add or extend a behavioral
test for every gate change and register it in `scripts/actions-ci-groups.tsv`; an
unregistered test does not run in Actions.
Pull-request workload tiers and their current classifications are documented in
[`docs/ci-workflow-tiers.md`](docs/ci-workflow-tiers.md).

## Autonomous batches — review before AI merge authority is enabled

The org gate defaults to human approval, but code, executable dependency,
workflow, policy, prompt, and agent-instruction changes automatically receive
one or two cumulative AI review passes. Generated lockfile-only and non-agent
documentation changes may use the no-model lane.
An operator can set `AI_REVIEW_AUTHORITY=ai-merge`, which can merge a green PR
in ~1–3 minutes before an out-of-band `code-reviewer` pass finishes. When that
authority is enabled for non-trivial or fanned-out autonomous work:

- Run the independent `code-reviewer` **before pushing**, or open the PR as a
  **draft** (the gate skips drafts) / apply the **`hold`** label until the review
  passes, then mark ready / remove `hold`. `DO NOT MERGE`/`hold` are honored as
  terminal holds (ADR 0012).
- Worktree agents may be cut from a **stale** base — fetch real `origin/main` and
  branch from it before working, and keep local `main` synced after squash-merges
  (remote is the source of truth; local `main` goes stale).
- PRs that touch shared append surfaces are conflict-prone when run in parallel;
  the `NEXT/` fragments + generated ADR index above remove the common cases.

## Package PM release-control policy

PM work for Verjson package repositories retains the type-surface ruleset and
uses the organization-owned package ruleset policy. The release App is the sole
type-surface bypass actor; private release credentials stay confined to the
canonical snapshot job. Before any package release, run the exact ruleset
preflight/postimage audit, the release-App canary, and the pinned release
rehearsal. Do not hand-edit live bypass actors or treat an unaudited consumer
exception as a release fix.

## Active Issues / Areas for Improvement

Each entry states the concrete fact and how/when it was last verified — a live re-check,
not just inspection of prose (#956: an entry asserting external status should say how it
was confirmed, since inspection-only claims go stale silently).

- [#2354](https://github.com/verJSON/.github/issues/2354) — The Actions event filter omitted valid direct-review dispatches. Verified open on 2026-12-02 via `gh issue view`. Close after the repaired receipt-bound path is verified live.
- [#1954](https://github.com/verJSON/.github/issues/1954) — Authenticate snapshot-to-publisher handoff; existing generated snapshot callers do not provide run-bound handoff evidence. Opt-in `--require-downstream-completion` hold staged for adopters; full authenticated receipt still open. Verified 2026-11-27 via GitHub issue state and branch `fix/1954-downstream-completion-hold`.
- [#1869](https://github.com/VerJSON/.github/issues/1869) — Canonical node-ci cost levers for trunk-based three-tier flow (build-once ArtifactSet, remaining sandbox profiles). Compatibility-lane helper extraction landed in [#2103](https://github.com/verJSON/.github/pull/2103) / [#2106](https://github.com/verJSON/.github/pull/2106); owner-gated build-once ArtifactSet still open. Verified 2026-11-17 via `gh issue view` and merged PR state.

- [#1905](https://github.com/VerJSON/.github/issues/1905) — F-1R + #2059 are on main; no further `.github` race fix. Remains open for F-1R fleet regeneration; natively blocked by #1933 (Gate A). Actions-disabled adopter enablement continues under #1985 (this issue blocks that one in the native graph). Verified 2026-11-15 via issue comments and native dependency API.

- [#1831](https://github.com/VerJSON/.github/issues/1831) — Canonical `.github` relay backlog empty and §3 live enforcement done; remaining owner decision is §4 `allows_public_repositories` on runner groups (`DigitalOcean`/`GitHub`/`runner-fleet-recovery`/`verjson-runner-canary` still `true` as of 2026-11-17). Verified 2026-11-17 via pending TSV + live runner-group API.

- [#1964](https://github.com/VerJSON/.github/issues/1964) — Define issuer-bound agent-to-agent review authority; open, tracked separately from #1945 after the 2026-11-13 ARB dependency review. Do not treat agent review evidence as authoritative until its identity criteria pass.

- [#2066](https://github.com/Verjson/.github/issues/2066) — Protected type-surface baseline recovery is needed after retention removes the declared release; open, verified 2026-11-13 with `gh issue view` and Verjson/authz#207.

- [#1966](https://github.com/VerJSON/.github/issues/1966) — Isolate compatibility lanes and verified inputs; open, verified 2026-10-30 via `gh issue view`.


- [#1948](https://github.com/verJSON/.github/issues/1948) — Container candidate versions are not yet bound to the selected release fragments; natively blocked by #1949. Verified open 2026-11-12 via live `gh issue view`.

- [#1949](https://github.com/verJSON/.github/issues/1949) — Container promotion is not yet bound to the authorized release source. The interim guard from #1952 (merged as eadc23b5, ADR 0078 amendment 2026-11-12) rejects candidates whose source commit differs from the release source. Draft [ecosystem ADR 0015](https://github.com/VerJSON/verjson-docs/pull/35) carries the proposed governing decision; #1950 retains its pointer. Natively blocked by #1945. Verified open 2026-11-13 via live `gh issue view` and the native dependency API.

- [#1763](https://github.com/verJSON/.github/issues/1763) — Authorization arm could wait indefinitely on a lost runner assignment. ADR 0230 watchdog is on org ruleset 20722935 at `gate-rearm@24db445f` (live `gh api` 2026-11-15); [#2114](https://github.com/verJSON/.github/pull/2114) bound the same watchdog on `ai-review-merge.yml`. Open until a live cancel receipt exists. Original stuck runs: verjson-payments 37352915856 / 38427381694.

- [#2223](https://github.com/verJSON/.github/issues/2223) — Fleet merge-admission caller generation before `verjson-merge-admission=enforced`; residual of [#1945](https://github.com/verJSON/.github/issues/1945) after property-scoped ruleset `27387670` and managed-cohort enrollment. Verified 2026-11-18 via live ruleset readback + conformance.

- [#2199](https://github.com/verJSON/.github/issues/2199) — Armed adopters still missing generated completeness callers after #1810 closed (mostly `ai-review-lifecycle-rearm.yml`); quiet expectation re-recorded in #2201. [#2200](https://github.com/verJSON/.github/issues/2200) tracks missing dispatchable admission callers: `verjson-vault` callers landed on main via [verjson-vault#4](https://github.com/verJSON/verjson-vault/pull/4); `verjson-authz` remains with `verjson-authz-pm` ([authz#218](https://github.com/verJSON/verjson-authz/issues/218)). Verified 2026-11-17 via live contents probe + vault PR merge.

- [#1667](https://github.com/Verjson/.github/issues/1667) — Track configurable generated OCI candidate destinations for GHCR, GAR, and Sonatype Nexus. Opened 2026-10-01 after live issue searches and checking related [.github#1264](https://github.com/Verjson/.github/issues/1264), [.github#1186](https://github.com/Verjson/.github/issues/1186), and [verjson-ci#30](https://github.com/Verjson/verjson-ci/issues/30); those cover adopter rollout and GitLab CE Nexus engine work, not registry-neutral canonical publisher destinations.

- [#1692](https://github.com/Verjson/.github/issues/1692) — Target current `main` HEAD in dev via a fast, validated image path and promote one fully verified pinned digest set from nonprod to prod with separate environment controls; opened 2026-10-05 after confirming the candidate and release generators lack a general app deployment caller.

- [#1655](https://github.com/Verjson/.github/issues/1655) — Signed merge-gate provenance rollout, opened 2026-09-28 after #1339 met its evidence gate; ADR 0211 still requires a real `pull_request_target` capture before rollout.

- [#1363](https://github.com/Verjson/.github/issues/1363) — Split AI authorization-arm enrollment from `verjson-core-checks` (ADR 0206). `#1401` and `verjson-agents#417` are closed; live 2026-11-15 `gh api` shows `verjson-agents` with `verjson-stack=actions` and `verjson-core-checks=enforced` plus a default-branch admission caller. Property split / ruleset retarget and #1385 key custody remain. Ruleset 20722935 currently pins `gate-rearm@24db445f`.

- [#629](https://github.com/Verjson/.github/issues/629) — Protected runner canary rollout. Adopter callers exist on `verjson-git-runners` main; parent [.github#1281](https://github.com/verJSON/.github/issues/1281) closed via [#2203](https://github.com/verJSON/.github/pull/2203) (credential-free receipt transport). ADR 0144 environment reviewer removal done 2026-11-17 (`production` now sole `branch_policy`). Remains open for host-evidence / droplet secrets and a live non-prod canary → stop → rollback receipt under [verjson-git-runners#197](https://github.com/Verjson/verjson-git-runners/issues/197). Verified 2026-11-17 via live environment API postimage.

Prune an entry when its issue closes. This list loads into every session, so a
closed entry costs context in each one and misreports the state of the work.
