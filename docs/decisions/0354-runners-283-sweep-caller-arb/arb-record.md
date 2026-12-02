# Merge admission caller alignment review

VerJSON/verjson-git-runners PR #283. Run arb-runners-283-3d7a1ce. The board reviewed head 3d7a1ce13ce8d1071ab7696da72ddaed65982c30 against base 1b9e909ff690b6ff547b11c0b9ac79d112667ad0 and canonical VerJSON/.github revision dc84f04d8c4ea3b37249e5fec42f88b2e6a4424b.

## Decision

C1 received three ACCEPT ballots in round one of three. The adopted v3 validator returned APPROVED with board consensus, SQLite run-state verification and clear delivery conditions for the consumer pin. The review applies only to this implementation. VerJSON maintainers retain protected delivery authority.

## Canonical slate

```canonical-slate-json
{"balloted_slate_sha256":"962f8c26cae410235bcf83cc777011aeaedda1c51859bc954556c664c08fa8bd","base":"1b9e909ff690b6ff547b11c0b9ac79d112667ad0","contract_sha":"dc84f04d8c4ea3b37249e5fec42f88b2e6a4424b","delta_sha256":"741c86b0ffc3780d2757581736dff222e005e76a3d77c489e9d5ec81959be672","head":"3d7a1ce13ce8d1071ab7696da72ddaed65982c30","ledger_sha256":"4c13d6931325ea073adcd69e9048b11037261993a05490601aa4957e72a12953","packet_sha256":"a9c4e809127787a41aedb5ddb76be03207d44eb63e17257ecce9f8031ac74896","pr":"VerJSON/verjson-git-runners#283","run_id":"arb-runners-283-3d7a1ce","status":"APPROVED","votes":{"claude-opus-5-5":"ACCEPT","gpt-6.2-astra":"ACCEPT","grok-4.7-build":"ACCEPT"}}
```

Balloted charter and slate SHA-256 962f8c26cae410235bcf83cc777011aeaedda1c51859bc954556c664c08fa8bd. Gate R canonical fence SHA-256 c929f87de40e1d63ffa36c42c7c9b57e7e3551d2870225204bb7988160a86e05. The whole-file SHA-256 is recorded separately by the source publication and archive receipts.

## Verified scope

