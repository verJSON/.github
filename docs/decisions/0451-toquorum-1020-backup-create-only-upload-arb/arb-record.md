# ARB chair record — arb-tq1020-r3: toquorum create-only backup upload and log privacy (toquorum#1020)

- **Run ID:** `arb-tq1020-r3`, chained from `arb-tq1020-r1` and `arb-tq1020-r2`.
- **Date:** 2026-12-14 (UTC)
- **Subject head:** toquorum#1020 at `72f82ec7ade82f01985e310ab1991aa8249f6ba4`, base main `990a294113efc369c6389fc56c5ca1178d52543b`. Discovery ran at `62912ac9d909742e6db0ccd7a2e32de8df361213`.
- **Verdict: APPROVED.** toquorum#1020 may merge at exact head `72f82ec7ade82f01985e310ab1991aa8249f6ba4`. All three verified members unanimously accepted every candidate on the slate.
- **Ledger slate digest:** `180310c4a74ef4777cee0cfaf5dffe5ca4f84ce91045c23bae9c6a889c3e181d` (ledger v3, revision 1, round 1 of 1 in this run).
- **Validator:** `validate_ledger.py ledger.json --state RUN.sqlite` exits 0 with:
  - `APPROVED`, scope `full_slate`, `next_action: NONE`;
  - `run_state_verified: true`, `board_consensus: true`, `delivery_conditions_clear: true`;
  - `errors: []`.

## ADR 0271 receipt citation

The consumer's input is the first `canonical-slate-json` fence below. Its body is one JSON line, and its SHA-256 is the **citation slate digest**.

```canonical-slate-json
{"heads":{"verJSON/toquorum#1020":"72f82ec7ade82f01985e310ab1991aa8249f6ba4"},"items":["M-1","C-1","R-1","R-2","R-3","R-4","R-5","R-6","R-7","R-8","R-9"],"ledger_slate_sha256":"180310c4a74ef4777cee0cfaf5dffe5ca4f84ce91045c23bae9c6a889c3e181d","run_id":"arb-tq1020-r3","status":"APPROVED"}
```

- **Citation run id:** `arb-tq1020-r3`
- **Citation slate digest (SHA-256 of the fence body):** `80f6b33f23b05675c22c724bb4a82bd230a7c07135c8fd6d772a369e4dd7a236`
- **Ledger slate digest:** `180310c4a74ef4777cee0cfaf5dffe5ca4f84ce91045c23bae9c6a889c3e181d`

## Charter and process

- **The decisions this implements.** The team lead made them under the owner's authority. Both statements, verbatim:
  - "standing authority for you to go on every blocker that needs my approval to proceed: go 1006" (portal, 2026-12-14);
  - "Take this as standing authority to proceed with your recommendations as long as all options are documented along with the reason for your recommendation. Your recommendation should not necessarily be the most expedient but in line with our company ethos, principles. and software and AI engineering best practices and architecture." (portal, 2026-12-11).
- **Why.** After #1018, the repair run 49389508132 dumped Postgres and mirrored MinIO. Then `gcloud storage cp` failed with 403 `storage.objects.get`. The VM's service account has `roles/storage.objectCreator` only on `gs://toquorum-dev-backups`, which is write-only by design.
- **Decision (D-193): keep the bucket write-only and upload create-only.** Reason: a compromised VM must not be able to read or exfiltrate every historical backup. That is least privilege, and it keeps the backups ransomware-resistant. Options considered:
  1. **Grant `storage.objects.get` or `roles/storage.objectViewer`:** rejected. It stays the documented fallback as an owner IAM change: `roles/storage.objectViewer` on the bucket for `toquorum-vm@accordo-498804.iam.gserviceaccount.com`.
  2. **gcloud with flags:** rejected, not provably create-only.
  3. **A single-request or XML API create-only upload:** not chosen. The token would travel with the file, and a lost answer could not be recovered.
  4. **Verifying from outside the VM now** (audit logs, a separate verifier identity, finalize notifications): deferred. Each needs new IAM or infrastructure.
