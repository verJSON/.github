# ARB chair record — arb-tq1018-r2: toquorum backup values from the running containers (toquorum#1018)

- **Run ID:** `arb-tq1018-r2`, chained from `arb-tq1018-r1`.
- **Date:** 2026-12-14 (UTC)
- **Subject head:** toquorum#1018 at `118627348d3c6aada62066dc8911c1c379742bfc`, base main `06e76fcc3f1716988362405b9a5918c1cfa4f75e`. Discovery ran at `bcdb7c679232b19a697dedeffd0e19acda098726`.
- **Verdict: APPROVED.** toquorum#1018 may merge at exact head `118627348d3c6aada62066dc8911c1c379742bfc`. All three verified members unanimously accepted every candidate on the slate.
- **Ledger slate digest:** `009183d4284074700ff1f9a9b4efdc3771f34845bb9a2109fa8083d6f1dc2570` (ledger v3, revision 1, round 1 of 1 in this run).
- **Validator:** `validate_ledger.py ledger.json --state RUN.sqlite` exits 0 with:
  - `APPROVED`, scope `full_slate`, `next_action: NONE`;
  - `run_state_verified: true`, `board_consensus: true`, `delivery_conditions_clear: true`;
  - `errors: []`.

## ADR 0271 receipt citation

The consumer's input is the first `canonical-slate-json` fence below. Its body is one JSON line, and its SHA-256 is the **citation slate digest**.

```canonical-slate-json
{"heads":{"verJSON/toquorum#1018":"118627348d3c6aada62066dc8911c1c379742bfc"},"items":["M-1","C-1","R-1","R-2","R-3","R-4","R-5","R-6","R-7","R-8"],"ledger_slate_sha256":"009183d4284074700ff1f9a9b4efdc3771f34845bb9a2109fa8083d6f1dc2570","run_id":"arb-tq1018-r2","status":"APPROVED"}
```

- **Citation run id:** `arb-tq1018-r2`
- **Citation slate digest (SHA-256 of the fence body):** `25d1d07ae6a1f80edbeb55d3364538b41dd85d9760d491e67ab005defcef1c5a`
- **Ledger slate digest:** `009183d4284074700ff1f9a9b4efdc3771f34845bb9a2109fa8083d6f1dc2570`

## Charter and process

- **The decision this implements.** The team lead decided to repair the backup through the reviewed deploy path (D-191), under the owner's authority. Both statements, verbatim:
  - "standing authority for you to go on every blocker that needs my approval to proceed: go 1006" (portal, 2026-12-14);
  - "Take this as standing authority to proceed with your recommendations as long as all options are documented along with the reason for your recommendation. Your recommendation should not necessarily be the most expedient but in line with our company ethos, principles. and software and AI engineering best practices and architecture." (portal, 2026-12-11).
