# ARB chair record — arb-infra-ingress-r1: toquorum-infra nonprod web ingress on (toquorum-infra#45)

- **Run ID:** `arb-infra-ingress-r1`. Discovery ran at `35248bc86cefb7b915388b94d1a3d8119591ec56`.
- **Date:** 2026-12-16 (UTC)
- **Subject head:** toquorum-infra#45 at `3675d4a719546632251d040fa2caddb8d868e9d1` (base main `0917b5a530925e329a2d5a130977e1f0157180ed`, the merge of #42).
- **Verdict: APPROVED.** toquorum-infra#45 may merge at exact head `3675d4a719546632251d040fa2caddb8d868e9d1`, subject to the delivery conditions below. In round 2, all three verified members accepted every candidate unanimously.
- **Ledger slate digest:** `430fa4c619cee6c1e4f7454296e74c61d68999cb61ebf6417205547e87a8f93c` (ledger v3, revision 2, round 2 of 2).
- **Validator:** `validate_ledger.py ledger.json --state RUN.sqlite` exits 0 with these results:
  - `APPROVED`, scope `full_slate`, `next_action: NONE`;
  - `run_state_verified: true`, `board_consensus: true`;
  - `delivery_conditions_clear: true`;
  - `errors: []`.

## ADR 0271 receipt citation

The consumer's input is the first `canonical-slate-json` fence below. Its body is one JSON line, and its SHA-256 is the **citation slate digest**.

```canonical-slate-json
{"heads":{"verJSON/toquorum-infra#45":"3675d4a719546632251d040fa2caddb8d868e9d1"},"items":["M-1","C-1","R-1","R-2","R-3","R-4"],"ledger_slate_sha256":"430fa4c619cee6c1e4f7454296e74c61d68999cb61ebf6417205547e87a8f93c","run_id":"arb-infra-ingress-r1","status":"APPROVED"}
```

- **Citation run id:** `arb-infra-ingress-r1`
- **Citation slate digest (SHA-256 of the fence body):** `de1b962b41dd865763270233e7bd4fedc9013fea3c894a345799d201cd158a23`
- **Ledger slate digest:** `430fa4c619cee6c1e4f7454296e74c61d68999cb61ebf6417205547e87a8f93c`

## Charter and process

- **Question:** Merge adjudication under verJSON/.github ADR 0271: may verJSON/toquorum-infra#45 merge at exact head 3675d4a719546632251d040fa2caddb8d868e9d1 (base main 0917b5a530925e329a2d5a130977e1f0157180ed)? It closes toquorum-infra#43 (ADR 0003 step 8): Pulumi.nonprod.yaml sets toquorum-gcp:enableWebIngress to "true" in the CLI's quoted spelling, so the program declares the web firewall (tcp 80 and 443 to the toquorum-dev tag from exactly the checked-in Cloudflare IPv4 ranges on the toquorum-nonprod-dev VPC); the config test pins the value, holds the file to the operator script's exact pattern and ties the VM name and tag to the preview gate's declaration; docs/nonprod.md and NEXT.md record that nothing opens on merge, that the firewall is applied only with --apply-only --allow-web-ingress after the origin-pull check printed 400 (ADR 0005), the merge-to-apply window (full-mode runs refused until then; a rotation runs at 0917b5a), and that the range list is not refreshed here. Discovery at 35248bc: claude-opus-5-5 MERGE (ARB-OPUS-1..4), claude-sonnet-5-5 MERGE (F1-F3), deepseek-v4-pro MERGE (no findings); independent claude-opus-5-5 code review pass 1 (3 items) and pass 2 at the head. Every finding is adopted or dispositioned at the head. Acceptance: every candidate accepted by every required member. Non-goals: running pulumi, gcloud or anything against GCP or Cloudflare; the DNS record; the gate and script themselves (arb-infra-actas-r1/r2, ADR 0466).
- **Authority:** ADR 0003 (board arb-tq-nonprod-r1, verJSON/.github ADR 0434) decided Cloudflare-only web ingress for nonprod, set by Lightkeeper in a reviewed PR and applied by the owner; ADR 0005 (ADR 0466) decided the apply path and ordering. Both under the owner's standing authorities, quoted verbatim:
  - portal, 2026-12-11: "Take this as standing authority to proceed with your recommendations as long as all options are documented along with the reason for your recommendation. Your recommendation should not necessarily be the most expedient but in line with our company ethos, principles. and software and AI engineering best practices and architecture."
  - portal, 2026-12-14: "standing authority for you to go on every blocker that needs my approval to proceed: go 1006"

  Both cover decisions only; the apply needs the owner's own gcloud session and stays with the owner.
