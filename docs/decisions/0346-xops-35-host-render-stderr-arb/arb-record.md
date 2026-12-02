# Extreme Operations host renderer, issue 34

The archive locator is `arb-xops-34-374c326-20261202-r1`. Board engine run `xops-34-374c326-20261202-r1` reviewed `374c326fb2d5e4a68a2f68ac5acbc94b527b8f95` against `d5b4029669f42749164f71aa4e73aef0e0a6e168`. This is the stderr-disconnect portion of issue 34.

## Decision

Candidate XOPS-34 received 3 ACCEPT votes at revision 1. The adopted v3 validator reported `APPROVED`, `board_consensus=true`, `run_state_verified=true`, and `delivery_conditions_clear=false`. All three response-identified frontier members voted. No dissent was recorded. This technical recommendation leaves protected merge admission and operator deployment controls in force.

## Canonical slate

```canonical-slate-json
{"balloted_slate_sha256":"ddb650aa9532ef0a1bc3d6a9a20ebaab97e79b0445e77c6bec94c9d99b03c41e","base":"d5b4029669f42749164f71aa4e73aef0e0a6e168","board_consensus":true,"candidate_id":"XOPS-34","decisions":{"claude-opus-5-5":"ACCEPT","gpt-6.2-astra":"ACCEPT","grok-4.7-build":"ACCEPT"},"delta_receipt_sha256":"03bc66121f7a5448a3257bf6868da488c7babb3b42b3ec4bf8ce9547c46b3cc9","engine_run_id":"xops-34-374c326-20261202-r1","head":"374c326fb2d5e4a68a2f68ac5acbc94b527b8f95","issue":34,"ledger_sha256":"e2dfba1dff865f73f24dee3ca4b54f9fff2173c79ff51ec36b48acd69ad59b5f","repository":"VerJSON/extreme-operations-dot-ai","run_id":"arb-xops-34-374c326-20261202-r1","run_state_verified":true,"slate_revision":1,"validator_status":"APPROVED"}
```

Gate R fence SHA-256 `1c0d722e8e50d1bf9eb563a09897f68e89977e0a9006e4d75c950f9263519f18`. Balloted charter/slate SHA-256 `ddb650aa9532ef0a1bc3d6a9a20ebaab97e79b0445e77c6bec94c9d99b03c41e`. The former binds this archive fence and the latter binds the ledger revision each member saw.

## Evidence and boundaries

The base warning writes directly to an operator pipe at scripts/host-secrets-render.sh:172. The fix at lines 173–180 keeps checker stdout on its original descriptor, drains diagnostics through GNU tee, then exits with the saved renderer status. The regression at scripts/host-secrets-render.test.sh:220 detects a skipped checker and status 141 on the base. Six independent mock invocations also exercised large multiline diagnostics and returned renderer status 37 after checker status 12. The checker requires writable stdout for readiness and a writable capture if its stderr reader disconnects. The host already uses GNU tee. These tests exercised synthetic calls. Live credentials, atomic publication on a deployed host, production deployment, and the remaining documentation and optional exit-code scope on issue 34 are outside this decision.

## Independent findings and votes

- **gpt-6.2-astra** recorded ACCEPT. After the stderr reader disconnected, the parent exited 141 before running the checker. With writable capture and separate writable stdout, the pinned head completed the checker and preserved renderer status 37 despite checker exit 12. Raw ballot SHA-256 `7afce79cbfa328b47c297ad055951711585de16c1a6594f6ed4f0526ae2f7286`.
  - Protected merge and production deployment. Local regression results do not establish merge eligibility or authorize deployment. Before merge, require the exact-head review receipt, applicable protected approvals, and passing required CI. Deployment remains with the authorized operator under existing controls.
- **claude-opus-5-5** recorded ACCEPT. Head lines 173–178 send the warning and checker stderr through tee -pa. That keeps the capture appending and ignores EPIPE if the operator reader closes. Checker stdout goes to saved fd 3, so stdout and stderr stay separate. The || true contains pipefail and checker failure, and line 180 exits with the saved renderer status. Classification, environment-only secret transport and publication are unchanged. The regression fails on the parent with status 141 and passes on the head. Delivery stays under the existing protected review, green CI on this exact head, and the operator's deployment controls. Live host behavior is unverified and outside this decision; it is not a new gate. Non-blocking note: comment lines 160–162 are misordered, a pre-existing defect inherited from the base, which can be fixed separately. Raw ballot SHA-256 `124496ee80e8be353cc4f5a2f945966e829d314d4ef5caa72a58efd52fb963cc`.
- **grok-4.7-build** recorded ACCEPT. Pinned head keeps post-publish classification before check, drains warning and checker stderr through tee while checker stdout stays on fd 3, and returns the saved renderer status if the checker fails. All three reviews and the chair’s local closed-reader runs found no implementation blocker. Claude’s truncated ending and unverified live execution are retained dissent, not new gates; docs, exit-code policy, and existing protected, CI, and deployment controls remain outside this acceptance. Raw ballot SHA-256 `31fc902c3d39c377122493c67fb49e37ed560139cbaa8b105576bca14553c5e2`.

The xAI adapter timed out on its first independent source review and returned a substantive review with response model grok-4.7-build on retry. Claude’s independent response reached the output limit partway through its harness observation. The ballot packet includes the test shell options and was identical for all three. Actual model IDs were checked on probes, reviews and ballots against source-qualified upstream response metadata. These are noncryptographic identities. The chair did not vote.

## Source and post-board delta

