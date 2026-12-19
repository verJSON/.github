# Reusable Node workflow controls

`node-ci.yml` and `node-release.yml` bound each job to 30 minutes after a runner
starts it. Queue time is not part of that bound. Callers with a legitimately
longer suite can set the numeric `timeout-minutes` input:

```yaml
jobs:
  ci:
    uses: Verjson/.github/.github/workflows/node-ci.yml@<release-commit-sha>
    with:
      timeout-minutes: 45
```

For a temporarily slow browser shard, `node-ci.yml` also accepts numeric
`build-test-timeout-minutes`. It changes only the `build-test` job budget;
eligibility and dependency acquisition keep `timeout-minutes`. The default `0`
inherits that shared input, including a nondefault value. Overrides must be
integer minutes from 1 to 360; negative, fractional or larger values fail.
For a caller matrix, opt in only on the affected leg:

```yaml
jobs:
  browser:
    strategy:
      matrix:
        include:
          - browser: chromium
            build-timeout: 45
          - browser: firefox
            build-timeout: 0
    uses: Verjson/.github/.github/workflows/node-ci.yml@<release-commit-sha>
    with:
      timeout-minutes: 30
      build-test-timeout-minutes: ${{ matrix.build-timeout }}
```

Typed `ci-levels.json` callers can set the same numeric input on just the
affected level using the existing SHA + `--levels` generator. No test selection,
per-test timeout, assertion, runner selection, job name or required check changes.
Remove this temporary opt-in once the underlying test-runtime issues are fixed
and representative GitHub-hosted runs consistently finish below 30 minutes
with headroom and coverage intact. This is a job budget, not a higher default
or evidence that the slow tests are fixed; `node-release.yml` is unchanged.

Both workflows default GitHub Actions cache transfer **off** on the persistent
self-hosted pool. The runner's local npm download cache remains available, while
the accumulated cross-repository cache is never restored from or uploaded to
Actions. This avoids the failure observed in `Verjson/toquorum` run
`30363686973`, where a 4.1 GB cache kept each runner occupied for another 17–27
minutes after useful work completed. Omitting the input is equivalent to
`cache: false`.

Enable `cache: true` only for an isolated/cold runner that benefits from remote
restore. Enabled caches use a job-scoped directory under `runner.temp`, never
the persistent global npm cache, and default to a 1024 MB upload limit. Caches
over `cache-max-mb` are reported and cleared before setup-node's post step:

```yaml
jobs:
  ci:
    uses: Verjson/.github/.github/workflows/node-ci.yml@<release-commit-sha>
    with:
      cache: true
      cache-max-mb: 512
      cache-dependency-path: packages/service/package-lock.json
```

`cache-dependency-path` may also be a glob understood by `hashFiles` and
`actions/setup-node`. If it matches no lockfile, caching is skipped and the job
continues normally. In secretless npm mode, `cache: true` instead uses that hash
for an exact-key cross-run cache containing only SHA-512-verified
`registry.npmjs.org` content blobs selected by the current lockfile. The workflow
rejects metadata, symlinks, unexpected paths, corrupt content, internal package
identities, and private/public digest collisions before npm runs. Credentialed
acquisition state, private blobs, npm configuration, and credentials never enter
the persistent cache. Secretless pnpm keeps its existing uncached behavior.
The canonical node-release publisher also hashes a versioned namespace marker into its exact
npm cache key, so tokenless runs cannot restore entries written by earlier credentialed runs.
Registry authentication is independent of the job token and caching: callers
that install private `@verjson` packages pass
`NODE_AUTH_TOKEN`. Every caller also grants `packages: read` because the reusable
acquisition job requests it, although the build job itself requests no package
permission.

Playwright consumers may additionally set `browser-cache: true`. It is default-off
and active only in the credentialless secretless build job. The workflow creates
a fresh mode-`0700` directory below `runner.temp`, exports it as
`PLAYWRIGHT_BROWSERS_PATH`, and caches it under an exact
OS/architecture/lockfile key with no prefix restore. Restored and newly populated
trees reject symlinks and special entries and are capped at 10,000 files and 1
GiB; the directory is always scrubbed. The runner account's global home cache is
never read or saved. It never includes npm state or runs in credentialed
acquisition. System packages installed by `playwright install --with-deps` remain
outside this cache.

For validation of repositories with approved private dependencies, the
`secretless-pr` and `secretless-trusted-ref` modes split acquisition from
repository-controlled execution. The
acquisition job requests only `contents: read` and `packages: read` plus the
explicitly mapped package token, validates every package under the exact approved
scopes against the newline-separated package allowlist and GitHub Packages URL,
rejects repository
`.npmrc` files, and populates a cache with only the exact private download URLs
under a job-created config that scopes the token to `npm.pkg.github.com`.
When the lock contains no internal package and the allowlist is empty,
acquisition creates an empty content set without making a tokened npm request.

Secretless callers may set `package-manager: pnpm`. The caller must commit
`pnpm-lock.yaml` lockfile version 9 and an integrity-pinned Corepack
`packageManager` value such as `pnpm@11.20.0+sha512.<digest>` in `package.json`.
The same exact package/scope/URL/SHA-512 policy applies. Acquisition downloads
only those reviewed private tarballs and runs no pnpm command. After credential
scrub, the build imports the verified blobs into a run-attempt-local pnpm store
and runs `pnpm install --frozen-lockfile --ignore-scripts --prefer-offline`.
The default remains `npm`, so existing callers and their package-lock behavior
do not change.

A pnpm-only caller adds the same input to both secretless jobs and can retain its
ordered browser-test plan:

