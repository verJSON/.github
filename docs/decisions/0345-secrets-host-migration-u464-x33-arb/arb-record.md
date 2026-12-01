# Architecture Review Board record for PRs verJSON/unrwly#464 and verJSON/extreme-operations-dot-ai#33

**Run** `arb-secrets-host-migration-u464-x33-20261201-01`
**Exact heads** unrwly#464 `0bdb00e242e893225ca5842a0c8c372ba52a833c`; extreme-operations-dot-ai#33 `5e2a12094d9f7c71256a8af3e5d11be712f4f767`
**Merge bases** unrwly `main` `4b789fda0fc9fcfb81f1584ae80423b3db1642da`; xops `main` `c838821361c3515d3c6efe157943d05deed722a2`
**Contract** `verJSON/verjson-secrets@c75b9c4fb9d85edcb1d9cdaca252d993cc8ae617` (main, unreleased) and installed `v0.2.0` (`45b012d293a32980153b0245503aec4a6c89a1fb`)
**Disposition** Both migrations approved; no kind (a) defect; each PR may merge at its pinned head under the ordinary platform gates. Rollout order accepted with conditions.
**Ledger slate SHA-256** `4bd5d49aabb968c737816d222f2a01f768754608a89a3a637aaa5d82dfd520be`
**Canonical archive slate SHA-256** `e1415d5109245ec11fd8257c3a43c3e10ce1c8f60988438ff94aeb3ba711db66`
**Verified citation packet SHA-256** `ea3be474c711ea76999b561dfdfcaa7e692898e2a2649a8bc293f5692055b21a`

## Chair decision record

Run `arb-secrets-host-migration-u464-x33-20261201-01`, round 2 of 3. **Status: APPROVED (ledger). Merge decision: both PRs MAY merge at their pinned heads**, subject to the platform gates in M-U and M-X. One board reviewed both PRs because they apply the same migration to the same contract and share one rollout.

**One record, cited by both PRs.** `verJSON/.github` `scripts/ci-gate/arb-consensus-citation.sh` binds the target repository, PR and exact head through the citation review itself (`commit_id == head` on that PR, by an admin or maintain user, before the receipt). It binds the archive only by locator (`verJSON/.github@<40-hex>:docs/decisions/<adr>/arb-record.md`), `run_id` and the SHA-256 of the first `canonical-slate-json` fence. It never compares the fence's contents with the citing repository, PR or head. So this one record can validly serve both PRs. Each PR cites it in its own exact-head review, and the fence's `subjects` lists both PRs with their heads.