After validator approval at this head, the independent reviewer checked the local index, tracked worktree, untracked files, and all three frozen source hashes at 2026-12-02T00:35:29.307489+00:00. The delta was empty. The branch and main refs verified through git ls-remote still matched the reviewed head and base. The focused host-render contract passed again. This recheck produced no new ballots. Private review evidence SHA-256 `41613da2dbe6f8af254fdc73856c7c4d9bd52e4ed0417365aa358741e4d8f7ba`. Delta receipt SHA-256 `03bc66121f7a5448a3257bf6868da488c7babb3b42b3ec4bf8ce9547c46b3cc9`.

## Governance and communication contracts

The board used ledger schema 3 and the adopted manifest `e9125975a81edfb70371d6604bcb9ac9fa6b76b6f61b48c39c87242302984e75`, with three verified members, unanimous approval, and one of three rounds consumed. The shared packet passed citation coverage against both commits, digest `9d044f5942e4dc404ac4547a900207de7ebee894b5f9f034a0752797650ccc65`. Protected PR #33 established the prior renderer behavior and PR #5 introduced the earlier host workflow. The proposals alter no broader security policy or standard. The existing operator and repository owners retain decision authority.

Validator report SHA-256 `374d7bd64e40126bc4ca2397b0f1dda9e87cb935525ce73a6635ed258594fe21`; complete ledger SHA-256 `e2dfba1dff865f73f24dee3ca4b54f9fff2173c79ff51ec36b48acd69ad59b5f`. Exact raw response digests, retained failure output, common prompts and the private SQLite round state preserve the decision history. The ledger and report contracts preserved the response-identified models, conditional acceptance and dissent fields. No contract change is indicated.

## Standards grounding
- status: verified
- reason: work_start_baseline
- config_origin: installed
- config_provenance: installer-default
- source: verJSON/verjson-docs:governance/architecture-review-context.json@main
- config_sha: bb94a8c83eb48c4e84b46d4910a6394f598f2337
- manifest_sha256: 3e104311bd942ff2bc0faf50cf92aa64e6f57aba00cc469d2bfcde859ce15d03 (resolver-manifest-v1)
- binding_sha256: 7806f114ec77f2737cde6ae44e8795dca4144c7c162272c2df407fde9ed09a54 (resolver-binding-v1)
- canonical_complete: true
- baseline_eligible: true
- eligibility_reason: work_start_baseline
- work_started_at: 2026-12-02T00:03:59Z
- baseline_observed_at: 2026-12-02T00:00:55Z
- sources:
  - engineering-standards VerJSON/verjson-agents@7dc3fe98295b051896eef56ca5182410cd60ce14:CANON.md [git_commit, available]
  - code-style VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:agents/code-style.md [git_commit, available]
  - ci-tiers VerJSON/.github@68715ad57887484b3ae7401aa5c3bfb11c5556c7:docs/ci-workflow-tiers.md [git_commit, available]
  - node-workflows VerJSON/.github@68715ad57887484b3ae7401aa5c3bfb11c5556c7:docs/node-workflows.md [git_commit, available]
  - protected-reviews VerJSON/.github@68715ad57887484b3ae7401aa5c3bfb11c5556c7:docs/ruleset-conformance.md [git_commit, available]
  - merge-admission-decision VerJSON/.github@68715ad57887484b3ae7401aa5c3bfb11c5556c7:docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt/README.md [git_commit, available]
  - merge-admission-runbook VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:agents/merge-admission.md [git_commit, available]
  - delivery-workflow VerJSON/verjson-agents@7dc3fe98295b051896eef56ca5182410cd60ce14:rules/workflow.md [git_commit, available]
  - infrastructure-overview VerJSON/.github@68715ad57887484b3ae7401aa5c3bfb11c5556c7:docs/infrastructure/README.md [git_commit, available]
  - runner-routing VerJSON/.github@68715ad57887484b3ae7401aa5c3bfb11c5556c7:docs/runner-routing.md [git_commit, available]
  - runner-lanes-decision VerJSON/.github@68715ad57887484b3ae7401aa5c3bfb11c5556c7:docs/decisions/0040-runner-lanes-and-admission-axes/README.md [git_commit, available]
  - platform-composition VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:architecture/platform-composition.md [git_commit, available]
  - capability-catalog VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:catalog/packages.md [git_commit, available]
  - security-practices VerJSON/verjson-agents@7dc3fe98295b051896eef56ca5182410cd60ce14:rules/security.md [git_commit, available]
  - security-policy VerJSON/.github@68715ad57887484b3ae7401aa5c3bfb11c5556c7:SECURITY.md [git_commit, available]
  - dependency-principles VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:architecture/dependency-principles.md [git_commit, available]
  - ownership-boundaries VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:architecture/ownership-boundaries.md [git_commit, available]
  - decision-placement VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:governance/decision-placement.md [git_commit, available]
  - agent-message-contracts-decision VerJSON/verjson-agents@7dc3fe98295b051896eef56ca5182410cd60ce14:docs/decisions/0036-versioned-schema-contracts-for-agent-messages/README.md [git_commit, available]
  - agent-message-contracts-adoption VerJSON/verjson-agents@7dc3fe98295b051896eef56ca5182410cd60ce14:contracts/agent-messages/adoption.json [git_commit, available]
  - agile-ai-manifesto VerJSON/agile-ai-manifesto@15d91cb19be0b3889165b7a7ca7bb905afbcd831:public/index.html [git_commit, available]
  - tda-review-guide VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:governance/technical-design-authority.md [git_commit, available]
- gaps: none

Work-start provenance is the unedited shared-account PM marker on verJSON/verjson-cli issue 431, comment 7330098937, authored by pyousefi. It fixes the publication time of the baseline and provides no per-agent identity attestation.