```yaml
with:
  package-manager: pnpm
  secretless-pr: true
  approved-internal-packages: |
    @verjson/identity-contracts
  secretless-ci-script-plan: >-
    ["typecheck", "build", "test:visual"]
```

Use `secretless-trusted-ref: true` instead of `secretless-pr` in the trusted-ref
job; all other package policy and script-plan inputs must remain identical.
No install or lifecycle script runs in acquisition. The default approved scope is
`@verjson`; callers that need another internal scope must name it exactly and set
the protected repository variable `CI_SECRETLESS_PACKAGE_POLICY` to a JSON
object containing the exact `scopes` and `packages` arrays. An optional auxiliary
source resolves one repository-controlled pin to a full commit SHA, performs one
sparse private checkout, and adds only the exact sparse content path to the
transfer. Its four input fields must exactly match protected repository variable
`CI_SECRETLESS_AUXILIARY_POLICY`, so a PR cannot redirect the acquisition
token to another repository or path. It transfers npm's verified content-addressed download
cache, never `node_modules`, under an 80 MiB payload cap. Acquisition saves the
two-file envelope under an unguessable run-bound Actions cache key with no restore
prefix. A failed-job rerun may reuse an immutable envelope produced by an earlier
attempt of that same workflow run; a future attempt or another run is rejected.
The build job requires that exact cache hit and verifies the run, producer
attempt, package-lock digest, auxiliary repository/commit/path identity, payload
digest, and size before running
`npm ci --prefer-offline --ignore-scripts` with package, Git, cloud, and OIDC credential
paths empty. Job-local `always()` cleanup removes acquisition and restored state
on success, failure, and cancellation. No Actions artifact is created. Secretless
mode never passes `cache: true` to `setup-node`; its private handoff remains one
unguessable run-bound key with no prefix restore. When explicitly enabled, the
separate cross-run cache contains only the verified public blobs described above.
Consumer npm commands still use a job-scoped runtime cache removed at teardown:

```yaml
jobs:
  ci:
    permissions:
      contents: read
      packages: read
      statuses: read
    uses: Verjson/.github/.github/workflows/node-ci.yml@<immutable-sha>
    with:
      secretless-pr: true
      cache: true
      browser-cache: true
      approved-internal-packages: |
        @verjson/identity-contracts
        @verjson/tsconfig
    secrets:
      NODE_AUTH_TOKEN: ${{ secrets.NODE_AUTH_TOKEN }}
```

Do not use `secrets: inherit` on this route. Every caller grants `packages: read`
because reusable-workflow job permissions cannot elevate the caller permission
ceiling, even when `NODE_AUTH_TOKEN` is a dedicated token. That capability exists
only in acquisition. The build job retains only `contents: read` and scrubs
GitHub token paths before repository commands. All
PR acquisition and build jobs ignore the caller runner override and use the
isolated untrusted lane or a fresh hosted fallback. `secretless-pr` rejects
non-PR events and fork PRs. Both modes reject schema submodules, repository npm
config, unlisted internal packages, non-GitHub package URLs, old lockfile
formats, and unused
allowlist entries. Forks fail closed because pull-request secrets are unavailable;
do not replace `pull_request` with `pull_request_target` to obtain them. Existing callers keep
the original single-job install path because the mode defaults off.

Trusted post-merge or direct-ref validation uses a separate caller job with
`secretless-trusted-ref`: true. The credentialed acquisition job still runs on
the isolated lane and still executes no repository lifecycle or consumer script.
When eligibility succeeds, the credentialless build job uses the configured
`CI_LANE_UNTRUSTED` lane ahead of any caller runner input, because its lifecycle
rebuild and candidate sandbox require a GitHub-hosted Linux runner. A non-success
eligibility result or falsy parsed lane uses literal `ubuntu-24.04`; the
pre-checkout guard fails the required job if eligibility or acquisition does not
complete. The build runs after checkout credentials and package, Git, cloud, and
OIDC paths are scrubbed. Only that job moves: eligibility keeps the caller's
route and, in either secretless mode, fails before acquisition unless
`CI_LANE_UNTRUSTED` selects a single standard GitHub-hosted Linux image
([ADR 0234](decisions/0234-route-secretless-trusted-ref-builds-to-the-hosted-lane/README.md)). Admission accepts only `push` and an explicit `workflow_dispatch`;
`pull_request`, `pull_request_target`, schedules, and every other event fail before
token use. The two booleans are mutually exclusive. A trusted push bypasses a
stale `renovate/stability-days` status. Existing eligibility behavior stays
intact for other events, while explicit dispatch retains its established
manual override.

Keep event admission and permissions visible in the caller. Do not use
`secrets: inherit`; map only `NODE_AUTH_TOKEN` into each reusable invocation:

```yaml
on:
  pull_request:
  push:
    branches: [main]
  workflow_dispatch:

jobs:
  pull-request:
    if: github.event_name == 'pull_request'
    permissions:
      contents: read
      packages: read
      statuses: read
    uses: Verjson/.github/.github/workflows/node-ci.yml@<40-hex-canonical-contract-sha>
    with:
      secretless-pr: true
      approved-internal-packages: '@verjson/identity-contracts'
    secrets:
      NODE_AUTH_TOKEN: ${{ secrets.NODE_AUTH_TOKEN }}

  trusted-ref:
    if: github.event_name == 'push' || github.event_name == 'workflow_dispatch'
    permissions:
      contents: read
      packages: read
      statuses: read
    uses: Verjson/.github/.github/workflows/node-ci.yml@<40-hex-canonical-contract-sha>
    with:
      secretless-trusted-ref: true
      approved-internal-packages: '@verjson/identity-contracts'
    secrets:
      NODE_AUTH_TOKEN: ${{ secrets.NODE_AUTH_TOKEN }}
```

