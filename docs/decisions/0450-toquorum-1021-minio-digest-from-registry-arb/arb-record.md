# ARB chair record — arb-tq1021-r2: toquorum MinIO digest from the registry (toquorum#1021)

- **Run ID:** `arb-tq1021-r2`, chained from `arb-tq1021-r1`.
- **Date:** 2026-12-14 (UTC)
- **Subject head:** toquorum#1021 at `64398f8b20aa4ab497e9ca85cc066e6be6d23037`, base main `990a294113efc369c6389fc56c5ca1178d52543b`. Discovery ran at `9ef9c5ea0291f60c66823b23b5eb364b6475beea`.
- **Verdict: APPROVED.** toquorum#1021 may merge at exact head `64398f8b20aa4ab497e9ca85cc066e6be6d23037`. All three verified members unanimously accepted every candidate on the slate.
- **Ledger slate digest:** `c933fe23145a7341b2b70b1e57e7881e5a66aca4e725c0a0836e4ea2fce9e13c` (ledger v3, revision 1, round 1 of 1 in this run).
- **Validator:** `validate_ledger.py ledger.json --state RUN.sqlite` exits 0 with:
  - `APPROVED`, scope `full_slate`, `next_action: NONE`;
  - `run_state_verified: true`, `board_consensus: true`, `delivery_conditions_clear: true`;
  - `errors: []`.

## ADR 0271 receipt citation

The consumer's input is the first `canonical-slate-json` fence below. Its body is one JSON line, and its SHA-256 is the **citation slate digest**.

```canonical-slate-json
{"heads":{"verJSON/toquorum#1021":"64398f8b20aa4ab497e9ca85cc066e6be6d23037"},"items":["M-1","C-1","R-1","R-2","R-3","R-4","R-5","R-6","R-7"],"ledger_slate_sha256":"c933fe23145a7341b2b70b1e57e7881e5a66aca4e725c0a0836e4ea2fce9e13c","run_id":"arb-tq1021-r2","status":"APPROVED"}
```

- **Citation run id:** `arb-tq1021-r2`
- **Citation slate digest (SHA-256 of the fence body):** `979d298ab5ea423c514d3faf8c656cba3cb34e03db68f30794400d5cc5d717b8`
- **Ledger slate digest:** `c933fe23145a7341b2b70b1e57e7881e5a66aca4e725c0a0836e4ea2fce9e13c`

## Charter and process

- **The decision this implements.** D-191: build upstream MinIO RELEASE.2025-09-07 from source and pin it by digest, chosen as option (b). (a), the downgrade, was rejected because it downgrades a live data volume. (c), the VM's own image, was rejected because nobody can pull it, so it is not reproducible. The team lead made the decision under the owner's authority. Both statements, verbatim:
  - "standing authority for you to go on every blocker that needs my approval to proceed: go 1006" (portal, 2026-12-14);
  - "Take this as standing authority to proceed with your recommendations as long as all options are documented along with the reason for your recommendation. Your recommendation should not necessarily be the most expedient but in line with our company ethos, principles. and software and AI engineering best practices and architecture." (portal, 2026-12-11).
- **Why.** `build_minio` run 49390165583 built and pushed the image: Cloud Build `eded731b`, SUCCESS, tag `RELEASE.2025-09-07T16-13-09Z-07c3a429bfed-r14371a96`. Then `gcloud artifacts docker images describe` failed, because it also needs `containeranalysis.occurrences.list`, which the deployer lacks. So no digest was recorded.
- **#1021** (refs #1010; D-194 refines D-191):
  - The write-once lookup sends GET for the tag's manifest through Artifact Registry's OCI distribution API, at IMAGE_REPO's own host and path.
  - 200 with a valid Docker-Content-Digest reuses that digest. 404 with MANIFEST_UNKNOWN builds. Every other answer stops the step.
  - The token is masked, passed in a 0600 curl config file, and fetched again after a build.
  - **No IAM change.**
  - Options considered (D-194):
    - grant `containeranalysis.occurrences.list`: rejected, it is an IAM change and not needed;
    - `tags list`: rejected, because its output fields are not the Tag resource's, so a parsing miss would build over the tag;
    - the Cloud Build result, or a `cloudbuild.yaml` step: rejected, because neither answers whether the tag already exists.
- **Discovery** (at `9ef9c5e`):
  - claude-opus: CHANGES. F1 is a defect: a stray `node_modules` symlink. F2–F6 are proposals.
  - claude-sonnet: CHANGES. F1 is a defect: the same symlink. F2–F5 are proposals.
  - deepseek-v4-pro: MERGE, with proposals F1–F3.
- **Chair dispositions:** as C-1 and R-1 to R-7 state. Independent code-reviewer passes cr25–cr27, cr29 and cr31 shaped the design. The last pass found no defects.
- **arb-tq1021-r1, round 1** (revision 1, slate `ec1efce0fbf553096301e265174ce3e08ac878c0b03a421f1d8e51d928f60818`, at `64398f8`):
  - claude-sonnet and deepseek-v4-pro: ACCEPT ×9.
  - claude-opus: REVISE M-1, R-1 (the evidence line) and R-6 (immutable tags not tracked).
  - Both corrections were adopted: R-1 now cites `.gitignore` line 10, and issue #1024 tracks the immutable-tags options. The head is unchanged. The run was chained with an `extend` entry quoting both authorities.
  - Recorded response SHA-256: claude-opus `627ee6b74f72e33d777651e1f9a5235ec379c30bbbe1af9d98f618172a70a40e`, claude-sonnet `f260053f57e6d7104dbf063c3a95e33a9d6584abba3ff242a1c9beef90fbc4f8`, deepseek `121f9b88d5c4a2feea9fdf24f14e9aa3cef558472388cbbf0b7fd9e85fc02ef9`.
