---
date: 2026-11-30
id: 20261130T192946Z
refs: 1264
impact: patch
title: Apply the ARB's mandatory corrections to the GitLab wave 0 rehearsal
---

The GitLab wave 0 rehearsal plan and ADR 0258 now carry the corrections the
2026-11-30 ARB made mandatory before execution: the wave 0 set is
`agile-ai-manifesto`, `required-reviewers-rehearsal` and `scrm-schema`; every
`gitlab-wave0` suite runs in the hosted `docs` group; preflight stops on releases,
linked packages, LFS anywhere in reachable history and unreadable listings; creates
of the mirror service account and deploy keys are receipted and identity-bound;
§4 reads back every disabled feature; each sync is one atomic push that verify
compares against; and the owner's acceptance of the existing operator token is
recorded as a deviation with revocation at teardown.

The follow-up board on this change accepted any ref-neutral Renovate hold that #1264
records, moved the removal of the operator workspace after the token revocation and
the receipt, and made a deploy-key receipt write that fails stop §5.

Slate digests `911c101f02d112fb0d32cba6e2b3a782bc60d3669fbadd4800314f11574130d0`
and `6888e97feed89c1c84f28c5e6407c55ffa59c5df885b362befff0a491bc479bd`; each board
had one verified counted model, so no multi-model independence. No rehearsal step or
GitLab write was run. Part of #1264.
