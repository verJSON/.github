# ARB chair record — arb-tq1010-r1: toquorum guarded production release (toquorum#1013)

- **Run ID:** `arb-tq1010-r1`
- **Date:** 2026-12-14 (UTC)
- **Subject head:** toquorum#1013 at `1f5a8b290f3d6a7d6b0ed6e84270f2474800181f` (base main `5378892975ed20f7954d4405b91dde927b5acc6f`). Discovery ran at `5813c67770f6c19b82bb4706917f12ee1f0e23c2`.
- **Verdict: APPROVED.** toquorum#1013 may merge at exact head `1f5a8b290f3d6a7d6b0ed6e84270f2474800181f` (M-1). Release v0.11.0, cut at #1013's squash commit whose parent is `5378892975ed20f7954d4405b91dde927b5acc6f`, may be deployed to production through `release.yml` → `deploy-on-release.yml` → `deploy-dev.yml`, on the conditions in M-2: the read-only preflight at that commit meets P1-P7 of release plan v2.1, and the guard passes. Any unmet condition, a login failure or any failure after migrate stops the work with a report and no re-dispatch. A moved `main` needs a delta round. All three verified members unanimously accepted every candidate on the slate.
- **Ledger slate digest:** `46ade131148066f7dfdba8e7328c5ff28707f25998f65293101b92052d134276` (ledger v3, revision 2, round 2 of 2).
- **Validator:** `validate_ledger.py ledger.json --state RUN.sqlite` exits 0 with these results:
  - `APPROVED`, scope `full_slate`, `next_action: NONE`;
  - `run_state_verified: true`, `board_consensus: true`;
  - `delivery_conditions_clear: true`;
  - `errors: []`.

## ADR 0271 receipt citation

The consumer's input is the first `canonical-slate-json` fence below. Its body is one JSON line, and its SHA-256 is the **citation slate digest**.

```canonical-slate-json
{"heads":{"verJSON/toquorum#1013":"1f5a8b290f3d6a7d6b0ed6e84270f2474800181f"},"items":["M-1","M-2","C-1","R-1","R-2","R-3","R-4","R-5","R-6","R-7","R-8","R-9","R-10","R-11"],"ledger_slate_sha256":"46ade131148066f7dfdba8e7328c5ff28707f25998f65293101b92052d134276","run_id":"arb-tq1010-r1","status":"APPROVED"}
```

- **Citation run id:** `arb-tq1010-r1`
- **Citation slate digest (SHA-256 of the fence body):** `875a187639afad7cc3314290e1b9489d3b3870f78144160b2eaec185845fea9f`
- **Ledger slate digest:** `46ade131148066f7dfdba8e7328c5ff28707f25998f65293101b92052d134276`

## Charter and process

- **Question:** under verJSON/.github ADR 0271 there are two questions.
  - May verJSON/toquorum#1013 merge at its exact head?
  - May release v0.11.0, cut at #1013's squash commit on base `5378892`, be deployed to production? Production is the GCP VM `toquorum-dev` in accordo-498804, behind Cloudflare. The path is `release.yml` → `deploy-on-release.yml` → `deploy-dev.yml`, conditional on the read-only preflight and the guard.