Both jobs grant `packages: read` because both invoke the reusable acquisition
job. The mapped package token does not change that caller contract.

For parity with PR validation, pass the same exact
`approved-internal-scopes`, `approved-internal-packages`,
`secretless-auxiliary-source`, `secretless-rebuild-packages`,
`secretless-rebuild-env`, and `secretless-ci-script-plan` values to both jobs. That keeps the private cache,
immutable auxiliary tree, rebuild allowlist, and ordered audit/smoke plan
identical across the event split.

Consumers that need a reviewed private auxiliary tree, selective lifecycle
rebuilds, or a repository-specific command sequence keep those choices explicit.
`secretless-rebuild-env` currently accepts only `ONNXRUNTIME_NODE_INSTALL=skip`
for an approved `onnxruntime-node` rebuild.
`secretless-skip-install-scripts` lists exact package names whose install scripts
are deliberately never run, for dependencies that must download a binary or
compile against system libraries the network-denied sandbox cannot provide (for
example an optional `canvas`). Every installed package whose lock marks an
install script (`hasInstallScript`, or `requiresBuild` for pnpm) must appear in
exactly one of `secretless-rebuild-packages` or this list. A name on both lists,
or one the lock does not mark as needing install scripts, fails closed. Skipped
packages stay as extracted under `--ignore-scripts`, nothing executes them, and
the job log prints the skipped set. Matching is by package name, so every installed
copy of a skipped name, including nested versions, is skipped. A lane may skip every script-bearing package
and leave `secretless-rebuild-packages` empty; it then runs the accounting but
no rebuild.
Only a script-bearing package that sits at the top level of `node_modules/` is accounted
for. One that exists only nested (for example under another package's own
`node_modules/`) is outside the accounting: the lifecycle step neither requires it on
either list nor rebuilds it, a skip entry for it reads as stale, and the install's
`--ignore-scripts` leaves it unbuilt without a warning. If a consumer needs such a
native addon at runtime, make it a top-level dependency (so the lock hoists it and the
accounting sees it) or accept that it is absent; do not expect either list to cover it.
A pnpm rebuild also does not set `PNPM_CONFIG_IGNORE_PNPMFILE`, so a repository
`pnpmfile` can run inside the sandbox with the same trust as the rebuilt packages. On GitHub-hosted runners, the
workflow first provisions and verifies its bubblewrap/AppArmor boundary;
the rebuild fails closed on other runner types. npm or Corepack runs in a
Bubblewrap user, PID, and network namespace from a temporary root with only
system tools, the selected Node toolchain, required configuration, the checkout,
and (for pnpm) its Corepack cache mounted. Directory descriptors keep checkout
and tool mounts available after host paths are hidden. The checkout is read-only
and only `node_modules` is mounted writable. The package manager receives a
small environment with no credentials or GitHub Actions command-file paths.
Lifecycle code cannot inspect host process ancestry, use network egress, or
change later workflow commands through `GITHUB_ENV`. Secretless pnpm installs
disable repository pnpmfile hooks, the sandbox accepts only the runner's
canonical Corepack cache, and protected identity checks run before untrusted
scripts. GitHub-hosted non-Linux runners fail with an explicit platform error.

Explicit, nested, and default consumer scripts in secretless mode also run in
Bubblewrap on GitHub-hosted Linux. The workspace remains writable for build
outputs while `.git` is read-only; `RUNNER_TEMP` is replaced by a private
temporary filesystem, so scripts cannot discover or modify the runner's
workflow command files even if they search the host temp directory. The source
reusable preserves its caller-selected network policy; the generated protected
workflow applies its existing service-aware network isolation.
Candidate npm uses `/dev/null` for user configuration and a fresh empty global
configuration file inside the sandbox, while retaining only the generated
private cache setting.

Compatibility lanes also start npm through `/usr/bin/env -i` with an explicit
allowlist, `/bin/bash` as the script shell, `/dev/null` user configuration and a
sealed empty global configuration. Only verified compatibility metadata, fixed
runtime settings and explicitly granted service variables reach this entrypoint.
`VERJSON_COMPATIBILITY_ARTIFACT_SHA256` identifies the same verified artifact
snapshot mounted into the sandbox; consumers must verify it before extraction.

When an npm `package-lock.json` pins Prisma, trusted Node CI code validates the
locked `prisma`, `@prisma/engines`, and `@prisma/engines-version` metadata before
it downloads anything. The capability supports npm lockfile versions 2 and 3 on
GitHub-hosted Ubuntu 24.04 x64 with OpenSSL 3.0. It downloads the locked
`schema-engine.gz` only from `binaries.prisma.sh`, verifies the published
SHA-256 and bounded gzip payload, then exposes the executable outside the
workspace through a read-only bind at `/run/verjson-prisma/schema-engine`.
Candidate scripts receive that fixed path as `PRISMA_SCHEMA_ENGINE_BINARY`;
they do not receive the host staging path or credentials, and their existing
network-isolation policy remains in effect. An `always()` cleanup step removes
only the stage carrying the current run's owner marker. Unsupported metadata
or runner targets fail before candidate scripts run. See
[ADR 0259](decisions/0259-stage-locked-prisma-engine-outside-offline-sandbox/README.md).