**Counted board: a single verified model.** Only `claude` counts (claude-opus-5-5, verified by `discover_providers.py probe` and every response envelope). codex and agy are advisory: callable, but their served model is unverified. cursor-agent (`auth_required`) and opencode (`provider_error`) were unavailable. The chair is the same model family, and the chair's synthesis is not a vote. Under the owner's delegation (verjson-docs#52 comment 7289951251), this validated consensus counts as the owner's ratification of the decisions below. It grants no merge, review, receipt or release action.

ADR-style fence SHA-256 `e1415d5109245ec11fd8257c3a43c3e10ce1c8f60988438ff94aeb3ba711db66`. Validator slate SHA-256 `4bd5d49aabb968c737816d222f2a01f768754608a89a3a637aaa5d82dfd520be` (ledger schema version 3, revision 2; round 1 revision 1 was `3b7e9fab50b453067ecc4a0a7cf7cd2ce7763d3c9dae4825393b75344fb0cff3`). Citation packet SHA-256 `ea3be474…` (`check_review_packet.py`: ok, 44 snippets; round 1 `ad6cfb0d…`, 43). Validator: `validate_ledger.py ledger-final.json --state RUN.sqlite` prints "ARB ledger valid" and exits 0. JSON report: `APPROVED`, `scope: full_slate`, `run_state_verified: true`, `board_consensus: true`, `delivery_conditions_clear: true`.

```canonical-slate-json
{"adjudications":[{"adjudicated_by":"claude","candidate_id":"POSTPUB-U","dissent_sha256":"0958c901c7dbbaddacbcb4c59166f742c561412f0fb73f63c2984994fe6e110d","effect":"adopted at revision 2","member_id":"codex","outcome":"upheld","round":1},{"adjudicated_by":"claude","candidate_id":"POSTPUB-X","dissent_sha256":"0958c901c7dbbaddacbcb4c59166f742c561412f0fb73f63c2984994fe6e110d","effect":"adopted at revision 2","member_id":"codex","outcome":"upheld","round":1},{"adjudicated_by":"claude","candidate_id":"STDERR","dissent_sha256":"0958c901c7dbbaddacbcb4c59166f742c561412f0fb73f63c2984994fe6e110d","effect":"adopted at revision 2","member_id":"codex","outcome":"upheld","round":1}],"advisory_dissent":[{"candidates":["POSTPUB-U","POSTPUB-X","STDERR"],"member_id":"codex","raw_response_sha256":"0958c901c7dbbaddacbcb4c59166f742c561412f0fb73f63c2984994fe6e110d","round":1}],"board_kind":"delivery","citation_packet_sha256":{"r1":"ad6cfb0d9acd4a2584f9b89c174238c6140f85b299d7d0c71d9b30f957da3d8f","r2":"ea3be474c711ea76999b561dfdfcaa7e692898e2a2649a8bc293f5692055b21a"},"decision_rule":"Engine: unanimous over the single verified member claude (claude-opus-5-5), quorum 1. Owner charter applied by the chair: each candidate needs claude ACCEPT and at least 1 of 2 advisory (unverified) ACCEPTs; advisory dissent ruled on by claude in its ballot.","kind_a_blocking":[],"kind_a_disputed":[],"kind_b_follow_ups":["TRUNC","STDERR","DOCS","POSTPUB-X exit-code parity (optional)"],"ledger_status":"APPROVED","max_rounds":3,"member_identity":{"agy":"unverified: no served-model metadata","claude":"verified: discover_providers probe 2026-12-01T02:51Z served_model claude-opus-5-5; review and both ballot envelopes modelUsage claude-opus-5-5","codex":"unverified: requested gpt-6.1-sol, no served-model metadata","cursor-agent":"unavailable: auth_required at probe","opencode":"unavailable: provider_error at probe"},"next_action":"MERGE_UNDER_PLATFORM_GATES_THEN_ROLLOUT","prompt_transport":{"agy":"review: plan mode, no-shell note; ballots: inline packet","claude":"review: snapshot cwd, plan mode; ballots: inline packet, file tools disallowed, empty dir","codex":"review: read-only snapshot; ballots: inline packet, empty dir"},"ratification":"owner delegation verjson-docs#52 comment 7289951251: validated ARB consensus counts as owner ratification","raw_response_sha256":{"r1":{"agy":"4708841f7c94aa5c1fbec833593349a69c3b3d663c670f3b479bce2b3513c228","claude":"d87cb0d3b0147487ad25f738b8cd0fd7fc25e0d376aa6301f1e00187ef41ede2","claude_failed_launch":"e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855","codex":"0958c901c7dbbaddacbcb4c59166f742c561412f0fb73f63c2984994fe6e110d"},"r2":{"agy":"943224d08f7f1d14cf966d8de8917e955d53217e1920677b4afce4fe6f893e64","claude":"c40be2d96a86ba9bd07f83889a281c14464d282209b9158845760bbb3cf6c49c","codex":"3c66d07d146775e5913d37b44e31d5ab6cda53a132565950fedfdbe0bf0bbbcf"}},"retained_dissent":[{"candidate_id":"CONTRACT","decided_by":"chair","decision":"REVISE","disposition":"rejected","member_id":"claude","raw_response_sha256":"d87cb0d3b0147487ad25f738b8cd0fd7fc25e0d376aa6301f1e00187ef41ede2","round":1},{"candidate_id":"POSTPUB-U","decided_by":"chair","decision":"REVISE","disposition":"adopted","member_id":"claude","raw_response_sha256":"d87cb0d3b0147487ad25f738b8cd0fd7fc25e0d376aa6301f1e00187ef41ede2","round":1},{"candidate_id":"POSTPUB-X","decided_by":"chair","decision":"REVISE","disposition":"adopted","member_id":"claude","raw_response_sha256":"d87cb0d3b0147487ad25f738b8cd0fd7fc25e0d376aa6301f1e00187ef41ede2","round":1},{"candidate_id":"STDERR","decided_by":"chair","decision":"REVISE","disposition":"adopted","member_id":"claude","raw_response_sha256":"d87cb0d3b0147487ad25f738b8cd0fd7fc25e0d376aa6301f1e00187ef41ede2","round":1},{"candidate_id":"M-U","decided_by":"chair","decision":"REVISE","disposition":"rejected","member_id":"claude","raw_response_sha256":"d87cb0d3b0147487ad25f738b8cd0fd7fc25e0d376aa6301f1e00187ef41ede2","round":1}],"rollout_decision":"ACCEPTED_WITH_CONDITIONS","round_heads":{"r1":{"unrwly":"0bdb00e242e893225ca5842a0c8c372ba52a833c","xops":"5e2a12094d9f7c71256a8af3e5d11be712f4f767"},"r2":{"unrwly":"0bdb00e242e893225ca5842a0c8c372ba52a833c","xops":"5e2a12094d9f7c71256a8af3e5d11be712f4f767"}},"round_policy":"discover_verify_escalate","round_slate_sha256":{"r1":"3b7e9fab50b453067ecc4a0a7cf7cd2ce7763d3c9dae4825393b75344fb0cff3","r2":"4bd5d49aabb968c737816d222f2a01f768754608a89a3a637aaa5d82dfd520be"},"rounds_used":2,"run_id":"arb-secrets-host-migration-u464-x33-20261201-01","schema_version":3,"source_pins":[{"id":"unrwly-head","ref":"fix/verjson-secrets-host-script-migration","repo":"verJSON/unrwly","role":"primary","sha":"0bdb00e242e893225ca5842a0c8c372ba52a833c"},{"id":"unrwly-base","ref":"main","repo":"verJSON/unrwly","role":"baseline","sha":"4b789fda0fc9fcfb81f1584ae80423b3db1642da"},{"id":"xops-head","ref":"fix/verjson-secrets-host-script-migration","repo":"verJSON/extreme-operations-dot-ai","role":"primary","sha":"5e2a12094d9f7c71256a8af3e5d11be712f4f767"},{"id":"xops-base","ref":"main","repo":"verJSON/extreme-operations-dot-ai","role":"baseline","sha":"c838821361c3515d3c6efe157943d05deed722a2"},{"id":"secrets-main","ref":"main","repo":"verJSON/verjson-secrets","role":"context","sha":"c75b9c4fb9d85edcb1d9cdaca252d993cc8ae617"},{"id":"secrets-v020","ref":"v0.2.0","repo":"verJSON/verjson-secrets","role":"context","sha":"45b012d293a32980153b0245503aec4a6c89a1fb"}],"standards":{"binding_sha256":"f22db4de677210357781973ef5b2f07ee13bc5d0e4d351e33b1d7d1691a78293","config_sha":"bb94a8c83eb48c4e84b46d4910a6394f598f2337","manifest_sha256":"9257a36e0bf0559986ccb663696fedc32f19bbe7ccc4d05ba76142608e6dbd7b","status":"grounded"},"status":"APPROVED","subjects":[{"base_sha":"4b789fda0fc9fcfb81f1584ae80423b3db1642da","head_sha":"0bdb00e242e893225ca5842a0c8c372ba52a833c","merge_base_sha":"4b789fda0fc9fcfb81f1584ae80423b3db1642da","merge_decision":"MAY_MERGE_AT_PINNED_HEAD_SUBJECT_TO_PLATFORM_GATES","part_of":["verJSON/verjson-secrets#39","verJSON/verjson-secrets#42"],"pr":464,"repo":"verJSON/unrwly"},{"base_sha":"c838821361c3515d3c6efe157943d05deed722a2","head_sha":"5e2a12094d9f7c71256a8af3e5d11be712f4f767","merge_base_sha":"c838821361c3515d3c6efe157943d05deed722a2","merge_decision":"MAY_MERGE_AT_PINNED_HEAD_SUBJECT_TO_PLATFORM_GATES","part_of":["verJSON/verjson-secrets#39","verJSON/verjson-secrets#42"],"pr":33,"repo":"verJSON/extreme-operations-dot-ai"}],"tally_final_round":{"CONTRACT":{"advisory":{"agy":"ACCEPT","codex":"ACCEPT"},"advisory_accepts":2,"claude":"ACCEPT","supermajority_met":true},"DOCS":{"advisory":{"agy":"ACCEPT","codex":"ACCEPT"},"advisory_accepts":2,"claude":"ACCEPT","supermajority_met":true},"M-U":{"advisory":{"agy":"ACCEPT","codex":"ACCEPT"},"advisory_accepts":2,"claude":"ACCEPT","supermajority_met":true},"M-X":{"advisory":{"agy":"ACCEPT","codex":"ACCEPT"},"advisory_accepts":2,"claude":"ACCEPT","supermajority_met":true},"POSTPUB-U":{"advisory":{"agy":"ACCEPT","codex":"ACCEPT"},"advisory_accepts":2,"claude":"ACCEPT","supermajority_met":true},"POSTPUB-X":{"advisory":{"agy":"ACCEPT","codex":"ACCEPT"},"advisory_accepts":2,"claude":"ACCEPT","supermajority_met":true},"ROLLOUT":{"advisory":{"agy":"ACCEPT","codex":"ACCEPT"},"advisory_accepts":2,"claude":"ACCEPT","supermajority_met":true},"STDERR":{"advisory":{"agy":"ACCEPT","codex":"ACCEPT"},"advisory_accepts":2,"claude":"ACCEPT","supermajority_met":true},"TRUNC":{"advisory":{"agy":"ACCEPT","codex":"ACCEPT"},"advisory_accepts":2,"claude":"ACCEPT","supermajority_met":true}},"tally_round1":{"CONTRACT":{"agy":"ACCEPT","claude":"REVISE","codex":"ACCEPT"},"DOCS":{"agy":"ACCEPT","claude":"ACCEPT","codex":"ACCEPT"},"M-U":{"agy":"ACCEPT","claude":"REVISE","codex":"ACCEPT"},"M-X":{"agy":"ACCEPT","claude":"ACCEPT","codex":"ACCEPT"},"POSTPUB-U":{"agy":"ACCEPT","claude":"REVISE","codex":"REVISE"},"POSTPUB-X":{"agy":"ACCEPT","claude":"REVISE","codex":"REVISE"},"ROLLOUT":{"agy":"ACCEPT","claude":"ACCEPT","codex":"ACCEPT"},"STDERR":{"agy":"ACCEPT","claude":"REVISE","codex":"REVISE"},"TRUNC":{"agy":"ACCEPT","claude":"ACCEPT","codex":"ACCEPT"}},"validator_slate_sha256":"4bd5d49aabb968c737816d222f2a01f768754608a89a3a637aaa5d82dfd520be"}
```

## Required before merge (kind (a))
None. All three members found no kind (a) defect in round 1, and every member ACCEPTed M-U and M-X in round 2.

**Merge conditions (M-U, M-X).** Merge only at the pinned head, or at a later head after a delta review. The PR must be ready, with every required check, the heavy tier included, green on that exact head. `scripts/assert-mergeable-head.sh` must exit 0, and a Gate R receipt must cite this record. `gh pr merge` must pass `--match-head-commit` through ordinary protection, never `--admin`. For xops#33, the open AI-review hold on `5e2a120` (comment 7299010072) must also be cleared under its own gate. The kind (b) items below must be recorded in a tracked issue in each repository at or before merge.

## Kind (b) follow-ups (non-blocking)
- **TRUNC** (unrwly; this is the independent reviewer's unfixed point, classified **follow-up, not blocking**, by every member). `merge_host_local_env` stages the env file, vault values included, in a `mktemp` file in TMPDIR with no signal trap (`scripts/host-secrets-render.sh:35`). It then rewrites the live file in place with `cat "$tmp" > "$out"` (`:68`), which undoes the CLI's atomic rename. The code already exists on main (`unrwly@4b789fd:scripts/host-secrets-render.sh:67`). `droplet-release.sh` restores the pre-release env on any non-zero wrapper status (`:220-221`), but only when a pre-release env existed (`:215`), and that restore is itself an in-place write (`:192`). A crash or a manual owner run has no restore at all. Fix in the follow-up: merge into a same-directory temp at mode 0600 with the original owner, fsync it and rename it over the env file (or move the host-local overlay into the verjson-secrets render); add a trap that removes temps on signals; add a test that injects an interrupted write. Record in the same issue the post-publish lock-fence race (the merge runs without the render lock) and that host-local lines bypass the CLI's quoting and value refusals.
- **STDERR** (both). `tee -p` shields only the render CLI. When the operator's stderr reader has gone, the wrapper's own next `echo >&2` dies of SIGPIPE (unrwly `:220`, xops `:172`; chair-reproduced on bash 5.2.15). The wrapper then exits 141 before the merge and the check: still non-zero, so callers fail closed. Fix: route the diagnostics and the check call's stderr through `tee -p`, or handle both SIGPIPE and the EPIPE that a failed write returns under errexit. Add a test that closes the reader before the post-publish branch.
- **DOCS**. In xops, the comment at `scripts/host-secrets-render.sh:160-162` is out of order, and `docs/deploy-nonprod.md:93` omits the refusal of values that contain `'` or end in `\`. In unrwly, the section 1a `git archive` command (`docs/shared-host-environments.md:293-294`) omits `host-secrets-render.sh` and the two migration guards that `install-deploy-brokers.sh:50-52` requires. This gap predates the PR, and the installer fails closed.
- **POSTPUB-X parity** (optional). xops exits 1 on post-publish-failure where unrwly exits 3. Add a distinct status if an automated xops caller is ever added.

## Rollout order (ROLLOUT, accepted with conditions)
The order is: merge both PRs, reinstall the host copies, cut the `@verjson/secrets` release, then upgrade the host binaries, nonprod before prod, keeping 0.2.0 as rollback. The order is sound because both migrated scripts run on 0.2.0 and on main, while a pre-PR xops copy passes `--client-secret` (`xops@c838821:scripts/host-secrets-render.sh:100`), which the new release refuses. Conditions:
1. Reinstall from the merged commits only. For unrwly, run `scripts/install-deploy-brokers.sh` with every file it requires at `:50` (the section 1a archive command omits three). For xops, run `install -o root -g root -m 0755`. Confirm the installed bytes equal the merged blobs.
2. Still on 0.2.0, `--dry-run` and `--check-only` must pass for every environment, and GNU `tee` with `-p` must exist on each host.
3. A release manager cuts the release by `workflow_dispatch`.
4. Before upgrading each host, keep 0.2.0 as a local install. Registry retention keeps only the newest stable versions, so the registry copy is not a durable rollback. Rehearse the new binary through `VERJSON_SECRETS_BIN=<new> … --dry-run`, which surfaces values the new release refuses (`'`, trailing `\`) and any identity gaps. Upgrade nonprod first, then prod.
5. Roll back the binary only. Never restore a pre-PR host script while the new binary is installed.

## Adjudications and dissent
- **codex (advisory), round-1 REVISE on POSTPUB-U, POSTPUB-X and STDERR.** claude upheld all three in its round-1 ballot. The titles of POSTPUB-U and POSTPUB-X claimed that merge, check and the exit status always happen, which the SIGPIPE case disproves. STDERR's remedy must also handle EPIPE. Adopted at revision 2; disposition `adopted`, decided by the chair.
- **claude (counted), round-1 REVISE on CONTRACT and M-U.** claude claimed the unrwly wrapper misses a trailing `/.` or `/..`. Chair verification refuted it: `unrwly@0bdb00e:scripts/host-secrets-render.sh:120` is `case "$out/" in`, so the appended `/` turns a trailing `/`, `/.` or `/..` into `//`, `/./` or `/../`, which `:121` refuses. The chair executed the logic on eight cases. Disposition `rejected`, decided by the chair. Revision 2 adds `:120` to the evidence, and claude withdrew both votes in round 2. Root cause: the round-1 packet carried `:121` without the `case` line above it.
- **Retained dissent:** the five round-1 claude entries above, carried with their dispositions (`retained_dissent` in the ledger). No dissent remains in round 2: every member ACCEPTed every candidate. The owner-charter supermajority was met on every candidate (2/2 advisory ACCEPT).

## Candidates and votes (round 2, revision 2)
### CONTRACT · Both host scripts meet the verjson-secrets CLI contract at their pinned heads and stay compatible with the installed 0.2.0
Acceptance: Accepted as conformant at 0bdb00e2 and 5e2a1209: no secret on argv, only known "--flag value" forms per command, and every invocation valid on 0.2.0 and main. Both wrappers refuse with exit 2, before the CLI is called, an out path that is relative, contains //, /./ or /../, or ends in /, /. or /.. (unrwly by appending / at :120 then matching :121; xops by explicit patterns at :68).

| claude (counted) | codex | agy |
|---|---|---|
| ACCEPT | ACCEPT | ACCEPT |

Round 1 (revision 1): claude REVISE, codex ACCEPT, agy ACCEPT.
claude: I withdraw my round-1 REVISE. unrwly-head:scripts/host-secrets-render.sh:120 matches on "$out/", so /etc/x/ becomes //, /etc/x/. becomes /./ and /etc/x/.. becomes /../, and :121 refuses all three. Argv carries no secret (:162, :214, :228; xops-head:109/116/179). Check flags fit secrets-main:src/cli.ts:109. The client secret is env-only (secrets-main:src/cli.ts:114), which 0.2.0 accepts (secrets-v020:src/cli.ts:187).
Key sources: `verJSON/unrwly@0bdb00e:scripts/host-secrets-render.sh:120`, `verJSON/unrwly@0bdb00e:scripts/host-secrets-render.sh:121`, `verJSON/unrwly@0bdb00e:scripts/host-secrets-render.sh:162`.

### POSTPUB-U · unrwly post-publish-failure handling is correct while stderr stays writable: CLI stderr streams live through tee -p, the CLI status comes from PIPESTATUS[0], the match is anchored, merge and check are attempted, and the wrapper exits 3. droplet-release treats any non-zero wrapper status as failure. When a pre-release env existed, it attempts an in-place restore. The closed-stderr case is recorded under STDERR: exit 141 before merge and check, still non-zero. Restore non-atomicity is recorded under TRUNC.
Acceptance: Accepted at 0bdb00e2; the unrwly test file covers merge failure, failing merge tempfile, audit JSON forwarding and the anchor, and passes at the pinned head.

| claude (counted) | codex | agy |
|---|---|---|
| ACCEPT | ACCEPT | ACCEPT |

Round 1 (revision 1): claude REVISE, codex REVISE, agy ACCEPT.
claude: tee -p and PIPESTATUS[0] keep the CLI status (unrwly-head:scripts/host-secrets-render.sh:214-215). The match is anchored on the cli.ts:71 format (:218). Merge failure is recorded, not fatal (:221), check still runs (:228) and the wrapper exits 3 (:231). droplet-release.sh:220-221 fails closed. The closed-stderr case is correctly qualified and moved to STDERR. Chair-run tests cover merge failure and the anchor.
Key sources: `verJSON/unrwly@0bdb00e:scripts/host-secrets-render.sh:214`, `verJSON/unrwly@0bdb00e:scripts/host-secrets-render.sh:215`, `verJSON/unrwly@0bdb00e:scripts/host-secrets-render.sh:218`.

### POSTPUB-X · xops post-publish-failure handling fails closed. While stderr stays writable, it captures render diagnostics, preserves the CLI status, recognizes the anchored diagnostic, attempts a check of the installed file, and exits with CLI status 1. The closed-stderr case is recorded under STDERR. Exit-code parity with unrwly (3) remains an optional follow-up because no automated caller consumes it.
Acceptance: Accepted at 5e2a1209. Optional follow-up (kind (b)): a distinct exit status for post-publish, matching unrwly, if an automated xops caller is added.

| claude (counted) | codex | agy |
|---|---|---|
| ACCEPT | ACCEPT | ACCEPT |

Round 1 (revision 1): claude REVISE, codex REVISE, agy ACCEPT.
claude: The status is preserved (xops-head:scripts/host-secrets-render.sh:166) and the post-publish line is anchored (:169). The installed file is checked best-effort (:173), and the wrapper exits with the non-zero CLI status (:175). docs/deploy-nonprod.md:105 tells the operator the new file is installed. No automated caller reads the exit code, so parity with unrwly's 3 is correctly a kind (b) item.
Key sources: `verJSON/extreme-operations-dot-ai@5e2a120:scripts/host-secrets-render.sh:165`, `verJSON/extreme-operations-dot-ai@5e2a120:scripts/host-secrets-render.sh:166`, `verJSON/extreme-operations-dot-ai@5e2a120:scripts/host-secrets-render.sh:169`.

### TRUNC · Kind (b) follow-up, not blocking: unrwly merge_host_local_env stages the env (secret values) in a /tmp file with no signal trap and rewrites the live env file in place with cat > out, undoing the CLI atomic rename; pre-existing, mitigated by droplet-release restore on ordinary failures
Acceptance: A tracked unrwly issue before or at merge: merge into a same-directory temp at mode 0600 with the original owner, fsync, rename over out (or move the host-local overlay into the verjson-secrets render), a trap that removes temps on signals, and a test that injects a failed or interrupted write and finds the prior file intact. The same issue records the post-publish lock-fence race (merge runs without the render lock) and that host-local lines bypass the CLI quoting and value refusals.

| claude (counted) | codex | agy |
|---|---|---|
| ACCEPT | ACCEPT | ACCEPT |

Round 1 (revision 1): claude ACCEPT, codex ACCEPT, agy ACCEPT.
claude: The in-place `cat > out` (unrwly-head:scripts/host-secrets-render.sh:68) already exists on main (unrwly-base:67), so the PR does not make it worse. droplet-release.sh:192/215 limits the damage on ordinary failures. The /tmp staging with no trap (:35) and the unlocked merge are real hardening gaps. Kind (b) is right as long as the acceptance requires a tracked issue at or before merge, which it does.
Key sources: `verJSON/unrwly@0bdb00e:scripts/host-secrets-render.sh:35`, `verJSON/unrwly@0bdb00e:scripts/host-secrets-render.sh:68`, `verJSON/unrwly@4b789fd:scripts/host-secrets-render.sh:67`.

### STDERR · Kind (b) follow-up, not blocking: tee -p shields only the render CLI; if the operator stderr reader goes away, the wrapper own later stderr writes (and check audit line) die of SIGPIPE, so unrwly post-publish exits 141 before merge and check; still non-zero (fail closed)
Acceptance: Follow-up in each repo: make the wrapper's diagnostics and the check call's stderr tolerate a disconnected reader. Either route them through tee -p or handle both SIGPIPE and failed writes under errexit. Add a test that closes the reader before the post-publish branch and verifies that the required merge and check attempts occur and that the documented non-zero exit status is preserved.

| claude (counted) | codex | agy |
|---|---|---|
| ACCEPT | ACCEPT | ACCEPT |

Round 1 (revision 1): claude REVISE, codex REVISE, agy ACCEPT.
claude: Only the CLI's stderr goes through tee -p (unrwly-head:scripts/host-secrets-render.sh:214). The direct echo at :220, and xops-head:172, die of SIGPIPE when the reader has gone. Exit 141 is still non-zero, so callers fail closed. The merge and check get skipped, which is a recovery gap, not a silent success. Kind (b) with a reader-closed test is proportionate.
Key sources: `verJSON/unrwly@0bdb00e:scripts/host-secrets-render.sh:214`, `verJSON/unrwly@0bdb00e:scripts/host-secrets-render.sh:220`, `verJSON/extreme-operations-dot-ai@5e2a120:scripts/host-secrets-render.sh:172`.

### DOCS · Kind (b) documentation follow-ups, not blocking: xops comment lines spliced out of order; xops docs omit the refusal of values containing a single quote or ending in a backslash; unrwly section 1a git archive omits files install-deploy-brokers.sh requires (pre-existing; installer fails closed)
Acceptance: Fixed in a follow-up (or at a later head of either PR, which then needs a delta review): xops comment reordered, value refusal documented in xops docs, unrwly section 1a archive lists every file install-deploy-brokers.sh:50 requires.

| claude (counted) | codex | agy |
|---|---|---|
| ACCEPT | ACCEPT | ACCEPT |

Round 1 (revision 1): claude ACCEPT, codex ACCEPT, agy ACCEPT.
claude: Comments are out of order at xops-head:scripts/host-secrets-render.sh:160-162. xops-head:docs/deploy-nonprod.md:93 omits the value refusal that unrwly-head:docs/shared-host-environments.md:77 states. The archive at unrwly-head:docs/shared-host-environments.md:294 is missing files that install-deploy-brokers.sh:50 requires. That gap predates the PR and the installer fails closed. All are docs-only, so kind (b).
Key sources: `verJSON/extreme-operations-dot-ai@5e2a120:scripts/host-secrets-render.sh:161`, `verJSON/extreme-operations-dot-ai@5e2a120:docs/deploy-nonprod.md:93`, `verJSON/unrwly@0bdb00e:docs/shared-host-environments.md:77`.

### ROLLOUT · Rollout order: merge both PRs, reinstall the host copies, cut the @verjson/secrets release, upgrade host binaries nonprod first keeping 0.2.0 as rollback; with conditions
Acceptance: Order accepted with conditions: (1) reinstall from the merged commits only, unrwly with every file install-deploy-brokers.sh:50 requires, xops with install -o root -g root -m 0755, and confirm installed bytes equal the merged blobs; (2) on 0.2.0, --dry-run and --check-only pass per environment and GNU tee -p exists; (3) release by workflow_dispatch; (4) before each host upgrade keep 0.2.0 as a local install (registry retention keeps only the newest versions) and rehearse the new binary via VERJSON_SECRETS_BIN with --dry-run to surface refused values and identity gaps; nonprod before prod; (5) rollback is binary-only; never restore pre-PR host scripts while the new binary is installed.

| claude (counted) | codex | agy |
|---|---|---|
| ACCEPT | ACCEPT | ACCEPT |

Round 1 (revision 1): claude ACCEPT, codex ACCEPT, agy ACCEPT.
claude: Scripts must go in before the binary: the pre-PR copy passes --client-secret (xops-base:scripts/host-secrets-render.sh:100). The reinstall path goes through install-deploy-brokers.sh:153. The conditions on a GNU tee -p preflight, a local 0.2.0 kept for rollback (registry retention), a VERJSON_SECRETS_BIN dry-run rehearsal (secrets-main:README.md:100 refusals) and a binary-only rollback cover the cross-version hazards.
Key sources: `verJSON/extreme-operations-dot-ai@c838821:scripts/host-secrets-render.sh:100`, `verJSON/unrwly@0bdb00e:scripts/install-deploy-brokers.sh:153`, `verJSON/extreme-operations-dot-ai@5e2a120:docs/deploy-nonprod.md:84`.

### M-U · verJSON/unrwly#464 may merge at 0bdb00e2 (no kind (a) defect), subject to the ordinary platform gates
Acceptance: Merge only at 0bdb00e2 (or a later head with a delta review): PR ready, every required check including the heavy tier green on that exact head, scripts/assert-mergeable-head.sh exits 0, Gate R receipt with this record cited, gh pr merge --match-head-commit through ordinary protection (never --admin); TRUNC, STDERR and the unrwly DOCS item recorded in a tracked issue.

| claude (counted) | codex | agy |
|---|---|---|
| ACCEPT | ACCEPT | ACCEPT |

Round 1 (revision 1): claude REVISE, codex ACCEPT, agy ACCEPT.
claude: I withdraw my round-1 REVISE because :120/:121 handle trailing /, /. and /.. (verified above). No kind (a) defect remains at 0bdb00e2. The merge stays gated on the exact head, the heavy tier, assert-mergeable-head.sh, a Gate R receipt, --match-head-commit, no --admin, and a tracked issue for TRUNC, STDERR and the unrwly DOCS item. Secrets-class needs no relaxation of the platform guard.
Key sources: `verJSON/unrwly@0bdb00e:scripts/host-secrets-render.sh:218`, `verJSON/unrwly@0bdb00e:scripts/host-secrets-render.sh:121`.

### M-X · verJSON/extreme-operations-dot-ai#33 may merge at 5e2a1209 (no kind (a) defect), subject to the ordinary platform gates
Acceptance: Merge only at 5e2a1209 (or a later head with a delta review): PR ready, the open AI-review hold on this head cleared under its own gate, every required check green on that exact head, scripts/assert-mergeable-head.sh exits 0, Gate R receipt with this record cited, --match-head-commit, never --admin; STDERR, xops DOCS and the optional exit-parity item recorded in a tracked issue.

| claude (counted) | codex | agy |
|---|---|---|
| ACCEPT | ACCEPT | ACCEPT |

Round 1 (revision 1): claude ACCEPT, codex ACCEPT, agy ACCEPT.
claude: No kind (a) defect at 5e2a1209. The client secret is env-only (xops-head:scripts/host-secrets-render.sh:109) and post-publish fails closed (:169-175). The open AI-review hold must be cleared under its own gate before merge, and the acceptance requires that. Remaining conditions: exact-head checks, assert-mergeable-head.sh, Gate R, --match-head-commit, no --admin, and a tracked issue for STDERR, DOCS and exit parity.
Key sources: `verJSON/extreme-operations-dot-ai@5e2a120:scripts/host-secrets-render.sh:109`, `verJSON/extreme-operations-dot-ai@5e2a120:scripts/host-secrets-render.sh:169`.

## Members, identity and transport
| Member | CLI | Counted | Identity evidence | Review | Ballots |
|---|---|---|---|---|---|
| claude | claude -p, plan mode | yes (required, verified) | probe 2026-12-01T02:51Z served claude-opus-5-5; envelopes `modelUsage` claude-opus-5-5 | ok | r1: first launch failed before any model call (CLI argument error, recorded `nonzero_exit`), re-requested, ok `d87cb0d3…`; r2 ok `c40be2d9…` |
| codex | codex exec -s read-only | advisory | requested gpt-6.1-sol; served model unverified | ok | r1 `0958c901…`; r2 `3c66d07d…` |
| agy | agy --mode plan | advisory | no served-model metadata | ok (no-shell note) | r1 `4708841f…`; r2 `943224d0…` |

cursor-agent: unavailable (`auth_required` at probe). opencode: unavailable (`provider_error`). Every member got the same review prompt and the same read-only snapshot of the pinned files. Ballots carried the same inline slate and citation packet. claude's ballots also carried the advisory ballots, so that claude could rule on the dissent.

## Charter
Question: verJSON/unrwly#464 (head 0bdb00e2) and verJSON/extreme-operations-dot-ai#33 (head 5e2a1209) migrate host secrets scripts for the unreleased @verjson/secrets breaking changes (sensitive class: secrets handling). Do they meet the CLI contract and stay 0.2.0-compatible; is post-publish-failure handled; is the unrwly in-place env truncation blocking; is the rollout order sound; may each merge at its pinned head? Business outcome: Host secrets projection keeps working, fail-closed and secret-safe, across the @verjson/secrets breaking release for unrwly and xops. Scope: unrwly and extreme-operations-dot-ai host secrets wrappers; @verjson/secrets consumer rollout. Decision owner: repository owner pyousefi (delegated: validated ARB consensus counts as ratification, verjson-docs#52 comment 7289951251). Rule: the engine is unanimous over the single verified member claude, quorum 1. The chair also applied the owner charter: each candidate needs claude's ACCEPT and at least 1 of 2 advisory ACCEPTs, with claude ruling on advisory dissent in its ballot. Max rounds 3; round policy discover_verify_escalate (every candidate was introduced in round 1). Non-goals: redesign of verjson-secrets, style, unrelated parts of the scripts. Authority: one comment on each PR carrying this record; no reviews, receipts, pushes or merges.

## Evidence
- The PR bodies; fix commits unrwly `0bdb00e` and xops `5e2a120` (stderr streamed live via `tee -p`, exit status preserved, anchored match, sandboxed tests, and for unrwly the post-publish merge-failure path); the brief's summary of the independent unrwly#464 review (its findings were post-publish merge exit 3, sandboxed tests, live stderr via tee, exit status, anchor and docs; the unfixed point is TRUNC). The reviewer's own text is not on a durable surface, so this record relies on that summary. Neither PR has implementer report comments on GitHub.
- Contract: verjson-secrets `README.md:85-100,178-179,221-223,243,249` and `src/cli.ts:71,109,114,281,365,376` at `c75b9c4`. On v0.2.0, `src/cli.ts:187-192` reads the client secret from the environment, and `parseFlags` ignores unknown flags. The 0.2.0 `src/atomic-write.ts:9,134-138` already enforces the parent-directory 022 check, which corrects one round-1 claim that it was new.
- Chair runs on `git archive` snapshots of the pinned heads (read-only): unrwly `scripts/host-secrets-render.test.sh` prints 25 `ok` lines and "all host-secrets-render tests passed", exit 0; xops `scripts/host-secrets-render.test.sh` prints "contract: ok", exit 0 (bash 5.2.15, GNU tee 9.1; stub binaries, not the real CLI). Hosted CI on both heads: 16 checks succeeded, and the heavy and deploy tiers were skipped, so there is no hosted heavy-tier evidence yet.
- Chair probes: the unrwly path-refusal logic on 8 cases; SIGPIPE death of a wrapper's stderr write after its reader exits.

## Observations and limits
- Only one model is verified, so independence across models is not established. Two advisory models independently reached TRUNC and the rollout conditions. No live render against a real vault or a real `post-publish-failure` was run, and the tests use stubs. The validator checks the ledger, not the claims. Elapsed about 25 minutes from probe to submit. Calls: 3 reviews, 6 ballots, 1 failed launch re-requested; 2 rounds, 2 revisions. Token and cost data: agy round-1 review about 141k tokens; the others are unknown.
- Communication contract (ledger v3, ballot JSON, citation packet v1). They preserved evidence, dissent, digests and dispositions. One finding: a line-scoped packet can drop the construct that governs a cited line. claude's round-1 CONTRACT dissent came from seeing `:121` without the `case "$out/"` line at `:120`, and it cost a round. Procedural remedy, no schema change: the chair cites the enclosing construct's opening line with any cited `case` arm or loop body. Process note: `claude --disallowed-tools` is variadic, so the prompt must follow `--`.

## Standards grounding
- status: grounded
- reason: null
- config_origin: installed
- config_provenance: installer-default
- source: verJSON/verjson-docs:governance/architecture-review-context.json@main
- config_sha: bb94a8c83eb48c4e84b46d4910a6394f598f2337
- manifest_sha256: 9257a36e0bf0559986ccb663696fedc32f19bbe7ccc4d05ba76142608e6dbd7b (resolver-manifest-v1)
- binding_sha256: f22db4de677210357781973ef5b2f07ee13bc5d0e4d351e33b1d7d1691a78293 (resolver-binding-v1)
- canonical_complete: true
- sources:
  - engineering-standards VerJSON/verjson-agents@7dc3fe98295b051896eef56ca5182410cd60ce14:CANON.md [git_commit, available]
  - code-style VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:agents/code-style.md [git_commit, available]
  - ci-tiers VerJSON/.github@cd7dae49afe080a886cfe903a1f08099b40202f5:docs/ci-workflow-tiers.md [git_commit, available]
  - node-workflows VerJSON/.github@cd7dae49afe080a886cfe903a1f08099b40202f5:docs/node-workflows.md [git_commit, available]
  - protected-reviews VerJSON/.github@cd7dae49afe080a886cfe903a1f08099b40202f5:docs/ruleset-conformance.md [git_commit, available]
  - merge-admission-decision VerJSON/.github@cd7dae49afe080a886cfe903a1f08099b40202f5:docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt/README.md [git_commit, available]
  - merge-admission-runbook VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:agents/merge-admission.md [git_commit, available]
  - delivery-workflow VerJSON/verjson-agents@7dc3fe98295b051896eef56ca5182410cd60ce14:rules/workflow.md [git_commit, available]
  - infrastructure-overview VerJSON/.github@cd7dae49afe080a886cfe903a1f08099b40202f5:docs/infrastructure/README.md [git_commit, available]
  - runner-routing VerJSON/.github@cd7dae49afe080a886cfe903a1f08099b40202f5:docs/runner-routing.md [git_commit, available]
  - runner-lanes-decision VerJSON/.github@cd7dae49afe080a886cfe903a1f08099b40202f5:docs/decisions/0040-runner-lanes-and-admission-axes/README.md [git_commit, available]
  - platform-composition VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:architecture/platform-composition.md [git_commit, available]
  - capability-catalog VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:catalog/packages.md [git_commit, available]
  - security-practices VerJSON/verjson-agents@7dc3fe98295b051896eef56ca5182410cd60ce14:rules/security.md [git_commit, available]
  - security-policy VerJSON/.github@cd7dae49afe080a886cfe903a1f08099b40202f5:SECURITY.md [git_commit, available]
  - dependency-principles VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:architecture/dependency-principles.md [git_commit, available]
  - ownership-boundaries VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:architecture/ownership-boundaries.md [git_commit, available]
  - decision-placement VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:governance/decision-placement.md [git_commit, available]
  - agent-message-contracts-decision VerJSON/verjson-agents@7dc3fe98295b051896eef56ca5182410cd60ce14:docs/decisions/0036-versioned-schema-contracts-for-agent-messages/README.md [git_commit, available]
  - agent-message-contracts-adoption VerJSON/verjson-agents@7dc3fe98295b051896eef56ca5182410cd60ce14:contracts/agent-messages/adoption.json [git_commit, available]
  - agile-ai-manifesto VerJSON/agile-ai-manifesto@15d91cb19be0b3889165b7a7ca7bb905afbcd831:public/index.html [git_commit, available]
  - tda-review-guide VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:governance/technical-design-authority.md [git_commit, available]
- gaps: none

Posted by the board chair. Raw transcripts are private; their SHA-256 digests are in the fence.
