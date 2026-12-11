# ARB chair record — arb-agent46-r2: human-sponsored identities and versioned message schemas (verjson-identity-contracts#166 and verjson-docs#84)

- **Run ID:** `arb-agent46-r2`. Chained to `arb-agent46-r1` (slate `b638b4f3767e72933f058ca856fae75fda6a3c6aeccebc5294f9286014e5c478`; CHANGES_REQUESTED at identity-contracts `8b70e1d`, docs `2cfebf9`), whose discovery ran at the original heads identity-contracts `312884b` and docs `a85cddb`.
- **Date:** 2026-12-11 (UTC)
- **Subject heads:** verjson-identity-contracts#166 at `c9a226ec71b52cc599b95361b8467193731b3eb5` (base main `7fdad98e198503e21f151c9c6e41f4c32caa977a`) and verjson-docs#84 at `476e30105ce37bedf8d8d095f7dc64548c0c4a4b` (base main `567395554dd6d1cc9e26cb9bbaf8da69e6ef9b03`).
- **Verdict: APPROVED. verjson-identity-contracts#166 may merge at exact head `c9a226ec71b52cc599b95361b8467193731b3eb5`, and then verjson-docs#84 may merge at exact head `476e30105ce37bedf8d8d095f7dc64548c0c4a4b`.** Both verified members unanimously accepted every candidate on the slate.
- **Ledger slate digest:** `ab27c68b5a38e4a70937a1561942652b0ff8b7cfd8ec1349f07e78a6541ed215` (ledger v3, revision 1, round 1 of 1).
- **Validator:** `validate_ledger.py r2/ledger.json --state r2/RUN.sqlite` exits 0: `APPROVED`, `full_slate`, `next_action: NONE`, `run_state_verified: true`, `board_consensus: true`, `delivery_conditions_clear: true`, `errors: []`.

## ADR 0271 receipt citation

The consumer's input is the first `canonical-slate-json` fence below. Its body is one JSON line, and its SHA-256 is the **citation slate digest**. One archive serves both pull requests: the fence names each PR's exact head and the merge order.

```canonical-slate-json
{"heads":{"verJSON/verjson-docs#84":"476e30105ce37bedf8d8d095f7dc64548c0c4a4b","verJSON/verjson-identity-contracts#166":"c9a226ec71b52cc599b95361b8467193731b3eb5"},"items":["M-1","R-1","R-2","R-3","R-4","R-5","R-6","R-7","R-8","R-9"],"ledger_slate_sha256":"ab27c68b5a38e4a70937a1561942652b0ff8b7cfd8ec1349f07e78a6541ed215","merge_order":["verJSON/verjson-identity-contracts#166","verJSON/verjson-docs#84"],"run_id":"arb-agent46-r2","status":"APPROVED"}
```

- **Citation run id:** `arb-agent46-r2`
- **Citation slate digest (SHA-256 of the fence body):** `cd0af3fa228cf0241d2da2a34afa9828452b7fb1594cf4b4fdee2fee16d45c7d`
- **Ledger slate digest:** `ab27c68b5a38e4a70937a1561942652b0ff8b7cfd8ec1349f07e78a6541ed215`

## Charter

