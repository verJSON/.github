# ARB chair record — arb-tq-nonprod-r1: toquorum nonprod target and repository-id federation (toquorum-infra#28)

- **Run ID:** `arb-tq-nonprod-r1`
- **Date:** 2026-12-14 (UTC)
- **Subject head:** toquorum-infra#28 at `1d369584ff01350dbac094ddb0daeff51f8a0d61` (base main `78a698851c2f2235661abb6a32ca1775c412cf00`). Discovery ran at `71f7ed890fadeda90b979088bcde9dc4b7dd8c2b`.
- **Decision:** nonprod.toquorum.com is served from a VM-first GCP `toquorum-nonprod` (option (a), ADR 0003, amending ADR 0001). The interim DigitalOcean droplet (option (b)) is rejected for the reasons ADR 0003 records.
- **Verdict: APPROVED.** toquorum-infra#28 may merge at exact head `1d369584ff01350dbac094ddb0daeff51f8a0d61`. All three verified members unanimously accepted every candidate on the final slate.
- **Ledger slate digest:** `fd317d5615647b8b8ad3e5b02bb803115080cd2155590f88a9372b3b7bfaeb38` (ledger v3, revision 2, round 2 of 2).
- **Validator:** `validate_ledger.py ledger.json --state RUN.sqlite` exits 0 with these results:
  - `APPROVED`, scope `full_slate`, `next_action: NONE`;
  - `run_state_verified: true`, `board_consensus: true`;
  - `delivery_conditions_clear: true`;
  - `errors: []`.

## ADR 0271 receipt citation

The consumer's input is the first `canonical-slate-json` fence below. Its body is one JSON line, and its SHA-256 is the **citation slate digest**.

```canonical-slate-json
{"heads":{"verJSON/toquorum-infra#28":"1d369584ff01350dbac094ddb0daeff51f8a0d61"},"items":["M-1","C-1","C-2","R-1","R-2","R-3","R-4","R-5","R-6","R-7","R-8","R-9","R-10","R-11","R-12","R-13"],"ledger_slate_sha256":"fd317d5615647b8b8ad3e5b02bb803115080cd2155590f88a9372b3b7bfaeb38","run_id":"arb-tq-nonprod-r1","status":"APPROVED"}
```

- **Citation run id:** `arb-tq-nonprod-r1`
- **Citation slate digest (SHA-256 of the fence body):** `33ac82158566bc34b8a861f95bb8775c32fd2aff709277ef438406441db435c8`
- **Ledger slate digest:** `fd317d5615647b8b8ad3e5b02bb803115080cd2155590f88a9372b3b7bfaeb38`

## Charter and process

- **Questions:**
  - Which nonprod target serves nonprod.toquorum.com: (a) GCP `toquorum-nonprod` per toquorum-infra ADR 0001, or (b) an interim DigitalOcean droplet with an ADR 0001 amendment?
  - Under verJSON/.github ADR 0271, may verJSON/toquorum-infra#28 merge at its exact head?
- **Owner task** (relayed by the team lead, 2026-12-13): "incorporate verjson-editor in toquorum and deploy to nonprod.toquorum.com for testing". The team lead's instruction for this item: run an ARB on (a) versus (b), document both and record the decision, prepare the keyless-auth casing fix either way, and provision nothing yet.
- **Decision owner:** Pouya (pyousefi).
  - Standing authority (portal, 2026-12-11): "Take this as standing authority to proceed with your recommendations as long as all options are documented along with the reason for your recommendation. Your recommendation should not necessarily be the most expedient but in line with our company ethos, principles. and software and AI engineering best practices and architecture."
  - Standing authority (portal, 2026-12-14): "standing authority for you to go on every blocker that needs my approval to proceed: go 1006". It covers decisions only, not provisioning or credentials.