- **arb-tq1021-r2:** unanimous ACCEPT ×9. Recorded response SHA-256: claude-opus `ad583b4015fc8a32ba1750f17bb3ac156498ffb76499c42508201ca3901b6fe8`, claude-sonnet `b42f3e3de8b6c166f9a7493eddc9585aa5f54417e2fc18aafaad904705d2ea6f`, deepseek `5824db1c0a09199a472ef248318bb745f1203508f45d2c82a83387e6c8fd81ce`.
- **Chair checks at the head** (Node 26.15.0): `prepare_review.py` allowed substantive review, with no blocking finding. All of these passed:
  - typecheck and lint;
  - every `scripts/*.test.mjs`, including the executable build-step test;
  - the changelog contract test and render checks;
  - `test:results:check`;
  - the NEXT base-to-head check.
- **Hosted CI** succeeded at the head, and mergeStateStatus was CLEAN.
- **Not verified here:** the registry's live answers. **After merge:**
  1. Dispatch `build_minio`. It must take the 200 path and record the digest, and the observed result is recorded on #1010.
  2. Open a reviewed pin PR.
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

- **M-1:** Merge verdict: verJSON/toquorum#1021 MAY merge at exact head 64398f8b20aa4ab497e9ca85cc066e6be6d23037. Every discovery finding (claude-opus F1-F6; claude-sonnet F1-F5; deepseek-v4-pro F1-F3), recorded at 9ef9c5e, is resolved or dispositioned as C-1 and R-1..R-7 (as revised after round 1 of arb-tq1021-r1) state, and the change 9ef9c5e..64398f8 introduces no new defect. After merge: dispatch build_minio, record the digest, then a reviewed pin PR
- **C-1:** Design (all three verified): Artifact Registry accepts the gcloud OAuth access token as Bearer on /v2; with all four manifest types accepted, Docker-Content-Digest is the digest Cloud Build pushed; the URL comes from IMAGE_REPO alone, the push target; only a 404 whose body says MANIFEST_UNKNOWN builds, every other answer stops, so no path builds over an existing tag; the build_minio concurrency group (cancel-in-progress false) serialises dispatches; the registry read is within roles/artifactregistry.writer, no IAM change
- **R-1:** Stray symlink (claude-opus F1, claude-sonnet F1 defects; deepseek-v4-pro F2): the tracked root node_modules symlink, worktree residue, is removed (git ls-files node_modules is empty at the head) and .gitignore ignores a root-level node_modules symlink
- **R-2:** Executable step test (claude-opus F2, F3; claude-sonnet F3): the whole build step runs as the runner does (bash -eo pipefail, its own output files) against gcloud and registry stubs: a found tag is reused with no build; MANIFEST_UNKNOWN builds once and looks up again; a body-less 404 after the build is never read as the earlier answer; NAME_UNKNOWN, a body-less 404, no digest, 403 and a transport error stop without building; the URL, the four Accept types, a 0600 config and no token in argv are asserted
- **R-3:** Secrets and files (claude-sonnet F5; review): the token is masked (::add-mask::) and fetched again after a build so a long build cannot outlive it; the answer files live in RUNNER_TEMP and are cleared before each call; a transient 5xx stops the step (safe, rerun)
- **R-4:** Record (claude-sonnet F4): D-194 records the options with reasons (grant containeranalysis.occurrences.list; gcloud artifacts docker tags list; the Cloud Build result; a cloudbuild.yaml step) and the comment says a wrong path is expected to answer NAME_UNKNOWN; the UPDATELOG wording is corrected
- **R-5:** Observed behaviour (claude-opus F4; claude-sonnet F2; deepseek-v4-pro F3): Artifact Registry's error codes are assumed, and safety does not depend on them (a different code stops the step); the first post-merge build_minio dispatch must take the 200 path, log 'already exists; not rebuilding' and record the digest for tag RELEASE.2025-09-07T16-13-09Z-07c3a429bfed-r14371a96, and that observation is recorded; a deleted package stops rather than guesses
- **R-6:** Not adopted here (claude-opus F5, F6): Artifact Registry immutable tags are an infrastructure change outside this PR and are tracked in issue #1024 with options and reasons (immutable tags, a keep policy for pinned digests, or client-side write-once only); docs/TEST_RESULTS.md covers vitest only and test:results:check passes at the head
- **R-7:** Review before push (toquorum CLAUDE.md): independent claude-opus-5-5 passes cr25-cr27, cr29 and cr31 drove the move from images describe and tags list to the registry API, the IMAGE_REPO-only URL, MANIFEST_UNKNOWN gating, stale-answer clearing and the token refresh; the last pass found no defects

## Process accounting

The decision log covers arb-tq1021-r1 and r2:
- 9 substantive calls, 0 failed;
- 832,251 input and 121,382 output tokens, as reported;
- 939 s of accounted call time;
- 17 actionable findings;
- one `extend` entry, quoting both authorities.

The log does not include the code-reviewer passes or the probes.

## Communication-contract assessment

No schema change is indicated. Discovery caught a real repository-hygiene defect, the stray symlink. The round-1 dissent consisted of exact, checkable corrections to the slate's own accuracy, and fresh ballots settled it.