- **Question:** may verJSON/verjson-identity-contracts#166 merge at its exact head and then verJSON/verjson-docs#84 at its exact head, under verJSON/.github ADR 0271? #166 adds the v1 `Sponsorship` contract (`https://verjson.dev/schemas/verjson-identity-contracts/v1/sponsorship.schema.json`) and its ADR 0009. #84 amends verjson-docs ADR 0019 with human-sponsored agent and system-principal identities and Workspace mail-identity modes, and adds ADR 0032 (versioned JSON Schemas for every boundary message).
- **Decision owner:** Pouya (pyousefi). Owner directions of 2026-12-11 (Lightkeeper portal session), recorded in verJSON/verjson-docs#85 and #86: every machine and agent identity is human sponsored; onboard the Lightkeeper agent through verjson-access with an address made "real or alias"; no paid licence; reuse and extend existing libraries; every boundary message has a versioned, hierarchically named JSON Schema. The owner's standing authority (same session): independent adversarial reviews and ARB replace the owner's approvals and ratifications.
- **Decision rule:** `unanimous`, quorum 2, both members required, `discover_verify_escalate`. Budget: one decision log; `arb-agent46-r1` reserved 2 rounds and used 1; the log was extended by 1 round (`r2/extend.json`) for this run because the corrected heads change the charter's source pins. All 3 budgeted rounds are reserved.
- **Source pins:** ic-head `c9a226e`, docs-head `476e301`, supporting ic-r1 `8b70e1d`, docs-r1 `2cfebf9`, ic-discovery `312884b`, docs-discovery `a85cddb`, baselines identity-contracts main `7fdad98` and docs main `5673955`, context `verJSON/.github@9fcebb1`.
- **Preparation:** `prepare_review.py` allowed substantive review for both repositories at both runs' heads, with the trusted checks below and the applicable guidance (README, NEXT/README, decisions indexes, the changed ADRs, CONTRIBUTING.md) recorded by digest.
- **Chair checks (trusted runner, at the heads):** verjson-identity-contracts `npm test` (168 node + 40 vitest), typecheck, lint, ADR index, changelog contract, type-surface compatibility with published 1.1.0, NEXT base-to-head; verjson-docs `npm test` (catalog, ADR index, docs validation), NEXT base-to-head. All passed.
- **Defect-injection proofs (chair):** removing the self-sponsorship comparison fails the self-sponsorship test; comparing only `sub` fails the issuer-scoped-pair test; skipping the schema check in `isSponsorship` fails two tests.
- **CI:** not attested by this board; the merge gate's exact-head checks apply separately.

## Standards grounding
- status: complete_ungrounded
- reason: explicit_origin
- config_origin: explicit
- config_provenance: null
- source: verJSON/verjson-docs:governance/architecture-review-context.json@main
- config_sha: 567395554dd6d1cc9e26cb9bbaf8da69e6ef9b03
- manifest_sha256: 5219a82d109256ddef18790ce561dd08b9c365de217134129272213b469492bc (resolver-manifest-v1)
- binding_sha256: 4ba6492c0a2a6e9dd1d5e7fceb77c8821e19f858d6e99217ac9ec81c59343778 (resolver-binding-v1)
- canonical_complete: true
- sources:
  - engineering-standards VerJSON/verjson-agents@4282f38c82eebda4512a52f84bd2781fe5f96b26:CANON.md [git_commit, available]
  - code-style VerJSON/verjson-docs@567395554dd6d1cc9e26cb9bbaf8da69e6ef9b03:agents/code-style/README.md [git_commit, available]
  - ci-tiers VerJSON/.github@9fcebb18ae8f9d2f28b691e25387e9d9b2ea081d:docs/ci-workflow-tiers.md [git_commit, available]
  - node-workflows VerJSON/.github@9fcebb18ae8f9d2f28b691e25387e9d9b2ea081d:docs/node-workflows.md [git_commit, available]
  - protected-reviews VerJSON/.github@9fcebb18ae8f9d2f28b691e25387e9d9b2ea081d:docs/ruleset-conformance.md [git_commit, available]
  - merge-admission-decision VerJSON/.github@9fcebb18ae8f9d2f28b691e25387e9d9b2ea081d:docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt/README.md [git_commit, available]
  - merge-admission-runbook VerJSON/verjson-docs@567395554dd6d1cc9e26cb9bbaf8da69e6ef9b03:agents/merge-admission/README.md [git_commit, available]
  - delivery-workflow VerJSON/verjson-agents@4282f38c82eebda4512a52f84bd2781fe5f96b26:rules/workflow.md [git_commit, available]
  - infrastructure-overview VerJSON/.github@9fcebb18ae8f9d2f28b691e25387e9d9b2ea081d:docs/infrastructure/README.md [git_commit, available]
  - runner-routing VerJSON/.github@9fcebb18ae8f9d2f28b691e25387e9d9b2ea081d:docs/runner-routing.md [git_commit, available]
  - runner-lanes-decision VerJSON/.github@9fcebb18ae8f9d2f28b691e25387e9d9b2ea081d:docs/decisions/0040-runner-lanes-and-admission-axes/README.md [git_commit, available]
  - platform-composition VerJSON/verjson-docs@567395554dd6d1cc9e26cb9bbaf8da69e6ef9b03:architecture/platform-composition/README.md [git_commit, available]
  - capability-catalog VerJSON/verjson-docs@567395554dd6d1cc9e26cb9bbaf8da69e6ef9b03:catalog/packages/README.md [git_commit, available]
  - security-practices VerJSON/verjson-agents@4282f38c82eebda4512a52f84bd2781fe5f96b26:rules/security.md [git_commit, available]
  - security-policy VerJSON/.github@9fcebb18ae8f9d2f28b691e25387e9d9b2ea081d:SECURITY.md [git_commit, available]
  - dependency-principles VerJSON/verjson-docs@567395554dd6d1cc9e26cb9bbaf8da69e6ef9b03:architecture/dependency-principles/README.md [git_commit, available]
  - ownership-boundaries VerJSON/verjson-docs@567395554dd6d1cc9e26cb9bbaf8da69e6ef9b03:architecture/ownership-boundaries/README.md [git_commit, available]
  - decision-placement VerJSON/verjson-docs@567395554dd6d1cc9e26cb9bbaf8da69e6ef9b03:governance/decision-placement/README.md [git_commit, available]
  - agent-message-contracts-decision VerJSON/verjson-agents@4282f38c82eebda4512a52f84bd2781fe5f96b26:docs/decisions/0036-versioned-schema-contracts-for-agent-messages/README.md [git_commit, available]
  - agent-message-contracts-adoption VerJSON/verjson-agents@4282f38c82eebda4512a52f84bd2781fe5f96b26:contracts/agent-messages/adoption.json [git_commit, available]
  - agile-ai-manifesto VerJSON/agile-ai-manifesto@15d91cb19be0b3889165b7a7ca7bb905afbcd831:public/index.html [git_commit, available]
  - tda-review-guide VerJSON/verjson-docs@567395554dd6d1cc9e26cb9bbaf8da69e6ef9b03:governance/technical-design-authority/README.md [git_commit, available]