- **Why.** The first `repair_backup` run (deploy-dev.yml run 49375297593, from #1016) installed the reviewed backup.sh, but the unit still failed. The journal showed ``/opt/toquorum/.env: line 32: syntax error near unexpected token `newline'``, then `status=2/INVALIDARGUMENT`. backup.sh sourced the compose `.env` as shell, and every nightly run in the journal, back to at least 2026-11-25, failed this way. The run changed nothing else.
- **#1018** (refs #1010; D-192 refines D-191):
  - backup.sh never reads `.env`. It reads the MinIO credentials from `toquorum-minio`, `S3_BUCKET` from `toquorum-app`, and the Postgres user and database inside `toquorum-postgres` (pg_dump through `sh -c`). These are exactly what compose resolved.
  - Every value is read before anything is dumped. A missing container or variable fails the run loudly before any upload. The bucket is never guessed and half a backup is never uploaded: restores pair the Postgres dump and the MinIO archive by one exact stamp.
  - The MinIO credentials are percent-encoded byte by byte, in both copies. An empty bucket gives a count of 0.
  - deploy-guard.sh's storage check reads the credentials the same way. Its `bucket()` refuses to guess, and a missing MinIO container fails with a named reason.
  - Options considered (D-192): fix the VM's `.env` by hand (rejected: a production file outside review); parse `.env` as data (rejected: diverges from compose and would fall back silently to default credentials); keep sourcing it (the cause).
- **Discovery** (at `bcdb7c6`):
  - claude-opus: CHANGES. F1 is a defect: the release-note titles named the rejected design. F2-F5 are proposals: absent app container, before/after counts, test gaps, decision record.
  - claude-sonnet: MERGE. P1-P6 are proposals: execute the pg_dump quoting, UTF-8 test, distinct guard values, titles, twins, bucket source.
  - deepseek-v4-pro: MERGE. F1-F3 are proposals: guard bucket fallback, pg_dump quoting, titles.
- **Chair dispositions:** as C-1 and R-1 to R-8 state. Seven independent code-reviewer passes (cr12-cr18) drove the changes, including a reversal of the "Postgres first" approach once it broke restore-verify's invariant that a failed backup uploads nothing. The last pass found no defects.
- **arb-tq1018-r1, round 1** (revision 1, slate `798623066475b109de1ef640afc7fe1f1144f14ada7b52305880414217199508`, at `6c0b18e`):
  - claude-sonnet and deepseek-v4-pro: ACCEPT ×10.
  - claude-opus: REVISE M-1 and R-4. claude-sonnet's P2 also asked for the guard's `urlencode` twin to be tested.
  - The correction was adopted with its first option: `1186273` adds that test only. Breaking the guard's encoding makes it fail. Because the head changed, the run was chained, with an `extend` entry quoting both authorities.
  - Recorded response SHA-256: claude-opus `7c1150ba5089f9aa3dcc086f4e5b29666274c47402c75439c9eb32667b402ad6`, claude-sonnet `d53f9bf76e287a492839887bf90cdcff653dc59279b75ea3e331f4cb13c3185a`, deepseek `f7c0e940d31d3825778a68ef36cb2af7f01100db3f8fc878ac84f211b6404ff0`.
- **arb-tq1018-r2:** unanimous ACCEPT ×10. Recorded response SHA-256: claude-opus `baa98830f89724bfda50812305cdb40ac76ea5b53e4c99b796ad7b4e5573b8b1`, claude-sonnet `79f287ef215530ecd15d15300eb1a28e5a6a5c877761d5bd82239063ec69728d`, deepseek `476a1bac4804a11084e007f6b6f734f5f6828fdbb46f09765b8c795901eb853e`.
- **Chair checks at the head** (Node 26.15.0): `prepare_review.py` allowed substantive review, with no blocking finding. All of these passed:
  - typecheck and lint;
  - every `scripts/*.test.mjs` (backup 7, guard 18, restore-verify);
  - the changelog contract test and render checks;
  - shellcheck at warning level;
  - the rate-limit test;
  - the NEXT base-to-head check.
- **Hosted CI** succeeded at the head, and mergeStateStatus was CLEAN.
- **Not verified here:** the VM. The repair run after merge is the production proof.
- **After merge:** dispatch `repair_backup` again and require Result=success with the journal's upload proof. An IAM gap on the read-back is reported, not widened.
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

- **M-1:** Merge verdict: verJSON/toquorum#1018 MAY merge at exact head 118627348d3c6aada62066dc8911c1c379742bfc. Every discovery finding (claude-opus F1-F5; claude-sonnet P1-P6; deepseek-v4-pro F1-F3), recorded at bcdb7c6, is resolved or dispositioned as C-1 and R-1..R-8 state, and the change bcdb7c6..1186273 introduces no new defect. After merge: dispatch repair_backup again and require Result=success with the journal's upload proof (an IAM gap on read-back is reported, not widened)
- **C-1:** Design (all three verified): the running containers hold exactly what compose resolved, and docker-compose.yml sets MINIO_ROOT_USER, MINIO_ROOT_PASSWORD, S3_BUCKET, POSTGRES_USER and POSTGRES_DB with defaults, so backup.sh reads them with docker inspect and never parses or sources .env; pg_dump runs through sh -c so the user and database expand inside the container; secret values move only through pipes, a 0600 --env-file and the environment, never argv or logs; BACKUP_BUCKET comes from the systemd unit and MINIO_MC_IMAGE is pinned in the script, so nothing else came from .env
- **R-1:** Release-note titles (claude-opus F1 defect; claude-sonnet P4; deepseek-v4-pro F3): the CHANGELOG, UPDATELOG and NEXT entries are re-created with titles and slugs that say the backup takes its values from the running containers, matching their bodies and the code
- **R-2:** Absent containers (claude-opus F2; review passes): all values are read before anything is dumped, and a missing container or variable fails the run loudly before any dump or upload; the bucket is never guessed and half a backup is never uploaded, because restores take the Postgres dump and the MinIO archive by one exact stamp and restore-verify's test requires that a failed backup uploads nothing; a night lost while a deploy recreates a container is covered by that deploy's own pre-deploy backup and the next night's run
- **R-3:** Guard bucket (deepseek-v4-pro F1; claude-sonnet P6): deploy-guard.sh's bucket() reads the app container and, without it, fails with a named reason on stderr rather than parse .env or default; disk_object_count and verify_storage resolve it once and stop; a missing MinIO container fails verify-storage with a named reason, not silently under errexit
- **R-4:** Tests (claude-opus F4; claude-sonnet P1-P3; deepseek-v4-pro F2): the mocked docker exec runs the script's sh -c command with the container's POSTGRES_USER and POSTGRES_DB and a stub pg_dump, so the quoting is executed (host-side expansion fails 4 tests); a UTF-8 and %-containing password is checked byte by byte in both twins (backup.sh's mc env file and, round 1 claude-opus, deploy-guard.sh's exported MC_HOST_local in verify-storage, which fails if the guard's encoding breaks); the guard test's container values differ from .env and it asserts the listed bucket is the container's; backup.sh runs with only the unit's environment; main's backup.sh fails 7 backup tests
- **R-5:** Decision record (claude-opus F5): D-192 records reading the values from the containers, refining D-191, with the rejected options and reasons (fix the VM's .env by hand; parse .env as data; keep sourcing it) and the owner's authority verbatim
- **R-6:** Twins (claude-sonnet P5): container_env and urlencode exist in backup.sh, installed standalone, and in deploy-guard.sh; each copy says the other exists and to keep them in step, rather than add a sourced helper the standalone install would need
- **R-7:** Before and after counts (claude-opus F3), not adopted: the pre-deploy count and verify_storage both read the running app container's bucket; changing S3_BUCKET on a live stack is a data migration outside the deploy path, and a mismatch can only raise the existing lower-count warning or pass the listing floor, never hide objects MinIO cannot serve
- **R-8:** Review before push (toquorum CLAUDE.md): seven independent claude-opus-5-5 passes (cr12-cr18) found and drove fixes for .env parse gaps (comments, CRLF, export, interpolation, silent default credentials), the weak sourcing regex, a vanishing app container, a guessed default bucket, the read order ahead of the dump, an empty bucket, the size error on stdout and the guard's silent errexit; the last pass found no defects; round 1 (claude-opus) added the guard's urlencode test

## Process accounting

The decision log covers arb-tq1018-r1 and r2:
- 9 substantive calls, 0 failed;
- 1,960,644 input and 136,707 output tokens, as reported;
- 1,135 s of accounted call time;
- 15 actionable findings;
- one `extend` entry, quoting both authorities.

The log does not include the code-reviewer passes or the probes.

## Communication-contract assessment

No schema change is indicated. Discovery surfaced a real, checkable docs defect and concrete test gaps. The round-1 dissent was one exact, testable correction, and fresh ballots settled it at the corrected head.
