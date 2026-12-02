# 0368 — Archive the CLI snapshot integration-equivalence board

- **Date:** 2026-12-02
- **Status:** Archived under [ADR 0309](../0309-standing-archive-only-admission-lane/README.md).
- **Source:** [Published chair record](https://github.com/verJSON/verjson-cli/pull/447#issuecomment-7348187743), published unedited by `pyousefi` at 2026-12-02T14:13:22Z.

This archive preserves the completed exact-head integration/equivalence board for [CLI #447](https://github.com/verJSON/verjson-cli/pull/447) at `31c15db694531753cc1a9a796f7a53adfe789471`, tree `3e83951f6918dd5d29b76eda35abb7cfced99d6c`. The source integrates prior conditional head `792d514acab2bdbe2b707f8c60bfa90e00ed7743` with admitted main `9f0e7d7603d115645ca550679d3c2f24fdce87cb`. The latter is the actual PR merge-base; the ledger delta baseline remains `996d19f468f732b0a8f9fcfcbb6b24ac2f6be33c`. The record distinguishes all three comparison roles and hashes.

Three observed actual models accepted both candidates with `APPROVED_WITH_CONSTRAINTS`; the adopted v3 state-bound validator reports consensus. This is fresh source integration/equivalence consensus, with no old votes carried. All twelve inherited runtime conditions remain verbatim and pending, alongside two additional exact-head admission conditions, for fourteen pending conditions. `delivery_conditions_clear=false` and `next_action=RUN_VERIFICATION` remain unchanged. No condition supplies `target_stage`; none is assigned here. Five prior reservations plus this one consume six of the authorized seven rounds; one authorized round remains unused.

The two additional admission conditions bind the exact head and tree to the independent-review receipt and require a fresh delta review after any head change; one also preserves the generated ADR index check. This archive does not adjudicate or retire those conditions. The board independently checked frozen integration-equivalence bytes and saved receipts, but its models did not rerun the suites. The record preserves failed setup/schema assumptions and the unqualified earlier image fixtures, without treating them as product rejection evidence or successful qualification. Initial fenced Anthropic feedback remains advisory as returned; the first three formal ballots were strict JSON and officially recorded unchanged.

The record's structured model identity evidence is noncryptographic. The publication companion and balloted v3 ledger have distinct digests. Publication and archival supply no new decision or human ratification, no unconditional source or delivery clearance, and no live backup, physical durability, native verifier/OpenBao/Docker, restore/recovery, initialization, cutover, release, deployment, credential issuance, account enrollment, access or network authority. Custody remains `NOT_READY`; CLI #429 and #417 remain open. Trusted pinned verifier same-group cleanup is not a general hostile-process or session-escape sandbox. All independent review, citation, receipt, readiness, platform review, current-head CI and merge gates remain required.

The [chair record](arb-record.md) has whole-file SHA-256
`f547e9b015a64b0037db5c89856caf27b15ca312c8ce34e3afce7affcbf88994`.

Its run id is `arb-verjson-cli-447-31c15db-20261202`. The publication-fence digest is `ce05d2bd391a735bab4e97d3668b27571e7576baa9722a9eb264a477d602693a`; the original balloted-slate digest is `863ad6649b0723f31d2cbdde536e5bf21544215154afd6fad6da272a3686d831`.