- **Log deletion.** The logs of run 49389508132 held customer file names: `mc mirror` printed one line per object (#1019). The team lead deleted them for data minimisation, under the authority quoted above. The repository is private. A scan of every `deploy-dev.yml` run log found no other run with object names.
- **#1020** (refs #1010; fixes #1019; follow-ups #1022, #1023):
  - **Upload:** a resumable JSON API insert with `ifGenerationMatch=0` and a metadata-server token, both in 0600 curl config files.
    - The PUT carries no token and is not retried.
    - A lost answer is recovered from the session.
    - The response's name, generation, size and MD5 are checked against the local file.
    - It needs only `storage.objects.create`.
  - **Privacy:** tool output is withheld, logged only as counts and fixed categories.
  - **Guard output:** the guard shows only systemd's lines and backup.sh's exact templates, bound to the bucket, from this run's invocation when the reviewed script ran.
  - **Proof:** the guard proves both uploads from the run's journal and never reads the bucket.
  - **Bounds:** every step is limited in time.
- **Discovery** (at `62912ac`):
  - claude-opus: MERGE, with proposals P1–P6.
  - claude-sonnet: CHANGES. D1: stale comments. D2: the allowlist dropped `S3_BUCKET`. D3: the volume count failed open. Proposals P1–P4.
  - deepseek-v4-pro: CHANGES. F1: provenance of journal lines. F2: unbounded runtime. F3: a stale header.
- **Chair dispositions:** as C-1 and R-1 to R-9 state. Independent code-reviewer passes cr19–cr24, cr28, cr30, cr32 and cr33 shaped the design.
- **arb-tq1020-r1, round 1** (at `c6eeeac`, slate `2abb464fc8e4bdedcc331be2f9d32764bc415698830e5ff61ff5d2c895de3b63`):
  - claude-sonnet and deepseek-v4-pro: ACCEPT ×11.
  - claude-opus: REVISE M-1, R-2, R-5 and R-8.
  - Adopted:
    - #1023 filed for the unit's `TimeoutStartSec`;
    - the 45-minute wait described as an operational cap;
    - archive, token and 503 failures tested;
    - guard filters run under mawk;
    - titles corrected.
  - Because the head changed, the run was chained.
  - Recorded response SHA-256: claude-opus `31b6fc2cc0360419535105d43bd762aee270cb7d959617e2960c7f5a7e806bba`, claude-sonnet `78ebec98747341bf891a72a53518e62338e554fa9d2d585a01cfa7780d7bed27`, deepseek `7261104538ae227f9e0fcebf5a29f0b6f1964a505abcac27610788cf45206fa9`.
- **arb-tq1020-r2** (at `72f82ec`, slate `1af1d5d3e7be266112d5e68b98a806afb581dae07e0cce2a817f9f0fda0ede0b`):
  - claude-sonnet and deepseek-v4-pro: ACCEPT ×11.
  - claude-opus: REVISE R-8 only, the exact wording of the no-retry evidence. The run escalated at its round limit to the decision owner.
  - The wording was adopted verbatim and the head is unchanged. It was chained again under the standing authority.
  - Recorded response SHA-256: claude-opus `56d42a95fea6c97a152ca3aef886a34a15ffd5139706a70e2f2be4a2e8359004`, claude-sonnet `18acac061ce4d6d00eb246252ecfcd6f6a6c258282d1e15aeaef6a15bc00396c`, deepseek `de709b110fc11773bf041cdf84d8da9cb4a63542148d891e783ea3bb40260476`.
- **arb-tq1020-r3:** unanimous ACCEPT ×11. Recorded response SHA-256: claude-opus `c5010a83195a0c1ec3a3b18fdce9b3c6067bf48437ba838482f2ee228cb4fb91`, claude-sonnet `dcdebe47ba48df60a117e66388371b9ebbe2ced1a299e6950cd5d5fd6c7b7e4d`, deepseek `cb18c8cc42f5ff5f2cdeb1acc31e126fd6a136f816ce6eb8d43c92b6f73998f4`.
- **Chair checks at the head** (Node 26.15.0): `prepare_review.py` allowed substantive review, with no blocking finding. All of these passed:
  - typecheck and lint;
  - every `scripts/*.test.mjs` (backup 22, guard 24, contract, restore-verify);
  - the changelog contract and render checks;
  - shellcheck at warning level;
  - the rate-limit test;
  - the NEXT base-to-head check.
- **Hosted CI** succeeded at the head, and mergeStateStatus was CLEAN.
- **Not verified here:** the VM. **After merge:** dispatch `repair_backup` and require Result=success with both uploads' generation and MD5 in the log. If create-only still gets 403, stop and report the exact permission. The log is scanned for names before it is shared.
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

- **M-1:** Merge verdict: verJSON/toquorum#1020 MAY merge at exact head 72f82ec7ade82f01985e310ab1991aa8249f6ba4. Every discovery finding (claude-opus P1-P6; claude-sonnet D1-D3, P1-P4; deepseek-v4-pro F1-F3), recorded at 62912ac, is resolved or dispositioned as C-1 and R-1..R-9 (as revised after arb-tq1020-r1 and arb-tq1020-r2) state, with the TimeoutStartSec follow-up #1023 tracked, and the change 62912ac..72f82ec introduces no new blocking defect. After merge: dispatch repair_backup and require Result=success with both uploads' generation and MD5 in the log; if create-only still gets 403, stop and report the exact permission; the log is scanned for names before it is shared
- **C-1:** Design (all three verified): the resumable insert with ifGenerationMatch=0 needs storage.objects.create alone (the token-less PUT, the default noAcl response and the cloud-platform VM scope need nothing more), so the bucket stays write-only; the token and session URL travel only in 0600 curl config files; the response's name, generation, size and MD5 are checked against the local file; the guard proves both uploads from this run's journal and never reads or lists the bucket
- **R-1:** Stale comments (claude-sonnet D1; claude-opus P1; deepseek-v4-pro F3): the guard's usage header says repair-backup proves both uploads from the insert responses and never reads the bucket back; the run_backup comment sits above run_backup; backup.sh says only counts, sizes and categorised line counts are logged
- **R-2:** Allowlist names (claude-sonnet D2; claude-opus P2): the 'cannot inspect' template accepts only toquorum-(postgres|minio|app) and the 'has no' template only toquorum-(minio|app) with (MINIO_ROOT_USER|MINIO_ROOT_PASSWORD|S3_BUCKET), so a missing S3_BUCKET is shown and crafted words are withheld; a test runs backup.sh's real output (success; HTTP denied, exists, transport, no location, bad MD5, bad base64, wrong name, no generation, 201, 503; mirror and archive failures; a missing token; no app container; missing MINIO_ROOT_* and S3_BUCKET; lost and incomplete answers; a small dump) through the guard's filter under mawk when present; the scratch-directory warning template is not exercised by that test
- **R-3:** Volume count (claude-sonnet D3): find's messages are never shown; a failure other than an object vanishing mid-walk, matched as a whole line in the C locale so a key containing the phrase fails closed, fails the count in fixed words instead of lowering the floor
- **R-4:** Journal provenance (deepseek-v4-pro F1): the dump of the journal from before the change shows systemd's own lines only (older entries may hold lines a key forged); run_backup shows this run's invocation through the full filter only when the unit ran the reviewed script installed in this run (a failed run still shows them); otherwise systemd's lines only
- **R-5:** Bounded runtime (deepseek-v4-pro F2; claude-opus P4): pg_dump is limited to 20 minutes inside the container (and the docker CLI outside), the mirror to 30, the archive to 20, each upload to 30 (--max-time), and the guard waits at most 45 minutes for a running backup before failing with a fixed message, an operational cap that fails closed rather than proof the run is stuck (the step limits add up to more); a TimeoutStartSec on the unit itself (installed by vm-startup.sh at provisioning), sized under the 90-minute job timeout with the step limits fitted inside it, is tracked in #1023 and cited in D-193
- **R-6:** Lost answer (claude-sonnet P1): on a transport error or 5xx the PUT's session is asked once (Content-Range: bytes */SIZE); 200/201 is verified like any answer, 308 or anything else fails; a 201 is accepted
- **R-7:** Record (claude-opus P5, P6; claude-sonnet P2, P4): D-193 adds the single-request and XML API create-only options with reasons, the residual risk that the proof is the VM's own journal with the outside-verification options deferred (audit logs, verifier identity, notifications), and that a failed run can leave a lone postgres object while restores take complete pairs; the VM's scope is cloud-platform (setup.sh); follow-up #1022 tracks the app log tail on a failed deploy, so fixes #1019 closes only the backup journal path
- **R-8:** Tests (claude-opus P3; claude-sonnet P3): the guard's filter runs under mawk when the machine has it, in both backup.test.mjs and deploy-guard.test.mjs, and a missing mawk shows as a skipped test; 201, 308, 503 and a lost answer on the PUT and no token on the PUT (with the session config checked) are covered. The PUT's lack of retry is shown in the source (the PUT call carries no --retry, and its config carries only the URL) and, at the script level, by behaviour on a 503: one upload PUT and one status query per object, with the postgres query counted. A mock curl cannot observe curl's own internal retries; leftover credential files are removed by backup.sh's EXIT trap with $WORK, which tests do not observe
- **R-9:** Review before push (toquorum CLAUDE.md): independent claude-opus-5-5 passes cr19-cr24, cr28, cr30, cr32 and cr33 drove the move from redaction to withholding, the exact-template allowlist bound to the bucket, the token-less unretried PUT, the GCS error shape, the C-locale find match, the in-container pg_dump limit and the invocation scope; the last pass found no defects

## Process accounting

The decision log covers arb-tq1020-r1, r2 and r3:
- 12 substantive calls, 0 failed;
- 1,916,353 input and 237,324 output tokens, as reported;
- 1,888 s of accounted call time;
- 21 actionable findings;
- two `extend` entries, each quoting both authorities.

The log does not include the code-reviewer passes or the probes.

## Communication-contract assessment

No schema change is indicated. Discovery surfaced real defects: a fail-open count, a missed template, forgeable journal lines and unbounded runtime. Every later dissent was an exact, checkable correction, and fresh ballots settled each one.