- gaps: none

Organization standards: complete_ungrounded (explicit_origin; verJSON/verjson-docs:governance/architecture-review-context.json@main). This work was not checked against published organization standards; it makes no standards-compliance or methodological-independence claim.

## Members and identity

| Member | CLI | Served model (response metadata) | Counted |
| --- | --- | --- | --- |
| claude-opus | `claude` 2.1.286 (Claude Code) | claude-opus-5-5 (probe 2026-12-11T16:14:22.379915+00:00; every call's `modelUsage`) | yes |
| claude-sonnet | `claude` | claude-sonnet-5-5 (probe 2026-12-11T16:14:28.179635+00:00; every call's `modelUsage`) | yes |
| deepseek-advisory | `codewhale` 0.10.5, `--provider deepseek --model deepseek-v4-pro` | **unverified**: CodeWhale records the requested route, not the served model from response metadata | no (advisory) |

Single-provider board: both counted members are Anthropic Claude models. DeepSeek V4 Pro ran discovery and cast advisory ballots in both runs, read-only in a throwaway copy of the snapshot with only its API key in its environment. Its votes are not counted, and no probe evidence was claimed for it.

## Discovery (original heads identity-contracts `312884b`, docs `a85cddb`)

- **claude-opus:** CHANGES, defects D1-D8: D1 `kind` defaulted to human (fails open); D2 a sponsor could approve, confirm or review for their own agent; D3 `group` mode could adopt and later delete a pre-existing group; D4 group settings unspecified; D5 sponsor change and group membership undefined; D6 the `Sponsorship` contract's `iss`/`sub` had no mapping to policy person IDs; D7 ADR 0032's additive-within-major rule contradicted immutable bytes per ID; D8 the legacy-host exception had no limit. Proposals P1-P8 (sharing consequence, address reuse, alias narrowing, missing agent-message convention, server-mode coverage, email rendering overclaim, cross-references, test gaps).
- **claude-sonnet:** CHANGES, defects F1-F13, overlapping Opus on kind default, sponsor-as-proxy, sponsor transfer, group adoption and settings, address reuse, contract mapping and versioning; plus F2 (an "agent signs through its sponsor's keys" alternative contradicted item 3), F6 (connector risk class), F10 (status lines claimed the board outcome), F11 (NEXT issue numbers), F12 (overclaims), F13 (test mutations). Proposals P1-P5.
- **deepseek-advisory:** CHANGES: F1 ADR 0032 versioning vs ADR 0007; F2 server-mode authorization by group claims not bound to kind; F3-F6 group settings, sponsor transfer, uncatalogued repositories, dangling ADR 0026 citation.
- **Chair verification:** every defect was confirmed against the texts, the verjson-access policy schema (`version: z.literal(1)`, no kind) and `@verjson/authz` ADR 0015; the Workspace claims (alias resolution, super-admin reach, groups needing no licence and unable to sign in) were agreed by all three reviewers.

## Fixes

- **R-1:** `kind` required, no default; adoption by policy `version` 2, after which verjson-access refuses non-adopting versions; non-humans hold no signer role or key; server mode refuses non-human and `act`-delegated sessions whatever their groups; non-human accounts never in role groups ("item 10 of this record").
- **R-2:** the sponsor counts as a non-human subject or author in every separation-of-duties check.
- **R-3:** sponsor eligibility rechecked at apply; sponsor change revokes before it grants.
- **R-4:** `group` mode create-only with journaled immutable ID; named settings read back at every plan; one MEMBER, no nesting; retired, not deleted; server-wide risk declared; consequences recorded.
- **R-5:** `Sponsorship` emitted only once both identity-provider accounts exist, `iss`/`sub` from the connector issuer and signed `providerAccounts`.
- **R-6:** ADR 0032: published files immutable; every later version its own full-SemVer file; consumers-first rollout; domain owners; agent-message convention; third-party formats at the adapter; exception tied to an open adoption issue with review by 2027-03-31 (identity-contracts#167, recorded in its ADR 0009).
- **R-7:** `Sponsorship` tests for all identifier fields, both subjects' required fields, non-objects, schema-invalid input, issuer-scoped identity and nested read-only types.
- **R-8:** NEXT fragments name #85 and #86; ADR 0026 citation replaced by #63; rendering gap named; status lines claim the owner's direction; references qualified; verjson-access#46 annotated.
- **R-9 (disposition):** the alias substitution is recorded and the owner's acknowledgement requested on verjson-docs#84 without blocking merge; `isSponsorship`'s double read stays, its contract limited to JSON-decoded values.

## Ballots

- **arb-agent46-r1** (slate `b638b4f3…c478`): claude-sonnet ACCEPT ×10. claude-opus ACCEPT on R-2, R-3, R-5, R-7, R-8, R-9; REVISE on M-1, R-1, R-4, R-6 (unqualified "item 10" references, policy adoption, one file per published SemVer). deepseek-advisory ACCEPT ×10 (not counted). Recorded response SHA-256: opus `122bfd4f1c15d9f9338f9baea7dd99af38cc51fff8d0972d89f5889faf72aa79`, sonnet `4b5527e8fa586a64b89f2c00e28641cdff9c89088e5c5ed606b7f6582a8890b5`.
- **arb-agent46-r2** (slate `ab27c68b…d215`): claude-opus ACCEPT ×10, claude-sonnet ACCEPT ×10, each M-1 reason opening with the endorsement sentence. deepseek-advisory ACCEPT ×10 (not counted). Recorded response SHA-256: opus `8323d8c2ddf80399b4b40b6b5ee52d529109c7403d8c3cbef705b00af0138c2e`, sonnet `e395fc8845f1fc46aea4bd9500bc147a8fa8048772708768847556db361e3cee`.

## Process accounting (one decision log, two runs)

6 counted-member substantive calls, 0 failed, 0 retries; provider-reported tokens: 7,263,532 input and 85,283 output; 786 s of accounted call time; 25 actionable findings; rounds budget 3 (2 + 1 extension), all reserved. Advisory DeepSeek calls are not in the log. Cost not computed (no pricing supplied).

## Non-blocking observations

- These records decide rules; verjson-access does not enforce them until its implementation (#46) lands, under its own review.
- The owner's acknowledgement of `group` mode as the "alias" is requested on verjson-docs#84.
- ADR 0032's exception leaves two schema ID hosts until each owning repository adopts the layout (review by 2027-03-31).

## Communication-contract assessment

- **What held up.** Three independent discoveries converged on the same root causes (fail-open kind, sponsor as proxy, group adoption, versioning), which made the chair's slate easy to verify; round 1 surfaced two defects the fixes themselves introduced (renumbered cross-references, patch file naming), resolved by text-only corrections bound to new heads.
- **Observation.** No schema change is indicated for this board. A DeepSeek provider adapter that reads the served model from the API response (in progress in verjson-agents) would let a future board count that seat.

## Files (`/home/aiciv/arb-runs/agent46/`, private)

`providers.json`, `resolve.json`, `grounding.md`, `accounting.jsonl`, `accounting-summary.json`, discovery envelopes `review-r1-*`, r1 `slate.json`, `draft.json`, `ledger-r1.json`, `packet.json`, `checks.json`, prompts, ballots, `RUN.sqlite`; `r2/` (the same, plus `extend.json`, `submit.json`, `validate.json`, `citation-digest.txt`, this record).
