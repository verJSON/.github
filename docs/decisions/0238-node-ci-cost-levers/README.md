# 0238 — node-ci cost levers: larger hosted sizes, diff-classified plans, and what stays caller-side

- **Date:** 2026-10-22
- **Status:** Accepted
- **Issue:** [Verjson/.github#1869](https://github.com/Verjson/.github/issues/1869)
- **Category:** runner topology and required-check scope (sensitive class)
- **Related:** [ADR 0222](../0222-documentation-diffs-skip-heavy-actions-ci/README.md),
  [ADR 0234](../0234-route-secretless-trusted-ref-builds-to-the-hosted-lane/README.md),
  [ADR 0147](../0147-route-untrusted-ci-to-ephemeral-hosted-runners/README.md)

## Context

A private adopter spent 3,406 runner-minutes on 58 pull-request runs in one day.
Most of it was repeated work: three lanes each build the app, an optional heavy lane
runs beside the lane that gates it, and a documentation-only diff pays for every
lane. #1869 proposed five canonical levers. Each was checked against what the reusable
workflow can actually own: `node-ci.yml` is one job per call. It cannot see its
sibling lanes, it runs only the caller's `package.json` scripts, and a matrix inside it
would rename the required `<lane> / build-test` context.

## Decision

1. **Larger hosted sizes are admitted for callers outside Verjson (implemented).** The
   ADR 0234 hosted-lane guard accepts `ubuntu-<latest|YY.MM>` optionally followed by
   `-4-`, `-8-`, `-16-`, `-32-` or `-64-` plus `cores`. The list is closed: arm, gpu,
   and arbitrary suffixes remain refused, as does any label mixed with a self-hosted
   label. A label cannot tell a hosted larger runner from a self-hosted one, and the
   credentialed acquisition job also runs on this lane. The organization's own repositories
   therefore keep exactly the reconciled standard image (`runner-admission-reconcile`,
   ADR 0147, which pins `CI_LANE_UNTRUSTED` to `["ubuntu-24.04"]` and allowlists larger
   runners by identity); a Verjson repository needs a reviewed allowlist identity and a
   reconciler change before it may use a larger size. An external adopter selects the size
   through its own `CI_LANE_UNTRUSTED` variable; the owner comparison folds case because the
   canonical login is `verJSON`, and owns the trust of its runner groups.
   The runtime `RUNNER_ENVIRONMENT=github-hosted` checks in the lifecycle rebuild and
   candidate sandbox remain the backstop. Larger machines raise the resource ceiling of
   the sandboxed scripts but not their reach.
2. **A diff classifier selects a lighter plan (implemented).** Two new optional inputs,
   `secretless-ci-non-app-script-plan` and `secretless-ci-non-app-paths`, let a
   `secretless-pr` call run a reduced non-empty plan, still as the same job and so under
   the same `<lane> / build-test` context. The classifier reads the changed-file list
   from the GitHub compare API at the PR's admitted base and head, never from the
   checkout, and fails closed to the full plan on any API error, truncation, empty list,
   or path outside the allowlist; a base or head that is not a 40-hex object name is a
   malformed event and fails the step. Non-application means a path under `docs/`, `NEXT/` or
   `CHANGELOG/`, a top-level Markdown file, or a caller-declared directory prefix; nested
   Markdown is application content until declared. Only `secretless-pr` on a
   `pull_request` event is eligible, never a trusted-ref push. Workflow files and Node package, lockfile,
   registry-config, git and toolchain-pin files can never classify as non-app, whatever
   the caller declares. A declared prefix asserts that nothing under it feeds the Node
   build, so `python/requirements.txt` under a declared `python/` is non-app. The classifier
   judges paths only: it does not see tree modes, so a changed symlink or gitlink under a
   non-app prefix is non-app too. That is a coverage choice, not a security boundary: both
   plans run in the same credentialless sandbox with the same token handling.
3. **Optional-lane ordering stays caller-side (no change).** A reusable workflow cannot
   `needs:` a sibling caller job. An adopter orders an optional heavy lane by writing
   `needs: verify` and `if: needs.verify.result == 'success'` on that caller job. This is
   safe only for lanes that are not required contexts, because a skipped caller job posts
   the wrong check name (see #1869's run 39548139618). This ADR records the pattern.
4. **Worker and shard counts stay in the consumer's scripts (no change).** node-ci
   runs `package.json` scripts and never invokes vitest or Playwright, so it has
   nothing to pass `--maxWorkers` or `--shard` to. A `shards` input would need a matrix
   in the reusable, which renames the required context to `build-test (n)`. Adopters
   shard in their own scripts, or fan out at the caller and aggregate in a required job
   they own.
5. **Build-once artifacts are deferred (open decision).** Lanes build in separate
   sandboxes, and sharing a `.next` build means a new egress path out of the credentialless
   sandbox plus a consume path that treats the artifact as untrusted. That widens the
   secretless guarantee and needs its own decision from the owner before any code.
6. **Sandbox system packages are deferred (open decision).** The sandbox has no sudo
   and no `/var`. Playwright system libraries are part of the contract of the hosted
   `ubuntu-24.04` and `ubuntu-latest` images, and an adopter must not use
   `--with-deps` inside the sandbox. A matching `pg_dump` major (for example a `pg-major`
   input) means installing an apt package before the sandbox starts, which belongs in an
   audited, pinned provisioning step like the existing sandbox provisioning. It is
   not designed here.

## Consequences

An external adopter can trade per-minute rate for wall time on a vetted size without
holding an old pin. The security posture of the secretless lane is unchanged: no input in this
change touches credentials, network policy, or the sandbox. Item 5's direction is recorded
in the 2026-10-24 amendment below; implementation remains subject to its security gates.
Item 6 is resolved by the 2026-10-28 amendment below; implementation must follow that fixed profile contract.

*Annotation 2026-10-23 (#1875).* Items 5 and 6 here are this ADR's own numbering
(build-once artifacts; sandbox system packages). They are not changes 5 and 6 of the
[#1869](https://github.com/Verjson/.github/issues/1869) cost list (larger hosted runners;
the unbounded container cache), which landed as #1871 and #1870, and #1872 added the diff
classifier. None of those three delivered either deferred decision, so both remain open
and need the owner's decision before any code.

## Amendment 2026-10-22 — concurrency stays caller-side; test levels not yet designed in the engine

ARB change 3 of #1869 proposed `concurrency` groups with `cancel-in-progress` inside the
reusable CI workflows. A disposable private probe repository (two calls of one reusable
workflow in one run, `workflow_dispatch`) established four facts:

- A group that evaluates to the empty string is a **startup failure with no jobs**, at job
  level, at workflow level, and through a `fromJSON(...) || null` object form. A reusable
  workflow therefore cannot make its group conditional on an input.
- `github.job` is `j` in both calls and `github.run_id` is shared, so nothing available to a
  called workflow distinguishes two calls in one run.
- Two calls that resolve the same group in one run cancel each other (`Canceling since a
  higher priority waiting request for <group> exists`); without `cancel-in-progress` the
  pending one is still replaced.
- Callers with several lanes (the case #1869 measured) would hit exactly that.

So a group declared directly in the reusable is either shared by sibling lanes, which
serializes or cancels them, or needs a caller-supplied lane key that still cannot be left
empty when the feature is off. A job-level variant is conceivable (a preceding job exports a
unique per-call value such as `job.check_run_id` through `needs` for the disabled path, and
a caller-supplied lane key plus the pull-request number names the enabled path), but it adds
a dependency to every call, cancels per job rather than per run, and its failure paths are
undesigned; it is **not adopted here**, not proven impossible. **Decision: cancelling
superseded pull-request runs stays at the caller's workflow level**, where one group covers
all lanes. `docs/node-workflows.md` carries the snippet (cancel only `pull_request`; every
other event, including `pull_request_target`, gets a disjoint `run-` group unique to the
run), and `scripts/ci-gate/reusable-ci-no-concurrency.test.py` pins that the reusable CI
workflows and the protected twin declare none and that the snippet is exact.

Probe receipts: repository `pyousefi/ci-concurrency-probe-1869` (private, archived), commits
`0089e5c`, `1cd28ad`, `dfba982`; runs 39749615522 (two same-group calls cancelled each
other), 39750020363, 39750024475, 39750029020 (empty group at job level, workflow level and
`fromJSON || null`: each completed `failure` with zero jobs), 39749867750 (`github.job` and
`github.run_id` identical in both calls). The startup-failure message itself is not
exposed through the API; the evidence is the zero-job failed run.

A typed `test-levels` input is **not** part of this amendment. The script-plan engine is
parsed in three separate Python blocks of `node-ci.yml` and rewritten by string replacement
into the protected twin; continue-after-failure semantics for a non-fail-fast level need a
design of their own and a decision on what `cancel` means for a level once concurrency is
caller-side. Until then the existing `secretless-ci-script-plan` is an ordered, fail-fast
list.

## Amendment 2026-10-22 — typed test levels, generated not interpreted

The ARB (four models) converged on ARB change 3's open question. A reusable workflow has
a static job graph, so a dynamic DAG needs generation. **Decision:** a caller declares
ordered levels in `ci-levels.json` and `scripts/gen-node-ci-caller.py` emits one
`node-ci.yml` call per level; `scripts/ci_levels.py` is the single validator and renderer.
`node-ci.yml`, the protected twin, and every digest are untouched, and with no levels file
the generator emits the single `ci` job, so `ci / build-test` is unchanged.

- **`failFast` is level-local**, with matrix semantics: it governs siblings inside a
  level and never aborts an independent level. Slice 1 implements only `true`; `false`
  needs the in-lane work of a later slice and is rejected with `fail_fast_unsupported`
  rather than accepted as a silent no-op.
- **Continue-after-failure belongs to the edge.** `needs` entries carry `condition`
  `success` (default) or `completed`. A `completed` edge renders
  `!cancelled() && (needs.x.result == 'success' || needs.x.result == 'failure')`, because
  a bare `!cancelled()` would not enforce prerequisite success. Every level with `needs`
  renders explicit direct-result predicates, so a success edge is not skipped because a
  grandparent failed behind a `completed` edge.
- **`cancel` is dropped.** Unknown fields are typed errors. In-run cancellation through
  the Actions API needs `actions: write` and a privileged controller, which the
  credentialless untrusted lane (above) forbids; job conditions cannot stop running
  siblings. Superseded-run cancellation stays the caller workflow-level `concurrency`
  block from the amendment above.
- **No silent green.** The generated `test-levels` aggregate (fixed name, `always()`,
  `permissions: {}`) fails unless each expected level succeeded and each other level was
  skipped, so failure, cancellation, and unexpected skips all fail it. `continue-on-error`
  is never used, because GitHub treats skipped required checks as passing.
- **Validation is one pure function** producing an immutable plan or `{code, path,
  message}` errors: duplicate keys and ids, unknown fields, malformed booleans, empty
  work, unknown or non-preceding `needs` (cycles are unrepresentable), needs that skip
  where the dependent runs, unknown `node-ci.yml` inputs, and bounded plan size.

Not decided here: unifying the three embedded script-plan parsers, in-lane
`failFast: false`, and the build-once artifact set, which still needs the owner's
sandbox-egress decision above. Required-check enrollment of `test-levels` must be
validated live against a ruleset before any adopter relies on it; this slice proves the
rendered text and its truth tables, not a live Actions run.

## 2026-12-16 correction: aggregate runner selection

Issues [#2281](https://github.com/verJSON/.github/issues/2281) and
[#2412](https://github.com/verJSON/.github/issues/2412) identified the same producer
gap: the generated aggregate used a literal hosted runner that consumer runner
policy rejected. Emit the catalog's strict untrusted-lane selector instead.
Public pull-request events retain their explicit hosted landing; other calls use
`CI_LANE_UNTRUSTED` with the hosted default, without a trusted/fallback lane.

The aggregate still has no permissions, performs no checkout and enforces every
expected level result. This correction neither qualifies a self-hosted pool nor
changes ADR 0234's hosted-only secretless execution boundary. Adopters obtain the
change by repinning a released contract and regenerating their callers, without
hand-editing generated workflows. Public and private consumer policy admission is
checked against the generated job itself.


## Amendment 2026-10-23 — fail fast on pull requests; the cancel job is not adopted

Issue [#1817](https://github.com/Verjson/.github/issues/1817) asked for a stop-on-first-red
build. The ARB (two Codex models plus the author) decided each of its four items.

- **Cancel-on-failure job: not adopted.** A reusable's `github.run_id` is the caller's
  run, so "cancel its own run" cancels every sibling lane and unrelated job in the caller
  workflow, including required contexts that then read `cancelled` (assert-mergeable-head
  Gate C) and jobs that spend a per-head AI review pass. The job also cannot save anything
  inside a call: `needs: [every expensive job]` runs only after they all finish, and
  `node-ci`, `helm-ci` and `ui-ci` have one expensive job each. Reusable job permissions
  can only narrow the caller's, so the caller job would have to grant `actions: write` to
  every adopter, and the cancelling job itself bills a hosted runner. This follows the
  2026-10-22 decision above that in-run cancellation needs a privileged controller the
  credentialless lane forbids. Ordering and levels prevent downstream work but do not stop
  independent running lanes; that remains an accepted cost.
- **Matrix `fail-fast` on pull requests only (implemented).** `pulumi-ci.yml` `preview` and
  `actions-ci.yml` `shell-test-groups` set `fail-fast: ${{ github.event_name ==
  'pull_request' }}` (the Pulumi job additionally requires `pulumi-command == 'preview'`,
  because the same job also runs `up` and `refresh`), so trunk, `schedule`, `workflow_dispatch` and `merge_group` keep the
  full failure inventory and `pull_request_target` is never fail-fast. The container
  candidate publish matrices are release paths and are unchanged.
- **Cheap gates first (implemented where a gate exists).** On a pull request,
  `shell-test-groups` and `hosted-compatibility-tests` need `docs-contracts` and
  `runner-isolation` (about 20 seconds each in recent runs) to succeed. Every other event
  still runs them after a failed gate; `!cancelled()` plus explicit `success` results
  express that, because `!cancelled()` alone would also admit a failed prerequisite. The
  `shell-tests` aggregate is unchanged and still fails when a gate fails or a heavy job is
  skipped without a documentation-only classification. Cost: roughly the gate duration is
  added to wall time before the heavy jobs start, on every event. `adr-number-collision`
  was left out because it is about 5 seconds and rarely the first failure.
- **Same-ref supersession (verified, no generator change).** The default generated caller
  already carries the documented `concurrency` block exactly once; a test pins it.

**Accounting.** `scripts/ci_runner_minutes.py` estimates rounded runner-minutes per
workflow over a date window from the jobs API (`filter=all`), counting reruns and
started-then-cancelled jobs and flagging bad timestamps. It is an estimate, not the invoice.
Compare equal windows and event mix before and after the first adopter regenerates its
caller, and report wall time and retry frequency beside the minutes. No saving is claimed
here because none has been measured.

## Amendment 2026-10-24 — constrained same-run build-once artifacts

Issue [#1692](https://github.com/Verjson/.github/issues/1692) tracks the broader
ArtifactSet/TestReceipt/PromotionReceipt chain. This amendment decides only whether
ordinary CI may build once and share that build among checks in the same workflow run.

- **Scope and fallback.** Sharing is opt-in through a typed `buildArtifact` request
  and a trusted policy row. A shared ArtifactSet is limited to one repository, run,
  and attempt. Before selection, any unsupported or unverified condition chooses the
  original per-lane plans. After selection, producer, upload, artifact-integrity, or
  required-receipt failures make the aggregate fail; they never turn a failed shared
  run into a passing per-lane run.
- **Trusted selection and caller changes.** A reusable workflow pinned by immutable
  `job.workflow_sha` loads the authoritative policy and helper from its own revision.
  Repository and organization variables, caller JSON, and caller-controlled artifacts
  cannot authorize sharing. For a pull request, preflight compares the candidate
  checkout's `.github` tree with the event's base commit. Sharing is eligible only
  when those trees match. Preflight and each direct producer or consumer authorization
  repeat this check. A pull request that changes workflows, local actions, policy, or
  other `.github` content uses per-lane builds until the change is merged. The caller
  workflow revision remains bound into artifact identity and the build profile, but
  is not a digest allowlist that callers must regenerate against.
- **Export boundary.** The producer runs in an isolated, writable workspace. After its
  process tree has stopped and been reaped, trusted host-side code copies only declared,
  allowlisted output roots into host-owned staging using descriptor-relative,
  no-follow traversal. Reject traversal, symlinks, hard links, special files, duplicate
  paths, unexpected entries, and count, depth, file-size, total-size, or archive-size
  excesses. Hash and upload the exact staged bytes. Candidate code cannot write the
  exporter, receipt store, or artifact-service token. Only top-level export roots are
  admitted; nested roots use per-lane builds because mounting a nested output over its
  ancestor could hide sibling sources, manifests, or tests.
- **Artifact identity and consumption.** A trusted supervisor derives the manifest and
  receipt from GitHub context and observed execution, not candidate-supplied JSON.
  Bind repository, ref, checked-out commit, caller and reusable-workflow revisions,
  run and attempt, producer job and lane, build command and inputs, lockfiles,
  toolchain, export-policy revision, and every path, size, mode, and digest. The
  producer uploads with `retention-days: 1`. Each consumer selects the exact artifact
  ID and digest for the same run and attempt, downloads it, verifies the bounded
  archive with no-follow extraction, and executes from read-only verified bytes in an
  isolated, credentialless sandbox. Limit each ArtifactSet to 512 MiB compressed and
  1 GiB aggregate expanded files across consumers. Export size is measured after
  sharing is selected, so an export that exceeds either limit fails closed.
- **Plan compatibility.** A canonical build-profile digest covers every modeled
  build-affecting input and environment value, including lockfiles, runner and OS
  identity, Node and package-manager names and versions, rebuild settings, build
  configuration, lifecycle hooks, and build script. Each consumer independently
  derives the profile from effective inputs. Different or unmodeled build-affecting
  inputs, service requirements, broader egress, or an incompatible plan choose
  per-lane builds before selection. Direct build tools, task runners, local executable
  paths, unsupported wrappers, and commands outside the explicit check-tool allowlist
  remain per-lane. Package-manager calls must resolve recursively to tracked package
  scripts. Nested pnpm and Yarn invocations remain per-lane because project
  configuration can select a different script shell. Workspace-selection flags,
  alternate npm user or global config paths, and tracked `.npmrc` workspace selections
  also remain per-lane. For admitted credentialless npm checks, force
  `script-shell=/bin/sh` after caller-requested environment removals. Treat newlines
  as shell command boundaries. Reject shell grouping, redirection, carriage returns, pathname expansion, and non-ASCII or unsupported control whitespace in admitted commands. Only explicitly supported read-only command forms and options are admitted; unknown flags, output and cache destinations, snapshot updates, formatter writes, linter fixes, and positional mutating subcommands use per-lane fallback. Vitest admission is limited to a bare CI-mode invocation or explicit `run`, with no extra options. Whitespace-only script plans use a static per-lane fallback. Direct TypeScript checks remain per-lane because configurable incremental build metadata may write under exported roots; positional mutators such as `mocha init` and `tap plugin add` are not admitted.
- **Typed request and policy.** The optional `buildArtifact` request names a declared
  producer level, one or more declared consumer levels, and repository-relative output
  paths. The generator reserves synthetic job IDs `artifact-mode-gate`,
  `artifact-preflight`, and `artifact-producer`, rejecting collisions. The trusted
  policy row controls repository visibility, audience approval, producer and consumer
  levels, build script, allowed and required output roots, and exact profile-file paths.
  Profile files must be tracked regular files at the caller commit; reject symlinks and
  other file types, and hash Git blob bytes rather than the candidate working tree.
  Emit the aggregate profile digest, not individual file hashes. Caller paths must be
  nonempty, normalized, slash-separated repository-relative file or directory roots
  without globs, absolute paths, empty components, or `.`/`..` components. Compare
  roots by whole path components. Invalid requests or absent policy rows choose
  per-lane builds. The adopter policy table is currently empty, so no repository is
  authorized to share artifacts.
- **Credentialless mode gate.** A generated `artifact-mode-gate` independently
  evaluates each level's original event and branch filters from GitHub context and
  requires the event-appropriate `secretless-pr` or `secretless-trusted-ref` mode,
  even when a later `needs` condition skips that level. Missing or incorrect mode is
  a red configuration error: candidate code does not run in per-lane fallback. Only
  after this mandatory gate passes may a sharing-specific eligibility miss select
  the original per-lane plans. When `buildArtifact` is declared, `Plan.secrets` must
  be exactly `NODE_AUTH_TOKEN`, used only by the dependency-acquisition job. No other
  secret mapping is accepted, and the token never reaches producer or consumer
  candidate steps. Verify credentials are absent before producer execution, before
  artifact use, and again before consumer scripts. Any credential found after sharing
  selection fails closed without retrying per-lane.
- **Eligibility DAG and results.** Trusted preflight checks out the exact caller commit
  without executing candidate code, resolves effective full and non-app script plans
  through the same classifier and normalizer as `node-ci`, and evaluates the original
  event, branch, and prerequisite predicates. It selects sharing only when the
  producer and every consumer are scheduled, their effective profiles match, and the
  unique policy build script is first in each participant plan. Removing that entry
  must leave every consumer plan nonempty; remaining lifecycle hooks must not invoke
  the shared build.

  The generated DAG has a mode gate, selection preflight, synthetic producer, original
  level jobs, and the existing aggregate. The mode gate has no level-job dependency.
  Nonparticipant jobs gain only its dependency. In a share-eligible graph, preflight
  depends on the mode gate and the external prerequisite closure needed to evaluate
  participant predicates. The producer depends on its original prerequisite closure
  and runs only after successful selection and its original predicate. In a statically
  ineligible graph, the producer has no participant-derived prerequisite edges and is
  skipped. The generator validates the complete rendered DAG for cycles. In per-lane
  fallback, original levels run their original plans and the skipped producer is
  ignored. In selected sharing, every scheduled participant consumes the same
  ArtifactSet and emits a supervisor-generated TestReceipt through caller-owned
  `needs` outputs. The aggregate verifies each receipt's own bytes and its binding to
  the exact ArtifactSet ID and digest. Missing, skipped, cancelled, or mismatched
  required evidence fails the aggregate.
- **Sandbox and network boundary.** Candidate producer and consumer steps run in the
  credentialless Bubblewrap/AppArmor profile with capabilities dropped. Verify the
  Bubblewrap binary and enforcing child profile, set `no_new_privs`, and fail closed
  if host-isolation checks fail. Service-required plans remain per-lane; artifact mode
  does not add `actions: write` or give candidate code artifact-service credentials.
  Before enabling any policy row, an outside-Verjson adopter canary must verify
  loopback and external egress behavior and that every artifact reader is authorized
  to read the build inputs. Hashing or secret-scanning outputs does not establish
  confidentiality: valid build outputs can encode private source or dependencies.
- **Validation and rollout.** Before first upload or consumption, adversarial tests must
  reject exporter races, archive traversal, artifact substitution or replay,
  incompatible profiles, missing receipts, skips, cancellation, and credential access.
  Keep sharing disabled until an outside-Verjson adopter canary is green and equal
  before-and-after runner-minute windows have been measured. No savings are claimed
  until measured.
- **Promotion remains separate.** Same-run CI artifacts and test receipts do not
  satisfy deployment or promotion evidence. Issue #1692 covers a separate protected
  candidate ArtifactSet and fail-closed TestReceipt and PromotionReceipt chain bound
  to source repository, ref, commit, immutable caller and contract revisions, run and
  attempt, final image digests, provenance, and SBOMs. Promotion uses
  environment-specific credentials and explicit approvals only after verification.
  Scoped read-only credentials used to acquire dependencies stay outside the candidate
  sandbox and never reach candidate code. For Next.js, `NEXT_PUBLIC_*` values are
  compiled at build time, so a cross-environment image also requires runtime
  configuration or separate environment-specific artifacts
  ([official Next.js guidance](https://nextjs.org/docs/pages/guides/environment-variables#bundling-environment-variables-for-the-browser)).

## 2026-10-25 amendment — Level-local fail-fast and trusted entry receipts

- **Issue:** [Verjson/.github#1869](https://github.com/Verjson/.github/issues/1869); this implementation is part of the issue.

### Decision

A typed `test-levels` entry may declare strict boolean `failFast`; omission defaults to `true`. The immutable parsed level carries this value through generated callers, authorization, and both `node-ci.yml` executors. It controls the ordered scripts within a level and does not change GitHub matrix `fail-fast`.

Entries run sequentially in the existing shared workspace. With `failFast: true`, an ordinary candidate nonzero exit prevents later launches and records the remaining entries as `not-run-fail-fast`. With `false`, an ordinary nonzero exit is recorded and later entries run for diagnostics, while the failure remains latched and the level ultimately fails. Later outputs do not attest that earlier scripts passed because entries can change shared workspace state. The workflow does not use `continue-on-error`.

A trusted host supervisor writes versioned JSON receipts for every planned entry and for the plan beneath a fresh private directory in host `RUNNER_TEMP`, outside candidate mounts. Receipts bind repository, event, ref, admitted candidate commit, workflow SHA, run and attempt, job and level, complete ordered plan digest, ordinal, and entry identity. Candidate outcome, host cancellation, supervisor signal, and cleanup are recorded separately. Exclusive no-follow creation and atomic finalization prevent candidate processes from spoofing receipts. Hard kill or runner loss may prevent receipt completion; missing evidence fails the level.

### Trusted execution and cancellation

Both executors run a trusted helper as Bubblewrap PID 1 using `--as-pid-1`. The wrapper verifies PID 1 and successfully sets and reads back `PR_SET_DUMPABLE=0` before starting a candidate. It launches the candidate with `Popen(close_fds=True)` and exclusively waits for that direct child. Candidate output is kept off the wrapper's trusted result stream. The non-dumpable PID 1 boundary prevents the candidate from accessing its file descriptors through `/proc/1/fd` or tracing it.

Bubblewrap's separate `--json-status-fd` stream must contain one ordered `child-pid` event and one matching `exit-code` event. Strict JSON parsing rejects duplicate keys, non-finite values, malformed records, and contradictory or duplicate known events; valid unknown event objects and extra fields are ignored. PID 1 sends bounded TERM and KILL to remaining namespace processes, reaps adopted children, and reports cleanup complete only when no non-init process remains. Cleanup failure is terminal.

The host and PID 1 install SIGINT and SIGTERM handlers while those signals are blocked, then explicitly unblock them; candidates inherit an unblocked mask. Handlers enqueue signals, and every dequeued event passes through one latch helper. The first dequeued signal stays latched even after the queue empties. Candidate self-signals remain candidate outcomes and cannot set host-cancellation or supervisor-signal fields.

Before readiness, PID 1 verifies its PID namespace and enforces the AppArmor profile, zero process capabilities, and `no_new_privs`; it also prepares the candidate environment. The host pins the reported supervisor with a pidfd, sends one launch or abort frame, closes the control pipe to establish EOF, and requires a matching acknowledgement. A final host-signal poll immediately before `Popen` is the launch commit: cancellation during security validation or after ACK but before that poll produces `candidate-not-started`; a signal after the commit is forwarded to the live candidate. If pidfd signaling reports `ESRCH`, the supervisor has exited; the host does not claim forwarding and continues draining status while preserving observed outcome and cleanup evidence.

### Receipt and acceptance rules

The host stages the plan receipt privately, validates one-to-one entry coverage, takes a final host-signal queue cutoff, and publishes acceptance atomically. If cancellation wins before that boundary, the plan is interrupted even when completed entry receipts remain factual, so receipts cannot imply job success. Host interruption, including cancellation before the first entry, marks the remaining suffix `not-run-aborted`, regardless of `failFast`. At most one `interrupted` entry is allowed; it requires no prior terminal receipt and begins the terminal suffix, which may contain only `not-run-aborted` entries. An interrupted plan rejects candidate-terminal and infrastructure-failure entries, preserving infrastructure-failure precedence. `not-run-fail-fast` is reserved for entries skipped after an ordinary nonzero candidate exit with `failFast: true`; if cancellation wins final acceptance, that skipped suffix is reclassified before the interrupted plan receipt is published.

If candidate cleanup fails after a candidate ran, the infrastructure receipt retains `candidateStarted`, its factual return code or signal, the supervisor signal, and failed cleanup. Prelaunch cancellation followed by cleanup failure retains `candidateStarted: false`, no candidate outcome, and host/supervisor provenance. Cleanup-verification exceptions record `cleanup=unverified` and preserve the known candidate outcome and exception cause. An infrastructure plan carries `hostCancellationSignal` only when a matching infrastructure-failure entry with cleanup `failed` or `unverified` carries the same signal; a signal first observed at final cutoff cannot add plan provenance. Candidate `signal` records only candidate-originated signals, and `supervisorSignal` must match host provenance.

Cancellation, timeout, launch, sandbox or boundary failure, cleanup failure, receipt failure, and unexpected supervisor errors are terminal and prevent later launches. Ordinary candidate failures alone may continue with `failFast: false`. Existing credentials, permissions, egress, service, cache, workspace, and matrix behavior remains unchanged. The `false` path stays fail-closed until protected-twin parity, registered tests, independent receipt validation, and GitHub-hosted Bubblewrap acceptance pass. Local source and protected tests do not establish the hosted acceptance gate.

## Amendment 2026-10-26 — constrained Postgres 17.11 sandbox profile

- **Issue:** [Verjson/.github#1869](https://github.com/Verjson/.github/issues/1869), D2 sandbox profiles.
- **ARB:** Conditional GO for the first PostgreSQL profile; this amendment records that narrow choice without changing the separate build-once decision in item 5.

The `postgres-17.11` profile is explicit and default-off. It resolves only the reviewed amd64 manifest `docker.io/library/postgres@sha256:3518071376d0b6156b02e1db2747a78511b5b9dc3763cc79c506ebe2dc2ee71c`. It rejects other profile IDs, changed digests, non-amd64 runners, legacy service images, `producer`/`consumer` ArtifactSet roles, and non-secretless execution. The eligibility guard rejects compatibility requests and producer/consumer roles before credentialed dependency acquisition; the ordinary `level` build-artifact role remains permitted and does not enable ArtifactSet sharing. Trusted setup starts one database container per run with Docker network mode `none`, no published TCP port, temporary data storage, and a per-run Unix socket. A dedicated non-superuser can connect to `app_test` and create objects in `public`, but cannot create databases or roles, use server files or programs, or administer the server.

The provisioner verifies that `psql` and `pg_dump` are 17.11 from the same pinned image, stages only the clients and required libraries, and records their hash manifest before candidate execution. Bubblewrap receives the socket and bundle through read-only mounts. The Postgres profile always retains `--unshare-net`, including entries that request legacy services; it does not mount the Docker socket or expose a privileged command broker. Runtime checks bind the container image/network/port boundary, socket inode/mode, and client manifest before and after each candidate. Candidate-launch failures, including timeout or cancellation, boundary failures, and candidate-process cleanup failures, cannot produce a successful entry receipt. The later profile teardown runs after candidate receipts may already have been written; a teardown failure must fail the workflow job, but may leave those factual candidate entry receipts in place. The profile remains incompatible with ArtifactSet producer/consumer roles, and `config/ci-build-artifact-policy.json` remains empty. No sandbox egress, service, or artifact-sharing exception is authorized for the Postgres profile. A selected Postgres profile also rejects any non-empty direct or protected-baseline-resolved `secretless-compatibility-ranges` request before candidate launch.

The GitHub-hosted acceptance fixture checks the real Bubblewrap/AppArmor path, Drizzle Kit schema push, migration routines, normalized `pg_dump --schema-only` comparison between two fresh databases, network/metadata/Docker denial, database-mediated egress denial, least privilege, boundary failure receipts, and timeout/cancellation cleanup. Local Docker and Bubblewrap runs are useful development evidence only; they do not establish hosted AppArmor acceptance. The remaining general system-package and Playwright profiles stay deferred pending their own constrained design and hosted evidence.

The external canary's `scripts/generate-schema-sql.mjs` still uses the legacy `postgres:17.6` tag. That is adopter drift to update at the canary; it does not change the canonical profile's reviewed 17.11 digest.

## Amendment 2026-10-26 — isolated schema-validation PostgreSQL profile

- **Issue:** [Verjson/.github#1817](https://github.com/Verjson/.github/issues/1817), canonical CI fail-fast and sandbox profiles.
- **Decision:** Keep generic `postgres-17.11` unchanged and add the default-off `postgres-schema-validation-17.11` profile for the adopter's schema-validation contract. It uses the same reviewed amd64 image digest, container network isolation, Unix socket, and same-image client bundle.

The schema-validation profile creates only `schema_snapshot`, `schema_migrations`, and `schema_reference`. It exposes only the fixed `DATABASE_URL_SCHEMA_SNAPSHOT`, `DATABASE_URL_SCHEMA_MIGRATIONS`, and `DATABASE_URL_SCHEMA_REFERENCE` socket URLs, alongside `PGHOST=/run/verjson-postgres`, `PGPORT=5432`, and `PGUSER=verjson_ci`. The database owner remains `postgres`; the candidate role has no superuser, database-creation, or role-creation capability. Trusted setup revokes the default `PUBLIC` database privileges, grants the candidate `CONNECT` to all three databases and `USAGE, CREATE` on each `public` schema, and grants `TEMP` only on `schema_migrations`. That database alone receives the fixed verifier prelude (`authenticated`, `auth`, and `storage` objects); the migration role owns those fixed objects so it can apply the existing policies without a database-level `CREATE` grant. No compatibility, producer/consumer artifact-sharing, service, TCP, egress, Docker-socket, or privileged-broker exception is introduced.

Schema generation and reference push use `schema_snapshot` and `schema_reference`; migration replay uses `schema_migrations`. The hosted acceptance compares normalized outputs across these three independent clean databases, checks their privilege and prelude boundaries, and exercises the Bubblewrap/AppArmor runner. Candidate scripts must call `/opt/verjson/postgres-client/bin/psql` and `/opt/verjson/postgres-client/bin/pg_dump` by absolute path: npm may put a workspace `.bin` directory ahead of inherited `PATH`. The hosted acceptance places failing workspace shims first on `PATH` and verifies that the pinned absolute clients still run. Local Docker/Bubblewrap tests do not establish GitHub-hosted AppArmor acceptance.

## Amendment 2026-10-26 — preserve non-executable PostgreSQL client payloads

- **Issue:** [Verjson/.github#1817](https://github.com/Verjson/.github/issues/1817), external schema-validation canary.
- **ARB:** GO for passing the fixed wrapper path as `argv[0]` to the pinned loader; keep the copied client ELF files `0444`. Astra, Sol, and `code-reviewer` agreed after reviewing the exact pinned PostgreSQL image. Fable and Opus review tools were unavailable.

Normal `psql` startup calls PostgreSQL's executable-path validation after connecting. The staged ELF has no execute bit, so passing its `.elf` path as `argv[0]` fails `X_OK` even though the trusted loader can read and run it. Each `bin/psql` and `bin/pg_dump` wrapper now passes its fixed absolute wrapper path with glibc `--argv0`; the wrapper is `0555`, while the client ELF and shared libraries remain non-writable and the ELF remains non-executable. Staging's version probe uses the copied loader with `--argv0` and fails closed if unsupported. There is no fallback that broadens ELF permissions.

Hosted acceptance now runs a connected `psql` query without `-X` and checks its command name, and the existing schema normalization runs real `pg_dump --schema-only`. The PostgreSQL profile's database grants, Unix-socket-only connection, network isolation, and read-only client mount do not change. The canonical PR's hosted acceptance and the external adopter canary remain the rollout evidence.

## Amendment 2026-10-26 — harden same-run ArtifactSet parsing and selection

- **Issue:** [Verjson/.github#1869](https://github.com/Verjson/.github/issues/1869), D1 hardening.
- **ARB:** Conditional GO from Astra, Sol, and `code-reviewer` for hardening only. Fable and Opus Agent review tools were unavailable. Enrollment remains NO-GO.

### Decision

The canonical ArtifactSet reader now rejects direct GNU sparse members and rejects every `GNU.sparse.*` key and PAX `size` override in local, global, and Solaris extended headers before delegating to Python's tar parser. It inspects the full padded extension block, requires valid record framing and zero padding, and replays the bounded bytes to the standard parser exactly once. It also rejects a parsed member with sparse metadata before either manifest or payload extraction. Ordinary bounded PAX path headers remain supported.

Extension accounting is owned by the archive and initialized before its first header. Each extension payload is limited to 16 KiB; at most 513 extension headers, 8,667,648 cumulative padded header and data bytes, and 16 consecutive extension headers are accepted. The count and byte totals persist across ordinary members. Zero-length extensions count, and chain depth resets after a normal member. Quota checks happen before extension payload reads or parser delegation; the parser does not depend on catching recursion failure.

Caller routing uses the raw preflight selection as a case-exact JSON boolean. Only `false` from a successful preflight permits the original per-lane plan. A consumer plan requires exact `true`, attempt 1, a successful producer, and exact `true` share availability. Missing or malformed values authorize neither route. A retry uses per-lane execution only when successful preflight explicitly returns `false`; the attempt number alone does not select fallback. The always-run aggregate verifies its raw selection booleans and producer, upload, artifact, and receipt evidence even when an earlier level fails. Consumer TestReceipts are emitted only after artifact verification and candidate script-plan execution both succeed, in standard and protected workflows.

These controls do not enroll an adopter. `config/ci-build-artifact-policy.json` remains integer version `1` with an empty `repositories` object. Enrollment first requires runtime enforcement over the actual executing caller graph, including immutable pins, roles, prerequisites, outputs, and aggregate requirements. Only after that enforcement lands may a candidate immutable canonical revision carry one unmerged canary-only policy row and a generated external caller pinned to that revision. The outside-Verjson canary must pass before that row is merged. No broader sandbox egress or artifact-consumption exception is authorized here.

## Amendment 2026-10-26 — share normalized script-plan validation

- **Issue:** [Verjson/.github#1869](https://github.com/Verjson/.github/issues/1869), Change 3 slice 2.
- **ARB:** GO from Astra, Sol, and `code-reviewer`; Fable and Opus review tools were unavailable.

Add `.github/actions/node-ci-script-plan/normalized_entries.py` as the single pure validator for normalized entry shapes. Both the standard Node CI executor and protected candidate executor load it and `script_plan.py` from the exact `JOB_WORKFLOW_SHA` into runner temporary storage; the new module imports the parser only from that same trusted directory. Keep the composite action pin at `3b95498a2b59401c95986a1fec539a2aa4cef2b8`, its files, and its byte-hash invariant unchanged.

The validator owns strict normalized-entry types and booleans, root-before-nested ordering, nested path/index binding, and agreement between nested manifests and normalized entries. Reuse the parser for script grammar and nested manifest validation while preserving current limits, inferred service rules, Unicode whitespace handling, duplicate JSON key behavior, and blank/default versus explicit-empty semantics. Keep filesystem containment, package-script lookup, service/environment authorization, runner admission, sandbox setup, and receipts in the trusted executors. Keep the protected workflow generator as a transformer and regenerate its twin and the runner-isolation/required-identity digests.

Golden cases and both executor call paths cover valid and malformed normalized shapes, including fail-closed rejection of level wrappers. No runtime authorization, containment, or execution behavior moves into the pure validator.

## Amendment 2026-10-27 — bind ArtifactSet selection to the caller workflow
- **Issue:** [Verjson/.github#1869](https://github.com/Verjson/.github/issues/1869), D1 caller-graph authorization.
- **ARB:** GO for exact caller-workflow digest binding from Astra, Sol, and `code-reviewer`; Fable and Opus review tools unavailable. Enrollment remains NO-GO.

Trusted ArtifactSet policy rows must contain the caller workflow path and SHA-256 digest. Preflight derives the path from `GITHUB_WORKFLOW_REF`, reads its regular Git blob at `CALLER_WORKFLOW_SHA` (the existing value from `${{ github.workflow_sha }}`), and compares the bytes with the approved digest. This binds the bytes of that caller file, including its declared `needs` edges, immutable reusable-workflow `uses` pins, artifact output wiring, and aggregate job. It does not bind separate local reusable workflow files that the caller may reference. A workflow path or digest mismatch makes preflight select independent lane plans; producer or consumer role reauthorization fails closed with the mismatch reason.

No policy row may be added until local reusable workflow delegation is rejected or every referenced local workflow is bound by the authorization check. The loader accepts rows only under policy version 2 and rejects non-empty version 1 tables; the checked-in version 1 table remains empty. Enrollment must also resolve the policy/pin cycle: the caller digest depends on the canonical workflow pin, while the policy row is currently loaded from that same canonical workflow revision. The current same-revision update sequence cannot establish a new row and its caller digest by itself. Resolve this through an independently trusted policy publication or a reviewed trust-anchor design before enrollment.

The required aggregate's merge protection is a separate enrollment prerequisite. Before any policy row is added, independently verify that the aggregate is required by active branch protection or rulesets; the runtime digest check does not prove that protection. The policy table remains empty until these checks and the other enrollment gates pass.

## Amendment 2026-10-27 — public pull-request routing and review cancellation
- **Issues:** [#1831](https://github.com/Verjson/.github/issues/1831), public reusable-workflow isolation; [#1869](https://github.com/Verjson/.github/issues/1869), caller-side cancellation.
- **ARB:** Astra, Sol, and `code-reviewer` converged on the full design; the selector-only patch was NO-GO. Fable and Opus review tools were unavailable.
Public reusable-workflow entrypoints are evaluated for all five public PR events: `pull_request`, `pull_request_review`, `pull_request_review_comment`, `merge_group`, and `pull_request_target`. Public callers route to the literal GitHub-hosted runner before caller runner inputs or configured lanes; denied workflows must emit a failing sentinel and guard every job so an all-skipped workflow cannot report success. The package-backed `public-v1` profile always uses the hosted runner, including on private repositories and non-PR event contexts. Control-plane exceptions are limited to workflows that do not check out caller content.
The reusable `ai-review-merge.yml` worker has no workflow-level concurrency or dispatch trigger. Direct dispatch uses generated `ai-review-merge-dispatch.yml`, which owns the per-pull-request concurrency group; this preserves caller-side cancellation while keeping the externally pinned worker path stable. Tests pin the generated caller and worker separation.

## Amendment 2026-10-28 — bound caller-workflow digest verification
- **Issue:** [Verjson/.github#1930](https://github.com/Verjson/.github/issues/1930), repository-controlled caller-workflow blob size.
- **ARB:** GO on the 1 MiB admission cap and bounded hashing; Astra and Sol converged. Fable and Opus Agent review tools were unavailable.
The caller workflow blob at `CALLER_WORKFLOW_SHA` is rejected before extraction when its Git-reported size exceeds 1 MiB. Accepted blobs are written to a temporary file with a 30-second subprocess timeout, checked for exact byte count and successful extraction, and hashed in 64 KiB chunks. The limit bounds verifier output and hashing work; it does not claim to bound Git's internal object reconstruction or prior fetch and checkout costs. Digest comparison, path and mode checks, fallback selection, and enrollment gates are unchanged.

## Amendment 2026-10-28 — Playwright system-library profile (#1875)

Local package provenance for the reviewed archive key is `ubuntu-keyring` 2023.11.28.1build1: the downloaded `.deb` SHA256 is `c377ccf26964f4c206c05c0bc7adb708e031beb919bb9a0ff63af983d064cd66`; extracting its `ubuntu-archive-keyring.gpg` yielded SHA256 `80a36b0a6de2f69f49d2df75ef473ccde121e9e190b9ea01d20a4f63778d5c31`. This does not verify the actual hosted runner key bytes; hosted acceptance must confirm the pinned digest before the profile is accepted. The catalog and provisioner pin that key digest. Before APT starts, the trusted provisioner checks the canonical source path, opens the key without following links, verifies its root ownership, stable file identity, and exact bytes, then copies the key into the private invocation root; the parent directories' modes are not an admission condition (2026-11-12 amendment below). APT uses only that root-owned, read-only snapshot in all `Signed-By` entries. A missing, changed, oversized, replaced, or mismatched key fails closed. A runner-image key rotation requires fresh package provenance and an explicit digest/catalog review; it must not be handled by relaxing metadata checks or copying whatever key the host provides.

D2 is resolved for the fixed profile `playwright-chromium-1.63.0-ubuntu-24.04-amd64`. A trusted GitHub-hosted Ubuntu 24.04 amd64 step may install the profile’s exact Chromium system-library archives offline after validating the signed Ubuntu Noble package indexes, exact dependency plan, package versions, sizes, and SHA256 digests of every archive it installs; closure packages the image already ships at or above their pins are left in place (2026-11-12 amendment below). The catalog accepts only the fixed profile ID; callers cannot supply package names, versions, URLs, paths, or commands. The trusted step writes a root-owned receipt under `/run`, which the runner verifies immediately before the existing Bubblewrap launch. The lane’s network policy and existing read-only system mounts remain unchanged. Browser binaries and cold-cache seeding remain separate; no apt or Playwright `install-deps` command runs in the untrusted candidate. PostgreSQL profile provisioning remains a separate contract.

APT receives a root-owned, non-writable `APT_CONFIG` under its private temporary root. Before APT reads configuration parts, that file redirects `Dir::Etc::Parts` to an empty private directory and `Dir::Etc::main` to `/dev/null`; the sanitized environment passes the exact file to `apt-get`, `apt-helper`, and `apt-get indextargets`, while fixed signed sources and later isolation options remain in force. Before installation, the provisioner audits `/etc/dpkg/dpkg.cfg` and the exact Noble fragment glob `/etc/dpkg/dpkg.cfg.d/[0-9A-Za-z_-]*`. The scanner opens configuration without following symlinks, checks root ownership, mode, stable file identity, and size limits, and rejects any physical line of 1023 bytes or more before comment or whitespace processing. It accepts only the narrow benign directives and hook grammar; quoted or assigned `no-debsig`, differential options, malformed syntax, and unknown directives fail closed.

Every global `pre-invoke`, `post-invoke`, or `status-logger` hook fails closed except a hook in the exact `/etc/dpkg/dpkg.cfg.d/needrestart` file. That exception is admitted only after `dpkg-query` confirms the installed package identity, version, and architecture and the installed bytes match the exact file in the corresponding `.deb`, whose control identity, size, and SHA256 match the authenticated Noble package index. The installer runs in a private mount and PID namespace with a read-only copy of `/etc/dpkg` that omits only this verified fragment and a private empty read-only `HOME`. Directory snapshots compare stable identity, ownership, and mode while ignoring mutable directory counters; the complete loaded `/etc/dpkg` configuration tree and file bytes must remain unchanged on the host. Any namespace setup, descendant teardown, or cleanup failure prevents a receipt.

The actual installed-state plan must be nonempty for hosted acceptance and may not install, upgrade, downgrade, or reinstall `dpkg`; this check runs before package downloads or package mutation. The reviewed closure may list `dpkg`; the guard applies only to what the actual plan would change (2026-11-12 amendment below). APT, dpkg queries, and `dpkg-deb` use one supervised subprocess path that handles SIGTERM, timeout, child-spawn registration races, and TERM-resistant descendants. No receipt is written until the child process group and private temporary state are gone and the installed package state and dpkg audit pass.

Maintainer scripts from the exact archives in the reviewed closure execute as root on the trusted ephemeral GitHub-hosted runner. When dpkg upgrades an installed package, it may also invoke scripts from the prior runner-image version, so trust includes the runner image’s installed package state. The private namespace masks dpkg configuration and the private home only; it is not a general filesystem sandbox. The profile step completes before the untrusted candidate runs, uses no secrets, and preserves the lane’s existing network policy. The pre-merge acceptance job is limited to same-repository pull requests, requests only `contents: read`, selects the fixed GitHub-hosted Ubuntu 24.04 image, and records runner-image identity, the real nonempty install plan, receipt verification, host-config comparison, dpkg audit, and receipt cleanup.

## Amendment 2026-11-02 — authenticate the inner supervisor before control

- **Issue:** [Verjson/.github#1966](https://github.com/Verjson/.github/issues/1966).

Treat Bubblewrap's reported host PID and its pidfd as provisional until the blocked
trusted PID 1 returns a fresh host challenge on its private result stream. Version 3
of the wrapper protocol requires the proof between readiness and the separate
launch or abort decision. The host compares the nonce and PID namespace, verifies
the pinned process remains live across namespace inspection, and only then may
publish the namespace or signal the inner pidfd. Missing, malformed, stale, or
duplicate proof fails closed; pre-authentication cancellation uses the outer pinned
group and preserves the host signal. A cancellation-source failure prevents plan
receipt acceptance even if the source later recovers.

This restores the intended identity boundary; a numeric PID and a namespace inode
alone do not authenticate a process after PID reuse. The challenge relies on the
pre-candidate wrapper exclusively holding its control and result endpoints. It does
not establish hosted AppArmor or kernel support, and the outer atomic launcher and
trusted build handoff remain separate delivery requirements. Signaling the pinned
supervisor group uses `PIDFD_SIGNAL_PROCESS_GROUP`, so secretless script plans
require Linux 6.9 or later and fail closed with a message naming that requirement on
older kernels, including `ubuntu-22.04` lanes selected through `CI_LANE_*`.

## Amendment 2026-11-02 — disclose the shared-workspace writer assumption

- **Issue:** [Verjson/.github#1966](https://github.com/Verjson/.github/issues/1966).

The operator accepts the residual risk that another host process with write access
can replace or move workspace mount destinations while a secretless script plan
is prepared or running. Both standard and protected jobs must disclose this
assumption in an Actions warning and job summary before starting the script plan.
A pinned source descriptor does not pin the destination, and this disclosure is
not evidence that competing host writers are absent. Candidate-process cleanup,
receipt validation, hosted sandbox acceptance, and merge protections remain
independent requirements.

## Amendment 2026-11-06 — PID 1 reaps adopted orphans while the candidate runs

- **Issue:** [Verjson/.github#2043](https://github.com/Verjson/.github/issues/2043).

The 2026-10-25 amendment had PID 1 wait exclusively for its direct child and reap
adopted children only during cleanup. Under `--as-pid-1` the supervisor is the
namespace init, so every orphan is re-parented to it; a killed orphan stayed a zombie,
and therefore a process-group member, until the candidate ended. Candidates that kill
a process tree and wait for `kill(-pgid, 0)` to fail timed out, which broke
`ci / build-test` for v4.4.0 adopters (Verjson/verjson-ai run 42152694304).

PID 1 now reaps adopted children on every candidate polling cycle, as an init does.
The reaper must never consume the candidate's own status: `Popen` maps a lost status
(`ECHILD`) to return code 0, so a bare `waitpid(-1)` that wins the race would turn a
failing candidate into a pass. The reaper therefore peeks with
`waitid(P_ALL, WEXITED | WNOHANG | WNOWAIT)` and reaps only the specific exited pid,
stopping when the peeked pid is a candidate whose `Popen.returncode` is still unset;
`Popen.poll()` remains the only consumer of that status. A zombie's pid cannot be
reused until it is reaped, so the peek and the targeted reap name the same process.
Recording a stolen status back onto the `Popen` object was rejected: it depends on
every reaping path remembering to forward the status, and a single omission fails open.
`reaped` in the terminal record still counts the candidate once plus each adopted child.

## Amendment 2026-11-12 — protected generator byte tripwire

- **Issue:** [Verjson/.github#1875](https://github.com/Verjson/.github/issues/1875); pull request [Verjson/.github#1938](https://github.com/Verjson/.github/pull/1938).

`scripts/gen-node-ci-protected.py` bounds the canonical `node-ci.yml` source and its
generated protected twin. The 2026-10-25 build-once change set both bounds to 480,000
bytes, about 4.5 KiB above the largest file reviewed at the time (the then 475,474-byte
protected workflow); no platform limit was derived. Merging the Playwright profile with
the Prisma engine staging and supervisor changes made the canonical source 483,271 bytes.
Both bounds rise to 490,000 bytes, restoring a similar margin above the 483,271-byte
source and the 467,757-byte protected output. The bounds remain growth tripwires:
crossing one is a review point, not a routine bump. This raise is a labeled stopgap.
The durable remedy is to move inline candidate-execution heredocs from the canonical
workflow into the pinned trusted helper modules, so that per-feature workflow glue stays
small and the files regain headroom.

## Amendment 2026-11-12 — archive key parents and installed-closure pins (#1875)

- **Issue:** [Verjson/.github#1875](https://github.com/Verjson/.github/issues/1875); pull request [Verjson/.github#1938](https://github.com/Verjson/.github/pull/1938).

**Archive key parent directories.** Hosted acceptance failed on every head of #1938 through run 40726247539 with `Ubuntu archive signing key parent is unsafe (/usr/share, uid=0, mode=0777)`: the GitHub-hosted Ubuntu 24.04 image ships `/usr/share` world-writable, so the 2026-10-28 parent-chain mode check could never pass there. That check added no integrity. The key's bytes are pinned by SHA256 and read through a single no-follow descriptor whose type, root ownership, device/inode identity, size, and timestamps are re-checked before and after the read; only the authenticated bytes are copied into the private root-owned snapshot that APT uses. A writable parent can therefore only cause a different file to be read, and any bytes other than the pinned key fail with `Ubuntu archive signing key digest mismatch`. The parent-mode check is removed; the canonical-path, descriptor, identity, and digest checks remain. Tests cover a `0777` parent with authentic bytes (admitted) and with substituted bytes (refused for the digest).

**Pin only what the plan installs.** The 2026-10-28 design requested all 148 closure packages at exact versions and required each to be installed at exactly that version. The closure is computed against an empty system, so it includes packages the hosted image already ships, such as `libc6`, `libssl3t64`, `libsystemd0`, and `zlib1g`, which the image refreshes from `noble-updates` and `noble-security` (for example `libc6` 2.39-0ubuntu8.12 in `noble-security` against the 8.9 pin). The exact design would therefore demand a downgrade of a security-patched image library, and would fail outright once a pinned version left the signed index, because the `noble-updates` and `noble-security` indexes publish only the newest version of each package.

The decision:

1. A closure package that dpkg reports as installed (`ii`) for the pinned architecture at a version at or above its pin, under dpkg's version ordering, is accepted as the image provides it and is not requested.
2. Only closure packages that are missing or older than their pin are requested, each at its exact pinned version. Every row of the resulting APT plan must be a closure package at its exact pin, so a dependency that needs an unpinned version, including a newer version of an image package, fails closed. Every planned package's signed index record must equal its pin, and every downloaded archive must match the pinned size, SHA256, and control identity. The `dpkg` plan guard is unchanged.
3. After installation, the receipt records every closure package at its actual installed version, at or above its pin; verification before the candidate launch still detects any later change.
4. The catalog-only `Dir::State::status=/dev/null` simulation is removed. It could only succeed while every pin was still in the signed indexes. That the catalog is the complete dependency closure is a property established when the catalog is reviewed; at run time, the exact-pin plan check and the post-install closure check enforce it against the real image.

Alternatives considered: keeping exact whole-closure pins (downgrades patched image libraries and decays as soon as Ubuntu publishes an update); additionally requiring each image package's installed version to appear in the signed index (refuses any image built before the newest update, because the update pockets list only the newest version, and a version string attests no bytes, since dpkg keeps no archive digest); and installing whatever the signed index offers (gives up the reviewed pin for what the profile adds). The trade-off accepted: the profile verifies what it installs and does not re-attest the runner image's own packages, which are already the trust base for the kernel, `sudo`, Python, and dpkg that run the provisioner; a package older than its pin is upgraded to the pin, never accepted.

**Re-pin cadence.** A pinned version that a planned install needs disappears from the update pockets when Ubuntu supersedes it, and provisioning then fails closed with an unpinned-plan or missing-version error rather than installing anything unreviewed. Re-pin the catalog (new versions, sizes, SHA256 digests, manifest and catalog digests, re-reviewed against the signed indexes) whenever that failure appears in hosted acceptance or an adopter run, and with every Playwright profile version bump. Hosted acceptance runs on every catalog change and must pass on the ready pull request before merge. A scheduled freshness probe would report pin decay before adopters do; it is not added here, because it would widen the fixed hosted placement that ADR 0240's 2026-10-28 amendment limits to pull requests.

## Amendment 2026-11-13 — verify the privileged Playwright helper and seal the APT cache
- **Issue:** [VerJSON/.github#1875](https://github.com/Verjson/.github/issues/1875); the initial profile shipped in [PR #1938](https://github.com/Verjson/.github/pull/1938).
The protected Node workflow downloads `scripts/ci_playwright_system_libraries.py` from its pinned `JOB_WORKFLOW_SHA` and records the SHA-256 of those bytes. Before privileged provisioning and receipt cleanup, each step copies the helper into a root-owned, private `/run` directory, verifies the copy against that digest, and invokes only the verified copy with isolated Python. The runner-writable source file is never passed to `sudo`.

After APT finishes downloading the exact planned archives, the provisioner recursively transfers ownership of every entry beneath the private cache and archive directories, including `partial/` and nested entries, before checking archive digests and control identities. Any ownership-transfer failure stops before archive verification or offline installation. This prevents `_apt` from replacing a checked archive before installation. The archive cache must still match the exact planned package set, and the `dpkg` mutation guard remains in force.

The registered Playwright profile suite checks that recursive ownership operations precede the first archive verification and covers both privileged helper call sites. It injects an ownership-transfer failure and digest mismatches, proving no verification or privileged helper execution follows. Mutation checks killed omissions of recursive descent, the pre-verification seal, per-entry ownership transfer, cache-parent ownership, helper digest output, either privileged digest comparison, root-owned copies, and execution from the runner-writable source.

Trusted package-command failures report only an allowlisted operation stage, numeric exit code, and recognized APT/dpkg reason category. The helper does not expose command arguments, paths, or captured output in workflow logs, while distinguishing index update, plan simulation, archive download, and isolated offline installation failures.
The catalog advances `libc6` to `2.39-0ubuntu8.12` and `libglib2.0-0t64` to `2.80.0-6ubuntu3.10`, replacing the older `8.9` and `3.9` revisions. Hosted acceptance also requires the corresponding `libc-bin`, `libc-dev-bin`, `libc6-dev`, `libc6-i386`, `libglib2.0-data`, and `locales` package records so apt can resolve the pinned package plan without selecting an unreviewed package. All eight sizes, filenames, and SHA-256 digests came from Noble `Packages` indexes whose `InRelease` signatures and index hashes were checked against the pinned Ubuntu archive key; downloaded archives matched those records. The verified `libc-dev-bin`, `libc6-dev`, `libc6-i386`, and `locales` `2.39-0ubuntu8.12` versions are latest in both Noble updates and security. These are minimum reviewed versions: the runner retains newer installed packages, and provisioning raises only absent or older packages to their reviewed floor.

## Amendment 2026-11-14 — offline libc maintainer scripts in the private namespace (#1875)

- **Issue:** [Verjson/.github#1875](https://github.com/Verjson/.github/issues/1875); pull request [Verjson/.github#2088](https://github.com/Verjson/.github/pull/2088).

Hosted acceptance run 43568392727 showed the pinned `libc6` upgrade failing in its post-installation script with status 1. The runner has `/run/systemd/system`, but the final package installation runs in a private PID namespace with no reachable system manager; libc's post-installation script therefore fails when `systemctl daemon-reexec` cannot connect to PID 1. A Noble Docker reproduction confirmed that the `.9` to `.12` upgrade fails without offline mode and succeeds when only the final APT invocation receives `SYSTEMD_OFFLINE=1`. Set this environment flag on the isolated offline install alone, so package scripts treat manager operations as offline while index refresh and archive download retain their normal environment. Keep the `.12` security floor: older runner packages move forward to the reviewed version, and newer installed packages remain untouched. The namespace-install test asserts the flag is present in the final APT environment.

## Amendment 2026-11-15 — pin the secretless compatibility lane executor (#1869)

- **Issue:** [Verjson/.github#1869](https://github.com/Verjson/.github/issues/1869).

The 2026-11-12 tripwire amendment raised both generator bounds to 490,000 bytes and named the durable remedy: move inline candidate-execution heredocs into pinned helper modules so the workflow files regain headroom. The largest remaining heredoc was the runtime-resolved secretless compatibility lane executor, about 61 KiB of Python inside both `node-ci.yml` and its generated protected twin.

That executor now lives in `scripts/ci_secretless_compatibility_lanes.py`. Each workflow fetches it from `raw.githubusercontent.com/Verjson/.github/${JOB_WORKFLOW_SHA}/scripts/ci_secretless_compatibility_lanes.py`, requires a regular file, mode `0400`, a single link, and a SHA-256 digest, then runs `python3 -I` on that file with the `run` command. The protected generator still rewrites the step's condition, compatibility request, and credential scrub; it does not keep a second copy of the lane program. The standard and protected lane programs were already the same Python.

Measured after the move: `node-ci.yml` is 411,119 bytes (was 485,707) and `node-ci-protected.yml` is 406,822 bytes (was 481,410). Both bounds drop from 490,000 to 416,000, leaving 4,881 bytes above the larger file. Crossing either bound remains a review point, not a routine bump. Build-once ArtifactSet work stays out of this slice.

## Amendment 2026-11-15 — pin the secretless rebuild lifecycle executor (#1869)

- **Issue:** [Verjson/.github#1869](https://github.com/Verjson/.github/issues/1869).

The compatibility-lane move left the approved lifecycle rebuild as the next inline candidate-execution heredoc: 22,485 bytes of Python inside both `node-ci.yml` and its generated protected twin. The standard and protected programs were already the same Python.

That program now lives in `scripts/ci_secretless_rebuild_packages.py`. Each workflow fetches it from `raw.githubusercontent.com/Verjson/.github/${JOB_WORKFLOW_SHA}/scripts/ci_secretless_rebuild_packages.py`, requires a regular file, mode `0400`, a single link, and a SHA-256 digest, then runs `python3 -I` on that file with the `run` command. The protected generator still rewrites the step's condition and credential scrub; it does not keep a second copy of the rebuild program.

Measured after this move: `node-ci.yml` is 384,927 bytes (was 411,119) and `node-ci-protected.yml` is 380,630 bytes (was 406,822). Both bounds drop from 416,000 to 390,000, leaving 5,073 bytes above the larger file. Crossing either bound remains a review point, not a routine bump. Build-once ArtifactSet work stays out of this slice.

## Amendment 2026-12-16 — acquire the fixed public Postgres image anonymously

The constrained Postgres profiles already name one fixed public amd64 digest. Acquire it explicitly before creating database state, with a private empty Docker configuration and home, an explicit environment allowlist, bounded command timeouts, and the standard hosted local daemon. Resolve the acquired local image identity before proceeding. The profile continues to run its original immutable full reference, with `--pull=never`; its existing image, platform, network, user, mount, privilege, socket, client-bundle and cleanup checks remain in force.

Use the same explicit daemon for every profile operation: startup, inspection, execution, logs, copying and cleanup. Arbitrary caller Docker endpoints, contexts, TLS settings and registry credentials are excluded; only the explicitly generated bootstrap password is passed to the container-start command. The source-pinned shared acquisition helper is fetched at the reusable workflow's immutable execution SHA, then its exact source bytes are hash-checked before loading without a bytecode cache or import-path widening. Failures report only fixed reason codes, and the private acquisition configuration is removed on success, failure and handled interruption.

Hosted observations in [PR #2464](https://github.com/verJSON/.github/pull/2464) showed both reviewed public digests failing their first default/minimal-client acquisition attempts and succeeding with an isolated client. The later default-client AGE pull also succeeded, so caching, ordering and provider timing remain confounders. These observations support testing explicit anonymous acquisition; they do not prove a stable ambient-credential root cause. Delivery still requires exact-head Postgres hosted acceptance and the affected adopter's real CI.

This refinement applies to the fixed public Postgres profiles. Generic `db-image` and `cache-image` behavior is unchanged by this slice; anonymous acquisition for those arbitrary image inputs requires a separate explicit opt-in contract. ADR 0234's hosted-only secretless boundary is unchanged.

## Amendment (2026-12-16) — explicit anonymous generic service image acquisition

Part of [AI#999](https://github.com/verJSON/verjson-ai/issues/999) and
[AI#1003](https://github.com/verJSON/verjson-ai/issues/1003). The canonical
`anonymous-service-images` boolean defaults to `false`: generic DB/cache image
references and the current Docker credentials/context remain unchanged unless
a caller explicitly opts in. Fixed public Postgres profiles retain their
separately reviewed anonymous acquisition behavior.

The opt-in requires secretless execution on an actual GitHub-hosted Linux
runner. Trusted setup stages both helpers from the immutable executing workflow
SHA and verifies their regular-file shape, bounded bytes and pinned digests.
Acquisition uses the existing public-image helper, private empty HOME/config,
and the fixed local daemon. Startup consumes the returned image identity with
`--pull=never`; health, inspection, port lookup and cleanup use that same daemon.
A failed pull never falls back to inherited credentials or cached startup. The
generic service environment validator is extracted unchanged into the trusted
adapter, retaining Bash parsing and existing diagnostics in both modes. This
recovers real workflow growth headroom without raising the 390000-byte source
or output limits. No service means no helper staging or acquisition.

Generated callers opt in through typed per-level inputs using the existing
`--levels` producer. ArtifactSet profiles already hash those inputs; the missing
runtime default/environment projection is added so effective-input comparison
also covers the mode. No duplicate identity field or new generator CLI is added.
Existing service-backed sharing restrictions remain. Tests verify emitted
steps, legacy context/argv equivalence, malformed helper refusal, fail-closed
acquisition and cleanup, producer mode propagation, and runtime identity.
Hosted implementation qualification remains a delivery gate; earlier canary
mode correlation and reverse-control success do not establish registry or
credential causality. No self-hosted qualification or merge authority is granted.
