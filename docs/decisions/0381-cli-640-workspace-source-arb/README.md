# 0381 — Archive the CLI Workspace setup source review

- **Date:** 2026-12-04
- **Status:** Archived under [ADR 0309](../0309-standing-archive-only-admission-lane/README.md).
- **Source:** [verjson-cli-cloud#640 chair artifact provenance](https://github.com/verJSON/verjson-cli-cloud/pull/640#issuecomment-7424654920).

The board accepted the reusable Google Workspace CLI setup source at
`dd7ffa7d5014916348c8ba1f6b542479b83f9646`: three actual GPT, Claude and Grok
ballots accepted all three candidates. The native run is
`arb-cli-cloud-pr640-source-dd7ffa7-20261204`; native validation confirms
consensus and the terminal run state. Served-model metadata is not cryptographic
provider attestation.

The [unchanged chair artifact](arb-record.md) has whole-file SHA-256
`acd7827b05ac3c1d68ffe2fc20537aa760061544c1f8aa184e682de3a95218d4`.
Its native slate digest is
`65c908f162ce4000628a6d8b861a8ccc807873c0611c8b147b6dd92d2be04d00`;
the publication fence digest is
`2323e92cd36217a66ff1556a5f1844c30e59ece83138f185d2b027b4fbd9e616`.
The private/unpublished fields inside the artifact retain its preparation state;
this archive does not rewrite that history.

The record preserves prior dissent and invalid responses, all twelve delivery
conditions, five exhausted review reservations, and the owner's exception only
for the original installer's missing pre-work publication evidence. It neither
backdates provenance nor grants an exception to review or platform protections.

Accepted source scope covers the existing integrity-checked gws installer,
explicitly unauthenticated manual setup status, and separation of Google
permission requests from the Infisical transport. Local credentials and CLI
status do not establish Workspace or tenant authority. Earlier ceremony hooks
remain outside the setupOauth side-effect ordering guarantee.

This archive records the existing decision without adopting new policy.
Protected source delivery, a separately dispatched major release, live Workspace
permission qualification and the remaining runtime conditions are separate
gates. The broader reusable provider work remains tracked by
[verjson-cli-cloud#640](https://github.com/verJSON/verjson-cli-cloud/pull/640);
publication does not claim app deployment or account provisioning.
