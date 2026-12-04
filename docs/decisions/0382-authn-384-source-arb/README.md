# 0382 — Archive the authn PostgreSQL boundary source review

- **Date:** 2026-12-04
- **Status:** Archived under [ADR 0309](../0309-standing-archive-only-admission-lane/README.md).
- **Source:** [verjson-authn#384 chair artifact provenance](https://github.com/verJSON/verjson-authn/pull/384#issuecomment-7424926276).

The board accepted the authn source at
`4cf82f7b53d95042f285cbacb59ef8a8f14a6145` in run
`arb-authn384-source-r1`: three actual GPT, Claude and Grok ballots accepted all
three candidates. Native validation confirms full-slate consensus and terminal
run state, with seven delivery conditions retained unchanged.

The [unchanged chair artifact](arb-record.md) has whole-file SHA-256
`865ed976018dccfc7132f82f908f4d5a604f7cf6f2b76e36755ef37f0cab1c5a`.
Its native slate digest is
`0cbc3602aa38dd8fda06d4528d577ef76533296aa3095def57a66e5e557edee4`;
its canonical publication fence digest is
`160c4c2b2c815e74bf3d322ecacb67b9e66d02c1db11dde7914b658f9d6add43`.
Historical private staging fields remain unchanged; publication does not rewrite
the preparation state or the earlier probe failures and usage supplements.

Accepted source scope covers the optional PostgreSQL dependency boundary,
canonical identity-contracts consumer adaptation, and genuine artifact/full-suite
qualification. It adds no production principal inference or issuance authority.
Served-model metadata and unsigned upstream source-to-artifact consistency are
not cryptographic attestation.

The exact-head saved floor witness is author evidence. Root rehashed its log and
all sixteen changed source files, without independently rerunning the floor suite
or observing the installed version. Actual hosted admission remains separate;
draft-skipped checks do not prove execution. Registry metadata and a clean
registry consumer, plus supported-floor qualification against the future release
head, remain later release gates. The reviewer's nonblocking README wording note
is retained as later documentation work.

This archive records the existing decision and its conditions; it creates no new
policy or exception. Protected source delivery, an authorized dispatched release,
runtime qualification and accounts deployment remain unfinished. Production
identity issuance holds are unchanged. Source work remains tracked in
[authn#381](https://github.com/verJSON/verjson-authn/issues/381) and
[PR #384](https://github.com/verJSON/verjson-authn/pull/384).
