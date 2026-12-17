# ARB chair record — arb-clientid-r2: GitHub Apps named by Client ID in the admin credential kit (verjson-cli#467, verjson-docs#95)

- **Run ID:** `arb-clientid-r2`, chained from `arb-clientid-r1`.
- **Date:** 2026-12-13 (UTC)
- **Subject heads:** verjson-cli#467 at `515d72229ecb22a4cae4ffe0ce560150b3cec1f8` (base main `a1de7bdd118be3d2ffd2aabd3af0e2f868db0516`) and verjson-docs#95 at `dfa6dd5aac6cb299c5f422d5cbae4951ab1542c3` (base main `da929e316f259ab1bc684c9bb5d08d639abf59a9`). Discovery ran at cli `ae75c836e9e042d37f88724b928c407877f2c54d` / docs `80f1dc664a3e603358ae7356e308f34cf2bc8b81`.
- **Verdict: APPROVED.** verjson-cli#467 may merge at exact head `515d72229ecb22a4cae4ffe0ce560150b3cec1f8`, and then verjson-docs#95 at exact head `dfa6dd5aac6cb299c5f422d5cbae4951ab1542c3`. All three verified members unanimously accepted every candidate on the slate.
- **Ledger slate digest:** `067b79934085328b8e7a754bcb100732a6b0c5764cc3c2512572adc91b628799` (ledger v3, revision 1, round 1 of 1 in this run).
- **Validator:** `validate_ledger.py ledger.json --state RUN.sqlite` exits 0 with `APPROVED`, `full_slate`, `next_action: NONE`, `run_state_verified: true`, `board_consensus: true`, `delivery_conditions_clear: true` and `errors: []`.

## ADR 0271 receipt citation

The consumer's input is the first `canonical-slate-json` fence below. Its body is one JSON line, and its SHA-256 is the **citation slate digest**.

```canonical-slate-json
{"heads":{"verJSON/verjson-cli#467":"515d72229ecb22a4cae4ffe0ce560150b3cec1f8","verJSON/verjson-docs#95":"dfa6dd5aac6cb299c5f422d5cbae4951ab1542c3"},"items":["M-1","C-1","R-1","R-2","R-3","R-4","R-5","R-6","R-7","R-8","R-9","R-11","R-10"],"ledger_slate_sha256":"067b79934085328b8e7a754bcb100732a6b0c5764cc3c2512572adc91b628799","run_id":"arb-clientid-r2","status":"APPROVED"}
```

- **Citation run id:** `arb-clientid-r2`
- **Citation slate digest (SHA-256 of the fence body):** `387f1cf90fd526a2c9b19af2010779ded4d992d7f979abb61e66e115b6a8086a`
- **Ledger slate digest:** `067b79934085328b8e7a754bcb100732a6b0c5764cc3c2512572adc91b628799`

## Charter and process

- **Question:** under verJSON/.github ADR 0271, may verJSON/verjson-cli#467 merge at its exact head, and then verJSON/verjson-docs#95 at its exact head?
  - **#467** closes verjson-cli#466. GitHub's JWT guide says the App JWT's `iss` is "The client ID or application ID" and "Use of the client ID is recommended". #467 adds `credential-profiles` 1.1.0 and `credential-issuance` 1.1.0 as new versioned files, leaving 1.0.0 unchanged. In 1.1.0 a GitHub App source names exactly one of `clientId` or `appId`. `verjson-exec` accepts profiles 1.0.0 and 1.1.0, signs with the identifier the profile names, and labels it in `--explain`. It writes a 1.1.0 audit record only when a credential uses `clientId`. The PR also adds an ADR 0056 amendment, examples and tests.
  - **#95** updates the owner guide's P2 and profile steps for the Client ID and the `/admin/<tenant>/github/CLIENT_ID` placeholder.
- **Decision owner:** Pouya (pyousefi). The owner's direction was "instead of APP_ID, I believe it should be CLIENT_ID" (portal, 2026-12-13). The standing authority (portal, 2026-12-11) covers the review and the one-round extension.
- **Discovery** (cli `ae75c83` / docs `80f1dc6`):
  - claude-opus-5-5: MERGE, with P1-P4.
  - claude-sonnet-5-5: CHANGES. F1 is a defect: the guide's profile step cited 1.0.0. F2-F7 are proposals.
  - deepseek-v4-pro: MERGE, with F1-F4.