- **#28** (closes toquorum-infra#27):
  - ADR 0003 chooses a VM-first `toquorum-nonprod` and amends ADR 0001. It records the owner's click-level steps and the deploy steps.
  - Workload identity federation trusts GitHub's `repository_id` (1261216871) and `repository_owner_id` (279365001) claims, and binds `attribute.repository_id`. The case-sensitive repository name has rejected every dev deploy since the `Verjson` → `verJSON` rename. The workflow paths use the current spelling.
  - `gcp/stack-policy.cjs` names the legacy project as the only exception. Every other project gets its own VPC and subnet, a project-prefixed backup bucket that the rendered startup script also writes to, and a Cloud Build staging bucket with build grants.
  - `gcp/ingress-policy.cjs` keeps them Cloudflare-only, with ingress off by default.
  - `enableGke: false`, and the bootstrap enables the APIs the first apply needs.
  - App-side follow-ups are toquorum#1009.
  - Nothing is provisioned or applied.
- **Discovery** (`71f7ed8`): all three members preferred (a), and all asked for changes.
  - claude-opus-5-5: F1-F12.
  - claude-sonnet-5-5: F1-F8.
  - deepseek-v4-pro: F1-F4.
  - The shared defects: the default VPC with SSH from anywhere, `enableGke` still on, a backup-bucket name collision, missing runtime secrets, Cloud Build first-run grants, zone-wide SSL, legacy step-6 prerequisites, and bootstrap APIs.
- **Chair dispositions** (`1d36958`):
  - every defect is fixed in code with tests, or in ADR 0003's steps;
  - origin trust: Cloudflare Access, per-hostname origin pulls, and Access-token signature verification;
  - the app-side overlay is toquorum#1009;
  - unverifiable cloud state is an integration constraint at the owner's first preview and the first deploy.
- **Review before push:**
  - Two independent claude-opus-5-5 code-reviewer passes ran before the first push. Pass 1 found four defects, all fixed.
  - Three passes ran on the board-fix delta. They found these, each fixed:
    - the staging-bucket ownership check;
    - a hard-coded backup target;
    - origin-pull and Access-token weaknesses;
    - a weak IAP test;
    - a legacy+GKE regression;
    - log streaming;
    - an API-ordering race.
  - Mutation checks confirm the key assertions.
- **Round 1** (revision 1, slate `3fd7e16639e51a64433498897a76d0ca0d23664a4837e50ab7001e5536af0ba3`):
  - claude-opus and deepseek: ACCEPT ×16.
  - claude-sonnet: REVISE on M-1 and R-9. The evidence line was off by one, the title named items the ADR doesn't mention, and the range-file refresh had no disposition.
  - The chair adopted the correction without a head change. The range-file disposition is recorded on toquorum-infra#7 (issuecomment-7698929684).
- **Round 2** (revision 2): unanimous ACCEPT ×16.
- **Chair checks at the head** (`prepare_review.py`, Node 26.13.1): no blocking finding.
  - `npm --prefix gcp run build` passes.
  - `npm --prefix gcp test` passes 20/20.
  - Hosted Infrastructure CI succeeded, with `mergeStateStatus` CLEAN.
- **Not verified:** `pulumi preview` or `pulumi up`, the GCP project, billing and organization-policy state, Cloud Build's runtime account in a new project, the production SSL mode, and the legacy import state (R-11).

- **Decision rule:** `unanimous`, quorum 3, all members required, `discover_verify_escalate`.
- **CI:** this board does not attest CI. The merge gate's exact-head checks apply separately.

