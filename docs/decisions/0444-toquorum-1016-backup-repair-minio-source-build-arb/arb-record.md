# ARB chair record — arb-tq1016-r2: toquorum backup repair and MinIO source build (toquorum#1016)

- **Run ID:** `arb-tq1016-r2`, chained from `arb-tq1016-r1`.
- **Date:** 2026-12-14 (UTC)
- **Subject head:** toquorum#1016 at `4091d864b67baa26d1e3a193b11a3d83e486139f`, base main `f989e6f3cc7c7a82ac5aabd26038ad69dd155a1a`. Discovery ran at `99c79737835b637e9e689f3f303e575ec90cdc75`.
- **Verdict: APPROVED.** toquorum#1016 may merge at exact head `4091d864b67baa26d1e3a193b11a3d83e486139f`. All three verified members unanimously accepted every candidate on the slate.
- **Ledger slate digest:** `8287f74548389609976b8a516bf9988d47540e25461b4047d2be5a218f619ad0` (ledger v3, revision 1, round 1 of 1 in this run).
- **Validator:** `validate_ledger.py ledger.json --state RUN.sqlite` exits 0 with:
  - `APPROVED`, scope `full_slate`, `next_action: NONE`;
  - `run_state_verified: true`, `board_consensus: true`, `delivery_conditions_clear: true`;
  - `errors: []`.

## ADR 0271 receipt citation

The consumer's input is the first `canonical-slate-json` fence below. Its body is one JSON line, and its SHA-256 is the **citation slate digest**.

```canonical-slate-json
{"heads":{"verJSON/toquorum#1016":"4091d864b67baa26d1e3a193b11a3d83e486139f"},"items":["M-1","C-1","R-1","R-2","R-3","R-4","R-5","R-6","R-7","R-8","R-9","R-10","R-11"],"ledger_slate_sha256":"8287f74548389609976b8a516bf9988d47540e25461b4047d2be5a218f619ad0","run_id":"arb-tq1016-r2","status":"APPROVED"}
```

- **Citation run id:** `arb-tq1016-r2`
- **Citation slate digest (SHA-256 of the fence body):** `48364cdb85d949c16637b1dd0463e17c460806eac21bbf6ec8acedc35b8bbb03`
- **Ledger slate digest:** `8287f74548389609976b8a516bf9988d47540e25461b4047d2be5a218f619ad0`

## Charter and process

- **The decisions this implements.** The team lead made them under the owner's authority. Both statements, verbatim:
  - "standing authority for you to go on every blocker that needs my approval to proceed: go 1006" (portal, 2026-12-14);
  - "Take this as standing authority to proceed with your recommendations as long as all options are documented along with the reason for your recommendation. Your recommendation should not necessarily be the most expedient but in line with our company ethos, principles. and software and AI engineering best practices and architecture." (portal, 2026-12-11).
- **Why.**
  - The #1010 release preflight (deploy-dev.yml run 49340409783) found production MinIO at RELEASE 2025-09-07 (P4). The newest pullable build, bitnamilegacy 2025-07-23, is older.
  - It also found the nightly backup failing (P3): `Result=exit-code`, status 2. The likely cause is the VM's old backup.sh, which uses `minio/mc`, an image Docker Hub deleted.
  - Upstream MinIO has archived its repository. dl.min.io answers 410 for every community binary.