- **Chair dispositions** (cli `045b945` / docs `88c61f7`):
  - the guide cites 1.1.0;
  - the ADR, README and guide say the `clientId` pattern is unverified, and keep a refused Client ID apart from a GitHub host that rejects it at mint time;
  - they also say one audit log mixes versions;
  - `--explain` labels `client` or `app`;
  - the 1.1.0 issuance schema refuses GitHub identifiers on non-GitHub records;
  - tests pin expected verdicts, the `clientId` length bounds, an `appId` profile at 1.1.0, and issuance negative cases;
  - the merge order (#467 first) is stated on #95.
- **Review before push** (verjson-cli CLAUDE.md):
  - The first push of #467 preceded an independent code-reviewer pass; discovery served as that review.
  - An independent claude-opus-5-5 code-reviewer pass on the fix delta found one docs defect. It described a host that rejects the Client ID as if the pattern refused it.
  - That defect was fixed as suggested, and the repeat pass found no defects.
- **arb-clientid-r1, round 1:**
  - All three members asked to REVISE M-1. The fix commit had also committed two session-hook files (`memories/sessions/*.jsonl`), written into the checkout by a code-reviewer run started inside it.
  - claude-opus asked to REVISE R-3: the guide hedged only the `Iv` prefix.
  - claude-opus and claude-sonnet asked to REVISE R-9: one README line was still overlong.
  - Fixes at cli `515d722` / docs `dfa6dd5`: both files removed, the paragraph rewrapped, and the location hedged. A code-reviewer pass on these fixes found no defects.
  - The heads changed, so the run was extended by one round and chained.
- **Chair checks at the heads** (trusted runner, Node 26.13.1), all passed with no blocking result from `prepare_review.py`:
  - the kit suite, 26/26;
  - typecheck, eslint and prettier on the test file, with shellcheck run in the suite;
  - verjson-docs `npm test`;
  - the NEXT base-to-head checks in both repositories.
- **Not verified:** minting against real GitHub with a Client ID, the Client ID's format, and where GitHub's UI shows it. No App exists yet (verjson-docs#94).
- **arb-clientid-r2:** unanimous ACCEPT on all 13 candidates.

- **Decision rule:** `unanimous`, quorum 3, all members required, `discover_verify_escalate`.
- **CI:** this board does not attest CI. The merge gate's exact-head checks apply separately.

## Standards grounding
- status: complete_ungrounded
- reason: explicit_origin
- config_origin: explicit
- config_provenance: null
- source: verJSON/verjson-docs:governance/architecture-review-context.json@main
- config_sha: 50681411270d26ae2605e2c174669ec9ca2f167d
- manifest_sha256: 58a9cc2c794859a4c13fd0e2b25409a320daefca6baeb44e4b04dd88edc0ee17 (resolver-manifest-v1)
- binding_sha256: c2439976732f94f39c7cde8ff6e1025b51b504bba4c376d9a2fce39d62767669 (resolver-binding-v1)
- canonical_complete: true
- sources:
  - engineering-standards VerJSON/verjson-agents@4282f38c82eebda4512a52f84bd2781fe5f96b26:CANON.md [git_commit, available]
  - code-style VerJSON/verjson-docs@50681411270d26ae2605e2c174669ec9ca2f167d:agents/code-style/README.md [git_commit, available]
  - ci-tiers VerJSON/.github@52a537900ab078b45e0eef321ada3705624be4ac:docs/ci-workflow-tiers.md [git_commit, available]
  - node-workflows VerJSON/.github@52a537900ab078b45e0eef321ada3705624be4ac:docs/node-workflows.md [git_commit, available]
  - protected-reviews VerJSON/.github@52a537900ab078b45e0eef321ada3705624be4ac:docs/ruleset-conformance.md [git_commit, available]
  - merge-admission-decision VerJSON/.github@52a537900ab078b45e0eef321ada3705624be4ac:docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt/README.md [git_commit, available]
  - merge-admission-runbook VerJSON/verjson-docs@50681411270d26ae2605e2c174669ec9ca2f167d:agents/merge-admission/README.md [git_commit, available]
  - delivery-workflow VerJSON/verjson-agents@4282f38c82eebda4512a52f84bd2781fe5f96b26:rules/workflow.md [git_commit, available]
  - infrastructure-overview VerJSON/.github@52a537900ab078b45e0eef321ada3705624be4ac:docs/infrastructure/README.md [git_commit, available]
  - runner-routing VerJSON/.github@52a537900ab078b45e0eef321ada3705624be4ac:docs/runner-routing.md [git_commit, available]
  - runner-lanes-decision VerJSON/.github@52a537900ab078b45e0eef321ada3705624be4ac:docs/decisions/0040-runner-lanes-and-admission-axes/README.md [git_commit, available]
  - platform-composition VerJSON/verjson-docs@50681411270d26ae2605e2c174669ec9ca2f167d:architecture/platform-composition/README.md [git_commit, available]
  - capability-catalog VerJSON/verjson-docs@50681411270d26ae2605e2c174669ec9ca2f167d:catalog/packages/README.md [git_commit, available]
  - security-practices VerJSON/verjson-agents@4282f38c82eebda4512a52f84bd2781fe5f96b26:rules/security.md [git_commit, available]
  - security-policy VerJSON/.github@52a537900ab078b45e0eef321ada3705624be4ac:SECURITY.md [git_commit, available]
  - dependency-principles VerJSON/verjson-docs@50681411270d26ae2605e2c174669ec9ca2f167d:architecture/dependency-principles/README.md [git_commit, available]
  - ownership-boundaries VerJSON/verjson-docs@50681411270d26ae2605e2c174669ec9ca2f167d:architecture/ownership-boundaries/README.md [git_commit, available]
  - decision-placement VerJSON/verjson-docs@50681411270d26ae2605e2c174669ec9ca2f167d:governance/decision-placement/README.md [git_commit, available]
  - agent-message-contracts-decision VerJSON/verjson-agents@4282f38c82eebda4512a52f84bd2781fe5f96b26:docs/decisions/0036-versioned-schema-contracts-for-agent-messages/README.md [git_commit, available]
  - agent-message-contracts-adoption VerJSON/verjson-agents@4282f38c82eebda4512a52f84bd2781fe5f96b26:contracts/agent-messages/adoption.json [git_commit, available]
  - agile-ai-manifesto VerJSON/agile-ai-manifesto@15d91cb19be0b3889165b7a7ca7bb905afbcd831:public/index.html [git_commit, available]
  - tda-review-guide VerJSON/verjson-docs@50681411270d26ae2605e2c174669ec9ca2f167d:governance/technical-design-authority/README.md [git_commit, available]
- gaps: none

Organization standards: complete_ungrounded (explicit_origin; verJSON/verjson-docs:governance/architecture-review-context.json@main). This work was not checked against published organization standards; it makes no standards-compliance or methodological-independence claim.

## Members and identity

| Member | CLI | Served model (response metadata) | Counted |
| --- | --- | --- | --- |
| claude-opus | `claude` | claude-opus-5-5 (probe 2026-12-13T17:36:05.318914+00:00; every call's `modelUsage`) | yes |
| claude-sonnet | `claude` | claude-sonnet-5-5 (probe 2026-12-13T17:36:09.985168+00:00; every call's `modelUsage`) | yes |
| deepseek | `deepseek_member.py` (verjson-agents ADR 0047) | deepseek-v4-pro (probe 2026-12-13T17:36:02.374718+00:00; every call's API response `model` and `system_fingerprint`, kept as JSON output) | yes |

Counted members come from two providers: Anthropic (two Claude models) and DeepSeek.

## Slate

- **M-1:** Merge verdict: verJSON/verjson-cli#467 MAY merge at exact head 515d72229ecb22a4cae4ffe0ce560150b3cec1f8, and then verJSON/verjson-docs#95 MAY merge at exact head dfa6dd5aac6cb299c5f422d5cbae4951ab1542c3. Every discovery finding (claude-opus P1-P4; claude-sonnet F1-F7; deepseek-v4-pro F1-F4), recorded at cli ae75c83 / docs 80f1dc6, and the code-reviewer pass's finding are resolved or dispositioned as C-1 and R-1..R-11 state, together with arb-clientid-r1's round-1 dissent,, and the changes ae75c83..515d722 and 80f1dc6..dfa6dd5 introduce no new defect
- **C-1:** Direction and versioning (all three confirmed): GitHub's JWT guide says iss is 'The client ID or application ID' and 'Use of the client ID is recommended'; credential-profiles 1.1.0 and credential-issuance 1.1.0 are new files with versioned $ids, the 1.0.0 files and examples are unchanged (verjson-docs ADR 0032), a GitHub App source names exactly one of clientId or appId in both the shell check and the schema (oneOf), clientId is refused in a 1.0.0 profile, iss is clientId // appId and cannot be injected into (both patterns exclude quote, backslash and line breaks), and existing 1.0.0 profiles still load, mint with appId and write 1.0.0 records
- **R-1:** Guide's profile step (claude-sonnet F1 defect): it linked credential-profiles 1.0.0 while the example it tells principals to copy is 1.1.0 with clientId; it now cites credential-profiles 1.1.0, says 1.0.0 with appId only is still accepted, says when to use appId, and the paragraph is rewrapped
- **R-2:** Merge order (claude-sonnet F2): verjson-cli#467 merges before verjson-docs#95, because the guide cites credential-profiles 1.1.0 and verjson-cli#466; the order is stated on #95 (issuecomment-7677201384) and in M-1
- **R-3:** Client ID format is unverified (claude-opus P1, claude-sonnet F3, deepseek-v4-pro F1, F4): the pattern ^Iv[0-9A-Za-z.]{1,64}$ follows the forms the chair knows of and is not verified against a real App or a GitHub document; the ADR 0056 amendment and the kit README say so, the guide's step 5 says the Client ID is expected on the App's General page and to begin Iv, neither yet observed on a verJSON App (arb-clientid-r1: claude-opus REVISE, adopted), and a refused Client ID falls back to appId until a later schema version loosens the pattern; the first App's Client ID and its location are checked against this (verjson-docs#94), as an integration follow-up, not a merge blocker
- **R-4:** Mint-time rejection is separate from a refused Client ID (claude-sonnet F4; independent code-reviewer pass): the kit does not compare a Client ID with the apiUrl host, so a GitHub host that does not accept a Client ID as iss (for example an older GitHub Enterprise Server) is not detected and minting fails at GitHub; the ADR amendment, kit README and guide now keep that case apart from a Client ID the profile check refuses, and both use appId; minting with a Client ID against real GitHub is unverified until the first App exists
- **R-5:** Mixed-version audit log (claude-sonnet F5, claude-opus P4): because a record is 1.1.0 only when a credential uses clientId, one log can mix 1.0.0 and 1.1.0 records; the ADR amendment and kit README now say a reader picks the schema by each record's schemaVersion, --verify-audit checks only the hash chain, and the chair found no other reader of the log in this repository
- **R-6:** Test coverage (claude-opus P2, claude-sonnet F6, deepseek-v4-pro F3): the parity test now also pins the expected verdict for every GitHub App identifier case (both, neither, malformed, newline, clientId in 1.0.0, appId in 1.1.0, a 1.0.0 document with appIds) and the clientId bounds (Iv alone refused, 64 after Iv accepted, 65 refused); the mint test runs for clientId at 1.1.0, appId at 1.0.0 and appId at 1.1.0 (which writes 1.0.0 records); a new test checks the 1.1.0 issuance schema refuses a 1.0.0 record with clientId, neither or both identifiers, and accepts a record with one App by clientId and one by appId; the kit suite passes 26/26 and the new issuance case fails without R-7's rule
- **R-7:** Issuance records (deepseek-v4-pro F2): the 1.1.0 issuance schema now refuses clientId, appId and installationId on a record whose source is not a GitHub App; serviceAccount or reference on a GitHub record are still allowed, as in 1.0.0, which is outside this change
- **R-8:** --explain label (claude-sonnet F7): --explain prints 'client <Client ID>' or 'app <App ID>', following the same clientId-first choice as iss and the audit projection; the mint test asserts the label per form
- **R-9:** Formatting (claude-opus P3; arb-clientid-r1: claude-opus and claude-sonnet REVISE, adopted): the kit README's audit paragraph is rewrapped with identical wording, and no line in it exceeds the file's wrap
- **R-11:** Stray session files (arb-clientid-r1: claude-opus, claude-sonnet and deepseek-v4-pro REVISE M-1, adopted): the fix commit 045b945 also committed two session-hook files, memories/sessions/current-session.jsonl and memories/sessions/session-20261213-174542.jsonl, written into the checkout by a code-reviewer run started in it; 515d722 removes both, git diff main lists no memories/ path, later reviewer runs start outside the checkouts, and an independent claude-opus-5-5 code-reviewer pass on the cleanup found no defects
- **R-10:** Review before push (claude-sonnet compatibility note, verjson-cli CLAUDE.md): the first push of #467 preceded an independent code-reviewer pass, and discovery served as that review; the fix delta was reviewed by an independent claude-opus-5-5 code-reviewer pass before push, which found one docs defect (R-4), and a repeat pass on the corrected delta found none

## Ballots

- **arb-clientid-r1, round 1** (revision 1, slate `19f7c69330037db87f3ca18127a3e4f76de34cfac5b063825505100a83ff7436`, heads cli `045b945` / docs `88c61f7`):
  - All three members asked to REVISE M-1, because of the stray session files.
  - claude-opus also asked to REVISE R-3 and R-9; claude-sonnet asked to REVISE R-9.
  - Every other vote was ACCEPT, and the chair adopted every correction.
  - Recorded response SHA-256: claude-opus `148547307576ba3e76d2410673495856b90cd8cb0c26d20d55717786d8c65d0e`, claude-sonnet `75d0e1b5f415eeff74694e6b60310d1da106b974e05cc404e47ed9e77e840536`, deepseek `ab96f9e178979d1eff40ae15f4b8511dae45db45527b85a24454528fad9dbf80`.
- **arb-clientid-r2:** claude-opus ACCEPT ×13, claude-sonnet ACCEPT ×13, deepseek ACCEPT ×13.
  - Recorded response SHA-256: claude-opus `8173e05a17187271df5460223d6f1c4d8e9ef67132f3a337fbc53924cded5481`, claude-sonnet `a2e615f302b8a23a735861e92400a7ee3881f3f0c4f243b8288cdcc84f5d84fb`, deepseek `b8442ae1d95cefd04b39d5e93777d2ca673c6c04a222e910525eed3a6d992500`.

## Process accounting

The decision's log covers both runs:
- 9 substantive calls by counted members, 0 of them failed;
- 2,598,154 input and 92,409 output tokens, as reported by the providers;
- 846 s of accounted call time;
- 21 actionable findings;
- one extension of one round, citing the owner's standing authority verbatim.

The three independent code-reviewer passes are not in the log. Cost was not computed, because no pricing was supplied.

## Communication-contract assessment

This board indicates no schema change. Every member's discovery ran on the same inline material. One finding shows that this works: all three ballots independently caught the stray files, because the deltas were inline.

## Files (`/home/aiciv/arb-runs/kit-clientid/r2/`, private)

- Providers: `providers-*.json`
- Run inputs and accounting: `grounding.md`, `accounting.jsonl`, `accounting-summary.json`, `extend.json`
- Discovery and reviewer passes: discovery envelopes, the code-reviewer envelopes (`cr*.envelope.json`)
- Ledger drafts and packet: `draft*.json`, `ledger*.json`, `packet.json`
- Checks and prompts: `checks.json`, `prepare*.json`, prompts, ballots
- Results: `submit*.json`, `validate.json`, `RUN.sqlite`, `citation-digest.txt`
- This record.
