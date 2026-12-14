# ARB chair record — arb-ed554-r2: verjson-editor elkjs EPL-2.0 licence election (verjson-editor#563)

- **Run ID:** `arb-ed554-r2`, chained from `arb-ed554-r1` (one extension round under the owner's standing authority).
- **Date:** 2026-12-14 (UTC)
- **Subject head:** verjson-editor#563 at `572bae94a6dc5515efbb71612a80df4870accc2a` (base main `3c18d62c4637927b4de61c0a3b8b0768f5be32ce`). Discovery ran at `60e7b2597bb084ff82ab23e1755e9bccdd67e2fb`; arb-ed554-r1 round 1 ran at `153f9bd159d427ba0061205df60a6b85d9585347`.
- **Verdict: APPROVED.** verjson-editor#563 may merge at exact head `572bae94a6dc5515efbb71612a80df4870accc2a`. All three verified members unanimously accepted every candidate on the slate.
- **Ledger slate digest:** `66a07cd2fddc9f3dab4286e915ff71da00b449dc82018928c03eebaf7de17ee0` (ledger v3, revision 1, round 1 of 1).
- **Validator:** `validate_ledger.py ledger.json --state RUN.sqlite` exits 0 with `APPROVED`, `full_slate`, `next_action: NONE`, `run_state_verified: true`, `board_consensus: true`, `delivery_conditions_clear: true` and `errors: []`.

## ADR 0271 receipt citation

The consumer's input is the first `canonical-slate-json` fence below. Its body is one JSON line, and its SHA-256 is the **citation slate digest**.

```canonical-slate-json
{"heads":{"verJSON/verjson-editor#563":"572bae94a6dc5515efbb71612a80df4870accc2a"},"items":["M-1","C-1","R-1","R-2","R-3","R-4","R-5","R-6","R-7","R-8","R-9","R-10","R-11"],"ledger_slate_sha256":"66a07cd2fddc9f3dab4286e915ff71da00b449dc82018928c03eebaf7de17ee0","run_id":"arb-ed554-r2","status":"APPROVED"}
```

- **Citation run id:** `arb-ed554-r2`
- **Citation slate digest (SHA-256 of the fence body):** `b82be239c7486cc2d42d91aa9b1b32febc9bbb03e4407389fbebe496c47efa7a`
- **Ledger slate digest:** `66a07cd2fddc9f3dab4286e915ff71da00b449dc82018928c03eebaf7de17ee0`

## Charter and process

- **Question:** under verJSON/.github ADR 0271, may verJSON/verjson-editor#563 merge at its exact head? #563 closes #554.
  - Mermaid 12.4.1, the only runtime dependency of the private adapter `@verjson/editor-diagram-mermaid`, installs `elkjs` 0.12.2, licensed `EPL-2.0 OR GPL-3.0-or-later`.
  - That falls outside the editor foundation's permissive-licence rule (ADR 0010 decision 5).
- **What #563 does:**
  - **Editor ADR 0062** takes `elkjs` under EPL-2.0 as a narrow recorded exception: unmodified, and reached only through Mermaid. It supersedes ADR 0024 decision 4 in part. It records six options:
    - (a) EPL-2.0: chosen;
    - (b) GPL: rejected;
    - (c1) Mermaid 11: rejected;
    - (c2) an overrides stub: rejected;
    - (c3) host drops the chunk: optional;
    - (c4) upstream makes `elkjs` optional again: the recommended follow-up.
  - **`THIRD_PARTY.md`** re-audits Mermaid's 116-package tree (Mermaid included) at 12.4.1 and lists the EPL-2.0 obligations: sections 3 and 4 for distributors, 2(c) and 7 for recipients, and notices kept through minification.
  - **The adapter** also secures `defaultRenderer`.
  - **`test/third-party-audit.test.ts`** ties the audit to the lockfile.
  - **The diagram browser spec** asserts that no ELK chunk loads on the known routes, with a positive control.
- **Decision owner:** Pouya (pyousefi). The team lead directed electing EPL-2.0 for `elkjs` (2026-12-14) under the owner's standing authority, quoted verbatim:
  - portal, 2026-12-14: "standing authority for you to go on every blocker that needs my approval to proceed: go 1006";
  - portal, 2026-12-11: "Take this as standing authority to proceed with your recommendations as long as all options are documented along with the reason for your recommendation. Your recommendation should not necessarily be the most expedient but in line with our company ethos, principles. and software and AI engineering best practices and architecture."
  
  This is an engineering licence election, not legal advice.
- **Discovery** at `60e7b25` (`arb-ed554-r1`): all three seats voted CHANGES.
  - claude-opus-5-5: D1 (EPL sections 4 and 7), D2 (ADR 0024 not superseded) and D3 (the issue's upstream option), plus proposals P1-P4.
  - claude-sonnet-5-5: F1 (ADR status), F2 (package count) and F3 (EPL sections 4 and 5), plus proposals F4-F6.
  - deepseek-v4-pro: 1 (EPL sections 4 and 2(c)) and 2 (the `defaultRenderer` route), plus proposals 3 and 4.
- **Chair dispositions** at `153f9bd`:
  - **EPL obligations:** completed for sections 3 and 4, 2(c) and 7, and for minification.
  - **ADR 0062:**
    - status is Proposed until approved;
    - supersedes ADR 0024 decision 4 in part;
    - records option (c4);
    - leaves the foundation verbatim.
  - **Wording:** the count now reads "116, Mermaid included", and the Mermaid 11 evidence is described as inactivity only.
  - **ELK routes:**
    - A Chromium probe showed bare Mermaid 12.4.1 loads ELK on every route, and the adapter blocks them all.
    - The adapter now secures `defaultRenderer` as defence in depth.
    - The spec covers the flowchart `defaultRenderer`, class and state routes, with a bare-Mermaid positive control and `.m?js` matching.
  - **Audit test:** now also checks direct-dependency versions.
- **Review before push:**
  - Five independent claude-opus-5-5 code-review passes ran: three before the first push, one on the discovery-fix delta and one on the round-1 fix delta.
  - Every finding was fixed.
  - The last pass found no defects.
- **`arb-ed554-r1` round 1** at `153f9bd`:
  - Every member accepted C-1, R-1..R-7 and R-10.
  - All three asked to REVISE M-1 and R-9: the `resolve()` comment misstated Node's module paths for scoped packages.
  - claude-opus asked to REVISE R-8: "five releases" should have been six.
  - deepseek-v4-pro's M-1 vote also questioned "ADR 0202 receipt". That is not a defect: ADR 0202 defines the exact-head receipt that ADR 0271 item 5 keeps.
  - Fixes at `572bae9`:
    - `resolve()` follows Node's module paths, with a regression test;
    - option (c1) no longer counts releases.
  - Every dissent was dispositioned (adopted, revision 2). The head changed, so the run was extended by one round and chained; the extension quotes the standing authority verbatim.
- **Chair checks at the head** (trusted runner, Node 26.13.1), with no blocking result from `prepare_review.py`:
  - build, `npm test` and lint;
  - the changelog contract test, the ADR index test, `render-next.sh` and `git diff --check`;
  - the NEXT base-to-head check;
  - the diagram browser spec (5/5) and the audit test (5/5).
  - Mutations fail the spec (adapter layout set to `elk`) and the audit test (a tree licence changed, or a direct-dependency version changed).
- **Not verified:**
  - any host's distributed bundle;
  - Mermaid upstream's view on making `elkjs` optional;
  - Mermaid releases newer than 12.4.1.
- **`arb-ed554-r2`:** unanimous ACCEPT on all 13 candidates.

- **Decision rule:** `unanimous`, quorum 3, all members required, `discover_verify_escalate`.
- **CI:** this board does not attest CI. The merge gate's exact-head checks apply separately.

## Standards grounding
- status: complete_ungrounded
- reason: explicit_origin
- config_origin: explicit
- config_provenance: null
- source: verJSON/verjson-docs:governance/architecture-review-context.json@main
- config_sha: 99922ec9c26a86324c4907f51af1ea17f306c3e2
- manifest_sha256: bfed81dfc8a0c4f50f25d3c3c5dda87ddeba30cbcdb39855af2a746eb58dbc12 (resolver-manifest-v1)
- binding_sha256: cafb2da0d330fb20b97f1ba120feee22307af3400804531542dd7e39afb856bd (resolver-binding-v1)
- canonical_complete: true
- sources:
  - engineering-standards VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:CANON.md [git_commit, available]
  - code-style VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:agents/code-style/README.md [git_commit, available]
  - ci-tiers VerJSON/.github@c774312957d6f904d3dc10ed288ed2c201de4157:docs/ci-workflow-tiers.md [git_commit, available]
  - node-workflows VerJSON/.github@c774312957d6f904d3dc10ed288ed2c201de4157:docs/node-workflows.md [git_commit, available]
  - protected-reviews VerJSON/.github@c774312957d6f904d3dc10ed288ed2c201de4157:docs/ruleset-conformance.md [git_commit, available]
  - merge-admission-decision VerJSON/.github@c774312957d6f904d3dc10ed288ed2c201de4157:docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt/README.md [git_commit, available]
  - merge-admission-runbook VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:agents/merge-admission/README.md [git_commit, available]
  - delivery-workflow VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/workflow.md [git_commit, available]
  - infrastructure-overview VerJSON/.github@c774312957d6f904d3dc10ed288ed2c201de4157:docs/infrastructure/README.md [git_commit, available]
  - runner-routing VerJSON/.github@c774312957d6f904d3dc10ed288ed2c201de4157:docs/runner-routing.md [git_commit, available]
  - runner-lanes-decision VerJSON/.github@c774312957d6f904d3dc10ed288ed2c201de4157:docs/decisions/0040-runner-lanes-and-admission-axes/README.md [git_commit, available]
  - platform-composition VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:architecture/platform-composition/README.md [git_commit, available]
  - capability-catalog VerJSON/verjson-docs@99922ec9c26a86324c4907f51af1ea17f306c3e2:catalog/packages/README.md [git_commit, available]
  - security-practices VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/security.md [git_commit, available]
  - security-policy VerJSON/.github@c774312957d6f904d3dc10ed288ed2c201de4157:SECURITY.md [git_commit, available]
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
| claude-opus | `claude` | claude-opus-5-5 (probe 2026-12-14T12:24:31.938606+00:00; every call's `modelUsage`) | yes |
| claude-sonnet | `claude` | claude-sonnet-5-5 (probe 2026-12-14T12:24:36.888598+00:00; every call's `modelUsage`) | yes |
| deepseek | `deepseek_member.py` (verjson-agents ADR 0047) | deepseek-v4-pro (probe 2026-12-14T12:24:38.967654+00:00; every call's API response `model` and `system_fingerprint`, kept as JSON output) | yes |

Counted members come from two providers: Anthropic (two Claude models) and DeepSeek.

## Slate

- **M-1:** Merge verdict: verJSON/verjson-editor#563 MAY merge at exact head 572bae94a6dc5515efbb71612a80df4870accc2a. Every discovery finding recorded at 60e7b25 (claude-opus D1-D3 and P1-P4; claude-sonnet F1-F6; deepseek-v4-pro 1-4) and arb-ed554-r1's round-1 dissent are resolved or dispositioned as C-1 and R-1..R-11 state. The change 60e7b25..572bae9 introduces no new defect
- **C-1:** Direction (all three seats agreed): taking elkjs under EPL-2.0 is sound and narrow. It is limited to an unmodified elkjs reached only through Mermaid, the GPL-3.0-or-later option is not relied on, and an ADR is the right vehicle because the foundation is recorded verbatim and ADRs decide how the editor converges on it. ADR 0062 records the options with reasons, as the owner's standing authority requires: (a) EPL-2.0 chosen; (b) GPL rejected; (c1) Mermaid 11 rejected; (c2) overrides stub rejected; (c3) host drops the chunk, optional; (c4) upstream optional elkjs, recommended follow-up. The record is an engineering licence election, not legal advice
- **R-1:** EPL-2.0 obligations were incomplete (claude-opus D1, claude-sonnet F3, deepseek-v4-pro 1, code-review pass 4): they listed only section 3. ADR 0062 Decision 4 and THIRD_PARTY.md now say that sections 3 and 4 bind the distributor and that 2(c) and 7 bind every recipient. Section 4 is the commercial distributor's duty to defend and indemnify the other Contributors, including against its own performance claims and warranties but not against IP infringement claims. 2(c) makes a recipient secure any other IP rights it needs. Section 7 ends the 2(b) patent licence on patent litigation, and ends all rights on uncured non-compliance with a material term. 'Why (a)' now describes the obligations as concrete and known in advance instead of 'bounded', and both texts say a host that sells a product takes its own advice
- **R-2:** ADR 0024 decision 4 was reversed without being marked superseded (claude-opus D2). ADR 0062 now has a 'Supersedes in part' line for ADR 0024 decision 4 (the ^11.17.2 pin), its Context item 3 and its consequence that ELK falls back because Mermaid 11 does not install it. ADR 0024 itself is not edited, per the decisions README's 'supersede (never edit)'. Code-review pass 4 caught an earlier draft that cited decision 3. The foundation (claude-sonnet F6, deepseek-v4-pro 4) is intentionally left as written, because it is 'Recorded verbatim; ADRs decide how', and ADR 0062's Context says so. ADR 0010 is likewise not edited, and ADR 0062 names the amendment
- **R-3:** Option the issue named (claude-opus D3): #554 offered 'have Mermaid exclude the ELK layout'. ADR 0062 now records (c4): ask Mermaid upstream to make elkjs optional again, as Mermaid 11 did with @mermaid-js/layout-elk, or to exclude ELK. This is the recommended follow-up, revisiting the ADR if it lands. It does not settle the position for the version installed now
- **R-4:** ADR status (claude-sonnet F1, deepseek-v4-pro 4): ADR 0062 now reads 'Proposed. It takes effect when ARB run arb-ed554-r1 (or a run chained from it) approves', following ADR 0061 and ADR 0060 on main. The archived chair record is the acceptance event
- **R-5:** Package count (claude-sonnet F2): the tree of 116 includes Mermaid itself. THIRD_PARTY.md now says '116 packages, Mermaid included', counted by following dependency, optional and peer edges, so dompurify's optional @types/trusted-types counts. The audit test asserts the same definition ('every package it installs (N, Mermaid included,')
- **R-6:** ELK routes (deepseek-v4-pro 2, claude-sonnet F4, claude-opus P1):
- A chair probe found that bare Mermaid 12.4.1 requests the ELK chunk for a flowchart defaultRenderer alone (front matter and init), and for class and state diagrams through layout or defaultRenderer. The adapter blocked every one of these routes before this change.
- The adapter now also secures defaultRenderer, as defence in depth.
- The diagram harness adds samples for each route. The spec asserts that each draws with dagre and that no chunk matching /elk-*.m?js/ is requested.
- A new positive-control test renders through bare Mermaid with layout elk and sees the chunk.
- Mutation check: with the adapter's layout set to 'elk', the spec fails.
- The stale 'Mermaid 11' comment in the adapter is fixed
- **R-7:** Notices through minification (claude-opus P3, claude-sonnet F5): the minified ELK chunk from `vite build demo` carries no elkjs notice. ADR 0062 and THIRD_PARTY.md now say that a distributor must keep the notices through bundling and minification, by keeping legal comments or shipping the notices beside the build (3.3). The demo is not distributed, so its build configuration is unchanged
- **R-8:** Mermaid 11 evidence (claude-opus P2, claude-sonnet; arb-ed554-r1 claude-opus REVISE): option (c1) now says the evidence is inactivity only, with no end-of-life notice found. Mermaid 11's last release was 11.17.2 on 2026-08-25, and every release since has been on 12.x (12.0.0 on 2026-09-10 through 12.4.1 on 2026-12-01). The release count that round 1 found wrong is gone. The option is revisited if 11.x releases resume
- **R-9:** Audit guard (claude-opus P4; deepseek-v4-pro 3; arb-ed554-r1 REVISE by all three members):
- The test asserts every direct-dependency row's version against the lockfile resolution from Mermaid, and mutating one row fails it.
- Peer edges count by design, and the text says so.
- In round 1, all three members showed that the resolve() comment misstated Node: Node's module paths skip only directories named node_modules, so from node_modules/@scope/pkg Node also tries node_modules/@scope/node_modules. resolve() now follows Node's module paths exactly, and a regression test pins the order for scoped, nested, workspace and missing cases. deepseek-v4-pro 3 is therefore resolved in the code, not rejected.
- Brittleness is intended: ADR 0062 decision 5 says every Mermaid Renovate update fails until the audit is redone
- **R-10:** Review before push:
- Three independent claude-opus-5-5 code-review passes before the first push. Every finding was fixed.
- A fourth pass on the discovery-fix delta found two documentation defects (the ADR 0024 decision number; the lead-ins citing only section 3) and two smaller points (the IP carve-out in section 4, 'material term' in section 7). All four were fixed as suggested.
- A fifth pass on the round-1 fix delta (resolve() and the release wording) found no defects
- **R-11:** arb-ed554-r1 round-1 dissent, at 153f9bd, and its dispositions:
- All three members asked to REVISE M-1. claude-opus asked to REVISE R-8, and all three asked to REVISE R-9.
- R-8 and R-9 are adopted as corrected at 572bae9.
- deepseek-v4-pro's M-1 vote also questioned 'ADR 0202 receipt'. That point is not a defect: verJSON/.github ADR 0202 defines the exact-head independent-review receipt that ADR 0271 item 5 keeps, and every archived board names it. The acceptance keeps it.
- The head changed, so fresh ballots are taken in this chained run, under the owner's standing authority quoted in the extension record

## Ballots

- **arb-ed554-r1, round 1** (revision 1, slate `b30a726cf0b4bea48f3fd5cfd4f500e5f59481aeb08dce6d1aaf3ac60ff3b15f`, head `153f9bd`): all three ACCEPT C-1, R-1..R-7 and R-10. claude-opus REVISE M-1, R-8 and R-9. claude-sonnet REVISE M-1 and R-9, ACCEPT R-8. deepseek REVISE M-1 and R-9, ACCEPT R-8. Every dissent was adopted (revision 2) and corrected at `572bae9`. deepseek's M-1 point on 'ADR 0202 receipt' is answered in R-11.
- **arb-ed554-r2, round 1** (revision 1, slate `66a07cd2fddc9f3dab4286e915ff71da00b449dc82018928c03eebaf7de17ee0`, head `572bae9`): claude-opus ACCEPT ×13, claude-sonnet ACCEPT ×13, deepseek ACCEPT ×13.
  - Recorded response SHA-256: claude-opus `b11420bfd1712833093b93bb0974abce5eeb4cf54cc0304c8322c5abc72af605`, claude-sonnet `3a741dec7a0dc127d14d676c80253957a045b9dc7c0c06ef865d0170faa29f23`, deepseek `1047a7477349885130e5f336782cd70c7d6020929bfc225c41122324fcf4857c`.

## Process accounting

The decision's log covers the run:
- 9 substantive calls by counted members, 0 of them failed;
- 2,561,469 input and 103,962 output tokens, as reported by the providers;
- 1,212 s of accounted call time;
- 24 actionable findings;
- three rounds reserved across two runs, all used (discovery and round 1 in `arb-ed554-r1`; one extension round in `arb-ed554-r2`, authorized under the owner's standing authority and quoted verbatim in the extension entry).

The independent code-reviewer pass, the provider probes and the hosted CI runs are not in the log. Cost was not computed, because no pricing was supplied.

## Communication-contract assessment

This board indicates no schema change.
- The Claude seats read a read-only snapshot in discovery. DeepSeek got the same material inline.
- All three seats found the same main gap independently: the EPL-2.0 obligations stopped at section 3.
- The round-1 dissent was factual: how Node resolves scoped packages, and a release count. It was settled with code and wording changes, not argument.
- Every member echoed the revision and the digest in every ballot.

## Files (`/home/aiciv/arb-runs/cto-editor/b554/`, private; the chained run in `r2/`)

- Providers: `providers-*.json`
- Run inputs and accounting: `grounding.md`, `accounting.jsonl`, `accounting-summary.json`, `context.json`
- Discovery and reviewer passes: discovery envelopes, the code-reviewer envelopes (`cr*.envelope.json`)
- Ledger drafts and packet: `draft*.json`, `ledger*.json`, `packet.json`
- Checks and prompts: `checks.json`, `prepare*.json`, prompts, ballots
- Results: `submit*.json`, `validate.json`, `RUN.sqlite`, `citation-digest.txt`
- This record.