The auxiliary source accepts exactly `repository`, `pinFile`, `checkoutPath`, and
`sparsePath`; the pin file must name the same repository and a lowercase 40-hex
commit. Rebuild entries must be exact locked package names. The script plan must
be a unique JSON array of exact `package.json` script names or objects with a
required `script` and optional `unsetEnv` and `requiresServices` fields.
`unsetEnv` may remove up to 16 non-credential environment names for that single
script; package, Git, cloud, and OIDC credential controls cannot be removed.
`requiresServices` is a JSON boolean. The standard `test`, `test:*`, and `*:test`
names keep service-variable access by default; set it to `true` for custom test
names. Only service-enabled scripts receive configured DB/cache values, and
the compatibility lane applies the same exact-script gate and does not inherit
DB/cache service values when its script is not service-enabled. They fail closed
on self-hosted runners. The generated protected workflow also
isolates network access for scripts without this capability. The source reusable
workflow keeps the caller-selected runner's normal network policy. Even in the
protected workflow, service-enabled scripts on GitHub-hosted runners have
unrestricted egress, not a service-only firewall.
Credential-bearing variables and credential query, fragment, or DSN fields
(including nested encoded fields, `key`, `code`, and signed-query aliases) are rejected;
the documented `OPENAI_API_KEY=ci-dummy-key` test sentinel is the only variable
name exception. Credentialed URLs are allowed only for localhost or the exact
workflow-selected service endpoint. Both features execute only after credential
scrub and the offline install. When a script plan is supplied it replaces the
default build/typecheck/test/lint sequence.

A repository whose private dependencies are not all reachable from the root
lockfile — an example directory with its own `package.json` and
`package-lock.json`, say — declares those manifests with
`secretless-nested-manifests`, a JSON array of 1–8 objects carrying exactly
`path`, `approvedPackages`, and `scriptPlan`:

```yaml
      secretless-nested-manifests: |
        [{"path": "examples/catalog-google-login",
          "approvedPackages": ["@verjson/oidc-claims-middleware"],
          "scriptPlan": ["verify"]}]
```

`path` is a relative checkout directory whose resolved location must stay inside
the workspace, and it must hold its own `package.json` and `package-lock.json`.
Authorization is **per manifest**: each lockfile's private package set must equal
that manifest's own `approvedPackages` exactly, so no manifest can install a
package another manifest approved, in either direction. Each `scriptPlan` is
validated against — and executed in — its own manifest directory, so a nested
plan cannot name a script that only the root `package.json` declares. Nested
manifests require `package-manager: npm`, and their acquired blobs join the same
bounded, digest-verified transfer the root manifest uses; the execution job
installs every manifest from that one verified cache with no network credential
and `--ignore-scripts`. Pass the same value to every job that invokes the
reusable workflow, exactly as with `approved-internal-packages`.

The handoff uses the repository cache service rather than organization artifact
storage. Acquisition generates an unguessable nonce and binds it to
`github.run_id` and its producer `github.run_attempt`; restore uses the internally
passed key
with no prefix and fails on a missing exact match. Save and restore use the same
stable relative workspace path, so cache version identity does not depend on a
runner's work root. **Re-run failed jobs** reuses the immutable transfer from the
completed earlier acquisition attempt within that same workflow run. Transfers
from another run or a future producer attempt fail closed. A full rerun creates a
fresh nonce-bound transfer for its newly executed acquisition job.

To adopt the #750 contract, pin the reusable path to the 40-hex commit that
contains this change—never a branch or moving tag:

```yaml
uses: Verjson/.github/.github/workflows/node-ci.yml@<40-hex-canonical-contract-sha>
```

Preserve the exact internal-package allowlist and update that pin atomically. No
caller permission change is required. This Node caller is not generated by the changelog tooling.
If the same adoption also advances canonical changelog artifacts, run
`Verjson/.github/scripts/gen-changelog-caller.sh` at that same immutable SHA and
regenerate its `workflow`, `renderer`, `contract-test`, PR gate, and release caller
together; never handwrite or partially repin those generated artifacts.

For `tequityapp/tequity-api`, the canonical caller that replaces its handwritten
acquisition/build split is:

```text
CI_SECRETLESS_PACKAGE_POLICY={"scopes":["@tequityapp","@verjson"],"packages":["@tequityapp/tequity-schema","@verjson/ai","@verjson/authn","@verjson/authz","@verjson/cloud-storage","@verjson/customer-lifecycle","@verjson/graphql-conventions","@verjson/identity-contracts","@verjson/object-storage","@verjson/observability","@verjson/oidc-claims-middleware","@verjson/payments","@verjson/pg"]}
CI_SECRETLESS_AUXILIARY_POLICY={"repository":"tequityapp/tequity-worker","pinFile":"config/worker-schema-pin.json","checkoutPath":".worker-schema","sparsePath":"migrations"}
```

Set both values as repository variables outside the PR branch, then use:

