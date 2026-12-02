# Cloud dependency and managed Pulumi qualification — PR #629

[PR #629](https://github.com/verJSON/verjson-cli-cloud/pull/629), run `arb-verjson-cli-cloud-629-505334d-20261202`, reviewed exact head `505334d5acdba1ef8d5c1cbb5e45f6280f3d0257` against admitted base `20e0057b1ca999df5d9f9c499619364244b39aa9`. The scope is the dependency-lock refresh, targeted cross-spawn 7.1.2 remediation, compatible managed Pulumi CLI/SDK alignment at 3.278.0, corresponding tests/fixture/guidance, and truthful reconciliation metadata.

## Disposition

**APPROVED: narrow source acceptance of the exact PR #629 delta.** All three verified actual models/providers explicitly accepted C629-1 in original round 1 of MAX3. Official raw-ballot recording, submission, and the adopted v3 state-bound validator exited 0: `board_consensus: true`, `run_state_verified: true`, `delivery_conditions_clear: true`, no errors, no dissent, no fallback, and no added architectural delivery condition. Only one round was reserved; two were unused. This record does not approve its own archive or waive protected delivery gates.

- OpenAI member `openai`: actual `gpt-6.2-astra`, ACCEPT, complete `stop`.
- Anthropic member `anthropic`: actual `claude-opus-5-5`, ACCEPT, complete `end_turn`.
- Google member `google`: actual `gemini-4-neon`, ACCEPT, normalized `stop` / native `STOP`.

Fresh installed discovery and explicit-route probes established successful structured model metadata before source assessment. Requested aliases and prose self-identification were not counted. The model identities are observations, not cryptographic provider attestations. The chair authored the two reconciliation merges and prepared evidence, and casts no independent vote. The separately anchored exact-head code-reviewer PASS is corroboration, not a fourth board vote.

## Source findings and qualification

The [managed CLI pin](https://github.com/verJSON/verjson-cli-cloud/blob/505334d5acdba1ef8d5c1cbb5e45f6280f3d0257/src/tools/registry.ts#L132) and locked SDK agree at 3.278.0. All four official release URLs and reviewed SHA-256 pins move together; the Linux x64 fixture metadata agrees with the registry and retains an 11-File archive inventory. Existing exact-version policy, below-pin blocking, newer-version refusal, no-install/CI non-mutation guards, and archive extraction defenses remain unchanged. The newer rejection fixture uses 3.279.0 and the older case retains 3.200.0. No compiler, lint, version or extraction check was relaxed.

The complete current-base lock delta has 46 changed surviving package entries and eight removed nested entries. A structural packet reconstructs the exact head JSON from the immutable base, including every nonidentity metadata change. All 47 earlier public registry identity receipts match: the additional retained Node types entry was already admitted by #632. Internal package pins are unchanged. All three known installed dependency paths resolve to the single cross-spawn 7.1.2 resolution. This addresses the scoped GHSA-ghv9-86vm-4v8m version; it does not establish default-branch alert #8 closure or remediation of all 22 open alerts.

The admitted direct Node types range remains `^24.19.4` and the Node runtime/CI floor remains 26.13.1. A direct devDependency classification does not imply absence of transitive production-install reachability. The published Pulumi SDK caret is unchanged; the board qualifies this frozen resolved graph, not every future unconstrained downstream resolution or live provider behavior.

The earlier qualification on immutable tree `82134be62c3a38c098f2e93c24214c7f5859dce4` at `5614a4b3ce1614a0618c03483941bb8e59607b7f` executed frozen installation on Node 26.13.1/npm 11.20.0, lint, typecheck, build, canonical shards of 565 and 993 unit tests (1,558 total, zero failures/skips), and package/local contracts. The successor preserves both local and regenerated bot ancestry; removing only its new NEXT entry reconstructs that exact tested tree. The independent reviewer verified the complete tree/blob/hash equivalence and exact-head changelog controls. Its prior 31 focused independent tests apply only to those identical bytes. No local 1,558-test rerun was claimed for the metadata-only successor. Captured hosted build-test success on exact 505 is separate point-in-time evidence, not final admission.

Four unchanged Pulumi platform pins match retained official release metadata/checksums; actual archive inventory and binary-version receipts cover Linux x64 only. This is integrity consistency, not cryptographic publisher-signature authentication, execution on other platforms, or live cloud provisioning. The earlier SDK/CLI mismatch test failure was fixed by consumer adaptation rather than weakening the guard. The earlier unsharded FIFO stall and inconclusive baseline comparison remain disclosed, without inventing a root cause.

## Release age and actual enforcement

The configured consumer preset `verJSON/renovate-config@23c625d936b145fae266bb311636c2d0e6f1ac6c:default.json` sets an external minimum release age of three days. All 47 receipted surviving versions met 72 hours at the measured snapshot; the youngest, cross-spawn 7.1.2, was 79.86 hours old at 2026-12-02T11:48:26Z, and a fresh registry read confirmed its publication timestamp and integrity. Registry timestamps and later elapsed time do not forge an App status.

Parent c07 had an observed Renovate Pending context. The captured exact-505 context was **MISSING**, not App success, and the parent status was not transferred. The pinned and current eligibility action blobs match: only an actively observed Pending context defers; missing status or status-read uncertainty runs CI. Current effective main rules do not require an additional literal Renovate App-success context. The board creates no such condition. A newly observed Pending context, required-check/provenance failure, executed deferral, other pending/non-passing check, applicable label/hold, required human/code-owner/latest-push review, or admission failure remains a real gate.

Root delivery still requires fresh exact-head checks and producer attribution, the full raw workflow/status inventory and absence of deferral, actual release-age policy, independent review, landed canonical archive/citation/receipt, applicable platform approvals, admission, readiness and SHA-matched merge. No local test, model consensus, stale parent approval or snapshot substitutes for these checks.

## Independent assessments, retry, and process disclosure

All three initial assessments independently received the same 58,802-byte bounded evidence before any peer findings. They found no concrete source defect. One OpenAI initial assessment returned HTTP 502 with zero response bytes, fixed error category unknown and validated Retry-After 340 seconds; it was officially recorded as a failed call and never as a vote. The owner authorized one retry strictly after 2026-12-02T12:11:32Z. It used the identical full prompt and upfront 4,096-token output cap, preserved the failed attempt, returned the same actual model with complete bare JSON and no findings, and was not treated as a ballot. No failure-cause diagnosis, blind retry, cooldown bypass, member substitution or new state/round occurred.

The common explicit ballot prompt was 59,286 bytes, SHA-256 `d2e51c281555e2cdf0930b4fdb18a393f5516136ae12698fb207ba69492e5737`, identical for all three successful responses. It carried the exact candidate ID/kind/title/full acceptance, material question/governance/context/rules/budget/revision, declared slate digest, and the entire checked source packet. All ten supporting cited lines were independently compared with immutable Git bytes before counting. Raw ballots were recorded unchanged; no vote was inferred, repaired or recalled.

**The full raw slate JSON was not inlined.** An optional attempt to add that serialization exceeded the local prompt limit and exited before writing; an orchestration error still dispatched the previously prepared unchanged common ballot prompt. The actual prompt and every attempt are preserved. A pre-count semantic audit verified every material decision/acceptance/constraint and supporting evidence; the owner separately adjudicated the missing owner literal as existing, already-authorized PM routing metadata, not a new owner-assignment decision. The narrow technical ballot remained materially identical. This record makes no claim that each member inspected the full raw ledger serialization. A precharter native-Gemini `STOP` case was also corrected in local validation from the same intact successful response; the original metadata was retained with no new call or response repair. Future dispatch should be conditional on every preceding check's success; no schema or platform protection was changed to conceal either process error.

## Standards timing and authority

The [prospective ARB work-start anchor](https://github.com/verJSON/verjson-cli-cloud/pull/629#issuecomment-7344353939) was verified eligible and unedited before this phase's source inspection. Initial bot implementation, consumer adaptation, reconciliation and old qualification were unanchored and gain no retrospective methodological-independence claim. The separately anchored independent review retains only its own phase scope. Shared-account publication proves timing, not per-agent authorship. The effective adopted v3 communication contract manifest is `e9125975a81edfb70371d6604bcb9ac9fa6b76b6f61b48c39c87242302984e75`.

The owner's standing direction applies to valid scoped consensus. Root retains publication, canonical archive, citation, final receipt, platform review, admission, promotion, merge, release and deployment authority. No source/ref edit, push, approval review, credential/network change or cloud/host action was performed by this board. This decision does not change another board's source, membership or exhausted budget.

## Publication identity

The fence below is the publication companion. Its digest is SHA-256 of the exact UTF-8 single JSON line without its terminating newline: `8780b6644bb825354146740d3a51a85690c58b40ba2d2abf9b8726b2c84951be`. It is distinct from the approved v3 balloted slate digest `32d2a260b1525af275afc31f6dc896f9d7eb6de38d92f6a145cdca928800baca`. The companion binds the untouched raw ledger bytes, checker-reported packet identity, complete base-to-head Git diff, and explicit member votes; archiving introduces no new decision.

## Standards grounding
- status: verified
- reason: work_start_baseline
- config_origin: installed
- config_provenance: installer-default
- source: verJSON/verjson-docs:governance/architecture-review-context.json@main
- config_sha: bb94a8c83eb48c4e84b46d4910a6394f598f2337
- manifest_sha256: 18d4eb225a91c6ce5b0cfac7f49262952ce051c8a162c836020ca4c99b9cb8f8 (resolver-manifest-v1)
- binding_sha256: 8d32d8b41e45e94143fb196f598ac22535056df260c56efdafe426ce79b54665 (resolver-binding-v1)
- canonical_complete: true
- baseline_eligible: true
- eligibility_reason: work_start_baseline
- work_started_at: 2026-12-02T11:45:03Z
- baseline_observed_at: 2026-12-02T11:44:37Z
- note: This eligible baseline covers only the prospective PR629 ARB phase. Initial implementation/qualification were unanchored; shared-account publication establishes timing, not per-agent identity.
- sources:
  - engineering-standards VerJSON/verjson-agents@68fb7d7cb290282c05be1653b7b4439310bd4e38:CANON.md [git_commit, available]
  - code-style VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:agents/code-style.md [git_commit, available]
  - ci-tiers VerJSON/.github@cb933de45de09ded94d70f9f994bc774751c7788:docs/ci-workflow-tiers.md [git_commit, available]
  - node-workflows VerJSON/.github@cb933de45de09ded94d70f9f994bc774751c7788:docs/node-workflows.md [git_commit, available]
  - protected-reviews VerJSON/.github@cb933de45de09ded94d70f9f994bc774751c7788:docs/ruleset-conformance.md [git_commit, available]
  - merge-admission-decision VerJSON/.github@cb933de45de09ded94d70f9f994bc774751c7788:docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt/README.md [git_commit, available]
  - merge-admission-runbook VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:agents/merge-admission.md [git_commit, available]
  - delivery-workflow VerJSON/verjson-agents@68fb7d7cb290282c05be1653b7b4439310bd4e38:rules/workflow.md [git_commit, available]
  - infrastructure-overview VerJSON/.github@cb933de45de09ded94d70f9f994bc774751c7788:docs/infrastructure/README.md [git_commit, available]
  - runner-routing VerJSON/.github@cb933de45de09ded94d70f9f994bc774751c7788:docs/runner-routing.md [git_commit, available]
  - runner-lanes-decision VerJSON/.github@cb933de45de09ded94d70f9f994bc774751c7788:docs/decisions/0040-runner-lanes-and-admission-axes/README.md [git_commit, available]
  - platform-composition VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:architecture/platform-composition.md [git_commit, available]
  - capability-catalog VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:catalog/packages.md [git_commit, available]
  - security-practices VerJSON/verjson-agents@68fb7d7cb290282c05be1653b7b4439310bd4e38:rules/security.md [git_commit, available]
  - security-policy VerJSON/.github@cb933de45de09ded94d70f9f994bc774751c7788:SECURITY.md [git_commit, available]
  - dependency-principles VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:architecture/dependency-principles.md [git_commit, available]
  - ownership-boundaries VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:architecture/ownership-boundaries.md [git_commit, available]
  - decision-placement VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:governance/decision-placement.md [git_commit, available]
  - agent-message-contracts-decision VerJSON/verjson-agents@68fb7d7cb290282c05be1653b7b4439310bd4e38:docs/decisions/0036-versioned-schema-contracts-for-agent-messages/README.md [git_commit, available]
  - agent-message-contracts-adoption VerJSON/verjson-agents@68fb7d7cb290282c05be1653b7b4439310bd4e38:contracts/agent-messages/adoption.json [git_commit, available]
  - agile-ai-manifesto VerJSON/agile-ai-manifesto@15d91cb19be0b3889165b7a7ca7bb905afbcd831:public/index.html [git_commit, available]
  - tda-review-guide VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:governance/technical-design-authority.md [git_commit, available]
- gaps: none

```canonical-slate-json
{"balloted_slate_sha256":"32d2a260b1525af275afc31f6dc896f9d7eb6de38d92f6a145cdca928800baca","base":"20e0057b1ca999df5d9f9c499619364244b39aa9","delta_sha256":"e91101633b992fb445ffef701a63bf7e7cd14e38e4e42c4d915110399d093125","head":"505334d5acdba1ef8d5c1cbb5e45f6280f3d0257","ledger_sha256":"916f682db38b4403677903a717eec463490e907e5cf0826e1bac3db7726b9389","packet_sha256":"6d9a752cce63030f3db2c69b40dbc8cf20444c9aa4e63b925a7080a3cd7a82a4","pr":"VerJSON/verjson-cli-cloud#629","run_id":"arb-verjson-cli-cloud-629-505334d-20261202","status":"APPROVED","votes":{"anthropic":"ACCEPT","google":"ACCEPT","openai":"ACCEPT"}}
```
