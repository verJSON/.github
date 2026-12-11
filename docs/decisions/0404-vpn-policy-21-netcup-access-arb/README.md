# 0404 — Archive the ARB chair record for verjson-vpn-policy PR #21, netcup access for the purebrain group (run arb-vpn21-r3)

- **Date:** 2026-12-11
- **Status:** Archived under [ADR 0309](../0309-standing-archive-only-admission-lane/README.md).
- **Source:** [Published chair record](https://github.com/verJSON/verjson-vpn-policy/pull/21#issuecomment-7608559133), published unedited at 2026-12-11T03:17:57Z.

This archive preserves the completed board's merge adjudication of [verjson-vpn-policy #21](https://github.com/verJSON/verjson-vpn-policy/pull/21) at `3a88f850cf524f2fddaa52c8647960f4957c8f87`. That PR adds the managed rule `purebrain-verjson-netcup`, which grants the `purebrain` access group tcp 22 and 443 to `verjson-netcup` and expires on 2027-02-09.

Run `arb-vpn21-r3` (ledger v3, unanimous) concludes `arb-vpn21-r1` after the r1 and r2 change requests were resolved. Its two verified members, claude-opus-5-5 and claude-sonnet-5-5, accepted every candidate. The board is single-provider, and the record discloses that under verjson-agents ADR 0046. The v3 validator verified consensus and saved run state. The owner's decision 6 confirmation and decision 4 agreement are on the source PR.

This record does not establish live NetBird state, an applied policy, or deployment. Applying the rule still needs the ADR 0003 operator-run apply, the owner's invariant 11 confirmation on the apply log, and a second apply after the destination group exists. This archive adds no decision, credential, deployment, policy change or hold-clearance authority, and it does not promote its source.

The [chair record](arb-record.md) has whole-file SHA-256
`0f0754c1c8f5bb835c2cd016754f9d794867f85a96042034b97098dc96bbea3f`.