```yaml
jobs:
  ci:
    permissions:
      contents: read
      packages: read
      statuses: read
    uses: Verjson/.github/.github/workflows/node-ci.yml@<40-hex-canonical-contract-sha>
    with:
      secretless-pr: true
      approved-internal-scopes: |
        @tequityapp
        @verjson
      approved-internal-packages: |
        @tequityapp/tequity-schema
        @verjson/ai
        @verjson/authn
        @verjson/authz
        @verjson/cloud-storage
        @verjson/customer-lifecycle
        @verjson/graphql-conventions
        @verjson/identity-contracts
        @verjson/object-storage
        @verjson/observability
        @verjson/oidc-claims-middleware
        @verjson/payments
        @verjson/pg
      secretless-auxiliary-source: >-
        {"repository":"tequityapp/tequity-worker","pinFile":"config/worker-schema-pin.json","checkoutPath":".worker-schema","sparsePath":"migrations"}
      secretless-rebuild-packages: |
        argon2
        esbuild
      secretless-ci-script-plan: >-
        ["verify:worker-schema","build","audit:deps","lint","test","typecheck:smoke",{"script":"smoke:otel","unsetEnv":["OTEL_SDK_DISABLED"]}]
      db-image: pgvector/pgvector:pg16
      db-env: |
        POSTGRES_PASSWORD=postgres
        POSTGRES_DB=tequity
        DATABASE_URL=postgres://postgres:postgres@127.0.0.1:${DB_PORT}/tequity
        TEQUITY_DISPOSABLE_TEST_CLUSTER=true
        OPENAI_API_KEY=ci-dummy-key
        OTEL_SDK_DISABLED=true
        TEQUITY_WORKER_MIGRATIONS_DIR=${{ github.workspace }}/.worker-schema/migrations
      cache-image: redis:7-alpine
      cache-env: |
        TEST_REDIS_URL=redis://127.0.0.1:${CACHE_PORT}
    secrets:
      NODE_AUTH_TOKEN: ${{ secrets.NODE_AUTH_TOKEN }}
```

Keep the pin file and every allowlist entry repository-reviewed. The caller uses
the reusable workflow directly; do not copy its acquisition or validation steps
into the consumer. If changelog contract artifacts move in the same adoption,
generate all five with `Verjson/.github/scripts/gen-changelog-caller.sh` at the
same immutable contract SHA.

The `setup-verjson-node` composite also defaults caching off and scopes an
explicitly enabled cache to the current job. Because a setup composite finishes
before caller-owned install/build steps, bespoke callers—not the composite—own
any end-of-job size guard.

`node-ci.yml` also allocates `VERJSON_CHANGELOG_TOOL_CACHE` with `mktemp`
beneath the checked-out workspace. The directory is created by the job user,
so a runner whose nominal `runner.temp` is a protected bootstrap path cannot
break a cold contract fetch. The unpredictable directory name and the
generated tooling's pinned digest prevent repository content or persistent
runner state from selecting executable contract bytes.

Set `anonymous-service-images: true` to acquire generic `db-image` and
`cache-image` services without the runner's registry credentials or Docker
context. This explicit opt-in requires secretless GitHub-hosted Linux execution;
it pulls an anonymously accessible image on the fixed local daemon and starts
that exact acquired identity with `--pull=never`. Every service operation,
including health, port lookup and teardown, uses that same daemon. Acquisition
errors fail closed without an authenticated retry or raw registry diagnostics.
Private images that require registry credentials must keep the default `false`,
which retains the existing Docker credentials/context and service semantics.
This setting does not change the constrained Postgres profile or authorize
Docker access inside candidate scripts.

For generated callers, put the JSON boolean `"anonymous-service-images": true`
in the intended `ci-levels.json` level's `inputs`, then regenerate with the
existing `gen-node-ci-caller.py <contract-sha> --levels ci-levels.json` command.
Ordinary levels select their normal secretless event mode; `buildArtifact`
continues to manage those modes. Service-backed participants still use the
existing non-sharing fallback. The selected mode is covered by the existing
ArtifactSet input/profile and runtime-authorization identity; no separate
receipt field is introduced. Neither service enabled means no helper staging
or image acquisition. Both service modes share the immutable canonical
validator for the existing environment rules below.

For `false`, validation reuses the already executing workflow Bash, passed as
an explicit executable path. It does not require that legacy runner's Bash to
live at `/usr/bin/bash`. The opt-in `true` route retains its fixed trusted Bash
and hosted-Linux boundary. Database/cache environment data never selects the
validator executable. Existing Bash and GNU-tool prerequisites still apply;
this does not add a platform-support promise.

Database and cache `*-env` inputs support ordinary `KEY=VALUE` test configuration
and their documented port placeholders. They reject shell startup hooks, runtime
code injection and loader variables, executable search path changes, Git
credential/configuration hooks, GitHub CLI host overrides, proxy and TLS trust
overrides, npm configuration overrides, and GitHub Actions runner or
command-file state before starting Docker. Matching is case-insensitive. These
inputs reject carriage returns before parsing so they cannot create extra
workflow command-file lines. Values remain unmasked and must not contain
credentials.

## Runner security tiers

| Tier | Workload | Route | Cache and credential posture |
|---|---|---|---|
| Isolated | Public repositories, fork PRs, or sensitive untrusted validation | Fixed GitHub-hosted image until the one-job ephemeral lane in `Verjson/verjson-github-runner#33` is proven | Fresh filesystem; no inherited secrets, cloud metadata, internal network, or host Docker socket |
| Trusted | Same-repository PRs and releases in selected private repositories | `["self-hosted","GCP"]` in a selected-repository runner group | Actions cache off; explicit least-privilege job permissions; no release secrets in PR jobs |
| Fast | Low-risk trusted validation that can share setup | Trusted route with one consolidated job | Install/generate once; local npm cache only; stale-run cancellation |

Runner labels describe capability, but runner-group access is the authorization
boundary. Public repositories must not receive the persistent GCP group merely
because a workflow names its labels. Third-party actions and reusable workflows
remain full-SHA or immutable-release pinned.

## Troubleshooting secretless dependency failures

**`Failed to restore cache entry. Exiting as fail-on-cache-miss is set` on the transfer
key.** The run-bound encrypted envelope written by acquisition could not be restored.
This is deliberately a failure and not a cold start: the build job is credentialless and
cannot re-acquire private packages. Two causes have been seen, and the build job now prints
both before cleanup runs.

