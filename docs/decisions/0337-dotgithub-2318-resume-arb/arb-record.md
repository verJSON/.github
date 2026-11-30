# Architecture Review Board record for PR #2318

**Run** `arb-dotgithub-2318-delivery-cd3bebde-20261130`
**Exact head** `cd3bebde3802ba5bbab8c63349ef5e2b0db00dd8`
**Standards and merge baseline** `c3c32c8561daafc59fa66d7618b3486adec1f24d`
**Disposition** Approved for protected source admission for the private demo profile.
**Ledger slate SHA-256** `dc6e888a2a53b753f5ddb78ad40d1095f3f1501c1bc4cc815c1a5432afe87ff3`
**Canonical archive slate SHA-256** `4929cd76480aec89494724b635dc7bd43ac9f1321fbe84a2cb80046ac7ba2283`
**Verified citation packet SHA-256** `e7d70e957f238f6741d84abdaa18d4b3f6e1864c4be81781abd0c3ac7f196125`

## Scope and evidence

The board approves the exact source for receiving an operator-installed completion binding after a committed publication. The broker limits demo main to one immutable caller and the pinned reusable preflight and publish jobs. The reader retains the pinned gateway key, destination and subject namespace and checks the signed outcome, current organization policy and exact frozen-tag ruleset. The generated caller checks the local tag object and snapshot commit, then checks the attestation deadline after the release lookup immediately before creating or editing the Release. [Proposed ADR 0335](https://github.com/verJSON/.github/blob/cd3bebde3802ba5bbab8c63349ef5e2b0db00dd8/docs/decisions/0335-brokered-snapshot-completion-binding/README.md)

The earlier `88f70263b21688bc83d69c1bac343f2af9074a13` verdict was unanimous for its exact source and resolved the after-lookup deadline dissent from `992407ab`. The landed ADR 0336 archive preserves that disposition. The current ballot considered the new managed planner delta, with unchanged deadline, trust, and publication authority checks. [Prior archived verdict](https://github.com/verJSON/.github/pull/2319)

On the earlier canonical caller, GitHub’s green wrapper reported successful policy preflight and verify. The issuer had consumed the selected fragment, so verify reported selected=false. Both policy-publish and Release publication were skipped. The offline generated-planner reproduction isolated that behavior. The new managed-only resume mode requires an explicit namespace-validated version and an existing regular changelog, selects no NEXT, and retains current policy, authoritative remote ref, ancestry, signed frozen tag, exact checked-out postimage, and effect-admission deadline checks. [Earlier hosted job outcomes](https://github.com/verJSON/demo-repository/actions/runs/46456469583)

The regression executes the actual generated planner step with no pending NEXT. Six targeted hold tests and 170 changelog tests passed. The generated managed adopter contract requires its separate pre-credential digest and ordinary profiles retain the prior hashes. [Managed planner regression](https://github.com/verJSON/.github/blob/cd3bebde3802ba5bbab8c63349ef5e2b0db00dd8/scripts/ci-gate/release-snapshot-hold.test.py#L84)

Fresh hosted issuer-to-release qualification and adopter admission remain separate. The board leaves deployment and merge to the normal authorized paths. It changes no required checks, grants, or environment policy. Issue #1954 remains open.

## Board

Three required seats accepted the same slate. The runtime probe and assessment and ballot response metadata identified the Claude Code model as `claude-opus-5-5`. Codex and Cursor were required identity-gap seats under the adopted ledger v2. Their assessment and votes ran separately and lack verified served-model identity. Antigravity was advisory on the prior review and OpenCode was unavailable in the fresh probe. The chair did not vote.

- **claude on A1** Accepted for protected source admission of exact head cd3bebde, private demo profile only. The delta fixes the old false green from run 46456469583, where the issuer had already consumed the selected fragment, so selected=false and the Release write was skipped. Five checks hold in the cited source. (1) Version namespace: resume requires an explicit SemVer version, and its prefix must match the configured prefix (changelog.py:992-1000). (2) Fragment bypass is limited to resume: resume rejects any fragment selection (1002-1003), and only the managed release-snapshot generator inserts the --resume-existing flag (gen-changelog-caller.sh:2671). Ordinary mode keeps fragment selection and the selector-digest check. (3) Component: it is validated against COMPONENT_NAME and is used only as plan metadata (1004-1005). (4) Local snapshot: resume requires CHANGELOG/<version>.md to be a regular file and refuses a symlink (1006-1008). (5) Remote checks after planning: planning still runs before every authoritative check. The remote tag must exist. The snapshot must be in the tagged tree, the tag must be an ancestor of HEAD, and the file must not differ from the tag (2895-2908). When the snapshot exists but the tag does not, the run fails closed (2911-2913). The historical checkout and completion binding follow (2921-2928). The pre-credential digest uses a separate profile, release-snapshot-resume, keyed only when completion is required. Ordinary profile digests are unchanged (5184-5189, 6544-6545). The after-lookup deadline guard, signer, and attestation are unchanged from the head reviewed in ADR 0336. The regression test runs the generated shell with an existing changelog and no NEXT fragments, and asserts selected=true. Residual risks limited to the excluded rollout: no fresh hosted Release write has been demonstrated, and adopter repin and qualification remain pending under #1954. Minor non-blocking note: the symlink check covers the snapshot file but not a symlinked CHANGELOG directory. The later remote check that the file matches the tag mitigates this.
- **codex on A1** The exact-head delta is supportable for protected source admission of the scoped demo profile. The generated planner regression confirms that managed resume selects an existing snapshot after NEXT is consumed. Resume requires an explicit SemVer in the configured namespace, rejects fragment inputs, validates component as summary metadata, and requires a regular changelog file with no symlink at the snapshot path. The selector-digest check still fails closed on a mismatch. Ordinary planning is unchanged. The authoritative remote tag ancestry and changelog comparison, signed snapshot identity and immutable postimage checks, and Release write deadline remain in force. The adopter contract strictly compares the managed pre-credential steps against a distinct pinned digest. A successful hosted Release write and broader adopter qualification remain unverified rollout risks outside this source admission. Normal protected checks still apply.
- **cursor on A1** Exact head cd3bebde addresses the prior false-green (issuer-consumed NEXT → selected=false → skipped policy-publish/Release write) via managed-only --resume-existing when require_downstream_completion is true. Resume enforces v-prefixed SemVer namespace match, rejects fragment selection, treats component as validated metadata only, requires a regular non-symlink CHANGELOG/<version>.md, and still gates historical checkout on remote tag ancestry plus immutable changelog match; ordinary release-snapshot paths and the after-lookup write-deadline guard are unchanged, and release-snapshot-resume carries a distinct pinned pre-credential digest. Hosted GitHub Release write after repin and adopter qualification remain excluded rollout concerns, not source-admission blockers for this private demo profile.

The private round state revalidated the exact response digests and source citation packet. The existing JSON ballot contract retained verification scope, declared identity gaps, and decision unanimity. No schema change is indicated.

## Standards grounding
- status: grounded
- reason: null
- config_origin: installed
- config_provenance: installer-default
- source: verJSON/verjson-docs:governance/architecture-review-context.json@main
- config_sha: bb94a8c83eb48c4e84b46d4910a6394f598f2337
- manifest_sha256: 7feafbcf00c965d37386b9b329ddb79d5e364149b41edf091825fe740cf49899 (resolver-manifest-v1)
- binding_sha256: efc5d420b142ac550e55caf1d9170755916db4648e1ddb1dc1917d65d0f81a0a (resolver-binding-v1)
- canonical_complete: true
- note: Managed-resume review phase only. The shared maintainer GitHub identity attests publication timing. Per-agent GitHub identity and implementation-phase work-start timing are unverified.
- sources:
  - engineering-standards VerJSON/verjson-agents@7dc3fe98295b051896eef56ca5182410cd60ce14:CANON.md [git_commit, available]
  - code-style VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:agents/code-style.md [git_commit, available]
  - ci-tiers VerJSON/.github@c3c32c8561daafc59fa66d7618b3486adec1f24d:docs/ci-workflow-tiers.md [git_commit, available]
  - node-workflows VerJSON/.github@c3c32c8561daafc59fa66d7618b3486adec1f24d:docs/node-workflows.md [git_commit, available]
  - protected-reviews VerJSON/.github@c3c32c8561daafc59fa66d7618b3486adec1f24d:docs/ruleset-conformance.md [git_commit, available]
  - merge-admission-decision VerJSON/.github@c3c32c8561daafc59fa66d7618b3486adec1f24d:docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt/README.md [git_commit, available]
  - merge-admission-runbook VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:agents/merge-admission.md [git_commit, available]
  - delivery-workflow VerJSON/verjson-agents@7dc3fe98295b051896eef56ca5182410cd60ce14:rules/workflow.md [git_commit, available]
  - infrastructure-overview VerJSON/.github@c3c32c8561daafc59fa66d7618b3486adec1f24d:docs/infrastructure/README.md [git_commit, available]
  - runner-routing VerJSON/.github@c3c32c8561daafc59fa66d7618b3486adec1f24d:docs/runner-routing.md [git_commit, available]
  - runner-lanes-decision VerJSON/.github@c3c32c8561daafc59fa66d7618b3486adec1f24d:docs/decisions/0040-runner-lanes-and-admission-axes/README.md [git_commit, available]
  - platform-composition VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:architecture/platform-composition.md [git_commit, available]
  - capability-catalog VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:catalog/packages.md [git_commit, available]
  - security-practices VerJSON/verjson-agents@7dc3fe98295b051896eef56ca5182410cd60ce14:rules/security.md [git_commit, available]
  - security-policy VerJSON/.github@c3c32c8561daafc59fa66d7618b3486adec1f24d:SECURITY.md [git_commit, available]
  - dependency-principles VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:architecture/dependency-principles.md [git_commit, available]
  - ownership-boundaries VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:architecture/ownership-boundaries.md [git_commit, available]
  - decision-placement VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:governance/decision-placement.md [git_commit, available]
  - agent-message-contracts-decision VerJSON/verjson-agents@7dc3fe98295b051896eef56ca5182410cd60ce14:docs/decisions/0036-versioned-schema-contracts-for-agent-messages/README.md [git_commit, available]
  - agent-message-contracts-adoption VerJSON/verjson-agents@7dc3fe98295b051896eef56ca5182410cd60ce14:contracts/agent-messages/adoption.json [git_commit, available]
  - agile-ai-manifesto VerJSON/agile-ai-manifesto@15d91cb19be0b3889165b7a7ca7bb905afbcd831:public/index.html [git_commit, available]
  - tda-review-guide VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:governance/technical-design-authority.md [git_commit, available]
- gaps: none

The [review-phase baseline](https://github.com/verJSON/.github/pull/2318#issuecomment-7284110598) was verified against its unedited publication. The shared maintainer account establishes GitHub publication timing. Implementation-phase start timing and per-agent GitHub identities remain unverified.

## Canonical archive slate

```canonical-slate-json
{"approval_scope":"protected source admission for the private nonproduction demo profile","base_sha":"c3c32c8561daafc59fa66d7618b3486adec1f24d","board_status":"APPROVED","citation_packet_sha256":"e7d70e957f238f6741d84abdaa18d4b3f6e1864c4be81781abd0c3ac7f196125","head_sha":"cd3bebde3802ba5bbab8c63349ef5e2b0db00dd8","ledger_schema_version":2,"ledger_slate_sha256":"dc6e888a2a53b753f5ddb78ad40d1095f3f1501c1bc4cc815c1a5432afe87ff3","policy_catalog_sha":"bb94a8c83eb48c4e84b46d4910a6394f598f2337","policy_source_shas":["15d91cb19be0b3889165b7a7ca7bb905afbcd831","7dc3fe98295b051896eef56ca5182410cd60ce14","bb94a8c83eb48c4e84b46d4910a6394f598f2337","c3c32c8561daafc59fa66d7618b3486adec1f24d"],"run_id":"arb-dotgithub-2318-delivery-cd3bebde-20261130","supersedes_review_head":"88f70263b21688bc83d69c1bac343f2af9074a13","supersedes_review_slate_sha256":"4615e6b2bc1aaf59a8a14418e3caf265b93c41b13f92fae8ed279c953b5fff51","target":"verJSON/.github#2318","votes":{"claude":"ACCEPT","codex":"ACCEPT","cursor":"ACCEPT"}}
```
