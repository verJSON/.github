# ARB chair record — arb-dg2520-r3: terminal merge restore (ADR 0521) second delta (verJSON/.github#2520)

- **Run ID:** `arb-dg2520-r3`
- **Date:** 2026-12-19 (UTC)
- **Subject head:** verJSON/.github#2520 at `d83c08fe553e6e8f4e211f68abaf263a7bea5c1c` (merge base `60e957815450526f2505a6ce897558af3e9f16e2`). Discovery ran at `b8bd5aa62c70107de6c513296d55e7020067318f`.
- **Decision:** lift the ADR 0249 terminal-merge hold as ADR 0521 decides. The existing merge-authorization App merges only after `scripts/assert-mergeable-head.sh` prints `true` for the exact head and the base ref carries no rule kind that assertion does not evaluate. It merges with no admin flag. Gate R's citation is bound to `main`, to this pull request and head, and to an approving verdict.
- **Verdict: APPROVED.** verJSON/.github#2520 may merge at exact head `d83c08fe553e6e8f4e211f68abaf263a7bea5c1c`, with a merge commit. All three verified members accepted every candidate on the slate.
- **Landing method:** a merge commit (`--merge --match-head-commit`), not a squash. The statuses caller-template epoch boundary `b83a131a644eaf6d352e121645527e5b4b5bc358` must stay an ancestor of `main`. The owner's merge rule governs who may merge, not the merge method; the team lead decided this on 2026-12-19.
- **Ledger slate digest:** `5dacdf2ae4429a6f29f687a07984be6cb45dacef1c091a83484155b2b49200d9` (ledger v3, revision 2, one scoped delta round).
- **Prior approvals:** run `arb-dg2520-r1` approved the decision unanimously at `61d8787913f5502c0f5eb183802cccf4da4cb3f4` (archived as ADR 0522). Run `arb-dg2520-r2` re-bound that approval unanimously to `1255b97476031ba5a836226563c710a6a409f47b` (archived as ADR 0524). `1255b97` could not merge, because its required arm run [50481858465](https://github.com/verJSON/.github/actions/runs/50481858465/job/155765556764) failed under the gate App's hourly rate limit (#2511), and a required arm cannot be re-run. This run binds the decision to the new head. That head differs only by a merge of main, which brought in archive #2530: every changed file is byte-identical to main, apart from the generated ADR index's own ADR 0521 row (candidate D-1). The arm and CI succeeded at the new head.
- **Validator:** `validate_ledger.py ledger.json --state RUN.sqlite` exits 0, with these results:
  - `APPROVED`, scope `full_slate`, `next_action: NONE`;
  - `run_state_verified: true`, `board_consensus: true`;
  - `delivery_conditions_clear: true`;
  - `errors: []`.

## ADR 0271 receipt citation

The consumer's input is the first `canonical-slate-json` fence below. Its body is one JSON line, and its SHA-256 is the **citation slate digest**.

```canonical-slate-json
{"heads":{"verJSON/.github#2520":"d83c08fe553e6e8f4e211f68abaf263a7bea5c1c"},"items":["M-1","C-1","C-2","R-1","R-2","R-3","R-4","R-5","R-6","R-7","R-8","R-9","D-1"],"ledger_slate_sha256":"5dacdf2ae4429a6f29f687a07984be6cb45dacef1c091a83484155b2b49200d9","run_id":"arb-dg2520-r3","status":"APPROVED"}
```

- **Citation run id:** `arb-dg2520-r3`
- **Citation slate digest (SHA-256 of the fence body):** `ed143e0c010286b275f89e9394e950d82b8f91ad0f0e7d308fe607af135975a4`
- **Ledger slate digest:** `5dacdf2ae4429a6f29f687a07984be6cb45dacef1c091a83484155b2b49200d9`

## Charter and process

- **Questions.**
  1. Should the ADR 0249 terminal-merge hold be lifted by restoring the existing merge App's terminal merge behind `scripts/assert-mergeable-head.sh` (ADR 0269 Decision 2), with no admin flag? The alternatives were keeping the hold, native auto-merge, or a new App, which the owner rejected.
  2. Under ADR 0271, may verJSON/.github#2520 merge at its exact head?
- **Owner direction.**
  - 2026-12-18, via the team lead: use the existing merge App and pipeline, not a new App.
  - Owner, 2026-12-19, own words: "Do not stop and send me the command. Run the merge if it has gone through adversarial independent review."
  - Team lead, 2026-12-19: land with a merge commit. The owner's rule governs who may merge, not the method. The statuses caller-template epoch boundary `b83a131a` must stay an ancestor of `main`.
- **Discovery** at `b8bd5aa`. All three members preferred restoring the merge.
  - claude-opus-5-5: MERGE with conditions (F1–F9).
  - claude-sonnet-5-5: CHANGES (F1–F10). F1 was a forgeable Gate R citation on a branch commit (#2283); F3 was rule kinds the bypassing App would merge around.
  - deepseek-v4-pro: MERGE (F1–F7).
- **Chair dispositions.** Gate R's citation now requires all of the following:
  - the archive reachable from the resolved `refs/heads/main` tip, and unchanged at that tip;
  - a slate bound to this PR and exact head;
  - every known verdict field approving;
  - the exact path shape;
  - a per-author lookup cap.
  The other dispositions:
  - `terminal-rule-scope.sh` refuses unmodelled rule kinds, strict status checks, and empty or malformed rules.
  - The merge-admission fingerprint covers each cited record at the branch tip.
  - ADR 0521 supersedes ADR 0249 and records the residual risks and the verjson-ai exposure.
  - The verjson-ai interim control: no ADR 0202 receipt goes on a verjson-ai PR until its callers are re-pinned.
  - The ADR was renumbered from 0514 to 0521 after a collision with open PR #2521.
- **Review before the ballot.** Nine independent claude-opus-5-5 code-review passes ran on the fix delta. Passes 1–8 found defects, and each was fixed. Pass 9 reported NO DEFECTS.
- **Chair checks at the head** (`prepare_review.py`): substantive review allowed, no blocking finding, and the gate suites passed. Hosted CI was green at the head: shell-tests and every shell-test group succeeded.
- **Round 1** (revision 1): all three members ACCEPT on all 12 candidates.

- **Decision rule:** `unanimous`, quorum 3, all members required, `discover_verify_escalate`.
- **CI:** this board does not attest CI. The merge gate's exact-head checks apply separately.

## Standards grounding
- status: complete_ungrounded
- reason: explicit_origin
- config_origin: explicit
- config_provenance: null
- source: verJSON/verjson-docs:governance/architecture-review-context.json@main
- config_sha: 7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead
- manifest_sha256: 3754b204f5ec044f21c97d3eaa6d5cbefb16d3a13be3716ebb097a93faee76e9 (resolver-manifest-v1)
- binding_sha256: 5e0174fd388b50c02a8e7514e4ac4a58b19c4bebbdb50a5860bd6a9701dd2fe9 (resolver-binding-v1)
- canonical_complete: true
- sources:
  - engineering-standards VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:CANON.md [git_commit, available]
  - code-style VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:agents/code-style/README.md [git_commit, available]
  - ci-tiers VerJSON/.github@17c9c2a4fa26486cfa5be5f8a0919ea4e4966622:docs/ci-workflow-tiers.md [git_commit, available]
  - node-workflows VerJSON/.github@17c9c2a4fa26486cfa5be5f8a0919ea4e4966622:docs/node-workflows.md [git_commit, available]
  - protected-reviews VerJSON/.github@17c9c2a4fa26486cfa5be5f8a0919ea4e4966622:docs/ruleset-conformance.md [git_commit, available]
  - merge-admission-decision VerJSON/.github@17c9c2a4fa26486cfa5be5f8a0919ea4e4966622:docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt/README.md [git_commit, available]
  - merge-admission-runbook VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:agents/merge-admission/README.md [git_commit, available]
  - delivery-workflow VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/workflow.md [git_commit, available]
  - infrastructure-overview VerJSON/.github@17c9c2a4fa26486cfa5be5f8a0919ea4e4966622:docs/infrastructure/README.md [git_commit, available]
  - runner-routing VerJSON/.github@17c9c2a4fa26486cfa5be5f8a0919ea4e4966622:docs/runner-routing.md [git_commit, available]
  - runner-lanes-decision VerJSON/.github@17c9c2a4fa26486cfa5be5f8a0919ea4e4966622:docs/decisions/0040-runner-lanes-and-admission-axes/README.md [git_commit, available]
  - platform-composition VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:architecture/platform-composition/README.md [git_commit, available]
  - capability-catalog VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:catalog/packages/README.md [git_commit, available]
  - security-practices VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:rules/security.md [git_commit, available]
  - security-policy VerJSON/.github@17c9c2a4fa26486cfa5be5f8a0919ea4e4966622:SECURITY.md [git_commit, available]
  - dependency-principles VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:architecture/dependency-principles/README.md [git_commit, available]
  - ownership-boundaries VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:architecture/ownership-boundaries/README.md [git_commit, available]
  - decision-placement VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:governance/decision-placement/README.md [git_commit, available]
  - agent-message-contracts-decision VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:docs/decisions/0036-versioned-schema-contracts-for-agent-messages/README.md [git_commit, available]
  - agent-message-contracts-adoption VerJSON/verjson-agents@584f0bf81edcbad89fb230a473561aca120081dc:contracts/agent-messages/adoption.json [git_commit, available]
  - agile-ai-manifesto VerJSON/agile-ai-manifesto@15d91cb19be0b3889165b7a7ca7bb905afbcd831:public/index.html [git_commit, available]
  - tda-review-guide VerJSON/verjson-docs@7ee99d3172f92e0eb1c36f0223e3bf7c3af1eead:governance/technical-design-authority/README.md [git_commit, available]
- gaps: none

Organization standards: complete_ungrounded (explicit_origin; verJSON/verjson-docs:governance/architecture-review-context.json@main). This work was not checked against published organization standards; it makes no standards-compliance or methodological-independence claim.

## Members and identity

| Member | CLI | Served model (response metadata) | Counted |
| --- | --- | --- | --- |
| claude-opus | `claude` | claude-opus-5-5 (probe 2026-12-18T16:11:32.763688+00:00; every call's `modelUsage`) | yes |
| claude-sonnet | `claude` | claude-sonnet-5-5 (probe 2026-12-18T16:11:37.145909+00:00; every call's `modelUsage`) | yes |
| deepseek | `deepseek_member.py` (verjson-agents ADR 0047) | deepseek-v4-pro (probe 2026-12-18T16:11:40.416011+00:00; every call's API response `model`, kept as JSON output) | yes |

The counted members come from two providers: Anthropic (two Claude models) and DeepSeek. Each member was called in turn, never at the same time.

## Slate (revision 2)

- **M-1:** Decision and merge verdict: lift the ADR 0249 hold as ADR 0521 decides (option (a)), and verJSON/.github#2520 MAY merge at exact head d83c08fe553e6e8f4e211f68abaf263a7bea5c1c with a merge commit. Every discovery finding (claude-opus F1-F9; claude-sonnet F1-F10; deepseek-v4-pro F1-F7), recorded at b8bd5aa, and every code-reviewer finding is resolved or dispositioned as C-1, C-2 and R-1..R-9 state, and the change b8bd5aa..d83c08f introduces no new defect
- **C-1:** Decision (all three members prefer (a)): restore the existing merge-authorization App's terminal merge behind assert-mergeable-head.sh (ADR 0269 Decision 2) with no admin flag; (b) keeping the hold leaves every ARB-approved PR waiting on the owner and adds no evidence the assertion lacks; (c) native auto-merge lacks the exact-head receipt revalidation and the Gate W/B/R evaluation; (d) a new App was rejected by the owner and would duplicate credential logic; adoption is by a statuses caller template epoch in the arm bootstrap (one owner ruleset re-pin) rather than per-repo caller PRs
- **C-2:** Token gating (opus F2, sonnet F5, deepseek F1): the receipt step writes the only authorization the merge-token mint depends on, after the receipt, the assertion's last line being true and the rule-kind scope check, in that order; terminal-merge-app-token.test.py rejects early authorization and a dropped scope check
- **R-1:** Forgeable citation (sonnet F1; code-reviewer passes 2-8): Gate R accepted any self-consistent archived record on any branch commit, any approving record for any PR, and status alone as the verdict; now the archive commit must be an ancestor of the resolved refs/heads/main tip, the record must be unchanged at that tip, the slate must name this PR at this exact head, every known verdict field must approve, the path must be docs/decisions/<adr>/arb-record.md, and the lookup cap counts distinct citation authors
- **R-2:** Bypassed rule kinds (sonnet F3; code-reviewer passes 1, 5): the App bypasses rulesets and the assertion models only required_status_checks and workflows; terminal-rule-scope.sh refuses any other rule kind except push-only kinds, refuses strict required status checks, and treats an empty or malformed rules response as unanswered
- **R-3:** Stale sweep verdicts (code-reviewer passes 5-8): the merge-admission fingerprint did not cover the cited record at main; it now records each cited record's blob, served path and type at the resolved branch tip, read only for exact-head COMMENTED reviews by current admin or maintain users and capped
- **R-4:** verjson-ai exposure stated correctly and ordered (opus F1, sonnet F2, deepseek F6): verjson-ai pins d112b30f, holds MERGE_APP_PRIVATE_KEY in merge-app (read live 2026-12-19) and can admin-merge on a bare ADR 0202 marker; ADR 0521 records it as pre-existing and not closed by this change; interim control: no ADR 0202 receipt on any verjson-ai PR until its callers are re-pinned; the re-pin PR is the first delivery after this merge, with its own board
- **R-5:** ADR record (sonnet F10, opus F9): lifting the hold supersedes ADR 0249, so ADR 0521 records the decision and ADR 0249 carries only a supersession pointer; ADR 0521's status cites this run
- **R-6:** Accepted residuals (deepseek F3, opus F5-F6, sonnet F8): the post-read base race, the check-state race between assertion and merge, and liveness on pending runs are documented in ADR 0521 with recovery; the trust root remains the ARB process until receipts and archives are published by a separate identity (verjson-access#90, #1964)
- **R-7:** Tests (opus F7, sonnet F9, sonnet F6): structural ordering, multi-line admission output, unmodelled rule kinds and both template epochs are tested; a live terminal merge is the integration check at the first promotion after the owner's ruleset re-pin
- **R-8:** Archive lane (opus F8, sonnet F4): ADR 0309 archive promotion would be a no-model authorization leading to an App merge; it is out of scope and needs its own ADR and board
- **R-9:** Landing method: the statuses template epoch is bounded by b83a131a, which must remain an ancestor of main, so #2520 lands with a merge commit (team lead, 2026-12-19: the owner's rule governs merge authority, not method); the owner then re-pins ruleset 20722935 and confirms AI_REVIEW_AUTHORITY
- **D-1:** Delta 1255b97..d83c08f is a merge of main only: every file it changes is byte-identical to verJSON/.github main except the generated docs/decisions/README.md, whose only difference from main is this pull request's own ADR 0521 row; run arb-dg2520-r1 approved 61d8787 unanimously (ADR 0522) and run arb-dg2520-r2 re-bound it to 1255b97 unanimously (ADR 0524); 1255b97 could not merge because its required arm run failed under the gate App's hourly rate limit (#2511) and a required arm cannot be re-run, so this scoped delta round binds the same decision to d83c08f, which ADR 0271 requires

## Ballots

- **Delta round** (revision 2, slate `5dacdf2ae4429a6f29f687a07984be6cb45dacef1c091a83484155b2b49200d9`): claude-opus ACCEPT ×13, claude-sonnet ACCEPT ×13, deepseek ACCEPT ×13.
  - Recorded response SHA-256: claude-opus `a768f8dee66ffc6f58bce7b804ceb491833196a61520efee769082faae8502ef`, claude-sonnet `4058289b781acb9dacaebb67dc764d995d88f97b18e0ebe825101713298c0a04`, deepseek `4797738d2492c0e3fcedcb1aed7a9eae8d247d7bf26e2297d7e0db955f20a565`.

## Process accounting

The decision's log records:
- 12 substantive calls by counted members, 0 of them failed;
- 6,078,648 input and 130,489 output tokens, as reported by the providers;
- 1,293 s of accounted call time;
- 26 actionable findings;
- 4 of 4 reserved rounds across the three runs. The budget was extended by one round for each delta, with the reasons recorded in the log.

The log does not include the nine independent code-review passes or the provider probes. Cost was not computed, because no pricing was supplied.

## Communication-contract assessment

This board indicates no schema change. Discovery gave the Claude seats a read-only snapshot and gave DeepSeek the same material inline. All three ballots were inline. All three discovery reports preferred the same option and gave reasons that can be checked. The one CHANGES verdict named concrete, verifiable defects. The chair fixed them in code and had the fixes reviewed before the ballot.

## Files (`/home/aiciv/arb-runs/merge-gate/board/`, private)

- Providers and inputs: `providers-*.json`, `grounding.md`, `context.json`, `facts.md`
- Accounting: `accounting.jsonl`, `accounting-summary.json`
- Discovery and review: `disc-*.md`, `cr1-report.md` to `cr9-report.md`, `delta.diff`
- Ledger and checks: `draft*.json`, `ledger.json`, `packet.json`, `packet-check.json`, `checks.json`, `prepare*.json`
- Ballots: `BALLOT-inline.md`, `ballot-*.response`, `BALLOT-r2-inline.md`, `ballot2-*.response`, `delta-r2.txt`, `BALLOT-r3-inline.md`, `ballot3-*.response`, `delta-r3.txt`
- Results: `submit-r1.json`, `submit-r2.json`, `validate.json`, `validate-r2.json`, `submit-r3.json`, `validate-r3.json`, `RUN.sqlite`, `RUN2.sqlite`, `RUN3.sqlite`, `citation-digest-r3.txt`
- This record.
