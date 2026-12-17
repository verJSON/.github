# ARB chair record — arb-tq1026-r1: toquorum production MinIO pin (toquorum#1026)

- **Run ID:** `arb-tq1026-r1`
- **Date:** 2026-12-14 (UTC)
- **Subject head:** toquorum#1026 at `1729b2c710a9be52e6a1c8a67f360f01f5b7dec7`, base main `cb039fa812c2b486aa6e9c16a795b101a3990ef8`. Discovery ran at `d1e53352708900711b5c25c66273d3653e74d69a`.
- **Verdict: APPROVED.** toquorum#1026 may merge at exact head `1729b2c710a9be52e6a1c8a67f360f01f5b7dec7`. All three verified members unanimously accepted every candidate on the slate in round 1.
- **Ledger slate digest:** `891dd53a78bca2812ead5fa7ab145031b0a087658ab4b65bf07c5c280d859b3b` (ledger v3, revision 1, round 1 of 2).
- **Validator:** `validate_ledger.py ledger.json --state RUN.sqlite` exits 0 with:
  - `APPROVED`, scope `full_slate`, `next_action: NONE`;
  - `run_state_verified: true`, `board_consensus: true`, `delivery_conditions_clear: true`;
  - `errors: []`.

## ADR 0271 receipt citation

The consumer's input is the first `canonical-slate-json` fence below. Its body is one JSON line, and its SHA-256 is the **citation slate digest**.

```canonical-slate-json
{"heads":{"verJSON/toquorum#1026":"1729b2c710a9be52e6a1c8a67f360f01f5b7dec7"},"items":["M-1","C-1","R-1","R-2","R-3","R-4","R-5","R-6","R-7","R-8"],"ledger_slate_sha256":"891dd53a78bca2812ead5fa7ab145031b0a087658ab4b65bf07c5c280d859b3b","run_id":"arb-tq1026-r1","status":"APPROVED"}
```

- **Citation run id:** `arb-tq1026-r1`
- **Citation slate digest (SHA-256 of the fence body):** `8ec25b2d90d825038afc721bd909783b55304448bbd7899701a273abbf03487b`
- **Ledger slate digest:** `891dd53a78bca2812ead5fa7ab145031b0a087658ab4b65bf07c5c280d859b3b`

## Charter and process

- **The decision this implements.** D-191, option (b): build upstream MinIO from signed source and pin it by digest. Production runs RELEASE 2025-09-07, newer than any pullable build.
  - (a), the downgrade, was rejected because it downgrades a live data volume.
  - (c), the VM's own image, was rejected because it is not reproducible.

  The team lead decided under the owner's authority. Both statements, verbatim:
  - "standing authority for you to go on every blocker that needs my approval to proceed: go 1006" (portal, 2026-12-14);
  - "Take this as standing authority to proceed with your recommendations as long as all options are documented along with the reason for your recommendation. Your recommendation should not necessarily be the most expedient but in line with our company ethos, principles. and software and AI engineering best practices and architecture." (portal, 2026-12-11).
- **#1026** (refs #1010; D-195 refines D-191):
  - **Pin:** the overlay pins `minio` to `${IMAGE_REPO}/minio@sha256:f30cb8b9cfc3ad27f4e16f5309b7ef62ec9d298347ff009277249a170f6fd8f9`, built from RELEASE.2025-09-07T16-13-09Z and recorded by `build_minio` run 49410012531.
  - **Guard:** it compares the full release timestamp (`TARGET_MINIO_RELEASE=2025-09-07T16-13-09Z`), and verify-storage requires that release to be the one running.
  - **Pull:** the deploy pulls every private image compose resolves, one at a time, and fails without a pinned minio.
  - **Registry check:** `check-pinned-minio.sh` confirms the digest's manifest in the registry in preflight and before the guard on every deploy. A pin the VM could not pull therefore fails before any backup or deploy marker.
  - **Rollback rule:** a rollback is by tag and deploys main's compose files, which keep the pin. `allow_minio_downgrade` is never used to undo it.
  - **No IAM change.**
  - **Follow-ups:** #1024 (enforce retention in the registry), #1025 (the restore drill image).
- **Discovery** (at `d1e5335`):
  - claude-opus: MERGE, with proposals P1–P6.
  - claude-sonnet: MERGE, with proposals F1–F6.
  - deepseek-v4-pro: CHANGES. GRD-1 (the date-only comparison) and RET-1 (digest retention) are defects. COM-1 and RLB-1 are proposals.
- **Chair dispositions:** as C-1 and R-1 to R-8 state. Independent code-reviewer passes cr34–cr36 shaped the change. The last pass found no defects.
- **Round 1:** unanimous ACCEPT ×10. Recorded response SHA-256: claude-opus `923784fb29912657667444285a9ffc90b9c9769aa89058569d8de13ad2b78cfd`, claude-sonnet `cc5a9bcf402eafc4b51dbf8201ffdfbc195f06ce4c1e1eb17492e171e465874e`, deepseek `fc47d113af90a71ba7a023b979a1793540f3db3360281fdf0a862cb015383869`.
- **Chair checks at the head** (Node 26.15.0): `prepare_review.py` allowed substantive review, with no blocking finding. All of these passed:
  - typecheck and lint;
  - every `scripts/*.test.mjs` (contract 17, guard 25);
  - the changelog contract test and render checks;
  - shellcheck at warning level on `deploy-guard.sh`, `backup.sh` and `check-pinned-minio.sh`;
  - the rate-limit test;
  - the NEXT base-to-head check.
