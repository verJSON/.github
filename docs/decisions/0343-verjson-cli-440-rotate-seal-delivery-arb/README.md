# 0343 — Archive the verjson-cli#440 rotate-seal delivery board

- **Date:** 2026-12-01
- **Status:** Accepted design; merge held at this head for CAKEY, HOLDREC and DOCS
- **Related:** [verJSON/verjson-cli#440](https://github.com/verJSON/verjson-cli/pull/440), [verJSON/verjson-cli#431](https://github.com/verJSON/verjson-cli/issues/431) (slice C3), [ADR 0333](../0333-verjson-cli-439-unsealer-transit-delivery-arb/README.md)
- **PR reviewed:** [verjson-cli#440 at aadc6257](https://github.com/verJSON/verjson-cli/pull/440/commits/aadc62576706aafab7cde0a66aa89cea930554ef)
- **Run:** `arb-verjson-cli-pr440-aadc625767-20261201-01`
- **Chair artifact SHA-256:** `54772efa242f6f213c8fe4f3f549f2df2570de9d8539a21ff3f3b9954350ba81`
- **Canonical slate SHA-256:** `904d58b6cc2f0403ffa3ba2819fa15ecf435fcd3f6f22ba9cb5e521374e84393`
- **Source attestation:** [Chair record on verjson-cli#440](https://github.com/verJSON/verjson-cli/pull/440#issuecomment-7296735242)
- **Admission:** archive-only lane ([ADR 0309](../0309-standing-archive-only-admission-lane/README.md))

The [board record](arb-record.md) preserves the exact-head verdict on slice C3
(`rotate-seal.sh`, ADR 0046 of verjson-cli): the design is accepted, and merge at
`aadc625` was refused until the CAKEY, HOLDREC and DOCS defects were fixed. The
[delta board](../0344-verjson-cli-440-rotate-seal-delta-arb/README.md) reviewed the
corrected head. This README records no new decision. The counted board was a single
verified model, so the approval shows no independent models agreeing.
