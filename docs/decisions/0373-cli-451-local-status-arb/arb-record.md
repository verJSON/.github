# CLI #451 — full-source consensus; runtime and delivery conditions pending

[PR #451](https://github.com/verJSON/verjson-cli/pull/451), part of [issue #430](https://github.com/verJSON/verjson-cli/issues/430). Source head `f71c3b371795282a34ffbd2739f0e43a1bde16ac`, tree `6f811c413276db66f2f05f80fd4fd6903d63f17b`, admitted-main baseline `ef3808e24ee626202bc5d9b908f8055dc0a0e033`. Actual balloted slate `c2f09e7452b88f5726893f7842bd7aa199beb23913a9f122fab760e2e543ad82`.

## Decision and scope

All three unchanged formal ballots ACCEPT candidate B451-1 with APPROVED_WITH_CONSTRAINTS. Three official ballot recordings, submit, and the state-backed validator exit 0. The official validator reports APPROVED, board_consensus=true and run_state_verified=true. This is source acceptance of the complete bounded local OpenBao initialization/seal diagnostic for main and unsealer bundles, including the corrected raw HTTP version/status guard. No old source acceptance or ballot was carried forward.

Seven original condition entries remain pending: delivery_conditions_clear=false; next_action=RUN_VERIFICATION. One is explicitly optional/nonblocking HTTP conformance hardening; the others retain their original runtime and protected-delivery wording. No entry is removed, collapsed, deduplicated, cleared or retargeted, and none supplies target_stage. The conditions below reproduce every original field verbatim.

The diagnostic performs one fixed, unauthenticated loopback request; enforces bounded output, execution and strict used-field/framing validation; binds the deployment/container identity before and after observation; and emits fixed private diagnostics without reading credentials or changing services. Source citations and acceptance remain exactly those in the untouched balloted ledger. All 12 changed paths and their new-side hunks were covered by the common citation packet. Admitted snapshot-main code is baseline context, not a new snapshot qualification.

## Evidence, dissent and scope ruling

The earlier source at 6c9f9618 stopped after Astra identified raw HTTP version/status normalization accepting malformed used fields. The corrected f71c3b37 guards those raw tokens before normalization. The new independent initial Astra advisory remained REVISE for a NUL in the ignored reason phrase. It is preserved unchanged as advisory evidence, never counted as a ballot or rewritten as agreement.

The root chair ruled the unused reason grammar a nonblocking RFC-conformance proposal. The accepted contract is bounded framing and exact used version/status/seal-JSON fields from one local read-only peer, not a general HTTP/RFC validator. Four full-wrapper controls show canonical and NUL-reason responses accepted, while wrong 503 and invalid used JSON fail with exit 1, empty stdout and fixed errors; each makes one request. The NUL behavior is not fixed and full RFC conformance is not claimed. The public scope proposal is [recorded separately](https://github.com/verJSON/verjson-cli/pull/451#issuecomment-7351388617). All formal members received the same common ruling and four controls and remained free to dissent.

The preserved parent verification records report 2,173 CLI plus 48 schema tests passing after one full rerun, build/lint/typecheck/repo/index/changelog checks and symlink package smoke passing. Fresh independent hardening reports 59 controls, the existing 56-case suite, six original-defect mutants, and verification of 16 author-log hashes. These are preserved hash-bound execution receipts, not test execution by the model reviewers. The initial unchanged MinIO held-lock fixture failed with spawnSync flock EPIPE and exit 1; its log remains preserved alongside the isolated pass and one full passing rerun. No assertion is made that all first attempts passed.

Exact OpenBao 2.7.3 image applet presence was observed, but two isolated startup fixtures exited before observer/HTTP execution for an UNKNOWN cause. Native image status, HTTP wire behavior, Docker transport, Compose labels/path matching, EOF/nc behavior and host prerequisites remain unqualified. No native success is inferred from tools being present, source tests or mocks.

## Actual membership, formal provenance and budget

| Member | Actual observed model | Formal vote | Formal status |
| --- | --- | --- | --- |
| openai | gpt-6.2-astra | ACCEPT | APPROVED_WITH_CONSTRAINTS |
| anthropic | claude-opus-5-5 | ACCEPT | APPROVED_WITH_CONSTRAINTS |
| google | gemini-4-neon | ACCEPT | APPROVED_WITH_CONSTRAINTS |

Fresh native discovery and roster plus three private-adapter probes ran. Counted identity comes from successful structured upstream response metadata, not requested aliases; it is noncryptographic. Generic native discovery cannot represent the qualified private adapter, which is explicitly disclosed. The [unedited prospective standards anchor](https://github.com/verJSON/verjson-cli/pull/451#issuecomment-7350971918) is eligible with no gaps and work start 2026-12-02T15:49:05Z. Shared GitHub account timestamps establish publication timing, not individual agent identity.

Every independent initial assessment used identical original input before peer findings. Original formal input was 59,945 bytes. Anthropic's first fenced formal response was rejected by official recording as FAILED_CALL/malformed_ballot and remains unchanged. Root authorized exactly one same-round format-only re-request: the complete original input plus 48 bytes of JSON-only reminder, totaling 59,993 bytes. The bare-JSON second response was recorded untouched. No response stripping, repair, roster reset or extra round occurred.

The original three-round cap remains: old 0b preparation had zero calls, SQLite state or reservations; stopped 6c9f9618 consumed global round 1 with one advisory and no ballots; this corrected-source successor consumes global round 2. Its max_rounds=2 preserves the remaining original budget. **2/3 global rounds reserved, one unused.** The prior 72-artifact stopped-run manifest and original zero-state preparation proof were rechecked unchanged.

## Seven pending conditions — original fields verbatim

### Condition 1

```json
{
  "candidate_id": "B451-1",
  "kind": "environmental_constraint",
  "member_id": "openai",
  "remediation_track": "Track runtime qualification in CLI #430: establish a working isolated pinned-image fixture and verify the rendered observer through Docker against the native endpoint before claiming runtime support. Retain independent exact-head review, delivery gates, and existing custody holds.",
  "scope": "Source acceptance only for the main and unsealer local diagnostics at f71c3b37. No merge, release, deployment, custody, or credential authorization.",
  "status": "pending",
  "vulnerability": "Exact-image runtime behavior remains unverified. Both startup fixtures exited before the probe ran; the cause is unknown. Tool presence alone does not establish Docker transport or native endpoint behavior."
}
```

### Condition 2

```json
{
  "candidate_id": "B451-1",
  "kind": "environmental_constraint",
  "member_id": "anthropic",
  "remediation_track": "verjson-cli #430: run an exact-image qualification of each state (uninitialized, sealed, unsealed) for both main and unsealer roles, with captured exits, before relying on the tool operationally.",
  "scope": "Exact openbao/openbao:2.7.3@sha256:ba4b133e… image, BusyBox nc and Docker exec transport",
  "status": "pending",
  "vulnerability": "No native seal-status endpoint or docker exec -i nc success has been observed. Both isolated fixtures exited before HTTP for an UNKNOWN cause. Unverified: BusyBox nc half-closing on stdin EOF and reading to the server's close, rather than exiting early (empty response, so 'http') or hanging until the 8s KILL (so 'listener'). Also unverified: the Go listener's actual HTTP/1.0 status line and Content-Length framing. Any of these would make the tool report unavailable rather than a false state."
}
```

### Condition 3

```json
{
  "candidate_id": "B451-1",
  "kind": "environmental_constraint",
  "member_id": "anthropic",
  "remediation_track": "verjson-cli #430: verify the label value produced by apply.sh on the real hosts, including symlinked installDir. Document or canonicalize the path if they differ.",
  "scope": "Compose config_files label matching against the resolved script path",
  "status": "pending",
  "vulnerability": "The controller compares the label to Path($0).resolve(strict=True).with_name('compose.yaml'). If installDir or any parent is a symlink, or apply.sh records a non-canonical or multi-file config_files value, a correct deployment fails closed as an 'identity' error. This is a false-unavailable risk, not a false-state risk."
}
```

### Condition 4

```json
{
  "candidate_id": "B451-1",
  "kind": "environmental_constraint",
  "member_id": "anthropic",
  "remediation_track": "verjson-cli #430: add host prerequisite checks during runtime qualification. Keep custody, unseal and transit-readiness verification as separate procedures.",
  "scope": "Host runtime prerequisites (python3, GNU timeout, Docker socket access under sudo)",
  "status": "pending",
  "vulnerability": "There is no live evidence of GNU timeout exit codes on the target hosts (124 vs 137 under -s KILL); both map to 'deadline'. A missing python3 or GNU timeout yields only a generic observation failure. The main-host sealing cause remains UNKNOWN, and transit readiness is not observed."
}
```

### Condition 5

```json
{
  "candidate_id": "B451-1",
  "kind": "environmental_constraint",
  "member_id": "anthropic",
  "remediation_track": "Optional follow-up conformance proposal under #430 to anchor the full status line. It is not a precondition for source acceptance.",
  "scope": "Status-line grammar conformance (nonblocking)",
  "status": "pending",
  "vulnerability": "The reason phrase (including NUL) and bare LF after the status code are accepted but never used. No impact on the used fields, framing or output was demonstrated."
}
```

### Condition 6

```json
{
  "candidate_id": "B451-1",
  "kind": "environmental_constraint",
  "member_id": "google",
  "remediation_track": "Tracked in verjson-cli#430: diagnose the isolated startup fixture failure and perform separate runtime qualification of openbao-status.sh against the exact pinned 2.7.3 image and real Docker Compose transport across uninitialized, sealed, and unsealed states before claiming runtime readiness.",
  "scope": "Exact pinned OpenBao image (openbao/openbao:2.7.3@sha256:ba4b133eb9586630024e71a617e66f37f29cc3534cdd46a6233e098ceded8dc9) and live Docker Compose runtime execution of openbao-status.sh across main and unsealer bundles",
  "status": "pending",
  "vulnerability": "Both isolated uninitialized container fixtures exited prior to HTTP/status execution for an UNKNOWN cause, leaving live Compose label matching, docker exec -i stdin-EOF behavior with in-container BusyBox timeout -s KILL 8 and nc, and actual /v1/sys/seal-status HTTP/1.0 wire framing unqualified at runtime."
}
```

### Condition 7

```json
{
  "candidate_id": "B451-1",
  "kind": "environmental_constraint",
  "member_id": "google",
  "remediation_track": "Maintain all existing holds (contracts/161, production issuance, custody NOT_READY, and #430 init/custody/migration procedures) and require hosted checks, platform approval rules, exact-head independent review, and fresh-main merge-admission receipt verification prior to any promotion, merge, release, or deployment.",
  "scope": "CLI451 merge/delivery promotion and issue #430 operational readiness (initialization, custody, sealing-cause diagnosis, transit readiness, migration, release, and deployment)",
  "status": "pending",
  "vulnerability": "Source acceptance of the diagnostic observer does not resolve the UNKNOWN main sealing cause, verify transit key/token/TLS readiness, satisfy custody NOT_READY or existing holds, or substitute for hosted CI and merge-admission gates."
}
```

## Authority and operational holds

This source consensus does not finish #430, diagnose the main sealing cause, establish transit readiness, initialize or unseal OpenBao, qualify custody/recovery/migration, or authorize deployment, release, cutover, account enrollment, credentials or access changes. Custody remains NOT_READY; identity-contracts#161 and production agent credential issuance holds remain. Platform approvals, current hosted checks, independent exact-head review, archive and attestation, COMMENTED consensus citation, last ADR 0202 receipt, heavy-tier readiness and fresh-main assertion exit 0/true remain distinct delivery gates. This child record neither publishes nor executes those gates.

## Communication-contract assessment

The installed adopted-v3 contract manifest is `e9125975a81edfb70371d6604bcb9ac9fa6b76b6f61b48c39c87242302984e75` and was unchanged. Strict recording correctly rejected malformed formal JSON; the authorized bounded retry preserved substantive input and failure evidence. Raw advisory dissent, scope adjudication, independent formal votes, uncertainty and all seven conditions remain separately traceable. No schema or communication-contract change is indicated. Generic discovery's private-adapter gap and noncryptographic identities remain disclosed limitations, not silently repaired evidence.

## Unballoted publication companion

The following compact companion supports archive parsing only. It is explicitly **not** the official balloted v3 ledger. Its run_id `arb-verjson-cli-451-f71c3b37-20261202` is a publication locator because the official ledger has no run_id. Its publication-fence SHA-256 `b1d1acf3c39cc011dd516f5cb076648f8be65b8adb5bd988d03146fbfefb5188` hashes this exact single UTF-8 JSON line without its final newline; it differs from the actual balloted slate digest above. Archiving cannot rewrite votes, clear a condition or grant live authority.

```canonical-slate-json
{"actual_models_observed_noncryptographic":{"anthropic":"claude-opus-5-5","google":"gemini-4-neon","openai":"gpt-6.2-astra"},"ballot_schema_version":3,"balloted_slate_sha256":"c2f09e7452b88f5726893f7842bd7aa199beb23913a9f122fab760e2e543ad82","base":"ef3808e24ee626202bc5d9b908f8055dc0a0e033","base_role":"Admitted main baseline for complete source-feature review.","board_consensus":true,"budget_sha256":"332ba946d7d8586469f9a1d113802660df6183b1d06955b592d8c64ea04b41b3","citation_packet_raw_sha256":"89bfbc203a06771e4ba9f0b57bfb11c53a90726d310d905da020493ee32b9d3a","common_material_sha256":"f7a5673860a1d865f602f1c9916a27a6d795dbe0b498ec14bac6a1fd3009c8c2","custody":"NOT_READY","delivery_conditions":[{"candidate_id":"B451-1","kind":"environmental_constraint","member_id":"openai","remediation_track":"Track runtime qualification in CLI #430: establish a working isolated pinned-image fixture and verify the rendered observer through Docker against the native endpoint before claiming runtime support. Retain independent exact-head review, delivery gates, and existing custody holds.","scope":"Source acceptance only for the main and unsealer local diagnostics at f71c3b37. No merge, release, deployment, custody, or credential authorization.","status":"pending","vulnerability":"Exact-image runtime behavior remains unverified. Both startup fixtures exited before the probe ran; the cause is unknown. Tool presence alone does not establish Docker transport or native endpoint behavior."},{"candidate_id":"B451-1","kind":"environmental_constraint","member_id":"anthropic","remediation_track":"verjson-cli #430: run an exact-image qualification of each state (uninitialized, sealed, unsealed) for both main and unsealer roles, with captured exits, before relying on the tool operationally.","scope":"Exact openbao/openbao:2.7.3@sha256:ba4b133e… image, BusyBox nc and Docker exec transport","status":"pending","vulnerability":"No native seal-status endpoint or docker exec -i nc success has been observed. Both isolated fixtures exited before HTTP for an UNKNOWN cause. Unverified: BusyBox nc half-closing on stdin EOF and reading to the server's close, rather than exiting early (empty response, so 'http') or hanging until the 8s KILL (so 'listener'). Also unverified: the Go listener's actual HTTP/1.0 status line and Content-Length framing. Any of these would make the tool report unavailable rather than a false state."},{"candidate_id":"B451-1","kind":"environmental_constraint","member_id":"anthropic","remediation_track":"verjson-cli #430: verify the label value produced by apply.sh on the real hosts, including symlinked installDir. Document or canonicalize the path if they differ.","scope":"Compose config_files label matching against the resolved script path","status":"pending","vulnerability":"The controller compares the label to Path($0).resolve(strict=True).with_name('compose.yaml'). If installDir or any parent is a symlink, or apply.sh records a non-canonical or multi-file config_files value, a correct deployment fails closed as an 'identity' error. This is a false-unavailable risk, not a false-state risk."},{"candidate_id":"B451-1","kind":"environmental_constraint","member_id":"anthropic","remediation_track":"verjson-cli #430: add host prerequisite checks during runtime qualification. Keep custody, unseal and transit-readiness verification as separate procedures.","scope":"Host runtime prerequisites (python3, GNU timeout, Docker socket access under sudo)","status":"pending","vulnerability":"There is no live evidence of GNU timeout exit codes on the target hosts (124 vs 137 under -s KILL); both map to 'deadline'. A missing python3 or GNU timeout yields only a generic observation failure. The main-host sealing cause remains UNKNOWN, and transit readiness is not observed."},{"candidate_id":"B451-1","kind":"environmental_constraint","member_id":"anthropic","remediation_track":"Optional follow-up conformance proposal under #430 to anchor the full status line. It is not a precondition for source acceptance.","scope":"Status-line grammar conformance (nonblocking)","status":"pending","vulnerability":"The reason phrase (including NUL) and bare LF after the status code are accepted but never used. No impact on the used fields, framing or output was demonstrated."},{"candidate_id":"B451-1","kind":"environmental_constraint","member_id":"google","remediation_track":"Tracked in verjson-cli#430: diagnose the isolated startup fixture failure and perform separate runtime qualification of openbao-status.sh against the exact pinned 2.7.3 image and real Docker Compose transport across uninitialized, sealed, and unsealed states before claiming runtime readiness.","scope":"Exact pinned OpenBao image (openbao/openbao:2.7.3@sha256:ba4b133eb9586630024e71a617e66f37f29cc3534cdd46a6233e098ceded8dc9) and live Docker Compose runtime execution of openbao-status.sh across main and unsealer bundles","status":"pending","vulnerability":"Both isolated uninitialized container fixtures exited prior to HTTP/status execution for an UNKNOWN cause, leaving live Compose label matching, docker exec -i stdin-EOF behavior with in-container BusyBox timeout -s KILL 8 and nc, and actual /v1/sys/seal-status HTTP/1.0 wire framing unqualified at runtime."},{"candidate_id":"B451-1","kind":"environmental_constraint","member_id":"google","remediation_track":"Maintain all existing holds (contracts/161, production issuance, custody NOT_READY, and #430 init/custody/migration procedures) and require hosted checks, platform approval rules, exact-head independent review, and fresh-main merge-admission receipt verification prior to any promotion, merge, release, or deployment.","scope":"CLI451 merge/delivery promotion and issue #430 operational readiness (initialization, custody, sealing-cause diagnosis, transit readiness, migration, release, and deployment)","status":"pending","vulnerability":"Source acceptance of the diagnostic observer does not resolve the UNKNOWN main sealing cause, verify transit key/token/TLS readiness, satisfy custody NOT_READY or existing holds, or substitute for hosted CI and merge-admission gates."}],"delivery_conditions_clear":false,"formal_ballot_calls_including_failed_format":4,"formal_ballot_statuses":{"anthropic":{"B451-1":"APPROVED_WITH_CONSTRAINTS"},"google":{"B451-1":"APPROVED_WITH_CONSTRAINTS"},"openai":{"B451-1":"APPROVED_WITH_CONSTRAINTS"}},"head":"f71c3b371795282a34ffbd2739f0e43a1bde16ac","initial_assessment_calls":3,"issue":430,"ledger_sha256":"14a7052f107e849e6d151de1d9bd272dbbb206f151d7342d2ef2f6d21ef5db99","native_image_status_qualified":false,"next_action":"RUN_VERIFICATION","official_validator_status":"APPROVED","packet_sha256":"89bfbc203a06771e4ba9f0b57bfb11c53a90726d310d905da020493ee32b9d3a","pr":"verJSON/verjson-cli#451","prior_rounds_reserved":1,"prior_run_freeze_sha256":"0e927dab4bc781ad6866d81e1f5de7f124380a4fb5a65c7d3652915d81d9dbcf","publication_companion_is_not_balloted_ledger":true,"publication_input_freeze_sha256":"0a2a1aa8aa3b3d061b8f02f5ead8ec7a31d54615b2fab4391c03f7d0db1bad82","raw_formal_ballot_sha256":{"anthropic":"949473864c53df57ce807e9245139113558fd06067fadbd6d40670405fb74a16","google":"5c59465b12ad902f7c3691a492e97a7f684c5440c39413a7abf7aea0f3dc3b2a","openai":"269c4fb9cf47d7ee22c4746d82a8342aa2529dc103be5ca1dd7131f91430ea9a"},"release_deploy_credential_issuance_clearance":false,"repository":"verJSON/verjson-cli","review_kind":"Full feature and corrected raw-wire status/version guard; no prior votes carried.","run_id":"arb-verjson-cli-451-f71c3b37-20261202","run_id_role":"Publication locator only; official v3 ledger has no run_id.","run_state_verified":true,"same_round_format_retries":1,"state_sha256":"eff3700b2ee23dd708a6ff036304954aae4236e7edf81f7e58f2471ef7afd976","status":"APPROVED_WITH_CONSTRAINTS","target_stage_presence":"ABSENT in every original condition; none invented.","this_run_rounds_reserved":1,"total_reserved_rounds":2,"total_round_cap":3,"tree":"6f811c413276db66f2f05f80fd4fd6903d63f17b","unused_authorized_rounds":1,"validation_sha256":"5d9fb142f41d4c570210e66df292e62d60cb073518fe58e947ac23be38853483","votes":{"anthropic":"ACCEPT","google":"ACCEPT","openai":"ACCEPT"}}
```

## Standards grounding
- status: verified
- reason: work_start_baseline
- config_origin: installed
- config_provenance: installer-default
- source: verJSON/verjson-docs:governance/architecture-review-context.json@main
- config_sha: bb94a8c83eb48c4e84b46d4910a6394f598f2337
- manifest_sha256: fda164eaf22030a8260986a4c749f74293489a71f74275636745294518971e96 (resolver-manifest-v1)
- binding_sha256: 24496617fb9e35f97d7f26b006b98fc1a8e9e8cde16eeaef99b2528495dc3453 (resolver-binding-v1)
- canonical_complete: true
- baseline_eligible: true
- eligibility_reason: work_start_baseline
- work_started_at: 2026-12-02T15:49:05Z
- baseline_observed_at: 2026-12-02T15:49:02Z
- sources:
  - engineering-standards VerJSON/verjson-agents@dbc28406ce3827afb16264f0a533f44df707ac90:CANON.md [git_commit, available]
  - code-style VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:agents/code-style.md [git_commit, available]
  - ci-tiers VerJSON/.github@76a421a641318d35d383b4d4cdfa8003384fc290:docs/ci-workflow-tiers.md [git_commit, available]
  - node-workflows VerJSON/.github@76a421a641318d35d383b4d4cdfa8003384fc290:docs/node-workflows.md [git_commit, available]
  - protected-reviews VerJSON/.github@76a421a641318d35d383b4d4cdfa8003384fc290:docs/ruleset-conformance.md [git_commit, available]
  - merge-admission-decision VerJSON/.github@76a421a641318d35d383b4d4cdfa8003384fc290:docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt/README.md [git_commit, available]
  - merge-admission-runbook VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:agents/merge-admission.md [git_commit, available]
  - delivery-workflow VerJSON/verjson-agents@dbc28406ce3827afb16264f0a533f44df707ac90:rules/workflow.md [git_commit, available]
  - infrastructure-overview VerJSON/.github@76a421a641318d35d383b4d4cdfa8003384fc290:docs/infrastructure/README.md [git_commit, available]
  - runner-routing VerJSON/.github@76a421a641318d35d383b4d4cdfa8003384fc290:docs/runner-routing.md [git_commit, available]
  - runner-lanes-decision VerJSON/.github@76a421a641318d35d383b4d4cdfa8003384fc290:docs/decisions/0040-runner-lanes-and-admission-axes/README.md [git_commit, available]
  - platform-composition VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:architecture/platform-composition.md [git_commit, available]
  - capability-catalog VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:catalog/packages.md [git_commit, available]
  - security-practices VerJSON/verjson-agents@dbc28406ce3827afb16264f0a533f44df707ac90:rules/security.md [git_commit, available]
  - security-policy VerJSON/.github@76a421a641318d35d383b4d4cdfa8003384fc290:SECURITY.md [git_commit, available]
  - dependency-principles VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:architecture/dependency-principles.md [git_commit, available]
  - ownership-boundaries VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:architecture/ownership-boundaries.md [git_commit, available]
  - decision-placement VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:governance/decision-placement.md [git_commit, available]
  - agent-message-contracts-decision VerJSON/verjson-agents@dbc28406ce3827afb16264f0a533f44df707ac90:docs/decisions/0036-versioned-schema-contracts-for-agent-messages/README.md [git_commit, available]
  - agent-message-contracts-adoption VerJSON/verjson-agents@dbc28406ce3827afb16264f0a533f44df707ac90:contracts/agent-messages/adoption.json [git_commit, available]
  - agile-ai-manifesto VerJSON/agile-ai-manifesto@15d91cb19be0b3889165b7a7ca7bb905afbcd831:public/index.html [git_commit, available]
  - tda-review-guide VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:governance/technical-design-authority.md [git_commit, available]
- gaps: none