## Standards grounding
- status: complete_ungrounded
- reason: explicit_origin
- config_origin: explicit
- config_provenance: null
- source: verJSON/verjson-docs:governance/architecture-review-context.json@main
- config_sha: 99922ec9c26a86324c4907f51af1ea17f306c3e2
- manifest_sha256: f9684401b0185a60acbd2c4f541491a2f29cfa301ca3a6c053cc47f6a68a6afe (resolver-manifest-v1)
- binding_sha256: a6d4b993ebc7437a2c2b3ba40617d2b1774c35686eb322b7aac6b383e70932c5 (resolver-binding-v1)
- canonical_complete: true
- sources:
  - engineering-standards VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:CANON.md [git_commit, available]
  - code-style VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:agents/code-style/README.md [git_commit, available]
  - ci-tiers VerJSON/.github@26d152ad200dd53108bc9dabae22e7c2dae0c5ec:docs/ci-workflow-tiers.md [git_commit, available]
  - node-workflows VerJSON/.github@26d152ad200dd53108bc9dabae22e7c2dae0c5ec:docs/node-workflows.md [git_commit, available]
  - protected-reviews VerJSON/.github@26d152ad200dd53108bc9dabae22e7c2dae0c5ec:docs/ruleset-conformance.md [git_commit, available]
  - merge-admission-decision VerJSON/.github@26d152ad200dd53108bc9dabae22e7c2dae0c5ec:docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt/README.md [git_commit, available]
  - merge-admission-runbook VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:agents/merge-admission/README.md [git_commit, available]
  - delivery-workflow VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/workflow.md [git_commit, available]
  - infrastructure-overview VerJSON/.github@26d152ad200dd53108bc9dabae22e7c2dae0c5ec:docs/infrastructure/README.md [git_commit, available]
  - runner-routing VerJSON/.github@26d152ad200dd53108bc9dabae22e7c2dae0c5ec:docs/runner-routing.md [git_commit, available]
  - runner-lanes-decision VerJSON/.github@26d152ad200dd53108bc9dabae22e7c2dae0c5ec:docs/decisions/0040-runner-lanes-and-admission-axes/README.md [git_commit, available]
  - platform-composition VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:architecture/platform-composition/README.md [git_commit, available]
  - capability-catalog VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:catalog/packages/README.md [git_commit, available]
  - security-practices VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/security.md [git_commit, available]
  - security-policy VerJSON/.github@26d152ad200dd53108bc9dabae22e7c2dae0c5ec:SECURITY.md [git_commit, available]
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
| claude-opus | `claude` | claude-opus-5-5 (probe 2026-12-14T12:06:40.358940+00:00; every call's `modelUsage`) | yes |
| claude-sonnet | `claude` | claude-sonnet-5-5 (probe 2026-12-14T12:06:44.992752+00:00; every call's `modelUsage`) | yes |
| deepseek | `deepseek_member.py` (verjson-agents ADR 0047) | deepseek-v4-pro (probe 2026-12-14T12:06:47.097188+00:00; every call's API response `model` and `system_fingerprint`, kept as JSON output) | yes |

The counted members come from two providers: Anthropic (two Claude models) and DeepSeek.

## Slate (revision 2)

- **M-1:** Decision and merge verdict: nonprod.toquorum.com is served from the VM-first GCP toquorum-nonprod (option (a)), and verJSON/toquorum-infra#28 MAY merge at exact head 1d369584ff01350dbac094ddb0daeff51f8a0d61. Every discovery finding (claude-opus F1-F12; claude-sonnet F1-F8; deepseek-v4-pro F1-F4), recorded at 71f7ed8, and the code-reviewer findings are resolved or dispositioned as C-1, C-2 and R-1..R-13 state (R-9 as corrected in round 1), and the change 71f7ed8..1d36958 introduces no new defect
- **C-1:** Decision (all three members prefer (a)): nonprod.toquorum.com is served from a VM-first GCP toquorum-nonprod (ADR 0003, amending ADR 0001): project-level isolation with its own state and KMS key, the existing keyless WIF + Cloud Build + IAP deploy instead of a standing SSH deploy key (verjson-docs ADR 0035), IaC, and production's Compose-VM shape; (b), an interim DigitalOcean droplet, is faster and slightly cheaper but sits in the account that holds verjson-prod under an account-wide token, needs a long-lived SSH key, has no IaC and would duplicate (a); speed does not separate them because any deploy waits on the editor release key; GKE is deferred (enableGke false) until a workload exists
- **C-2:** Federation fix verified by all three: GitHub's repository_id and repository_owner_id claims are strings compared as quoted strings in valid CEL; principalSet://…/attribute.repository_id/<id> is the right form for the mapped attribute; dropping the assertion.repository name check loses nothing because the exact workflow_ref checks still pin owner/name in the current spelling and the ids add rename and recreation safety; the IAMMember member change replaces create-before-delete and fails closed; the policy refuses non-numeric ids and malformed names so config cannot inject into the condition; both stacks carry verJSON/toquorum, 1261216871 and 279365001
- **R-1:** Default VPC (claude-opus F1, claude-sonnet F1, deepseek-v4-pro F2): VM-first nonprod put the VM on the fresh project's default network with default-allow-ssh from 0.0.0.0/0; every project except the named legacy one now gets its own VPC toquorum-nonprod-dev and subnet with or without GKE (legacy+GKE keeps the previous behaviour), the IAP SSH rule sits on that network unconditionally, and tests pin the wiring and that nothing between network and VM is gated on GKE alone
- **R-2:** VM-first config (claude-sonnet F2, deepseek-v4-pro F1, claude-opus F11): Pulumi.nonprod.yaml now sets enableGke false in this change, and a test pins it, so following ADR 0003 cannot provision GKE and Cloud NAT
- **R-3:** Backup bucket (claude-opus F2; code-reviewer pass): toquorum-dev-backups is a global name owned by the legacy project; isolated projects use <project>-<vm>-backups (length-checked), and the first-boot script is rendered with that bucket so nonprod backups never target the legacy bucket, while the legacy script is returned byte-for-byte
- **R-4:** Runtime secrets (claude-opus F3, claude-sonnet F4): the VM's .env holds CHANGE_ME placeholders and deploy-dev.yml aborts while they remain; ADR 0003 step 5 has the owner set nonprod-only values over IAP until toquorum#1009 renders them from Secret Manager with a scoped secretAccessor, never copying production values
- **R-5:** First Cloud Build in a fresh project (claude-opus F4, claude-sonnet F5; code-reviewer passes): isolated projects get the toquorum-nonprod_cloudbuild staging bucket (30-day lifecycle) with deployer objectAdmin and legacyBucketReader, Cloud Build objectViewer and a project logging.logWriter grant ordered after the APIs; toquorum#1009 makes deploy-dev.yml pass --gcs-source-staging-dir (gcloud's default-bucket ownership check needs project-wide storage.buckets.list) and --suppress-logs with polling (log streaming needs Viewer); which runtime account a new project uses and org policies are an integration check at owner step 4 and the first deploy
- **R-6:** SSL mode (claude-opus F5, deepseek-v4-pro F4): Full (strict) is applied by a Cloudflare Configuration Rule scoped to nonprod.toquorum.com, never the zone-wide setting that also governs toquorum.com
- **R-7:** Legacy step 6 (claude-opus F6, claude-sonnet F7, deepseek-v4-pro F3): it requires the legacy stack already imported with scripts/import-existing.sh, cloudBuildServiceAccount set to the runtime account that script prints (the empty value derives the Compute default and would replace three working grants), a preview showing exactly the provider update and the binding replacement, and an abort on anything else
- **R-8:** Origin trust (claude-opus F10, claude-sonnet F3; code-reviewer passes): Cloudflare ranges and the zone-level origin-pull certificate are shared by every Cloudflare customer, so the hostname is gated by Cloudflare Access, origin pulls are per-hostname with an uploaded client certificate, and the origin verifies the Cf-Access-Jwt-Assertion signature against the team's keys plus issuer, expiry and audience; web ingress is enabled only after toquorum#1009 lands these
- **R-9:** App-side overlay (claude-opus F9, claude-sonnet F4, F8): Origin CA certificate delivery, nginx TLS and real_ip, an app-level health check (curl -f passes a 301), release-tag protection for the deploy-on-release trust and SEED_ON_START handling are tracked in toquorum#1009, a prerequisite of owner steps 7 and 8; the Cloudflare range-file refresh and rollback (claude-sonnet F8) is owed by the change that sets enableWebIngress true (refresh from the Cloudflare IPs API with source and etag, review the CIDR diff, roll back by revert, which fails closed), recorded on toquorum-infra#7
- **R-10:** Bootstrap APIs (claude-sonnet F6): bootstrap-nonprod-backend.sh now also enables cloudresourcemanager and serviceusage, which the first apply's getProject and Service resources need, and a test pins it
- **R-11:** Unverified until credentials exist (claude-opus F12, claude-sonnet not-verified list, deepseek-v4-pro): whether toquorum-nonprod and its billing exist, organization policies (resource locations, default-network creation), Cloud Build's runtime account, the production SSL mode and the legacy import state; integration constraint: ADR 0003 step 4's preview and the first deploy-dev.yml run, with ADR step 4 naming the location constraint
- **R-12:** Agent credentials (deepseek-v4-pro): creating ADR 0035 credential-kit item P3 (GCP WIF for agents) with a nonprod-scoped role would let Lightkeeper run step 4 and later re-applies; recorded in ADR 0003 step 4 as the alternative to the owner's own apply
- **R-13:** Review before push: two independent claude-opus-5-5 code-reviewer passes before the first push found four defects (ingress guard fail-open on a name mismatch, missing wiring tests, rename wording, an ADR file reference) and three passes on the board-fix delta found the staging-bucket ownership check, a hard-coded backup target, origin-pull and Access-token weaknesses, a weak IAP test, a legacy+GKE regression, log streaming and an API-ordering race; each was fixed, with mutation checks on the key assertions

## Ballots

- **Round 1** (revision 1, slate `3fd7e16639e51a64433498897a76d0ca0d23664a4837e50ab7001e5536af0ba3`):
  - claude-opus and deepseek: ACCEPT ×16.
  - claude-sonnet: ACCEPT ×14, and REVISE on M-1 and R-9.
  - The chair adopted the correction at revision 2 with no head change. The disposition is recorded in RUN.sqlite and in the ledger's `retained_dissent`.
  - Recorded response SHA-256: claude-opus `e59ba7f771084e6a7944b4fe22132e3edb4d62196aa029cba30d5a7ecbb664f2`, claude-sonnet `8741f3fc5ec9fb350ab76fa83a99e340c995cb66ccd05807ff776209b6d30e53`, deepseek `b7902f20b2533358e263ddfc51f69c10d8423b735742cd7e5cc2c05cef84ef8c`.
- **Round 2** (revision 2, slate `fd317d5615647b8b8ad3e5b02bb803115080cd2155590f88a9372b3b7bfaeb38`): claude-opus ACCEPT ×16, claude-sonnet ACCEPT ×16, deepseek ACCEPT ×16.
  - Recorded response SHA-256: claude-opus `3d52cda1b2236f98560fbc3a7643039c333275157aac1e1867a188c84b156e7c`, claude-sonnet `1f341839dc5521991760c4571869e8091988389aee99e290c542237635be0023`, deepseek `ad227e8f210a0ba3be8f0cf3748f201e87b14093148c8167cf37760a3d0bf38e`.

## Process accounting

The decision's log records:
- 9 substantive calls by counted members, 0 of them failed;
- 2,458,048 input and 127,294 output tokens, as reported by the providers;
- 1,430 s of accounted call time;
- 26 actionable findings;
- 2 of 2 reserved rounds used.

The log does not include the five independent code-reviewer passes or the provider probes. Cost was not computed, because no pricing was supplied.

## Communication-contract assessment

This board indicates no schema change. The Claude seats read a read-only snapshot, and DeepSeek received the same material inline. All three discovery reports independently found the same default-VPC and VM-first configuration defects, and they preferred the same option with reasons that can be checked. The one round-1 dissent was a precise, verifiable correction to evidence and scope, and it was adopted as given.

## Files (`/home/aiciv/arb-runs/cto-editor/np/board/`, private)

- Providers: `providers-*.json`
- Run inputs and accounting: `grounding.md`, `context.json`, `accounting.jsonl`, `accounting-summary.json`
- Discovery: discovery envelopes and reports (`disc-*.md`), plus the code-reviewer reports (`cr*-report.md`)
- Ledgers and packets: `draft*.json`, `ledger-r1.json`, `ledger.json`, `packet*.json`, `retained-r1.json`
- Checks and prompts: `checks.json`, `prepare*.json`, prompts, ballots
- Results: `submit-r1.json`, `submit-r2.json`, `validate.json`, `RUN.sqlite`, `citation-digest.txt`
- This record.