- A canonical pin from before #1251 (commit `6c4c694f`, 2026-09-04) saved the envelope under a path that included
  `run_attempt`. Actions folds the cache path into the entry's version, so a failed-job
  rerun (attempt 2 or later, with acquisition not re-run) used a different version and
  always missed, whatever the key. Current pins use one path per run. Bump the pin and
  start a **new** run; re-running an old run keeps its original pin.
- The entry was evicted or expired. Re-run **all** jobs so acquisition writes a fresh
  envelope.

The separate public-npm cache (`cache: true`) is unrelated: a miss there only costs a
download.

**`getaddrinfo EAI_AGAIN` for a binary download during "Rebuild exact approved lifecycle
packages without credentials".** The rebuild sandbox has no network by design (both workflows), so a
package whose install script downloads a binary (for example `@playwright/browser-chromium`)
cannot be listed in `secretless-rebuild-packages`. Put it in `secretless-skip-install-scripts`
(needs a pin that contains #1888) and provision the browser in an ordered script-plan entry
before the tests, with `browser-cache: true` set: each script gets its own throwaway home,
so the download survives to the test script only through the cache directory that input
exports as `PLAYWRIGHT_BROWSERS_PATH`. Under the protected workflow a script gets egress
only when its plan entry sets `requiresServices: true` (the standard `test`, `test:*` and
`*:test` names have it by default, so omitting the flag does not guarantee network denial;
the unprotected reusable keeps the caller's network policy). `browser-cache: true` stores the provisioned browsers
but does not provision them, and `playwright install --with-deps` does not work inside the
sandbox.

**This route has not been verified in a live run.** It is derived from the
script-plan semantics above. The live evidence covers a narrower path. An external adopter
run on 2026-10-26 passed `e2e-full / build-test` after a Playwright browser-cache miss
([run 40380731114](https://github.com/terptechpub/self-publish-ai-app/actions/runs/40380731114)).
Its `test:ci:e2e-full` script ran `playwright install chromium` itself, and the run
called the source reusable `node-ci.yml`, which keeps the runner's network policy, so no
script-plan network isolation was in force; `browser-cache: true` saved what that one
script downloaded. That run listed no browser package in `secretless-skip-install-scripts`
and had no separate provisioning entry. The parts specific to this route are
still unproven: skipping a browser package's install script, provisioning in an
earlier plan entry that sets `requiresServices: true`, the browsers surviving to
a later script through the cache directory, and network isolation under the generated
protected workflow. Treat the route as experimental until
a run exercises it. No route guarantees CDN availability, so transient DNS
failures such as `EAI_AGAIN` can still fail a cold browser install.

## Concurrency belongs to the caller

The reusable CI workflows intentionally do not set `concurrency`. A called
workflow cannot tell two calls in one run apart (`github.job` is the same in
every call and no `github` field carries the caller's job id), and an empty group is a
startup failure with no jobs, verified on 2026-10-22 (ADR 0238 amendment). Any
group the reusable declared would be shared by sibling lanes in the caller's run
and would serialize or cancel them. Declare it once at the caller's workflow
level, where one group covers every lane. Only a new commit on the pull request
(`synchronize`) cancels the run it supersedes. An `opened`, `reopened` or
`ready_for_review` event carries the same head, so it waits for the running run
instead of cancelling a ready run into a red required check (#1984). A push,
merge-queue, tag or dispatch run is never cancelled, because those get a `run-` group
unique to the run, disjoint from the `pr-` groups (a `pull_request_target` run
never shares a group with a `pull_request` run):

```yaml
concurrency:
  group: ci-${{ github.workflow }}-${{ github.event_name == 'pull_request' && format('pr-{0}', github.event.pull_request.number) || format('run-{0}', github.run_id) }}
  cancel-in-progress: ${{ github.event_name == 'pull_request' && github.event.action == 'synchronize' }}
```

The group embeds the workflow name, so two workflows in one repository must not share
a `name`. A caller whose workflow runs only on `pull_request` may write
`cancel-in-progress: ${{ github.event.action == 'synchronize' }}` directly.

Release cancellation is different: interrupting a run after publication starts
can leave a partially completed release. Release callers should normally use a
stable branch/ref group with `cancel-in-progress: false`, or omit concurrency
when overlapping release triggers are already impossible. Choose at the caller,
where the event and publication semantics are known.

## Ordered test levels

A caller that wants staged testing (lint, then unit, then integration, then a
release gate) declares the stages in `ci-levels.json` and generates its workflow
instead of hand-writing one job per stage:

```bash
python3 scripts/gen-node-ci-caller.py <40-hex-contract-sha> --levels ci-levels.json > .github/workflows/ci.yml
```

Without `--levels` the output is the single `ci` job, so the required context stays
`ci / build-test`. The generator is opt-in; `node-ci.yml` is unchanged.

```json
{
  "version": 1,
  "secrets": ["NODE_AUTH_TOKEN"],
  "pushBranches": ["main", "develop"],
  "levels": [
    {"id": "unit", "inputs": {"node-version": "22"}},
    {"id": "integration", "needs": [{"level": "unit"}], "events": ["pull_request", "push"]},
    {"id": "diagnostics", "needs": [{"level": "unit", "condition": "completed"}], "events": ["pull_request"]}
  ]
}
```

`secrets` may also map a declared `node-ci.yml` secret to a differently named
repository secret. This is required when the reusable input uses characters that
repository secret names do not allow, such as the hyphen in `submodules-token`:

```json
"secrets": {"submodules-token": "SUBMODULES_TOKEN"}
```

The array form remains shorthand for same-name mappings. The generator validates
the caller secret against `node-ci.yml` and rejects repository secret names that
are invalid or use GitHub's reserved `GITHUB_` prefix.

When a `ci-levels.json` caller should use its per-run GitHub token to read
internal packages, set the fixed `package-token` option instead of mapping
`NODE_AUTH_TOKEN` in the `secrets` object:

```json
"package-token": "github-token"
```

This automatically supplies `NODE_AUTH_TOKEN` from `${{ secrets.GITHUB_TOKEN }}`
to every generated `node-ci.yml` call and keeps the caller's `packages: read`
permission. Every ordinary level must opt into `secretless-pr` or
`secretless-trusted-ref`, so the token stays inside isolated dependency
acquisition; the default credentialed install path rejects this option.
`buildArtifact` supplies those isolated modes automatically and keeps its v1
plan shape. The option accepts only `github-token`; it does not make `GITHUB_*`
names available in the general secret map or allow caller supplied expressions.

- **Order.** A level may only `needs` a level declared before it, so cycles cannot be
  written. Unrelated levels run in parallel.
- **Edges.** `success` (the default) runs the level only when the prerequisite
  succeeded. `completed` also runs it after the prerequisite failed, for diagnostics,
  but never after a cancel or skip; a `completed` edge to a level whose own prerequisite
  failed is skipped, and the aggregate fails anyway. A level cannot need one that skips where it runs.
- **Filters.** `events` and `branches` (the pull request's base branch, else the ref name: a
  pushed or dispatched branch or tag) select where a level runs (`pull_request`, `push`, `workflow_dispatch`; `merge_group` is not supported yet). Branch comparison inherits GitHub expression semantics and ignores case, so avoid branches that differ only by case. A push-only level whose branches miss `pushBranches` is rejected as unreachable. `inputs` are `node-ci.yml` inputs, checked against
  its declared names and types (required inputs are not enforced). `secretless-pr` needs
  `events: ["pull_request"]` and `secretless-trusted-ref` needs push or dispatch events,
  because `node-ci.yml` fails the other pairings.
- **`failFast`.** `true` (the default) is the existing in-level behavior. `false` is
  rejected until in-lane support lands; today `true` documents intent and renders nothing.
- **No `cancel`.** Unknown fields are errors. Cancelling superseded pull-request runs is
  the caller's workflow-level `concurrency` block above, which the generator emits.
- **Aggregate.** The fixed `test-levels` job always runs with no permissions and fails
  unless every level expected for the event and branch succeeded and every other level was
  skipped; failed, cancelled, and unexpectedly skipped levels all fail it. Require
  `test-levels` in rulesets, not the per-level contexts. No job uses `continue-on-error`.
- **Drafts.** Every generated job, the aggregate included, is skipped while the pull
  request is a draft, so a draft holds no runner. The trigger requests
  `ready_for_review`, so marking the pull request ready runs the whole plan on its head.
  A draft skips rather than fails: a skip is never the SUCCESS the merge gate requires
  of a required context, while a draft-time failure would stay on the head after the
  ready run passed ([ADR 0253](decisions/0253-generated-node-ci-callers-defer-drafts/README.md)).
  The single-job caller follows the same rule, and its `ci / build-test` is not reported
  on a draft. A multi-level caller's draft does report a skipped `test-levels`, which
  native protection may count as passing until the ready run's `test-levels` reports.
  Only the organization merge gate (`assert-mergeable-head.sh`, ADR 0229), run before
  autonomous merges, holds the merge until then; a native merge is not held.
- **Errors.** Invalid files exit 1 with one `code path: message` line per error.

## Publishing a contract-selected release

`node-release.yml` is publish-only. It requires an existing SemVer tag in the
declared `v` or stream namespace, checks out that exact tag, verifies its
immutable `CHANGELOG/<version>.md`, then publishes the package and GitHub release.
The full namespace is stripped before package stamping, so `python-v1.2.3`
publishes package version `1.2.3`. It cannot create a tag, push a commit, inspect
commit subjects, or choose a version.

Use the generated dispatched caller; it verifies the source tree, calls
`changelog-release.yml` to create the snapshot and tag, then calls
`node-release.yml` with the same explicit version:

```yaml
jobs:
  publish:
    needs: snapshot
    uses: Verjson/.github/.github/workflows/node-release.yml@<immutable-sha>
    with:
      version: ${{ inputs.version }}
      prefix: ${{ inputs.prefix }}
      node-version: '24'
      scope: '@verjson'
      package-dirs: '["."]'
    secrets:
      NODE_AUTH_TOKEN: ${{ secrets.NODE_AUTH_TOKEN }}
  announce:
    needs: publish
    if: needs.publish.outputs.new-release-published == 'true'
    runs-on: ubuntu-24.04
    steps:
      - run: echo "published ${{ needs.publish.outputs.new-release-version }}"
```

The generated caller pins both reusable workflows to one immutable contract SHA.
It routes changelog verification and snapshot through the configured runner
policy, then passes the Node release inputs to `node-release.yml`. The legacy
`runner` input remains accepted for compatibility but is ignored; all Node
release jobs use fresh GitHub-hosted `ubuntu-24.04` runners. Callers need hosted
GitHub Actions capacity for the full Node release workflow. This runner
boundary is recorded in
[ADR 0221](decisions/0221-separate-node-release-runner-boundaries/README.md).
An empty publication scope is rejected at the reusable
boundary; this workflow does not claim public-npm support while its credentials
and restart proof target GitHub Packages. Regenerate the caller and its contract
test together when any of those parameters change; never use `@main`.

Two properties to respect:

- **Compare against `'true'`, never against `'false'`.** Workflow outputs are
  strings, and a job that failed or was skipped propagates an *empty* value.
  `== 'true'` therefore treats "did not publish", "failed", and "never ran" alike
  and declines to fire; `!= 'false'` fires on all three.
- **`new-release-published` is emitted last.** It is `'true'` only after both
  `npm publish` and `gh release create --verify-tag` succeed.
- **Installation and publication use different credentials.** Pass
  `NODE_AUTH_TOKEN` for private cross-repository dependencies. The reusable
  workflow uses its repository-scoped `GITHUB_TOKEN` only to publish that
  repository's package and GitHub release.

`NODE_AUTH_TOKEN` reaches exactly one step, and that step never builds a
dependency tree: it runs `npm cache add` for each locked
`https://npm.pkg.github.com/download/...` URL, checks that the npm cache holds
the content named by the lockfile's sha512 `integrity`, and exits. That step is
the contract's `scripts/npm-private-acquisition.sh`, checked out at
`contract-ref`; the release callers `scripts/gen-changelog-caller.sh` generates
run the same file in `verify` (ADR 0220). The next
step runs `npm ci --prefer-offline` without the token, so every lifecycle hook,
git dependency preparation, and dependency-owned `.npmrc` runs with no package
credential. `npm ci --ignore-scripts` is not that boundary: npm 10 still runs
`prepare` for linked and directory dependencies, and every npm prepares a git
dependency with a child `npm install` that inherits the token and reads the
dependency's own `.npmrc`. Consequences for callers:

- every GitHub Packages entry in `package-lock.json` or `npm-shrinkwrap.json`
  needs lockfile version 2 or 3, its exact download `resolved` URL, and one
  sha512 `integrity`; anything else fails the acquisition step or, when the
  entry is not recognized as private, the tokenless install. A version 1
  lockfile that names no GitHub Packages host still installs;
- both steps use one explicit cache, `${{ runner.temp }}/verjson-npm-cache`;
- a git dependency whose own preparation installs private GitHub Packages no
  longer receives the token and fails rather than exposing it;
- when private downloads exist, acquisition refuses any npm other than major
  10 or 11, the majors bundled by current Node 18 through 26 releases and
  verified by `scripts/node-release-credential-isolation.test.py`. Early
  Node 18.x and 20.x releases shipped npm 8 or 9, which the gate rejects.

The decision and its evidence are in
[ADR 0220](decisions/0220-confine-release-credentials-to-dependency-acquisition/README.md).

The credentialed acquisition step temporarily moves the tagged workspace's
root `.npmrc` out of npm's project-config search path, then restores it on
success or failure. Persistent npm caching is opt-in and disabled whenever
`NODE_AUTH_TOKEN` is supplied because GitHub-hosted Actions caches cross
workflow runs and must not retain private dependency tarballs.

## Compatibility sandbox filesystem contract

Compatibility scripts run inside a credentialless bubblewrap namespace. Both npm cache
variables point to a writable, sandbox-created cache. Uppercase and lowercase npm user and
global config variables are redirected to sandbox-owned empty npmrc paths. Existing paths
named by every ambient cache and config case variant, the ambient home `.npm` and `.npmrc`,
and the standard system npmrc locations are overlaid with empty mounts inside the
namespace. Consumer code therefore cannot read or reuse those host cache and configuration
contents by absolute path.

The only host cache content admitted is a disposable staging copy of verified npm
`content-v2` blobs. Every source entry is checked with `lstat`; directories and regular
files are accepted, while a symlink to an otherwise regular host file fails before any
consumer code runs. The staging bind parser accepts only `--bind`, `--dir`, `--ro-bind`,
`--ro-bind-try`, and `--tmpfs`. Its arity and destination offsets are tested against the
installed `bwrap --help` synopsis, and unknown or truncated arguments fail closed.

Each top-level checkout entry other than `node_modules` is a bind mountpoint inside the
sandbox. A build may freely change an entry's contents, but it must not remove or replace
the top-level entry's inode: Linux reports that operation as `EBUSY`. Empty a top-level
scratch directory in place, or create and remove scratch directories beneath it, instead
of deleting the mountpoint itself. Top-level checkout symlinks must be relative and resolve
inside the checkout; absolute, dangling, cyclic, and workspace-escaping links fail before
consumer execution.

`cache-env` is validated before the cache container starts. When `db-image` is
enabled, `DB_HOST` and `DB_PORT` are reserved for the selected database endpoint
and cache configuration cannot replace them. Cache-only callers may use those
names as ordinary container configuration.

## Playwright system libraries

The current Playwright 1.63.0 outside canary may opt into `playwright-sandbox-profile: playwright-chromium-1.63.0-ubuntu-24.04-amd64`. This profile is limited to GitHub-hosted Ubuntu 24.04 amd64 secretless script plans. Trusted setup installs, from signed, hash-pinned Ubuntu metadata, only the packages of the fixed system-library dependency closure that the runner image lacks or ships below their reviewed pins; newer image packages are kept, never downgraded. It writes a receipt of the complete installed closure that is checked before the candidate launches. A superseded pin fails closed until the catalog is re-pinned (ADR 0238, 2026-11-12 amendment). It does not install browser binaries or change the lane’s network policy. Keep `playwright install-deps` out of the untrusted candidate; browser binaries and cold-cache seeding remain separate from this profile.