- **Hosted CI** succeeded at the head, and mergeStateStatus was CLEAN.
- **Not verified here:** the VM and the registry's live answer. **After merge:**
  1. Re-run the #1010 preflight, which now also confirms the pinned digest.
  2. Cut the release and deploy.
  3. verify-storage confirms the pinned release is running.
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

- **M-1:** Merge verdict: verJSON/toquorum#1026 MAY merge at exact head 1729b2c710a9be52e6a1c8a67f360f01f5b7dec7. Every discovery finding (claude-opus P1-P6; claude-sonnet F1-F6; deepseek-v4-pro GRD-1, RET-1, COM-1, RLB-1), recorded at d1e5335, is resolved or dispositioned as C-1 and R-1..R-8 state, and the change d1e5335..1729b2c introduces no new defect. After merge: re-run the #1010 preflight (which now also confirms the pinned digest), then cut the release and deploy; verify-storage confirms the pinned release is running
- **C-1:** Design (all three verified): the overlay changes only the minio image, so the base stack's server /data --console-address :9001, user 0:0, env and the minio-data volume apply; the image's ENTRYPOINT is the minio binary and distroless PATH includes /usr/bin; minio has no healthcheck, app waits on service_started, and minio-init, verify-storage and backup.sh reach MinIO with the separate minio-client image; the release equals the one production runs, so the volume format does not change; the pull uses sudo -E with --profile full like up, serially, before up --no-build
- **R-1:** Full release comparison (deepseek-v4-pro GRD-1): the guard reads the full RELEASE timestamp and compares it with TARGET_MINIO_RELEASE=2025-09-07T16-13-09Z, so that release and older ones deploy while anything newer, including a later build the same day, is refused unless allow_minio_downgrade is set; the contract ties the value to the Dockerfile tag's bare timestamp
- **R-2:** Retention (deepseek-v4-pro RET-1; claude-opus P3; claude-sonnet F2, F3): check-pinned-minio.sh confirms the pinned digest's manifest in the registry (200 naming that exact digest) in preflight and before the guard on every deploy, so a deleted or unpullable pin fails before any backup or deploy marker; the running VM keeps the image locally; enforcing retention in the registry (immutable tags or a keep policy) is an owner infrastructure change tracked in #1024, which the reviewer's own acceptance allows as 'and/or'
- **R-3:** No exec into minio anywhere (deepseek-v4-pro COM-1; claude-opus P2): the contract scans every deploy script and compose file, every workflow and every helper script, and the only command run inside toquorum-minio is the guard's minio --version; backup.sh reads credentials with docker inspect and mirrors with the minio-client image
- **R-4:** Version bound to the running server (claude-opus P1): verify-storage fails unless minio --version of the running container equals TARGET_MINIO_RELEASE, which the Dockerfile's build already checks for the binary it builds
- **R-5:** Rollback (deepseek-v4-pro RLB-1; claude-opus P4; claude-sonnet F1): a rollback dispatches by image tag from main and deploys main's compose files and guard, which keep the pin; the allow_minio_downgrade input says never to use it to roll back past the pin (D-195); the previous MinIO image is held per image id as a stopped container (the only copy of the VM's original build) and removed by hand only after a deliberate decision, as the guard's comment says
- **R-6:** Tests (claude-sonnet F4, F5): an executable test runs the deploy's pull block with stub sudo and docker (serial pulls in order; no pinned minio or no private image stops with the message), the registry check is run against found, other digest, 404 and transport answers, and the empty-list case reports instead of exiting silently
- **R-7:** Record and comments (claude-sonnet F6; claude-opus P5, P6): D-195 records the pin, the pull design, the full-release guard, the registry check, the rollback rule and the options with reasons; the overlay header and the prune comment are corrected; local dev keeps the base 2025-07-23 build on its own volume, recorded as accepted in D-195; the restore drill image is tracked in #1025
- **R-8:** Review before push (toquorum CLAUDE.md): independent claude-opus-5-5 passes cr34-cr36 drove the serial pull of the private image, the no-shell contract, the empty-list message and the bare-timestamp contract; the last pass found no defects

## Process accounting

The decision log covers arb-tq1026-r1:
- 6 substantive calls, 0 failed;
- 911,881 input and 112,853 output tokens, as reported;
- 910 s of accounted call time;
- 16 actionable findings.

The log does not include the code-reviewer passes or the probes.

## Communication-contract assessment

No schema change is indicated. Discovery caught two real gaps: a same-day downgrade that a date-only comparison would miss, and an unpullable pin that would only fail after the backup. Both were fixed before the ballots, which were unanimous.