- **Owner approval** (portal, 2026-12-14), relayed by the team lead, verbatim: "standing authority for you to go on every blocker that needs my approval to proceed: go 1006". The owner's 2026-12-11 standing authority, verbatim: "Take this as standing authority to proceed with your recommendations as long as all options are documented along with the reason for your recommendation. Your recommendation should not necessarily be the most expedient but in line with our company ethos, principles. and software and AI engineering best practices and architecture." D-189 documents every option and the reason for the choice.
- **#1013** (refs toquorum#1010):
  - **Real-IP restore.** `deploy/nginx.gcp-dev.conf` restores `CF-Connecting-IP` for Cloudflare's published ranges only, the same block as `deploy/nginx.prod.conf`. Without it, since #870 every per-IP limit and audit IP would key on Cloudflare edge addresses. The rate-limit test checks both confs.
  - **Backup path.** `backup.sh` and `restore-verify.sh` move from the deleted `minio/mc` and `minio/minio` digests to pinned `bitnamilegacy/minio-client` and `bitnamilegacy/minio`. The client runs with `--entrypoint mc`, and both run as user 0:0.
  - **`deploy/gcp/deploy-guard.sh`** has three modes:
    - `pre-deploy`: refuses a MinIO downgrade unless the dispatch-only `allow_minio_downgrade` is set; holds the running MinIO image in a stopped container per image ID; records the object count; waits out a running nightly backup; requires a fresh oneshot backup (Result, ExecMainStatus and a changed start timestamp).
    - `verify-storage`: lists every object version through the running server, with URL-encoded credentials in env, against the smaller of two volume counts.
    - `preflight`: read-only, with every query in `BEGIN READ ONLY … ROLLBACK`.
  - **`deploy-dev.yml`** runs the guard before any VM change and the storage check after the health check. It gains `skip_backup` (applies only to a rollback that names a tag) and `allow_minio_downgrade`, and a 90-minute timeout.
  - **`deploy-preflight.yml`** is dispatch-only, has its own concurrency group and uses per-run `/tmp` names.
  - **CI** runs the new contract test (5), the mocked guard test (7) and the existing restore-drill test (11).
  - **Records:** D-189, plus NEXT, CHANGELOG and UPDATELOG fragments.
