# Architecture Review Board record for PR #2318

**Run** `arb-dotgithub-2318-delivery-88f70263-20261130`
**Exact head** `88f70263b21688bc83d69c1bac343f2af9074a13`
**Standards and merge baseline** `e4b9109067503416397ed07034058696400b9675`
**Disposition** Approved for protected source admission for the private demo profile.
**Ledger slate SHA-256** `4615e6b2bc1aaf59a8a14418e3caf265b93c41b13f92fae8ed279c953b5fff51`
**Canonical archive slate SHA-256** `be6a065410c144de8b8f848435bbb44dfcbf5b5a444d57b3d571ec147c470ced`
**Verified citation packet SHA-256** `f4f8a674bb2afbc96201a90b7f34c6635bdf05fbd37da2725e5883938351fa27`

## Scope and evidence

The board approves the exact source for receiving an operator-installed completion binding after a committed publication. The broker limits demo main to one immutable caller and the pinned reusable preflight and publish jobs. The reader retains the pinned gateway key, destination and subject namespace and checks the signed outcome, current organization policy and exact frozen-tag ruleset. The generated caller checks the local tag object and snapshot commit, then checks the attestation deadline after the release lookup immediately before creating or editing the Release. [Proposed ADR 0335](https://github.com/verJSON/.github/blob/88f70263b21688bc83d69c1bac343f2af9074a13/docs/decisions/0335-brokered-snapshot-completion-binding/README.md)

The prior exact head `992407ab5e62e93fce9800f248a6109ad7c02fc7` received two ACCEPT votes and a blocking Codex REVISE vote on slate `2fcab7f5be0032426e8c338aff9c66e7fe8b690445aa8b2c0bfc01e6e4e61e12`. That ballot observed a slow Release lookup could outlast the deadline checked in the separate prior step. This is a fresh slate, with the earlier dissent preserved. [Prior review baseline](https://github.com/verJSON/.github/pull/2318#issuecomment-7283524100)

At the corrected head, five targeted offline generator tests passed. The new generated-script test exercises create and edit both before and at the exact deadline. The maintainer reproduced the defect against the previous implementation and checked that the adopter contract rejects removal of either guard. These results establish local request admission. The signed-flow tests still use modeled provider responses. [Behavioral regression](https://github.com/verJSON/.github/blob/88f70263b21688bc83d69c1bac343f2af9074a13/scripts/ci-gate/release-snapshot-hold.test.py#L84)

Fresh hosted issuer-to-release qualification and adopter admission remain separate. The board leaves deployment and merge to the normal authorized paths. It changes no required checks, grants, or environment policy. Issue #1954 remains open.

## Board

Three required seats accepted the same slate. The runtime probe and assessment and ballot response metadata identified the Claude Code model as `claude-opus-5-5`. Codex and Cursor were required identity-gap seats under the adopted ledger v2. Their assessment and votes ran separately and lack verified served-model identity. Antigravity was advisory on the prior review and OpenCode was unavailable in the fresh probe. The chair did not vote.

- **claude on A1** The corrected head addresses the earlier dissent. In managed mode only, scripts/gen-changelog-caller.sh:1181-1186 sets COMPLETION_EXPIRES from the authenticated policy-publish output and adds a strict less-than deadline guard. Ordinary mode leaves write_env and write_deadline empty, so its output is unchanged, and release-snapshot-hold.test.py:81 confirms this. The guard is placed after the gh release view lookup at :1237 and directly before the edit at :1241-1242 and the create at :1244-1245. Bash -e and an explicit exit 1 make it fail closed. The adopter contract at :6336-6347 requires the env binding and an exact pairing of the guard line with the command line for both write commands, so a removed or reordered guard is rejected. The regression at release-snapshot-hold.test.py:84-117 runs the generated script with stubbed gh and date calls. It covers both create and edit, one second before and exactly at the deadline. It asserts that the lookup happened, that no write occurs at expiry, and that the specific error is reported. This bounds authorization at local request initiation only. Provider-side atomic acceptance under a delayed request is not covered and is accepted by the scope. The deadline still comes from the unchanged OIDC broker chain (snapshot_release_policy_oidc.py:110-128), which binds the exact snapshot. Excluded rollout risks: administrator-visible no-bypass evidence for the installed ruleset revision, hosted issuer and publisher qualification, adopter regeneration, and closure of #1954. These remain deployment prerequisites, not source-admission blockers. Normal protected checks still apply.
- **codex on A1** The corrected head closes the source-admission gap for the demo-only profile. The managed write step receives the authenticated publish deadline and checks it after the Release lookup, immediately before both local write invocations. The regression exercises both lookup outcomes and confirms that each write succeeds before expiry and is refused at expiry. The generated adopter contract requires the deadline input and both guards. Ordinary mode emits neither the input nor the guards. Normal protected checks still apply. Provider-side mutation timing, hosted issuer, publisher, and adopter qualification, unreadable grant handling, and administrator confirmation of the empty bypass list for the installed ruleset revision remain outside this source-admission ballot.
- **cursor on A1** Corrected head 88f70263 closes the prior source-admission gap: managed callers export policy-publish completion_expires into the Release write step and inject the deadline guard after gh release view and immediately before both gh release edit and create (gen-changelog-caller.sh:1181–1185, :1237–1245). The generated adopter contract requires that env binding and both pre-write guards (:6340–6347). release-snapshot-hold.test.py exercises stubbed lookup-then-clock create and edit paths pre-deadline and at-deadline with no write on expiry (:84–117); ordinary mode still omits the binding (:81–82). Unchanged OIDC verify_completion retains exact binding (:118). Scoped acceptance is request-initiation authorization for the private demo profile only; hosted provider mutation, issuer/publisher/adopter qualification, #1954 closure, and administrator no-bypass evidence at the installed ruleset revision remain excluded rollout concerns, not blockers of this source admission.

The private round state revalidated the exact response digests and source citation packet. The existing JSON ballot contract retained verification scope, declared identity gaps, and decision unanimity. No schema change is indicated.

## Standards grounding
- status: grounded
- reason: null
- config_origin: installed
- config_provenance: installer-default
- source: verJSON/verjson-docs:governance/architecture-review-context.json@main
- config_sha: bb94a8c83eb48c4e84b46d4910a6394f598f2337
- manifest_sha256: b50f6116f21dcaec5dd546991218ae9b6884fb9214d1ec3cd95da23702d2a769 (resolver-manifest-v1)
- binding_sha256: 936e3726612559d19a06f90244184b145d1d2bb81681fd3ab2bcbe22e325faee (resolver-binding-v1)
- canonical_complete: true
- note: Corrected-head review phase only. The shared maintainer GitHub identity attests publication timing. Per-agent GitHub identity and implementation-phase work-start timing are unverified.
- sources:
  - engineering-standards VerJSON/verjson-agents@7dc3fe98295b051896eef56ca5182410cd60ce14:CANON.md [git_commit, available]
  - code-style VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:agents/code-style.md [git_commit, available]
  - ci-tiers VerJSON/.github@e4b9109067503416397ed07034058696400b9675:docs/ci-workflow-tiers.md [git_commit, available]
  - node-workflows VerJSON/.github@e4b9109067503416397ed07034058696400b9675:docs/node-workflows.md [git_commit, available]
  - protected-reviews VerJSON/.github@e4b9109067503416397ed07034058696400b9675:docs/ruleset-conformance.md [git_commit, available]
  - merge-admission-decision VerJSON/.github@e4b9109067503416397ed07034058696400b9675:docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt/README.md [git_commit, available]
  - merge-admission-runbook VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:agents/merge-admission.md [git_commit, available]
  - delivery-workflow VerJSON/verjson-agents@7dc3fe98295b051896eef56ca5182410cd60ce14:rules/workflow.md [git_commit, available]
  - infrastructure-overview VerJSON/.github@e4b9109067503416397ed07034058696400b9675:docs/infrastructure/README.md [git_commit, available]
  - runner-routing VerJSON/.github@e4b9109067503416397ed07034058696400b9675:docs/runner-routing.md [git_commit, available]
  - runner-lanes-decision VerJSON/.github@e4b9109067503416397ed07034058696400b9675:docs/decisions/0040-runner-lanes-and-admission-axes/README.md [git_commit, available]
  - platform-composition VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:architecture/platform-composition.md [git_commit, available]
  - capability-catalog VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:catalog/packages.md [git_commit, available]
  - security-practices VerJSON/verjson-agents@7dc3fe98295b051896eef56ca5182410cd60ce14:rules/security.md [git_commit, available]
  - security-policy VerJSON/.github@e4b9109067503416397ed07034058696400b9675:SECURITY.md [git_commit, available]
  - dependency-principles VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:architecture/dependency-principles.md [git_commit, available]
  - ownership-boundaries VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:architecture/ownership-boundaries.md [git_commit, available]
  - decision-placement VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:governance/decision-placement.md [git_commit, available]
  - agent-message-contracts-decision VerJSON/verjson-agents@7dc3fe98295b051896eef56ca5182410cd60ce14:docs/decisions/0036-versioned-schema-contracts-for-agent-messages/README.md [git_commit, available]
  - agent-message-contracts-adoption VerJSON/verjson-agents@7dc3fe98295b051896eef56ca5182410cd60ce14:contracts/agent-messages/adoption.json [git_commit, available]
  - agile-ai-manifesto VerJSON/agile-ai-manifesto@15d91cb19be0b3889165b7a7ca7bb905afbcd831:public/index.html [git_commit, available]
  - tda-review-guide VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:governance/technical-design-authority.md [git_commit, available]
- gaps: none

The [review-phase baseline](https://github.com/verJSON/.github/pull/2318#issuecomment-7283766184) was verified against its unedited publication. The shared maintainer account establishes GitHub publication timing. Implementation-phase start timing and per-agent GitHub identities remain unverified.

## Canonical archive slate

```canonical-slate-json
{"approval_scope":"protected source admission for the private nonproduction demo profile","base_sha":"e4b9109067503416397ed07034058696400b9675","board_status":"APPROVED","citation_packet_sha256":"f4f8a674bb2afbc96201a90b7f34c6635bdf05fbd37da2725e5883938351fa27","head_sha":"88f70263b21688bc83d69c1bac343f2af9074a13","ledger_schema_version":2,"ledger_slate_sha256":"4615e6b2bc1aaf59a8a14418e3caf265b93c41b13f92fae8ed279c953b5fff51","policy_catalog_sha":"bb94a8c83eb48c4e84b46d4910a6394f598f2337","policy_source_shas":["15d91cb19be0b3889165b7a7ca7bb905afbcd831","7dc3fe98295b051896eef56ca5182410cd60ce14","bb94a8c83eb48c4e84b46d4910a6394f598f2337","e4b9109067503416397ed07034058696400b9675"],"run_id":"arb-dotgithub-2318-delivery-88f70263-20261130","supersedes_review_head":"992407ab5e62e93fce9800f248a6109ad7c02fc7","supersedes_review_slate_sha256":"2fcab7f5be0032426e8c338aff9c66e7fe8b690445aa8b2c0bfc01e6e4e61e12","target":"verJSON/.github#2318","votes":{"claude":"ACCEPT","codex":"ACCEPT","cursor":"ACCEPT"}}
```