The generator reproduced both caller and trigger byte-for-byte. The ten named completion workflows resolve among 22 workflows; the read-only plan permissions fit the established caller ceiling. Evaluation can write an eligible fingerprint with matching reads while the skip variable is absent. Skipping applies only to scheduled runs with an exact true opt-in. The archive-only admission exception is confined to VerJSON/.github. [Consumer caller](https://github.com/VerJSON/verjson-git-runners/blob/3d7a1ce13ce8d1071ab7696da72ddaed65982c30/.github/workflows/merge-admission-caller.yml#L33) · [Canonical producer](https://github.com/VerJSON/.github/blob/dc84f04d8c4ea3b37249e5fec42f88b2e6a4424b/.github/workflows/merge-admission.yml#L90)

## Members and votes

gpt-6.2-astra — ACCEPT. The regenerated caller and tested contract pin match dc84f04d, preserving all ten triggers, the read-only permission ceiling and exact-head admission checks. Matching full-file hashes resolve the review-source discrepancy. Neither repository nor inherited organization settings enable skipping; hosted timeout and fallback proof remains an activation requirement, not a delivery blocker.

claude-opus-5-5 — ACCEPT. The diff is limited to the generated caller pin dc3008626f4b7da78bdf5e88da9c46fe2510f500 -> dc84f04d8c4ea3b37249e5fec42f88b2e6a4424b (line 33, header regeneration command consistent), tests/contract_pins.json line 8, and a changelog fragment. The ten workflow_run names, 15-minute schedule, concurrency group and caller job ceiling (actions/checks/contents/pull-requests/statuses: read) are unchanged and already cover the canonical plan job's widened read-only grants, so there is no permission escalation. The checkout remains persist-credentials:false and the App token is still withheld from the assertion and fingerprinter via env -u. Skipping is fail-closed to full fan-out: the filter runs only on schedule with the exact shell string 'true', and the chair found MERGE_ADMISSION_SWEEP_SKIP absent at both repository and inherited organization scope. The fingerprint is recorded independently of opt-in, only on gate refusals 3-6 or admission, and only when both reads agree. It cannot admit, and refusals stay in progress. The archive-only lane is case-folded to verjson/.github, so this consumer gets no exemption. The declared-family test binds merge-admission.yml to the pins file and now passes against the corrected pin. The protected-review and ADR 0257 grounding is content-identical at dc84f04d and 32f1875b by whole-file digest. The added per-evaluation fingerprint cost before activation is disclosed and bounded at 120s per read inside the 15-minute evaluate job. Late-timeout/full-plan proof, alerting, canaries, savings measurement, #197 deployment/rollback and #2325 residuals are activation and operational matters explicitly outside this implementation decision, so they do not condition delivery of this pin.

grok-4.7-build — ACCEPT. The generated caller and tests/contract_pins.json both pin merge-admission at dc84f04d8c4ea3b37249e5fec42f88b2e6a4424b; the ten completion names match the PR/review inventory, and caller grants stay read-only. Canonical behavior records eligible fingerprints regardless of opt-in, skips only on schedule when MERGE_ADMISSION_SWEEP_SKIP is exactly true (unset at repo and org), and limits the archive lane to verjson/.github. Full-file hashes for protected-reviews and ADR 0257 match between dc84f04d and 32f1875b, so no source correction is required. Hosted 180s/5-minute proof, #2323 activation, #197, and #2325 residuals are later rollout conditions, not defects in this delivery.

Independent reviews preceded the shared synthesis and ballots. Structured upstream model metadata matched at discovery, independent review and ballot across the OpenAI, Anthropic and xAI proxy routes. This evidence is noncryptographic. Native CLI discovery verified Claude, returned unverified identities for Codex, Cursor and Antigravity, and reported an OpenCode provider error without a reset. These native probes add no votes. Quorum required all three frontier models.

## Outstanding rollout evidence

The plan falls back to its full original list when a failed or timed-out filter returns control to the plan step. The five-minute job deadline can preempt that fallback after a slow planner. The .github canary must demonstrate the late 180-second timeout inside the remaining budget and a failed-plan alert before activation. Expanded canaries and a seven-day before/after billing comparison remain with #2323. Fault-versus-refusal classification and other correctness residuals remain with #2325. Before balloting, the chair verified all pages of repository and inherited organization variable names. Neither listing contained the opt-in variable. ADR 0260 defines the activation gates. Issue #197 remains open for the independent runner deployment, host and rollback qualification. Fleet credentials and deployment authorization remain separate. Additional fingerprint reads can increase rate-limit pressure before activation; the board has no hosted measurement of that load. The protected-review and ADR 0257 excerpts resolved at 32f1875b after the work-start pin dc84f04d. The chair compared the complete bytes at both commits. Protected-review SHA-256 c109a1d59fc7e075b0abc6666b1ada6841503138aa83c00c31fdf636317286dd and ADR 0257 SHA-256 10da1188a159e4fce6cb123bf7252a54203da7c353ae3feafdf47609aa75b616 match at both revisions. This resolves the provenance question raised during independent review. The shared-account anchor verifies publication timing without per-agent attestation. No hosted fault, savings, or rollout outcome was established here. [Activation gates](https://github.com/VerJSON/.github/issues/2323) · [Correctness residuals](https://github.com/VerJSON/.github/issues/2325)

## Verification and communication

The producer pin at tests/contract_pins.json:8 agrees with the immutable caller. All six caller conformance cases passed; the previous declared pin failed its family-specific case. Privileged-caller validation also passed. Diff and changelog validation passed. The final check observed the frozen PR head and base and an empty index/worktree delta, with no fix commit following the ballots. Delta SHA-256 741c86b0ffc3780d2757581736dff222e005e76a3d77c489e9d5ec81959be672.

The adopted ledger v3 contract e9125975a81edfb70371d6604bcb9ac9fa6b76b6f61b48c39c87242302984e75 preserved provider identity, ballot membership, scope, and the separate rollout constraints. No unresolved dissent or schema change. [Contract adoption](https://github.com/verJSON/verjson-agents/pull/558#issuecomment-7163523808)

## Standards grounding
- status: verified
- reason: work_start_baseline
- config_origin: installed
- config_provenance: installer-default
- source: verJSON/verjson-docs:governance/architecture-review-context.json@main
- config_sha: bb94a8c83eb48c4e84b46d4910a6394f598f2337
- manifest_sha256: 7729c9de2fcb101491eeed9fdfaa903e52781700ad95033c3433ab2c74012405 (resolver-manifest-v1)
- binding_sha256: 1ad1057c6c5a8c9f4fcf25f503e0d963168a1a7b1600bce0b17d01a8c9b8df80 (resolver-binding-v1)
- canonical_complete: true
- baseline_eligible: true
- eligibility_reason: work_start_baseline
- work_started_at: 2026-12-02T03:02:03Z
- baseline_observed_at: 2026-12-02T03:01:45Z
- sources:
  - engineering-standards VerJSON/verjson-agents@68fb7d7cb290282c05be1653b7b4439310bd4e38:CANON.md [git_commit, available]
  - code-style VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:agents/code-style.md [git_commit, available]
  - ci-tiers VerJSON/.github@dc84f04d8c4ea3b37249e5fec42f88b2e6a4424b:docs/ci-workflow-tiers.md [git_commit, available]
  - node-workflows VerJSON/.github@dc84f04d8c4ea3b37249e5fec42f88b2e6a4424b:docs/node-workflows.md [git_commit, available]
  - protected-reviews VerJSON/.github@dc84f04d8c4ea3b37249e5fec42f88b2e6a4424b:docs/ruleset-conformance.md [git_commit, available]
  - merge-admission-decision VerJSON/.github@dc84f04d8c4ea3b37249e5fec42f88b2e6a4424b:docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt/README.md [git_commit, available]
  - merge-admission-runbook VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:agents/merge-admission.md [git_commit, available]
  - delivery-workflow VerJSON/verjson-agents@68fb7d7cb290282c05be1653b7b4439310bd4e38:rules/workflow.md [git_commit, available]
  - infrastructure-overview VerJSON/.github@dc84f04d8c4ea3b37249e5fec42f88b2e6a4424b:docs/infrastructure/README.md [git_commit, available]
  - runner-routing VerJSON/.github@dc84f04d8c4ea3b37249e5fec42f88b2e6a4424b:docs/runner-routing.md [git_commit, available]
  - runner-lanes-decision VerJSON/.github@dc84f04d8c4ea3b37249e5fec42f88b2e6a4424b:docs/decisions/0040-runner-lanes-and-admission-axes/README.md [git_commit, available]
  - platform-composition VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:architecture/platform-composition.md [git_commit, available]
  - capability-catalog VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:catalog/packages.md [git_commit, available]
  - security-practices VerJSON/verjson-agents@68fb7d7cb290282c05be1653b7b4439310bd4e38:rules/security.md [git_commit, available]
  - security-policy VerJSON/.github@dc84f04d8c4ea3b37249e5fec42f88b2e6a4424b:SECURITY.md [git_commit, available]
  - dependency-principles VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:architecture/dependency-principles.md [git_commit, available]
  - ownership-boundaries VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:architecture/ownership-boundaries.md [git_commit, available]
  - decision-placement VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:governance/decision-placement.md [git_commit, available]
  - agent-message-contracts-decision VerJSON/verjson-agents@68fb7d7cb290282c05be1653b7b4439310bd4e38:docs/decisions/0036-versioned-schema-contracts-for-agent-messages/README.md [git_commit, available]
  - agent-message-contracts-adoption VerJSON/verjson-agents@68fb7d7cb290282c05be1653b7b4439310bd4e38:contracts/agent-messages/adoption.json [git_commit, available]
  - agile-ai-manifesto VerJSON/agile-ai-manifesto@15d91cb19be0b3889165b7a7ca7bb905afbcd831:public/index.html [git_commit, available]
  - tda-review-guide VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:governance/technical-design-authority.md [git_commit, available]
- gaps: none