- **MinIO decision (D-191): option (b), build from upstream source into Artifact Registry and pin by digest.**
  - (a) Downgrade to bitnamilegacy 2025-07-23: rejected, because it downgrades a live data volume.
  - (c) Pin compose to the image already on the VM: rejected, because nobody can pull that image again, so it is not reproducible.
  - Release: RELEASE.2025-09-07T16-13-09Z, the release production runs.
    - The tag object `01ce918d` was signed by "Minio Trusted"; the chair verified the signature through GitHub on 2026-12-14.
    - The build pins and checks both the tag object and the commit (`07c3a429`).
    - 2025-10-15 was not chosen. Its tag is unsigned, it changes the server version, and its fixes (#21642, LDAP TLS) concern STS, service-account session policies and LDAP, none of which toquorum uses.
- **Backup decision (D-191): repair through the reviewed deploy path.**
- **#1016 delivers both** (refs #1010):
  - **deploy-dev.yml `MODE`.** It is always `deploy` on the release path. Two new dispatch-only modes, `repair_backup` and `build_minio`, each run in their own concurrency group. A dispatch that asks for more than one mode is refused.
  - **`deploy-guard.sh repair-backup`:**
    - takes a VM lock and refuses to run while a deploy is in progress;
    - logs the unit and its last 100 journal lines before changing anything;
    - installs the reviewed backup.sh as root 0755 and runs it freshly;
    - proves the upload from this run's own journal;
    - attempts a read-back. The VM's service account is write-only by design (objectCreator, `deploy/gcp/setup.sh`), so a refused read-back is reported as the exact IAM gap and never widened.
  - **pre-deploy** installs the reviewed backup.sh before the backup that gates a deploy.
  - **`deploy/minio/Dockerfile`:**
    - pins golang 1.27.5 and distroless static by digest;
    - checks the tag object and commit;
    - runs `go mod download` and then `go mod verify`, with `-mod=readonly` (go.sum is the root of trust);
    - requires the exact `--version` string.
  - **`cloudbuild.yaml`** runs the image once (version, server as 0:0, health) before pushing it.
  - **`build_minio`:**
    - write-once tag: release, commit and a hash of the build context;
    - an existing tag's digest is reused, a build happens only on a confirmed not-found, and any other lookup error fails the step;
    - the digest is validated.
  - **Also:** contract and guard tests, and D-191.
- **Discovery** (at `99c7973`):
  - claude-opus: CHANGES. F1 is a defect: the write-only bucket. F2-F6 are proposals: Go 1.24 out of support, checksum wording, signature provenance, digest checks, marker message.
  - claude-sonnet: CHANGES. D1 is a defect: a rebuild orphans the pinned digest. D2 is a defect: the write-only bucket. P1-P5 are proposals: smoke run before push, `go mod verify` ordering, binary hash, D-191 scope, test gaps.
  - deepseek-v4-pro: CHANGES. F1 is a defect: the SSH check in build mode. F2-F3 are proposals: Artifact Registry read permission, provenance wording.
- **Chair dispositions** (at `fa8a305`): every defect was fixed, and the proposals were adopted or dispositioned as R-1 to R-11 state. Two independent code-reviewer passes on the delta found these issues, all fixed:
  - a lookup error that rebuilt anyway;
  - an image built by an older recipe;
  - a journald race;
  - `-u` widening the journal match;
  - an unreadable journal;
  - vacuous test assertions.
- **arb-tq1016-r1, round 1** (revision 1, slate `aa64cf74fff9c5bd19271c008796ffbcf66cb0f16ecb05d83326472bc32ac7f2`):
  - claude-sonnet and deepseek-v4-pro: ACCEPT ×13.
  - claude-opus: REVISE M-1 (three comments still described the old repair and smoke behaviour) and REVISE R-9 (a wrong GOROOT reason).
  - Both corrections were adopted: the comments are fixed at `4091d86` (comments only), and R-9 is retitled verbatim. Because the head changed, the run was chained, with an `extend` entry quoting both authorities.
  - Recorded response SHA-256: claude-opus `70321774bac0be08171a6d52482cc1a06a28f527e3b9930a3c26631f582bed58`, claude-sonnet `ae19af251aa1236effcbc1dd60319603269e425f48eae3fa268ed99961b14b98`, deepseek `81c7c44aff966a0c82bc44d72fde28f14bdb6d1c8ea0f65db5046dbc36529c1d`.
- **arb-tq1016-r2:** unanimous ACCEPT ×13. Recorded response SHA-256: claude-opus `c6a0d01c92040759832569012b556d59c76a02c7193f17ebd25c90436a3aa0c4`, claude-sonnet `4ab961689c3115a317adab21ec7f2566c9b73b786ba093eb56898a50a5d5516d`, deepseek `45f6d020813c0cae2c2ba3aa4a8b7b2c8f52499e9a3cb44c1fe5fb6694e90420`.
- **Chair checks at the head** (Node 26.15.0): `prepare_review.py` allowed substantive review, with no blocking finding. All of these passed:
  - typecheck and lint;
  - every `scripts/*.test.mjs` (contract test 11, guard test 15);
  - the changelog contract test and render checks;
  - shellcheck at warning level;
  - the rate-limit test;
  - the NEXT base-to-head check.
- **Chair's local MinIO build** with Go 1.27.5: all modules verified, `minio --version` printed `RELEASE.2025-09-07T16-13-09Z (commit-id=07c3a429…)`, and `/minio/health/live` returned 200.
- **Hosted CI** succeeded at the head, and mergeStateStatus was CLEAN.
- **Not verified:** the VM, Cloud Build and IAM. There are no GCP credentials; both modes fail closed.
- **After merge:**
  1. Dispatch repair_backup. An IAM gap on the read-back is reported, not widened.
  2. Dispatch build_minio.
  3. Open a reviewed PR that pins the digest in the GCP compose overlay and moves the guard's target date.
  4. Re-run the #1010 preflight.
- **Decision rule:** `unanimous`, quorum 3, all members required, `discover_verify_escalate`.
- **CI:** this board does not attest CI. The merge gate's exact-head checks apply separately.

## Standards grounding
- status: complete_ungrounded
- reason: explicit_origin
- config_origin: explicit
- config_provenance: null
- source: verJSON/verjson-docs:governance/architecture-review-context.json@main
- config_sha: 99922ec9c26a86324c4907f51af1ea17f306c3e2
- manifest_sha256: 51c39dade6deb57ae88e82f666e2a82575147c2d3c4564bc2178d3adcf21ad24 (resolver-manifest-v1)
- binding_sha256: 583f6a6c3bf578b50f51d5a12d7e876f044559909d8519fa65d39bfbf87300a1 (resolver-binding-v1)
- canonical_complete: true
- sources:
  - engineering-standards VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:CANON.md [git_commit, available]
  - code-style VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:agents/code-style/README.md [git_commit, available]
  - ci-tiers VerJSON/.github@ec45c09ef386c4236bb4e20d0f6083b35c4bd4c2:docs/ci-workflow-tiers.md [git_commit, available]
  - node-workflows VerJSON/.github@ec45c09ef386c4236bb4e20d0f6083b35c4bd4c2:docs/node-workflows.md [git_commit, available]
  - protected-reviews VerJSON/.github@ec45c09ef386c4236bb4e20d0f6083b35c4bd4c2:docs/ruleset-conformance.md [git_commit, available]
  - merge-admission-decision VerJSON/.github@ec45c09ef386c4236bb4e20d0f6083b35c4bd4c2:docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt/README.md [git_commit, available]
  - merge-admission-runbook VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:agents/merge-admission/README.md [git_commit, available]
  - delivery-workflow VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/workflow.md [git_commit, available]
  - infrastructure-overview VerJSON/.github@ec45c09ef386c4236bb4e20d0f6083b35c4bd4c2:docs/infrastructure/README.md [git_commit, available]
  - runner-routing VerJSON/.github@ec45c09ef386c4236bb4e20d0f6083b35c4bd4c2:docs/runner-routing.md [git_commit, available]
  - runner-lanes-decision VerJSON/.github@ec45c09ef386c4236bb4e20d0f6083b35c4bd4c2:docs/decisions/0040-runner-lanes-and-admission-axes/README.md [git_commit, available]
  - platform-composition VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:architecture/platform-composition/README.md [git_commit, available]
  - capability-catalog VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:catalog/packages/README.md [git_commit, available]
  - security-practices VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/security.md [git_commit, available]
  - security-policy VerJSON/.github@ec45c09ef386c4236bb4e20d0f6083b35c4bd4c2:SECURITY.md [git_commit, available]
  - dependency-principles VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:architecture/dependency-principles/README.md [git_commit, available]
  - ownership-boundaries VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:architecture/ownership-boundaries/README.md [git_commit, available]
  - decision-placement VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:governance/decision-placement/README.md [git_commit, available]
  - agent-message-contracts-decision VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:docs/decisions/0036-versioned-schema-contracts-for-agent-messages/README.md [git_commit, available]
  - agent-message-contracts-adoption VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:contracts/agent-messages/adoption.json [git_commit, available]
  - agile-ai-manifesto VerJSON/agile-ai-manifesto@15d91cb19be0b3889165b7a7ca7bb905afbcd831:public/index.html [git_commit, available]
  - tda-review-guide VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:governance/technical-design-authority/README.md [git_commit, available]
- gaps: none

Organization standards: complete_ungrounded (explicit_origin; verJSON/verjson-docs:governance/architecture-review-context.json@main). This work was not checked against published organization standards; it makes no standards-compliance or methodological-independence claim.

## Members and identity

| Member | CLI | Served model (response metadata) | Counted |
| --- | --- | --- | --- |
| claude-opus | `claude` | claude-opus-5-5 (probe 2026-12-14T14:38:42.984350+00:00; every call's `modelUsage`) | yes |
| claude-sonnet | `claude` | claude-sonnet-5-5 (probe 2026-12-14T14:38:47.326228+00:00; every call's `modelUsage`) | yes |
| deepseek | `deepseek_member.py` (verjson-agents ADR 0047) | deepseek-v4-pro (probe 2026-12-14T14:38:49.456898+00:00; every call's API response `model` and `system_fingerprint`) | yes |

## Slate

- **M-1:** Merge verdict: verJSON/toquorum#1016 MAY merge at exact head 4091d864b67baa26d1e3a193b11a3d83e486139f. Every discovery finding (claude-opus F1-F6; claude-sonnet D1-D2, P1-P5; deepseek-v4-pro F1-F3), recorded at 99c7973, is resolved or dispositioned as C-1 and R-1..R-11 state, and the change 99c7973..4091d86 introduces no new defect. After merge: dispatch repair_backup (an IAM gap on read-back is reported, not widened), then build_minio, then a reviewed pin PR, then the #1010 preflight
- **C-1:** Design (all three verified): MODE is deploy on the release path (workflow_call passes no inputs) and every deploy step is gated success() && env.MODE == 'deploy'; repair_backup and build_minio are dispatch-only, each in its own concurrency group, and cannot compose, pull, prune or migrate; a multi-mode dispatch is refused; the distroless image matches compose usage (ENTRYPOINT /usr/bin/minio, command server /data, user 0:0, no healthcheck) and the guard reads its RELEASE string; RELEASE.2025-09-07 rather than 2025-10-15 keeps the volume's server version and a signed tag, and 2025-10-15's fixes (STS/session policies, LDAP) do not apply to toquorum's root-credential use; the trust condition is unchanged
- **R-1:** Write-only backup bucket (claude-opus F1, claude-sonnet D2 defects): setup.sh grants the VM's service account roles/storage.objectCreator only (write-only by design), so the repair now proves the upload from this run's own journal (InvocationID, journald flushed and retried; backup.sh runs gcloud storage cp under set -e and logs 'uploading to' and 'done') and then attempts the read-back; a refused listing is reported as the exact IAM gap (storage.objects.list) in a warning and never widened, a missing upload line, an unreadable journal or a stale or missing object fails, and D-191, NEXT, CHANGELOG and the PR body say so
- **R-2:** Write-once MinIO tag (claude-sonnet D1 defect; claude-opus F5): Artifact Registry deletes untagged versions after a day, so build_minio reuses an existing tag's digest, builds only on a confirmed not-found, stops on any other lookup error, validates the digest as sha256:<64 hex>, and tags by release, commit and a hash of every file in deploy/minio, so a changed recipe gets a new tag; only the digest is authoritative
- **R-3:** SSH check in build mode (deepseek-v4-pro F1 defect): the 'Ensure an SSH client is present' step is skipped when MODE is build-minio, which opens no SSH session, so a runner without OpenSSH cannot stall the build
- **R-4:** Supported toolchain (claude-opus F2): MinIO is built with golang 1.27.5 (pinned by digest; go.mod asks for 1.24 or later); the chair built it locally with Go 1.27.5: all modules verified, minio --version printed RELEASE.2025-09-07T16-13-09Z (commit-id=07c3a429…), and the server answered /minio/health/live 200
- **R-5:** Provenance and checksum wording (claude-opus F3, F4; claude-sonnet P2, P4; deepseek-v4-pro F3): go mod download now precedes go mod verify; the Dockerfile and D-191 say go.sum in the signed commit is the root of trust (the checksum database is consulted only for modules go.sum lacks) and that the tag signature was verified out of band through GitHub on 2026-12-14 (tagger Minio Trusted, reason valid) while the build pins and checks the tag object and commit; D-191 names 2025-10-15's fixes (#21642 sub-policy check, LDAP TLS), says they become necessary if STS, service accounts or LDAP are added, and notes MinIO is AGPL-3.0, run unmodified
- **R-6:** Run before push (claude-sonnet P1): cloudbuild.yaml runs the image's --version, starts it as compose does (user 0:0, server <dir>) on the cloudbuild network and requires /minio/health/live 200 through a digest-pinned curl image before images: pushes it
- **R-7:** Digest read permission (deepseek-v4-pro F2): setup.sh grants the deployer roles/artifactregistry.writer, which includes reading images, so gcloud artifacts docker images describe needs no new grant; a lookup error other than not-found stops the step (R-2)
- **R-8:** Deploy marker (claude-opus F6): pre-deploy writes the marker last, under the VM lock, so a failed pre-deploy leaves none; the repair refuses while it exists, saying a deploy has not verified storage yet (running or failed), and after the 90-minute job timeout says the deploy failed part-way and needs inspection
- **R-9:** Binary hash comparison (claude-sonnet P3), not adopted: Cloud Build logs go to Cloud Logging only, the earlier local reference hash was built with Go 1.24.13 and no longer applies, and reproducibility between Cloud Build and a host build has not been established; identity is established by the checked tag object and commit and the exact --version string, and the digest is recorded at build time for the pin PR
- **R-10:** Tests (claude-sonnet P5; review passes): the contract test now covers the cloudbuild steps and images, ENTRYPOINT, the write-once and lookup-error branches (non-vacuous), the recipe-hash tag and the SSH skip; the guard test covers a refused read-back, an unreadable journal, a missing upload line, a missing bucket, secrets in the unit environment, the deploy marker and a failed pre-deploy; the exact started_at boundary is not separately tested (string comparison, inclusive)
- **R-11:** Review before push (toquorum CLAUDE.md): five independent claude-opus-5-5 passes found and drove fixes for a repair sharing the deploy group, the unit environment in logs, misclassified listing failures, the bucket path, tag consistency, cleanup and errexit, the deploy window outside the lock, a stale marker, lookup-error rebuilds, an image from an older recipe, the journald race, -u widening the journal match and an unreadable journal

## Process accounting

The decision log covers arb-tq1016-r1 and r2:
- 9 substantive calls, 0 failed;
- 3,333,457 input and 178,519 output tokens, as reported;
- 1,501 s of accounted call time;
- 18 actionable findings;
- one `extend` entry, quoting both authorities.

The log does not include the code-reviewer passes or the probes.

## Communication-contract assessment

No schema change is indicated. Discovery surfaced real, checkable defects: the write-only bucket, the write-once tag and the SSH gate. Each correction was exact. The round-1 dissent concerned only stale comments and one reason, and fresh ballots settled it at the corrected head.