- **Scope:** one line of stack configuration plus its test and notes. Nothing opens on merge: the firewall exists live only once the operator runs `--apply-only --allow-web-ingress` at this merge SHA after the origin-pull check on the VM printed `400`, and the preview gate refuses the firewall without that flag.
- **Discovery** at `35248bc`: claude-opus-5-5 MERGE (ARB-OPUS-1 to 4), claude-sonnet-5-5 MERGE (F1 to F4), deepseek-v4-pro MERGE (no findings); independent claude-opus-5-5 code review pass 1 (3 items) at `35248bc` and pass 2 (NO DEFECTS) on the delta at `3675d4a`. Adopted at the head: the merge-to-apply window recorded (full-mode runs refused until the firewall is applied; a rotation runs at `0917b5a`); the "refresh the list" sentence replaced (the list unrefreshed here, Lightkeeper compares etag and CIDRs with the public endpoint before the session, a later refresh is its own reviewed change needing gate support for an update); the test holds the file to the script's exact pattern with no carriage return and ties vmName, netTag and the gate's declaration. Dispositioned with no change: sonnet F4 (the "next apply" wording has no operational effect because the same entry says the gate refuses the firewall without the flag) and opus 4 (the test is adequate).
- **Chair checks at the head** (`prepare_review.py`, Node 26.15.0, `substantive_review_allowed: true`, nothing blocking, re-run and bound to each round's slate digest): the gcp build (tsc) and all 63 infra tests. The config test fails on the previous value `"false"`.
- **Hosted CI:** Infrastructure CI succeeded at `35248bc` and `3675d4a`. This board does not attest CI; the merge gate reads it separately.
- **Not verified:** nothing was run against GCP or Cloudflare; pulumi and gcloud were not run. The real preview shape of the web firewall is unobserved; the owner session's first command is the read-only dry run at this commit with the flag (R-4).
- **Decision rule:** `unanimous`, quorum 3, all members required, `discover_verify_escalate`.

## Standards grounding
- status: complete_ungrounded
- reason: explicit_origin
- config_origin: explicit
- config_provenance: null
- source: verJSON/verjson-docs:governance/architecture-review-context.json@main
- config_sha: 99922ec9c26a86324c4907f51af1ea17f306c3e2
- manifest_sha256: 46dc880c489ea2fdc6468aca466076e4be4125f1ad5266a2f507487ebadbdad8 (resolver-manifest-v1)
- binding_sha256: 37b37479483cf1cd0b3a7b8a31c09b40d56160a9e99b67fb7965a2b19758a612 (resolver-binding-v1)
- canonical_complete: true
- sources:
  - engineering-standards VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:CANON.md [git_commit, available]
  - code-style VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:agents/code-style/README.md [git_commit, available]
  - ci-tiers VerJSON/.github@aa874ff1a1a5813d4ac8720b4582216cfffe45b6:docs/ci-workflow-tiers.md [git_commit, available]
  - node-workflows VerJSON/.github@aa874ff1a1a5813d4ac8720b4582216cfffe45b6:docs/node-workflows.md [git_commit, available]
  - protected-reviews VerJSON/.github@aa874ff1a1a5813d4ac8720b4582216cfffe45b6:docs/ruleset-conformance.md [git_commit, available]
  - merge-admission-decision VerJSON/.github@aa874ff1a1a5813d4ac8720b4582216cfffe45b6:docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt/README.md [git_commit, available]
  - merge-admission-runbook VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:agents/merge-admission/README.md [git_commit, available]
  - delivery-workflow VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/workflow.md [git_commit, available]
  - infrastructure-overview VerJSON/.github@aa874ff1a1a5813d4ac8720b4582216cfffe45b6:docs/infrastructure/README.md [git_commit, available]
  - runner-routing VerJSON/.github@aa874ff1a1a5813d4ac8720b4582216cfffe45b6:docs/runner-routing.md [git_commit, available]
  - runner-lanes-decision VerJSON/.github@aa874ff1a1a5813d4ac8720b4582216cfffe45b6:docs/decisions/0040-runner-lanes-and-admission-axes/README.md [git_commit, available]
  - platform-composition VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:architecture/platform-composition/README.md [git_commit, available]
  - capability-catalog VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:catalog/packages/README.md [git_commit, available]
  - security-practices VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/security.md [git_commit, available]
  - security-policy VerJSON/.github@aa874ff1a1a5813d4ac8720b4582216cfffe45b6:SECURITY.md [git_commit, available]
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
| claude-opus | `claude` | claude-opus-5-5 (probe 2026-12-16T18:02:45.002183+00:00; every call's `modelUsage`) | yes |
| claude-sonnet | `claude` | claude-sonnet-5-5 (probe 2026-12-16T18:02:49.753713+00:00; every call's `modelUsage`) | yes |
| deepseek | `deepseek_member.py` (verjson-agents ADR 0047) | deepseek-v4-pro (probe 2026-12-16T18:02:43.533472+00:00; every call's API response `model`, kept as JSON output) | yes |

The counted members come from two providers: Anthropic (two Claude models) and DeepSeek.

## Slate (revision 2)

- **M-1:** Merge verdict: verJSON/toquorum-infra#45 MAY merge at exact head 3675d4a719546632251d040fa2caddb8d868e9d1. It closes toquorum-infra#43 with the change as C-1 states; its test is as R-1 states; the record is as R-2 states; every discovery and review finding recorded at 35248bc is adopted or dispositioned as R-3 states; the change 35248bc..3675d4a (test and docs only) introduces no new defect; and the verification boundary is as R-4 states
- **C-1:** Change: Pulumi.nonprod.yaml sets toquorum-gcp:enableWebIngress: "true" in the CLI's quoted spelling, which cfg.getBoolean reads as true in the toquorum-gcp namespace and which the operator script's --allow-web-ingress check greps exactly (^  toquorum-gcp:enableWebIngress: (true|"true")$); no webIngressRanges is set, so gcp/ingress-policy.cjs falls back to the checked-in Cloudflare IPv4 ranges and refuses anything else; gcp/index.ts then declares the web firewall exactly as the preview gate's WEB_FIREWALL expects (project toquorum-nonprod, name toquorum-dev-web, description, INGRESS, the toquorum-nonprod-dev VPC, those ranges, tag toquorum-dev, tcp 80 and 443); enableGke stays false and the legacy stack reads its own config. The file is hand-edited in the CLI's spelling with the rest unchanged, because no credentialed Pulumi session exists here
- **R-1:** Test: the config test pins enableWebIngress to true (quoted or bare), asserts the file has no carriage return and holds it to the script's exact pattern, asserts no webIngressRanges, and ties the stack file's vmName (toquorum-dev), index.ts's netTag and the gate's WEB_FIREWALL name and targetTags together; it fails on the previous value. 63/63 infra tests pass on Node 26.15.0
- **R-2:** Record: nothing opens on merge; docs/nonprod.md and NEXT.md say the firewall exists live only once the operator applies it with --apply-only --allow-web-ingress after the origin-pull check printed 400 (ADR 0005), that the gate refuses it without the flag, that until it is applied every nonprod preview at this commit or later carries the create so the full (certificate) mode, which cannot take the flag, is refused and a rotation before the session runs at 0917b5a, that the range list was not refreshed here and Lightkeeper compares its etag and CIDRs with the public endpoint before the session, that a later refresh is its own reviewed change needing gate support for an update, and that a failed 400 check ends the session with this change reverted or tracked (ADR 0005 step 6)
- **R-3:** Dispositions: full-mode runs blocked until the apply (opus 1, sonnet F2, review 1): documented with the pre-B commit; the refresh sentence (opus 2, review 2): replaced, the list unrefreshed and a later refresh named as its own change; CRLF looseness (opus 3, sonnet F1, review 3): the test asserts no CR and the exact pattern; the text-pin gap (sonnet F3): vmName, netTag and the gate's declaration tied; the duplicate-key gap (opus 4): recorded as adequate, no change; the 'next apply' wording in NEXT.md (sonnet F4): dispositioned, no change, because the same entry states that the preview gate refuses the firewall without --allow-web-ingress, so the wording has no operational effect (the charter's summary line says sonnet reported F1-F3; the report holds F1-F4, the charter cannot change within a run, and this entry is the correction); sonnet's two confirmations: netTag is "toquorum-dev" (asserted by the test) and enableWebIngress is read in gcp/index.ts only once, in the resolveWebIngress call whose result gates the single web firewall. deepseek: no findings. Code-review pass 2 at the head reviewed the delta
- **R-4:** Verification boundary: the chair ran the infra tests; nothing was run against GCP or Cloudflare, and pulumi and gcloud were not run. The real preview shape of the web firewall is unobserved; the owner session's first command is the read-only dry run at this commit with the flag, which shows the gate's view before anything is applied, and the operator records its gate line on toquorum#1009

## Ballots

- **Round 1** (revision 1, slate `a02c132851c86fa52d9df098a70eb81769f82e3eea047bcad67b2cca3da6d207`): deepseek ACCEPT ×6; claude-opus and claude-sonnet ACCEPT ×4 and REVISE on M-1 and R-3. Outcome: CHANGES_REQUESTED.
  - Recorded response SHA-256: claude-opus `50808de43a1f8962c7eff5f4efeabb1dcf9655d175f7ed0ba00609bc90799e6f`, claude-sonnet `db7d26ce99fdaef3020cac5e782624002701448a06d29583b2061c8f9f797640`, deepseek `9960f4d2d576d4efe907be762595ef3881a3728f717c0786c19113744fa0fdf3`.
  - **The dissent:** R-3 claimed every discovery finding was adopted or dispositioned but omitted claude-sonnet's F4 (NEXT.md:5 says "the next apply creates" the firewall where only a flagged apply does; the same entry says the gate refuses it without the flag, so no operational effect); M-1 inherited the gap through "as R-3 states". The chair had read the report truncated. Both members offered a no-head-change disposition.
  - **Disposition:** adopted at revision 2, decided by the chair: R-3 dispositions F4 as no change with that reason, records that the charter's summary line ("F1-F3") cannot change within a run and is corrected by that entry, and answers sonnet's two confirmations (netTag is `toquorum-dev`, asserted by the test; `enableWebIngress` is read once in `gcp/index.ts`). M-1's text is unchanged. The head is unchanged.
- **Round 2** (revision 2, slate `430fa4c619cee6c1e4f7454296e74c61d68999cb61ebf6417205547e87a8f93c`): claude-opus ACCEPT ×6, claude-sonnet ACCEPT ×6, deepseek ACCEPT ×6. Outcome: APPROVED.
  - Recorded response SHA-256: claude-opus `4b0d95ae220a82fc0bcaebec743b307bed655f049c31837f6efbbef4a3cbb9e0`, claude-sonnet `5f9029bceb95f87f628a76b724ff66d149e0e22030ca859af603924b98db0b42`, deepseek `1c4eba114e9f71631589f640c4f578ccc567606447949de949bf27e92d472d88`.
- **Retained dissent:** the four round-1 REVISEs above, adopted; none outstanding.

## Delivery conditions

The validator lists none. The chair records these delivery steps, which the slate's acceptance criteria name:

1. **Merge** #45 at exact head `3675d4a719546632251d040fa2caddb8d868e9d1` only after its exact-head CI succeeds, `mergeStateStatus` is CLEAN, and the arb-consensus citation and ADR 0202 receipt are posted; merging opens nothing (M-1).
2. **No other apply at this commit before step 7** of the owner session; a certificate rotation before the session runs at `0917b5a530925e329a2d5a130977e1f0157180ed` (R-2).
3. **Before the session**, Lightkeeper compares `gcp/cloudflare-ip-ranges.json`'s etag and 15 CIDRs with `https://api.cloudflare.com/client/v4/ips` and records the result on toquorum#1009 (R-4); the session's step 2 dry run and step 7 apply follow the toquorum#1009 runbook, and the operator records each gate line there.

## Process accounting

The decision's log covers this run:
- 9 substantive calls by counted members (three discovery, three ballots per round), 0 failed;
- 594,012 input and 70,693 output tokens, as reported by the providers;
- 590 s of accounted call time;
- 9 actionable findings;
- 2 rounds reserved, 2 used.

The two code-review passes and the provider probes are not in the log. Cost was not computed, because no pricing was supplied.

## Communication-contract assessment

This board indicates no schema change. The round-1 dissent was a chair error, not a contract one: the chair summarised a discovery report from a truncated read and the slate's completeness claim (R-3) inherited the omission; two members caught it independently and both supplied the same two corrections, one of which needed no head change, so the run converged in its second round. The lesson is procedural: read each report in full before writing the dispositions candidate. The ledger, round engine and validator carried the dissent, its dispositions and the revision intact.

## Files (`/home/aiciv/arb-runs/np41/boardB/`, private)

- Providers: `providers-*.json`
- Run inputs and accounting: `grounding.md`, `context.json`, `accounting.jsonl`, `accounting-summary.json`
- Discovery and review: `PROMPT.md`, `CR-PROMPT.md`, `CR2-PROMPT.md`, `disc-*`, `cr1.*`, `cr2.*`
- Ledgers and packets: `draft0.json`, `draft.json`, `ledger-r1.json`, `retained-dissent.json`, `draft2.json`, `ledger.json`, `packet.json`, `packet-check.json`, `packet-check2.json`
- Checks and prompts: `checks.json`, `prepare-plan.json`, `prepare.json`, `prepare-plan2.json`, `prepare2.json`, `BALLOT.md`, `BALLOT2.md`, ballots in `r1/` and `r2/`
- Results: `submit-r1.json`, `submit-r2.json`, `validate.json`, `RUN.sqlite`, `citation-digest.txt`
- This record.