- **Release scope** (claude-sonnet's discovery defect, verified by the chair):
  - The deploy-dev history's last success is `017eb34` (2026-08-04). Later runs were cancelled while pending, or failed (Cloud Build 2026-09-10, WIF auth 2026-10-06).
  - The release therefore carries 403 commits and 30 pending migrations, among them:
    - dropping the plaintext `ClientAccess.token`, which invalidates every outstanding sign link;
    - the consent-evidence derivation, which aborts on unmatched consent;
    - suffixing duplicate top-level section names;
    - backfilling project numbers.
  - MinIO moves to `bitnamilegacy/minio:2025.7.23` on its existing volume.
  - No app-image rollback can run against the migrated schema, so recovery is fix forward or a restore from the pre-deploy backup (an owner action).
- **Discovery** (at `5813c67`):
  - claude-opus-5-5: #1013 CHANGES, release HOLD, F1-F9.
    - F1 defect: `backup.sh` pins a deleted image.
    - F2 defect: prune deletes the old MinIO image.
    - F3-F6: MinIO version, rollback target, old builder, workflow nits.
    - F7-F9: no defect (nginx, delivery worker, migrations).
  - claude-sonnet-5-5: #1013 CHANGES, release HOLD, F1-F7.
    - F1 critical defect: migration scope understated.
    - F2 defect: the backup gates rollback.
    - F3 and F4 defects: deleted image, pruned MinIO image.
    - F5-F7: proposals.
  - deepseek-v4-pro: #1013 MERGE, release HOLD, F1-F6.
    - F1-F3 defects: MinIO downgrade, rollback re-running the storage check, missing stop conditions.
    - F4-F6: proposals.
- **Chair dispositions** (at `1f5a8b2`, release plan v2):
  - the guard, the preflight, the backup and restore image fix, the workflow inputs and timeout;
  - D-189 and plan v2, with the 30-migration scope, the accepted data effects, honest recovery, stop conditions and preflight conditions P1-P7.
- **Review before push** (toquorum CLAUDE.md): four independent claude-opus-5-5 passes.
  - Pass 1 found a stale backup Result and an orphaned verify container.
  - Pass 2 found:
    - `.env` sourced as shell;
    - a retry releasing the MinIO hold;
    - the preflight sharing deploy-dev's concurrency group;
    - count false-failures;
    - a running nightly backup failing the check;
    - test gaps (the restore mock, js-yaml without `npm ci`).
  - Pass 3 found shared `/tmp` paths, a count race and unencoded credentials.
  - Pass 4 found no defects.
  - Every finding was fixed, with a test where testable.
- **Chair checks at the head** (Node 26.15.0), all passed, and `prepare_review.py` allowed substantive review with no blocking finding:
  - typecheck and lint;
  - every `scripts/*.test.mjs`, the changelog contract test and the render `--check` scripts;
  - shellcheck on the guard;
  - the rate-limit unit test;
  - the NEXT base-to-head check;
  - mutations of the backup image, the guard step order and the guard's preflight body, each of which fails the contract test.
  - The chair extracted the pinned bitnamilegacy/minio entrypoint: `server` as `$1` execs minio.
  - Hosted CI and Integration & E2E succeeded at the head, and mergeStateStatus was CLEAN.
- **Not verified:** the VM itself. There are no GCP credentials, so the guard and preflight first run on the VM when dispatched, and both fail closed. M-2 makes the release conditional on the preflight's facts.
- **Round 1** (revision 1):
  - claude-sonnet: ACCEPT ×14.
  - claude-opus: ACCEPT ×13, REVISE R-8.
  - deepseek-v4-pro: ACCEPT ×11, REVISE R-8, M-1 and M-2, all three tied to R-8.
  - The point: plan v2 did not name stop actions for a failed prune or pull, a non-migrate `compose up` failure, or an `nginx -t` or reload failure.
  - The chair adopted the corrections as plan v2.1 text and R-8 wording. The repository head is unchanged.
  - Plan v2.1 also records claude-opus's note: after the first nightly run, dispatch the preflight again and record the backup Result on #1010.
- **Round 2** (revision 2): unanimous ACCEPT on all 14 candidates.
- **Members' notes for the owner** (non-blocking):
  - claude-opus: P4 may well fail, because the VM may run a `minio/minio` newer than 2025-07-23. The release would then stop with the RCE still live, and deciding a downgrade is a new board question.
  - claude-sonnet: on a VM at `017eb34`, the `ElectronicConsent` table probably does not exist yet. P2's consent check then reads n/a, and the consent-evidence migration is the likeliest migrate failure. The backup and restore path covers it.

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
| deepseek | `deepseek_member.py` (verjson-agents ADR 0047) | deepseek-v4-pro (probe 2026-12-14T14:38:49.456898+00:00; every call's API response `model` and `system_fingerprint`, kept as JSON output) | yes |

The counted members come from two providers: Anthropic (two Claude models) and DeepSeek.

## Slate

- **M-1:** Merge verdict: verJSON/toquorum#1013 MAY merge at exact head 1f5a8b290f3d6a7d6b0ed6e84270f2474800181f. Every discovery finding (claude-opus F1-F9; claude-sonnet F1-F7; deepseek-v4-pro F1-F6), recorded at 5813c67, is resolved or dispositioned as C-1 and R-1..R-11 state, and the change 5813c67..1f5a8b2 introduces no new defect
- **M-2:** Release verdict: release v0.11.0, cut at the squash commit of #1013 whose parent is 5378892975ed20f7954d4405b91dde927b5acc6f, MAY be deployed to production through release.yml -> deploy-on-release.yml -> deploy-dev.yml, provided the read-only deploy-preflight.yml run at that commit meets P1-P7 of release plan v2 (no failed or unknown migration; pending migrations within the 30 listed and signatures_consent_unmatched 0 or n/a; backup unit oneshot with last Result success; running MinIO dated on or before 2025-07-23; APP_URL and AUTH_SECRET present and billing consistent; at least 5 GB free) and the guard passes; any unmet condition, a login failure or any failure after migrate stops the work with a report and no re-dispatch, and a moved main needs a delta round
- **C-1:** Real-IP restore (all three verified): nginx.gcp-dev.conf now carries the same set_real_ip_from list (Cloudflare's published IPv4/IPv6 ranges) and real_ip_header CF-Connecting-IP / real_ip_recursive as nginx.prod.conf; direct requests keep their socket address and cannot spoof the header; X-Real-IP and X-Forwarded-For stay $remote_addr after the restore and CF-Connecting-IP is blanked upstream; the rate-limit test checks both confs and fails on main's gcp-dev conf
- **R-1:** Release scope (claude-sonnet F1 defect): production last deployed 017eb34 on 2026-08-04 (later deploy-dev runs cancelled while pending or failed before the VM), so the release ships 403 commits and 30 pending migrations, not 5; release plan v2 lists them, states the accepted data effects (every outstanding sign link invalidated by dropping ClientAccess.token, duplicate top-level section names suffixed, project numbers backfilled) and that the consent-evidence migration aborts on unmatched consent; D-189 records the choice; the read-only preflight confirms the real pending list against _prisma_migrations before anything is dispatched
- **R-2:** Backup path (claude-opus F1, claude-sonnet F3 defects): backup.sh and restore-verify.sh pinned minio/mc and minio/minio digests Docker Hub deleted (the chair confirmed minio/mc returns 401); both now use bitnamilegacy/minio-client and bitnamilegacy/minio pinned by manifest-list digest, the client with --entrypoint mc and both as user 0:0 (the chair extracted the server entrypoint: `server` as $1 execs minio); the contract test fails on any minio/minio or minio/mc image name, and restore-verify.test.mjs (now in CI) asserts every client run and the server run
- **R-3:** Old MinIO image (claude-opus F2, claude-sonnet F4 defects): the pre-deploy guard keeps the running MinIO image in a stopped container named per image ID and never replaces an existing hold, so prune -af and a retried deploy cannot delete the only copy; plan v2 says no workflow is re-dispatched until the MinIO decision is made
- **R-4:** Rollback dispatch (claude-sonnet F2, deepseek-v4-pro F2): skip_backup exists for a rollback dispatch that names a tag (SKIP_BACKUP is true only for inputs.skip_backup == true && inputs.tag != ''), the storage check always runs and reports truthfully, and plan v2 orders the MinIO decision before any re-dispatch
- **R-5:** MinIO downgrade and object reads (claude-opus F3, claude-sonnet F5, deepseek-v4-pro F1): the guard reads the running server's RELEASE date and refuses a deploy that would start an older server unless allow_minio_downgrade (dispatch-only) is set; after health it lists every object version through the running server with the pinned client and requires at least the smaller of two volume counts (xl.meta) taken around the listing, warning only on a lower count than before (deletions are legitimate)
- **R-6:** Recovery is honest (claude-opus F4, F5; claude-sonnet F1): after the 30 migrations no app-image rollback can run (the 2026-08-04 code reads dropped columns), so plan v2 and D-189 state recovery as fix forward or restore from the pre-deploy backup through the guarded restore drill, an owner action; the old-builder migrate question is moot
- **R-7:** Backup freshness and job bounds (claude-opus F6, deepseek-v4-pro F4): the guard asserts Type=oneshot with its own error, waits out a running nightly backup, requires Result=success, ExecMainStatus=0 and a changed ExecMainStartTimestampMonotonic; the deploy job has timeout-minutes 90
- **R-8:** Stop conditions (deepseek-v4-pro F3; round 1: claude-opus and deepseek-v4-pro REVISE, adopted) and realip availability (deepseek-v4-pro F5): release plan v2.1 names an explicit stop/report action for each step after VM mutation: a failed image prune or pull; a compose up failure in a service other than migrate (report with compose ps and logs; no re-dispatch; owner decides; held MinIO image allows a manual recreate); a migrate failure; an nginx -t or reload failure (the running nginx keeps its in-memory conf without the real-IP restore and the pending-reload marker stays set, so a restart would load the rejected conf; report; no re-dispatch until a fixed conf is reviewed); and a health or storage failure; M-2's catch-all (any failure after migrate stops with a report and no re-dispatch) covers anything else. nginx -t fails closed under set -e, and nginx:alpine ships the realip module (claude-opus verified)
- **R-9:** Verification and configuration (claude-sonnet F6, F7; claude-opus F7, F8; deepseek-v4-pro F6): the preflight reports EMAIL_PROVIDER, presence of RESEND_API_KEY/SMTP_HOST/APP_URL/AUTH_SECRET/CLOUD_STORAGE_KMS_KEY and non-secret flags; plan v2 lists owner-run post-deploy checks (fresh sign link, deed download, visitor IPs in audit), expects /api/version to answer dev/v0.1.0 as proof of the new build, and the overlay comment no longer says the box is not behind Cloudflare
- **R-10:** Read-only preflight (new since discovery): deploy-preflight.yml is dispatch-only, runs in its own concurrency group with per-run /tmp names, copies the guard to /tmp and removes it, and calls only `preflight`, whose queries run in BEGIN READ ONLY ... ROLLBACK and which starts, creates or removes nothing (contract test and mocked guard test)
- **R-11:** Review before push (toquorum CLAUDE.md code-reviewer rule): four independent claude-opus-5-5 passes (before the first push; on the backup-check fix; on the guard; on the final fix) found the stale-result and orphaned-container issues, then sourcing .env as shell, a retry releasing the hold, a shared concurrency group, count races, a running nightly backup, shared /tmp paths and unencoded credentials, each fixed with a test where testable; the last pass found no defects

## Ballots

- **Round 1** (revision 1, slate `2f7b9c1ecfc28d38ba0ff54077a74ccbfbccbb7e6cee22af1f1184caa64a8203`):
  - claude-sonnet: ACCEPT ×14.
  - claude-opus: ACCEPT ×13, REVISE R-8.
  - deepseek: ACCEPT ×11, REVISE R-8, M-1 and M-2.
  - Recorded response SHA-256: claude-opus `7078208c88c324bb814f3bfbcdaf8488ec05ffa32c8199c995536d5fb55a5ad1`, claude-sonnet `b085eec6aecbdfc87617c1ac380d7c041e7bed4804dcf68593a4f0ddc3d81511`, deepseek `9a716ec136af4f13f3bb95b06570b0affedbb18c429974ea766a8fb71c8d2e0a`.
- **Retained dissent:** 4 REVISE votes, each disposed `adopted` at revision 2 by the chair, recorded in RUN.sqlite and carried in the ledger's `retained_dissent`.
- **Round 2** (revision 2, slate `46ade131148066f7dfdba8e7328c5ff28707f25998f65293101b92052d134276`): claude-opus ACCEPT ×14, claude-sonnet ACCEPT ×14, deepseek ACCEPT ×14.
  - Recorded response SHA-256: claude-opus `4ed94c2a307bf089a9a43ec2e8aacad3e1e83100c7eb4e771e9587cb5f84b7e6`, claude-sonnet `f28520aecc6cbfef856ce36212c5d189547fed4e83eacb2b6f6b8149e11685d4`, deepseek `ad0589bf9dbfd5322f6cdcde781d2e1c3eb6646d1d3d6125b9d896f4d4604636`.

## Process accounting

The decision's log covers the run:
- 9 substantive calls by counted members, 0 of them failed;
- 4,161,764 input and 183,202 output tokens, as reported by the providers;
- 2,079 s of accounted call time;
- 24 actionable findings;
- no `extend` entry; both reserved rounds were used.

The log does not include the four independent code-reviewer passes or the provider probes. Cost was not computed, because no pricing was supplied.

## Communication-contract assessment

This board indicates no schema change. The Claude seats read a read-only snapshot, and DeepSeek received the same material inline (about 146 KB at the ballot). Discovery produced concrete, checkable defects, and the chair verified each against the run history, the registry and the image layers. Every round-1 REVISE carried an exact correction, adopted at revision 2 as plan text and slate wording. The head did not change, so the run concluded within its two reserved rounds. One process note: the release half of this decision (M-2) rests on facts that only the preflight can read on the VM. The board therefore approved conditions rather than an outcome, and the preflight result is recorded on #1010 before Release is dispatched.

## Files (`/home/aiciv/arb-runs/cto-editor/rel1010/board/`, private)

- Providers: `providers-*.json`
- Release plan v2.1 and context: `snapshot/_arb_context/` (`release-plan.md`, `pending-migrations*.txt|sql`, `commits-since-2026-08-04-deploy.txt`)
- Run inputs and accounting: `grounding.md`, `context.json`, `accounting.jsonl`, `accounting-summary.json`
- Discovery and reviewer passes: discovery envelopes and the code-reviewer reports (`cr*-report.md`)
- Ledgers and packets: `draft*.json`, `ledger-r1.json`, `retained-r1.json`, `r2/ledger.json`, `packet.json`, `packet-r2.json`
- Checks and prompts: `checks*.json`, `prepare*.json`, prompts, ballots
- Results: `submit-r1.json`, `submit-r2.json`, `r2/validate.json`, `RUN.sqlite`, `citation-digest.txt`
- This record.
