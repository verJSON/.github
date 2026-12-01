# Architecture Review Board record for PR verJSON/verjson-cli#440

**Run** `arb-verjson-cli-pr440-aadc625767-20261201-01`
**Exact head** `aadc62576706aafab7cde0a66aa89cea930554ef`
**Standards and merge baseline** `ae3ec2a0aa9c92df85caec4c8dac7c5d64503b80`
**Disposition** Design approved; merge not allowed at this head until CAKEY, HOLDREC and DOCS are fixed.
**Ledger slate SHA-256** `e6d359d619baeee0430d73ec45f37462be4765d1b0857efe99b112c5e9853a30`
**Canonical archive slate SHA-256** `904d58b6cc2f0403ffa3ba2819fa15ecf435fcd3f6f22ba9cb5e521374e84393`
**Verified citation packet SHA-256** `ec12c3f431670062e0d7a5df8b44f1749c109fe002df3ccc08c744a5b4416c13`

## Published chair decision record

The chair published this record unedited on [verjson-cli#440](https://github.com/verJSON/verjson-cli/pull/440#issuecomment-7296735242). It is reproduced below without its title line.

Run `arb-verjson-cli-pr440-aadc625767-20261201-01`, round 1 of 3. **Status: APPROVED (ledger). Merge decision: NOT at the pinned head** `aadc62576706aafab7cde0a66aa89cea930554ef` (base `main` `ae3ec2a0a`, also the merge base). The board accepts the design and finds two small kind (a) defects plus matching ADR wording that must be fixed first (CAKEY, HOLDREC, DOCS); everything else may ship with recorded kind (b) debt and integration constraints.

**Counted board: a single verified model.** Only `claude` (claude-opus-5-5, verified by `discover_providers.py probe` and every response envelope) counts. codex, cursor-agent and agy are advisory: callable, but their served model is unverified. The chair is the same model family; the chair's synthesis is not a vote. Under the owner's delegation (verjson-docs#52 comment 7289951251) this validated consensus counts as the owner's ratification of the decisions below; it grants no merge at aadc625.

ADR-style fence SHA-256 `904d58b6cc2f0403ffa3ba2819fa15ecf435fcd3f6f22ba9cb5e521374e84393`. Validator slate SHA-256 `e6d359d619baeee0430d73ec45f37462be4765d1b0857efe99b112c5e9853a30` (ledger schema version 3, revision 1). Citation packet SHA-256 `ec12c3f431670062e0d7a5df8b44f1749c109fe002df3ccc08c744a5b4416c13` (`check_review_packet.py`: ok, 32 snippets). Validator: `validate_ledger.py ledger-final.json --state RUN.sqlite` prints "ARB ledger valid" and exits 0; JSON report `APPROVED`, `scope: full_slate`, `run_state_verified: true`, `board_consensus: true`.

```canonical-slate-json
{"adjudications":[{"adjudicated_by":"claude","finding":"codex round-1 REVISE on DOCS","outcome":"upheld in substance; folded into the DOCS fix as wording at the fix head, no slate revision","reason":"These are the right durable records, but at the pinned head four statements are wrong. ADR 0046 decision 3 says a key is never left readable (:61), which CAKEY disproves. Decision 6 promises exact restore commands (:86), which HOLDREC disproves. Decision 7 says success prints the CA fingerprint (:89), but the code prints it only after a CA rotation. The Consequences give one 300-second bound (:105), but a bad candidate adds a rollback recreate and its own health wait. The README's leftover-file claim (render.ts:941) is broader than what the code checks. Ruling on codex's REVISE: upheld in substance. Its correction is folded into the DOCS fix as wording at the fix head (non-slate-changing); no slate revision is required. The existing acceptance already requires decisions 3, 6 and 7 and the Consequences to match the code, the README scope fix, the refreshed checklist references and Accepted status with this board as ratification. At the fix head the implementer must also state that the rollback recreate has its own bounded wait, and that if recovery fails the script holds both locks for an operator with ingress left open.","round":1}],"advisory_dissent":[{"candidates":["DOCS"],"member_id":"codex","raw_response_sha256":"168be2fe8177544c7a3160bf6200a89c82296471a6fea538b4d4f9a1709eab7b","round":1}],"board_kind":"delivery","decision_rule":"Engine: unanimous over the single verified member claude (claude-opus-5-5), quorum 1. Owner charter (runs 18-44) also applied by the chair: each candidate needs claude ACCEPT and at least 2 of 3 advisory (unverified) ACCEPTs; advisory dissent ruled on by claude in its ballot.","kind_a_blocking":["CAKEY","HOLDREC","DOCS"],"kind_a_disputed":[],"ledger_status":"APPROVED","max_rounds":3,"member_identity":{"agy":"unverified: no served-model metadata","claude":"verified: discover_providers probe 2026-12-01T00:14:39Z served_model claude-opus-5-5; review and ballot envelopes modelUsage claude-opus-5-5","codex":"unverified: requested gpt-6.2-sol (CLI header), no served-model metadata","cursor-agent":"unverified: no served-model metadata"},"merge_conditions":"Not mergeable at aadc625. Mergeable at a later head that differs only by the CAKEY, HOLDREC and DOCS fixes and their tests, once: a delta review shows each fix's planted defect caught; the PR is ready and every required check incl. the heavy tier is green on that exact head with the locale tests executed (skip count recorded); scripts/assert-mergeable-head.sh exits 0 and gh pr merge uses --match-head-commit through ordinary protection, never --admin; kind (b) items and integration constraints are recorded on #431.","merge_decision":"NOT_AT_PINNED_HEAD","next_action":"FIX_AND_REVERIFY","prompt_transport":{"agy":"review: plan mode, re-requested once with a no-shell note after an empty response; ballot: inline, no tools","claude":"review: snapshot cwd, plan mode; ballot: inline packet, no tools","codex":"review: read-only snapshot; ballot: inline packet, empty dir","cursor-agent":"review: ask mode, trusted snapshot; ballot: inline, no tools"},"raw_response_sha256":{"agy":"52adf30d99b7dd1de98c64f04c8e04b0c376d6fd74d55b1b60c7eef63276a82c","claude":"52f27713f3a1187a037a8fab376fd9458bc2414ff9e4c870b6a5752080158dfb","codex":"168be2fe8177544c7a3160bf6200a89c82296471a6fea538b4d4f9a1709eab7b","cursor-agent":"422f1dae5b7a4794c4e33871d35f075052508235ea0880e1ade7db1db08a06f4"},"retained_dissent":[],"round_heads":{"r1":"aadc62576706aafab7cde0a66aa89cea930554ef"},"round_slate_sha256":{"r1":"e6d359d619baeee0430d73ec45f37462be4765d1b0857efe99b112c5e9853a30"},"rounds_used":1,"run_id":"arb-verjson-cli-pr440-aadc625767-20261201-01","schema_version":3,"source_pins":[{"id":"pr440-head","ref":"feat/431-c3-rotate-seal","repo":"verJSON/verjson-cli","role":"primary","sha":"aadc62576706aafab7cde0a66aa89cea930554ef"},{"id":"main-baseline","ref":"main","repo":"verJSON/verjson-cli","role":"baseline","sha":"ae3ec2a0aa9c92df85caec4c8dac7c5d64503b80"}],"status":"APPROVED","subjects":[{"base_sha":"ae3ec2a0aa9c92df85caec4c8dac7c5d64503b80","head_sha":"aadc62576706aafab7cde0a66aa89cea930554ef","issue":431,"merge_base_sha":"ae3ec2a0aa9c92df85caec4c8dac7c5d64503b80","merge_decision":"NOT_AT_PINNED_HEAD","pr":440,"repo":"verJSON/verjson-cli"}],"supermajority_met":true,"tally_final_round":{"ACTIVATE":{"advisory":{"agy":"ACCEPT","codex":"ACCEPT","cursor-agent":"ACCEPT"},"advisory_accepts":3,"claude":"ACCEPT","supermajority_met":true},"CAKEY":{"advisory":{"agy":"ACCEPT","codex":"ACCEPT","cursor-agent":"ACCEPT"},"advisory_accepts":3,"claude":"ACCEPT","supermajority_met":true},"DOCS":{"advisory":{"agy":"ACCEPT","codex":"REVISE","cursor-agent":"ACCEPT"},"advisory_accepts":2,"claude":"ACCEPT","supermajority_met":true},"HOLDREC":{"advisory":{"agy":"ACCEPT","codex":"ACCEPT","cursor-agent":"ACCEPT"},"advisory_accepts":3,"claude":"ACCEPT","supermajority_met":true},"LOCALE":{"advisory":{"agy":"ACCEPT","codex":"ACCEPT","cursor-agent":"ACCEPT"},"advisory_accepts":3,"claude":"ACCEPT","supermajority_met":true},"M1":{"advisory":{"agy":"ACCEPT","codex":"ACCEPT","cursor-agent":"ACCEPT"},"advisory_accepts":3,"claude":"ACCEPT","supermajority_met":true},"RISKS":{"advisory":{"agy":"ACCEPT","codex":"ACCEPT","cursor-agent":"ACCEPT"},"advisory_accepts":3,"claude":"ACCEPT","supermajority_met":true},"ROLLBACK":{"advisory":{"agy":"ACCEPT","codex":"ACCEPT","cursor-agent":"ACCEPT"},"advisory_accepts":3,"claude":"ACCEPT","supermajority_met":true},"TOKEN":{"advisory":{"agy":"ACCEPT","codex":"ACCEPT","cursor-agent":"ACCEPT"},"advisory_accepts":3,"claude":"ACCEPT","supermajority_met":true},"TRIAGE":{"advisory":{"agy":"ACCEPT","codex":"ACCEPT","cursor-agent":"ACCEPT"},"advisory_accepts":3,"claude":"ACCEPT","supermajority_met":true}},"validator_slate_sha256":"e6d359d619baeee0430d73ec45f37462be4765d1b0857efe99b112c5e9853a30"}
```

## Required before merge (kind (a))
1. **CAKEY** — `src/secrets/change-scripts.ts:1352-1353`: `stage()` checks the CA copy only with `openssl x509 -noout`, which accepts a file holding the certificate and a private key in either order (chair-verified, OpenSSL 3), then runs `chmod 0644` before `is_canonical_pem` (`src/secrets/openbao-host-check.ts:145`) refuses it. For that window the key is readable by local users, contradicting the comment at `:1350-1351` and ADR 0046 decision 3. Fix: run `is_canonical_pem "$candidate" x509` (already rendered, `openbao-host-check.ts:169`; optionally the CA:TRUE check too) before `chmod 0644`; tests for cert+key and key+cert files; planted defect caught. Found independently by all four members in round 1 (cursor-agent rated it kind (b) there, then ACCEPTed it as kind (a)).
2. **HOLDREC** — `src/secrets/change-scripts.ts:1427`: `restore_commands` prints `mv -T -f` for every kept name, but a hold between `ln` (`:1407`) and `mv` (`:1408`) leaves the kept name on the installed inode; GNU mv refuses that (chair-verified, coreutils 9.1: "are the same file", exit 1, both names kept), and the leftover then blocks the next run. `restore_previous` (`:1438`) already handles it. Fix: emit `rm -f -- <kept>` when it `-ef` the target, `mv -T -f` otherwise; test that stops a run between `ln` and `mv` and runs the recorded commands. Found by agy and codex.
3. **DOCS** — at the fix head: ADR 0046 decision 3 (`:61`), decision 6 (`:86`), decision 7 (`:89`, the fingerprint prints only after a CA rotation) and Consequences (`:105`: a bad candidate costs the 300 s wait plus a rollback recreate with its own health wait, and a failed recovery holds both locks with ingress open) must match the code; the README leftover claim (`src/secrets/render.ts:941`) must be scoped to the files being replaced or the code must check both; ADR 0046 status Accepted citing this board; the reviewer checklist's line references refreshed (they cite `dcce173`). Optional: ADR 0043 header `Amended by ADR 0046`.

**Merge conditions (M1):** merge only at a head that differs from aadc625 by these fixes and their tests, after a delta review shows each fix's planted defect caught; the PR is ready and every required check, the heavy tier included, is green on that exact head with the locale tests executed (record their skip count); `scripts/assert-mergeable-head.sh` exits 0 and `gh pr merge` passes `--match-head-commit` through ordinary protection, never `--admin`; the kind (b) items and constraints below are recorded on #431.

## Kind (b) debt and integration constraints (non-blocking; owner #431 C4 unless noted)
- TOKEN: pty test of the `read -s` branch (`change-scripts.ts:1272-1284`); optional stricter framing of piped input (reject a second line or NUL bytes) and of terminal whitespace (codex).
- ACTIVATE: check each target is a regular non-symlink file before staging, so a missing or symlinked original refuses without a needless recreate (codex, agy); optionally bind the run to the effective Compose secret sources under the apply lock (codex).
- ROLLBACK: report a failed candidate removal in `finish` (codex); a failed removal of kept files after a confirmed rotation (`:1467`) should print a note rather than turn success into exit 1 (claude); the mkdir-then-record signal window is the pre-existing shared lock pattern.
- LOCALE: an always-run static test that every bracket range in a rendered input check runs under `matches_in_c_locale` or `LC_ALL=C` (the tests skip where en_US.UTF-8 is absent, `tests/secrets-locale-fixtures.ts:11`); one shared helper instead of `change-scripts.ts:117` and `unsealer/scripts.ts:153`; escape only `[.+]` at `change-scripts.ts:884` (pre-existing grep 3.8+ stray `\%` warning).
- RISKS (integration constraints, owner PM/operators): a live rotation (success, bad-candidate rollback, measured outage) at the restore rehearsal before the first production rotation, #429 still gating production data; `wget`/`cat` in the pinned image and `--wait` on a sealed transit OpenBao confirmed there; first placement stays a checked manual copy; replacement-token issuance on the unsealer stays manual until C4; a failed rollback holds the locks with ingress open by design.
- TRIAGE: the #431 C3/C4 table (comment 7289569195) stands; C4 carries the interrupted-issuance race as an explicit acceptance case; agy suggests splitting C4 into two PRs. D1 stays pending and out of scope.

## Adjudications and dissent
- **codex (advisory) round-1 REVISE on DOCS** — claude, round 1: upheld in substance; folded into the DOCS fix as wording at the fix head, no slate revision. codex's reason: The 300-second timeout bounds each Compose health wait. Recreation adds time, and a failed rollback can leave OpenBao unavailable until an operator restores it. Correction: At the fix head, update ADR 0046 decisions 3, 6 and 7 to describe canonical PEM validation before chmod 0644, inode-aware recovery commands, and fingerprint output only after CA rotation. In Consequences, document the candidate recreate and its 300-second wait, the possible rollback recreate and its own 300-second wait, and the operator hold if recovery fails. Scope the README leftover-file claim to the targets being replaced. Check the amended ADR 0043 rows and NEXT against the fix head, refresh the reviewer checklist references, and mark ADR 0046 Accepted after validated board ratification. The ADR 0043 amendment header remains optional.
- **Retained dissent: none.** No REVISE or REJECT from the counted member; the only advisory dissent was ruled on above. Owner-charter supermajority met on every candidate (DOCS 2/3 advisory ACCEPT, all others 3/3).

## Candidates and votes (round 1, head `aadc625`, revision 1)
### TOKEN · The seal token never reaches argv, a child environment, a file other than its candidate, or output; only an ASCII s.+24 token is accepted, in the C locale, before any lock
Acceptance: Checklist item 1 holds at the pinned head. Kind (b), owner #431 C4: a pty test of the read -s branch; optional stricter framing of piped input (reject a second line or NUL bytes) and of terminal whitespace.

| claude (counted) | codex | cursor-agent | agy |
|---|---|---|---|
| ACCEPT | ACCEPT | ACCEPT | ACCEPT |
claude: The cited lines support checklist item 1. `set +x +a` and `unset seal_token` run before the token variable exists (change-scripts.ts:1235-1236). The grammar is checked in the C locale (:1280). The candidate is written by the printf builtin (:1345). The mounted token is compared through a pipe into cmp, never through argv (:1416). The pty test and stricter framing of piped input are hardening, not a defect, so deferring them to C4 as kind (b) is right.
Key sources: `verJSON/verjson-cli@aadc625:src/secrets/change-scripts.ts:1235`, `verJSON/verjson-cli@aadc625:src/secrets/change-scripts.ts:1236`, `verJSON/verjson-cli@aadc625:src/secrets/change-scripts.ts:1280`.

### CAKEY · Kind (a): a --ca-file holding the CA certificate and a private key (either order) passes stage()'s openssl x509 check and is made mode 0644 before is_canonical_pem refuses it, contradicting the code comment and ADR 0046 decision 3
Acceptance: Before merge: stage() runs is_canonical_pem "$candidate" x509 (or an equivalent exactly-one-certificate check; optionally also the CA:TRUE check) before chmod 0644, refusing with nothing changed; tests with certificate+key and key+certificate files assert refusal and that the copy never became readable by others; the planted defect (reverting to openssl x509 alone) fails them.

| claude (counted) | codex | cursor-agent | agy |
|---|---|---|---|
| ACCEPT | ACCEPT | ACCEPT | ACCEPT |
claude: The chair verified that `openssl x509 -noout` accepts a certificate bundled with a private key in either order. stage() then runs `chmod 0644` (:1352-1353) before is_canonical_pem (openbao-host-check.ts:145) refuses the file. For that window a file containing a key is readable by every local user. This contradicts the code comment at :1350-1351 and ADR 0046 decision 3. The leaked key would belong to the TLS trust behind the seal, which is the sensitive class. The fix is cheap because is_canonical_pem is already rendered into the script (:169). Kind (a), before merge, as written; the planted-defect test is the right proof.
Key sources: `verJSON/verjson-cli@aadc625:src/secrets/change-scripts.ts:1350`, `verJSON/verjson-cli@aadc625:src/secrets/change-scripts.ts:1352`, `verJSON/verjson-cli@aadc625:src/secrets/change-scripts.ts:1353`.

### HOLDREC · Kind (a): the hold record's restore commands emit mv -T -f for a kept name that still shares the installed file's inode (signal or failure between ln and mv), which GNU mv refuses as the same file, although restore_previous handles that case
Acceptance: Before merge: restore_commands emits rm -f -- <kept> when the kept name -ef the target and mv -T -f otherwise, mirroring restore_previous; a test stops the run between ln and mv of a target and runs the recorded commands successfully; ADR 0046 decision 6 says so. (Chair verified: GNU coreutils 9.1 mv exits 1, 'are the same file', both names kept.)

| claude (counted) | codex | cursor-agent | agy |
|---|---|---|---|
| ACCEPT | ACCEPT | ACCEPT | ACCEPT |
claude: If a hold happens between the `ln` (:1407) and the `mv` (:1408), the kept name still shares the installed file's inode. restore_commands (:1427) prints `mv -T -f` for it anyway. The chair verified that GNU mv refuses this ('are the same file', exit 1) and keeps both names. The leftover kept file then blocks the next run, because the script refuses files an earlier run left behind. restore_previous (:1438) already handles this case, so the recorded commands disagree with the script's own recovery logic. The hold record is the operator's only recovery path during an incident, so it must be exactly right. Kind (a), before merge, as written.
Key sources: `verJSON/verjson-cli@aadc625:src/secrets/change-scripts.ts:1427`, `verJSON/verjson-cli@aadc625:src/secrets/change-scripts.ts:1438`, `verJSON/verjson-cli@aadc625:src/secrets/change-scripts.ts:1407`.

### ACTIVATE · No installed file is rewritten in place; only OpenBao is recreated; success requires the recreated container to mount the installed bytes and report initialized and unsealed
Acceptance: Checklist items 3 and 4 hold. Kind (b), owner #431 C4: check each installed target is a regular non-symlink file before staging, so a missing or symlinked original refuses without a needless OpenBao recreate; optionally bind the run to the effective Compose secret sources under the apply lock.

| claude (counted) | codex | cursor-agent | agy |
|---|---|---|---|
| ACCEPT | ACCEPT | ACCEPT | ACCEPT |
claude: Lines :1407-1419 support checklist items 3 and 4. The previous file is kept by hard link and the candidate is installed by rename, so nothing is rewritten in place. Only OpenBao is recreated, with a bounded wait. Success requires the mounted bytes to equal the installed files and OpenBao to report initialized and unsealed. Checking for a regular, non-symlink original before staging only avoids a needless recreate, so kind (b) is right.
Key sources: `verJSON/verjson-cli@aadc625:src/secrets/change-scripts.ts:1407`, `verJSON/verjson-cli@aadc625:src/secrets/change-scripts.ts:1408`, `verJSON/verjson-cli@aadc625:src/secrets/change-scripts.ts:1415`.

### ROLLBACK · Rollback exits 1 after restoring; a failed restore or re-unseal, a signal or unexpected failure after the first rename, or a timer that cannot restart after a rotation holds both locks (exit 3) without closing ingress; locks match apply/rollback/recover
Acceptance: Checklist items 5 and 6 hold (apart from HOLDREC). Kind (b), owner #431 C4: report a failed candidate removal in finish instead of ignoring it; make a failed removal of the kept files after a confirmed rotation print a note rather than turn success into exit 1; the mkdir-then-record signal window is the pre-existing shared lock pattern.

| claude (counted) | codex | cursor-agent | agy |
|---|---|---|---|
| ACCEPT | ACCEPT | ACCEPT | ACCEPT |
claude: escalate is routed to hold (:1304), and hold deliberately leaves ingress open (:1307). That is correct because only OpenBao changed. restore_previous handles a file that was never replaced (:1438), and the previous files are removed only after a confirmed unseal (:1467). The HOLDREC carve-out is correctly separated. The remaining items (an unreported failed removal, a success turned into exit 1, the pre-existing lock pattern's signal window) are reporting and robustness debt, acceptable as kind (b).
Key sources: `verJSON/verjson-cli@aadc625:src/secrets/change-scripts.ts:1304`, `verJSON/verjson-cli@aadc625:src/secrets/change-scripts.ts:1307`, `verJSON/verjson-cli@aadc625:src/secrets/change-scripts.ts:1438`.

### LOCALE · aadc625 is correct and complete: every input-guarding bracket range in the rendered secrets-host and unsealer scripts matches in the C locale; bundling the C1/C2 sites in this PR is accepted
Acceptance: Before merge: record that hosted CI on the exact merge head ran the locale tests (skip count 0 for them), or state that it skipped them. Kind (b), owner #431 C4 or a follow-up issue: an always-run static test that every bracket range in a rendered input check goes through matches_in_c_locale or LC_ALL=C; one shared helper constant; escape only [.+] (or use a fixed-string match) at change-scripts.ts:884.

| claude (counted) | codex | cursor-agent | agy |
|---|---|---|---|
| ACCEPT | ACCEPT | ACCEPT | ACCEPT |
claude: The helper scopes `LC_ALL=C` to the match through a function-local variable (:117-119, unsealer/scripts.ts:153-155). Both token checks use it. The chair ran the locale tests with en_US.UTF-8 installed and none skipped. Bundling the C1/C2 call sites is sound because they share one helper. Because the locale tests skip where en_US.UTF-8 is missing (tests/secrets-locale-fixtures.ts:11), requiring a record of whether hosted CI ran them on the merge head is right. The static every-range test, the shared constant and the sed escape cleanup at :884 are fair kind (b) items.
Key sources: `verJSON/verjson-cli@aadc625:src/secrets/change-scripts.ts:118`, `verJSON/verjson-cli@aadc625:src/secrets/unsealer/scripts.ts:154`, `verJSON/verjson-cli@aadc625:src/secrets/unsealer/scripts.ts:474`.

### DOCS · ADR 0046, ADR 0043's amended rows, the README and NEXT are the right durable record but need corrections at the fix head
Acceptance: At the fix head: ADR 0046 decisions 3, 6 and 7 and Consequences match the code (CAKEY, HOLDREC, fingerprint only after a CA rotation, outage envelope = up to the 300 s wait plus the rollback recreate's health wait); the README either checks leftovers beside both files or says only the files being replaced; ADR 0046 status becomes Accepted with this board as ratification; the reviewer checklist's line references are refreshed for the new head. Optional: ADR 0043 header gains Amended by ADR 0046, matching ADR 0042's convention.

| claude (counted) | codex | cursor-agent | agy |
|---|---|---|---|
| ACCEPT | REVISE | ACCEPT | ACCEPT |
claude: These are the right durable records, but at the pinned head four statements are wrong. ADR 0046 decision 3 says a key is never left readable (:61), which CAKEY disproves. Decision 6 promises exact restore commands (:86), which HOLDREC disproves. Decision 7 says success prints the CA fingerprint (:89), but the code prints it only after a CA rotation. The Consequences give one 300-second bound (:105), but a bad candidate adds a rollback recreate and its own health wait. The README's leftover-file claim (render.ts:941) is broader than what the code checks. Ruling on codex's REVISE: upheld in substance. Its correction is folded into the DOCS fix as wording at the fix head (non-slate-changing); no slate revision is required. The existing acceptance already requires decisions 3, 6 and 7 and the Consequences to match the code, the README scope fix, the refreshed checklist references and Accepted status with this board as ratification. At the fix head the implementer must also state that the rollback recreate has its own bounded wait, and that if recovery fails the script holds both locks for an operator with ingress left open.
Key sources: `verJSON/verjson-cli@aadc625:docs/decisions/0046-scripted-seal-rotation-on-the-secrets-host/README.md:61`, `verJSON/verjson-cli@aadc625:docs/decisions/0046-scripted-seal-rotation-on-the-secrets-host/README.md:86`, `verJSON/verjson-cli@aadc625:docs/decisions/0046-scripted-seal-rotation-on-the-secrets-host/README.md:89`.

### RISKS · The implementer's open risks are acceptable to ship as tracked, non-blocking constraints
Acceptance: Integration constraints on #431: a live rotation (success, bad-candidate rollback, measured outage) at the restore rehearsal before the first production rotation (#429 still gates production data); the read -s branch pty-tested or exercised there; first placement stays a checked manual copy; replacement-token issuance on the unsealer stays manual until C4.

| claude (counted) | codex | cursor-agent | agy |
|---|---|---|---|
| ACCEPT | ACCEPT | ACCEPT | ACCEPT |
claude: The healthcheck already depends on wget in the pinned image, and a sealed OpenBao stays unhealthy, so a missing tool fails closed (openbao-server.ts:93). Activation is proven only by an unseal inside a bounded wait. Hold keeps ingress open. The constraints are acceptable on #431 if they are recorded as written: a live rotation (success, bad-candidate rollback, measured outage) at the restore rehearsal before the first production rotation, with #429 still gating production data; the read -s branch exercised there or pty-tested; first placement stays a checked manual copy; issuance stays manual until C4.
Key sources: `verJSON/verjson-cli@aadc625:src/secrets/openbao-server.ts:93`, `verJSON/verjson-cli@aadc625:src/secrets/change-scripts.ts:1415`, `verJSON/verjson-cli@aadc625:src/secrets/change-scripts.ts:1307`.

### TRIAGE · Deferring the board-run-44 follow-ups (codex TOKEN/RERUN, SECRET, ROOT; claude's kind (b) items) to C4 is sound: rotate-seal.sh consumes a token and never issues, looks up or revokes one
Acceptance: The #431 triage table (comment 7289569195) stands; C4 carries the interrupted-issuance race as an explicit acceptance case; D1 stays pending and out of scope.

| claude (counted) | codex | cursor-agent | agy |
|---|---|---|---|
| ACCEPT | ACCEPT | ACCEPT | ACCEPT |
claude: rotate-seal.sh only consumes a token and advises revoking the previous one by accessor (:1471). It never issues, looks up or revokes a token. Root-token handling stays in the unsealer scripts that C4 changes (unsealer/scripts.ts:474). The board-run-44 follow-ups therefore belong to C4. Making the interrupted-issuance race an explicit C4 acceptance case keeps it from being lost. D1 stays out of scope.
Key sources: `verJSON/verjson-cli@aadc625:src/secrets/change-scripts.ts:1471`, `verJSON/verjson-cli@aadc625:src/secrets/unsealer/scripts.ts:474`.

### M1 · verJSON/verjson-cli#440 may NOT merge at aadc625; it may merge at a later head that differs only by the CAKEY, HOLDREC and DOCS fixes and their tests
Acceptance: Merge only when: the fix head is independently re-verified (delta review covering CAKEY, HOLDREC, DOCS, each fix's planted defect caught); the PR is ready and every required check, including the heavy tier, is green on that exact head with the locale tests executed; scripts/assert-mergeable-head.sh exits 0 for it and gh pr merge uses --match-head-commit through ordinary protection, never --admin; kind (b) items and integration constraints are recorded on #431.

| claude (counted) | codex | cursor-agent | agy |
|---|---|---|---|
| ACCEPT | ACCEPT | ACCEPT | ACCEPT |
claude: CAKEY and HOLDREC are kind (a) defects at aadc625, and the DOCS statements are false there, so the PR may not merge at that head. The merge conditions are proportionate to the sensitive class: a delta review in which each fix's planted defect is caught; a ready PR with the heavy tier green on the exact head and the locale tests executed; scripts/assert-mergeable-head.sh exiting 0; gh pr merge with --match-head-commit through ordinary protection, never --admin; and the kind (b) items and integration constraints recorded on #431. They also match the platform review guard.
Key sources: `verJSON/verjson-cli@aadc625:src/secrets/change-scripts.ts:1353`, `verJSON/verjson-cli@aadc625:src/secrets/change-scripts.ts:1427`, `verJSON/verjson-cli@aadc625:docs/decisions/0046-scripted-seal-rotation-on-the-secrets-host/README.md:61`.

## Members, identity and transport
| Member | CLI | Counted | Identity evidence | Review | Ballot |
|---|---|---|---|---|---|
| claude | claude -p, plan mode | yes (required, verified) | probe 2026-12-01T00:14:39Z served claude-opus-5-5; envelopes `modelUsage` claude-opus-5-5 | ok | ok, recorded `52f27713…` |
| codex | codex exec -s read-only | advisory | requested gpt-6.2-sol (CLI header); served model unverified | ok | ok, `168be2fe…` |
| cursor-agent | agent --print --mode ask | advisory | no served-model metadata | ok | ok, `422f1dae…` |
| agy | agy --mode plan | advisory | no served-model metadata | first call empty (a shell tool was denied in headless mode); re-requested once with a no-shell note, ok | ok, `52adf30d…` |
opencode: unavailable (`provider_error` at probe). Every member got the same prompt (SHA-256 `0153cf9a…`) and the same read-only snapshot of the pinned head; ballots carried the same inline citation packet and FACTS; claude's ballot also carried the advisory ballots so it could rule on dissent.

## Charter
Question: verJSON/verjson-cli#440 (Part of #431, slice C3; ADR 0046): is rotate-seal.sh safe for the seal token and the unsealer CA trust (checklist items 1-8), is the aadc625 locale fix sound, are ADR 0046 and the amended ADR 0043/README/NEXT accurate, are the listed open risks and the C3/C4 triage of the board-run-44 follow-ups acceptable, and may the PR merge at the pinned head. Business outcome: A locked, checked, reversible and tested activation path for a replaced seal token or unsealer CA on the secrets host (sensitive class: secrets handling and the TLS trust behind the seal). Scope: verjson-cli secrets bundle (secrets-host OpenBao and its transit seal; unsealer scripts touched by the locale fix). Decision owner: repository owner pyousefi (delegated: a validated ARB consensus counts as ratification, verjson-docs#52 comment 7289951251). Rule: Engine: unanimous over the single verified member claude (claude-opus-5-5), quorum 1. Owner charter (runs 18-44) also applied by the chair: each candidate needs claude ACCEPT and at least 2 of 3 advisory (unverified) ACCEPTs; advisory dissent ruled on by claude in its ballot. Max rounds 3; round policy discover_verify_escalate (every candidate introduced in round 1). Non-goals: redesign, style, D1 (renew-self in the seal policy, 768 h; pending owner decision), C4 implementation. Authority: this comment is the board's only write.

## Evidence
- #431 slice C plan 7260983993, C3 anchor 7260386133, board-run-44 follow-ups 7280299755, C3 work-start anchor and C3/C4 triage 7289569195; PR reviewer checklist 7290858681; ADR 0046; diff `ae3ec2a..aadc625` (17 files); PR body (planted-defect sweep D01-D48: 47 caught, 1 equivalent); HARDEN `712c1b1` (8 tests, found the locale defect); GREEN `aadc625` (nine locale sites via `matches_in_c_locale`, 9 tests).
- Chair runs at the pinned head (git archive, read-only, exit codes unfiltered): the five changed test files 763/763 pass, 0 skipped, 0 todo (en_US.UTF-8 installed, bash 5.2.15); typecheck exit 0; lint exit 0. Hosted CI: 8 light checks green; the heavy tier (`ci`, `test-levels`) skipped while draft, so there is no hosted test evidence at this head.
- Chair probes: OpenSSL 3 `x509 -noout` exits 0 on cert+key and key+cert files; GNU coreutils 9.1 `mv -T -f` onto a same-inode hard link exits 1.

## Observations and limits
- Only one model is verified, so independence across models is not established; three advisory models independently reached the same two defects. No live run of `rotate-seal.sh` exists; all OpenBao and Docker behavior is modeled in fixtures. The validator checks the ledger, not the claims. Elapsed about 75 minutes; 4 review calls plus 1 re-request; 4 ballots; 1 revision; token and cost data unknown.
- Communication contract: the ballot schema preserved evidence, dissent and digests. One finding: agy in headless plan mode returns an empty response when it reaches for a shell tool; a no-shell note in the review prompt fixed it. No schema change indicated.

## Standards grounding
- status: grounded
- reason: null
- config_origin: installed
- config_provenance: installer-default
- source: verJSON/verjson-docs:governance/architecture-review-context.json@main
- config_sha: bb94a8c83eb48c4e84b46d4910a6394f598f2337
- manifest_sha256: fd944ceaeadc121db2ae0bfdfbdbe628a7a1431ef4844093d45c4a6824d50e32 (resolver-manifest-v1)
- binding_sha256: 3abd3bb4dcb5295a05ca439f40dcec0b4c21254bba0d7f94cee50d697d3237e9 (resolver-binding-v1)
- canonical_complete: true
- sources:
  - engineering-standards VerJSON/verjson-agents@7dc3fe98295b051896eef56ca5182410cd60ce14:CANON.md [git_commit, available]
  - code-style VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:agents/code-style.md [git_commit, available]
  - ci-tiers VerJSON/.github@d0f0a0c19c14e82c7f0cdf9c797517272fa1ba70:docs/ci-workflow-tiers.md [git_commit, available]
  - node-workflows VerJSON/.github@d0f0a0c19c14e82c7f0cdf9c797517272fa1ba70:docs/node-workflows.md [git_commit, available]
  - protected-reviews VerJSON/.github@d0f0a0c19c14e82c7f0cdf9c797517272fa1ba70:docs/ruleset-conformance.md [git_commit, available]
  - merge-admission-decision VerJSON/.github@d0f0a0c19c14e82c7f0cdf9c797517272fa1ba70:docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt/README.md [git_commit, available]
  - merge-admission-runbook VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:agents/merge-admission.md [git_commit, available]
  - delivery-workflow VerJSON/verjson-agents@7dc3fe98295b051896eef56ca5182410cd60ce14:rules/workflow.md [git_commit, available]
  - infrastructure-overview VerJSON/.github@d0f0a0c19c14e82c7f0cdf9c797517272fa1ba70:docs/infrastructure/README.md [git_commit, available]
  - runner-routing VerJSON/.github@d0f0a0c19c14e82c7f0cdf9c797517272fa1ba70:docs/runner-routing.md [git_commit, available]
  - runner-lanes-decision VerJSON/.github@d0f0a0c19c14e82c7f0cdf9c797517272fa1ba70:docs/decisions/0040-runner-lanes-and-admission-axes/README.md [git_commit, available]
  - platform-composition VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:architecture/platform-composition.md [git_commit, available]
  - capability-catalog VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:catalog/packages.md [git_commit, available]
  - security-practices VerJSON/verjson-agents@7dc3fe98295b051896eef56ca5182410cd60ce14:rules/security.md [git_commit, available]
  - security-policy VerJSON/.github@d0f0a0c19c14e82c7f0cdf9c797517272fa1ba70:SECURITY.md [git_commit, available]
  - dependency-principles VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:architecture/dependency-principles.md [git_commit, available]
  - ownership-boundaries VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:architecture/ownership-boundaries.md [git_commit, available]
  - decision-placement VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:governance/decision-placement.md [git_commit, available]
  - agent-message-contracts-decision VerJSON/verjson-agents@7dc3fe98295b051896eef56ca5182410cd60ce14:docs/decisions/0036-versioned-schema-contracts-for-agent-messages/README.md [git_commit, available]
  - agent-message-contracts-adoption VerJSON/verjson-agents@7dc3fe98295b051896eef56ca5182410cd60ce14:contracts/agent-messages/adoption.json [git_commit, available]
  - agile-ai-manifesto VerJSON/agile-ai-manifesto@15d91cb19be0b3889165b7a7ca7bb905afbcd831:public/index.html [git_commit, available]
  - tda-review-guide VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:governance/technical-design-authority.md [git_commit, available]
- gaps: none

Posted by the board chair (run 45). Raw transcripts are private; their SHA-256 digests are in the fence.
