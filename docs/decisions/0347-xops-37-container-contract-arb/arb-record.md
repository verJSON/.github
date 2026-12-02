# Container candidate contract for Extreme Operations PR 37

Run `arb-xops-37-2387666-20261202-r1` reviewed `2387666d917dc65efcb0aa6e412a7e6fa3639844` against `50754c07b69614b722b11a90c371b6bdada9b65a`. The canonical contract is VerJSON/.github at `ec490eed834663355df7e85fd7310e70c8a9dca7`. Issue 36 covers hosted PR validation and publication on an ordinary push to main.

## Decision

XOPS-37 received 3 ACCEPT votes on revision 1. The v3 validator returned `APPROVED`, `board_consensus=true`, `run_state_verified=true` and `delivery_conditions_clear=false`. The repository owner and existing controls govern delivery.

## Canonical slate

```canonical-slate-json
{"balloted_slate_sha256":"5a4abc2db0f13055e865395baa92b13a7c05bb7bf35d9c36e79dbe665c772b46","base":"50754c07b69614b722b11a90c371b6bdada9b65a","board_consensus":true,"candidate_id":"XOPS-37","canonical_contract":"ec490eed834663355df7e85fd7310e70c8a9dca7","decisions":{"claude-opus-5-5":"ACCEPT","gpt-6.2-astra":"ACCEPT","grok-4.7-build":"ACCEPT"},"delta_sha256":"12ba15060cfa832624592c4bca6bb186b6087944473f2c14d2605ec8edcba122","head":"2387666d917dc65efcb0aa6e412a7e6fa3639844","issue":36,"ledger_sha256":"c34a34264dcfc9af7c51ea41f68faef96b26cdfdd35938047d0424d39585da5d","pull_request":37,"repository":"VerJSON/extreme-operations-dot-ai","revision":1,"run_id":"arb-xops-37-2387666-20261202-r1","run_state_verified":true,"validator_status":"APPROVED"}
```

Gate R fence SHA-256 `d4d166836b91ca2cc611afbbfc88e14ac14533cbf5b9d60cfc1e6de6145ea9c0`. Balloted charter and slate SHA-256 `5a4abc2db0f13055e865395baa92b13a7c05bb7bf35d9c36e79dbe665c772b46`. The first digest authenticates the exact fence bytes against a separately supplied digest; the second identifies the revision circulated to the members.

## Technical evidence

The original reusable workflow rejected both the supplied smoke input and optional submodule secret. The new caller, generated contract test, manifest validator and registry destination helper reproduced byte for byte from the canonical generator. Builder identity matches the publishing workflow, and all five helper digests match their pinned blobs. The tracked caller permissions, event gates and secret mappings are unchanged. The old and new canonical publication workflows specify seven- and ninety-day artifact retention. Package retention is unchanged.

The existing optional secret mapping now works on trusted main publication. If configured, GitHub forwards the secret to the reusable workflow even when checkout is skipped. The acquisition job verifies the gitlink helper digest, which bounds normalized lock links to committed gitlinks, checks every declared submodule URL against the repository owner, and confirms the admitted commits. Its optional nonpersistent checkout fetches all top-level submodules and chooses the forwarded token or job token. The current lockfile produced an empty proof. Future gitlinks require review of the full top-level set. No secret value or presence was examined.

## Independent votes and conditions

**gpt-6.2-astra** — ACCEPT. At 2387666, all four generated files match canonical output; inputs, secrets, helper digests and builder identity align. PR validation is read-only; publication writes remain main-push-only. Permissions and 7/90-day artifact retention are unchanged. No implementation blocker. Raw ballot SHA-256 `6b9e6fd9a2fc2b701ac3cd284d8be539003b8f9a91530549af84cdde0de2d989`.

- Protected delivery. Local digest checks do not establish hosted execution. Require exact-head protected CI and review; obtain hosted evidence for all five helper digests and verify ordinary main-push publication and provenance. Owner decides delivery.

- Main publication. Empty proof skips checkout, not forwarding of configured SUBMODULES_TOKEN. Future checkout fetches all top-level submodules; confirmation covers only npm-admitted pins. Before activating checkout, review every top-level repository, owner-scoped HTTPS URL, pin and credential scope. Retain read-only job-token fallback and disabled credential persistence.

**claude-opus-5-5** — ACCEPT. No defect found. Both reusable workflows, both contract-ref inputs, and builderIdentity use ec490ee. Every forwarded input and secret is declared. Permissions, events, secret map and 7/90-day artifact retention are unchanged. Known conditions: hosted CI, review and main-push publication are pending; the lock proof is empty. Raw ballot SHA-256 `f720ae75e09c6749ec59574a2bef1107676482709404a22f22d8696235c04d99`.

- publish job, main push. Known condition: SUBMODULES_TOKEN is forwarded whenever it is configured, even though checkout is skipped. Owner confirms intended secret presence; no new credential.

- future npm gitlinks. Known condition: submodules:true fetches every top-level submodule, but only admitted paths are confirmed. Review repos, pins and token use when links are added.

- hosted execution. Known condition: local checks do not prove the hosted jobs verify the five helper digests. Protected PR validation, then ordinary main-push publication.

**grok-4.7-build** — ACCEPT. Head 2387666 matches contract ec490eed for both jobs, builder identity, and the acquisition digest. Permissions, main-only routing, smoke=false, and 7/90-day artifact retention are unchanged. No defect. Empty proof skips checkout; the now-valid optional secret map is separate from gated token use. Hosted checks remain pending. Alignment only; owner decides delivery. Raw ballot SHA-256 `9f7eb6947ba931468b87ad7e39871417e66a199ee936d409ada8e4bf59262245`.

- main publish secret map. Known condition: configured SUBMODULES_TOKEN is forwarded even when empty proof skips checkout. Presence was not inspected; no new credential. Keep it main-only and optional. Do not infer absence. Review any later scope change.

- gitlink checkout versus admitted proof. Known condition: future admitted links make submodules:true fetch every top-level submodule; confirm checks only admitted SHAs after the owner HTTPS guard. Review future repos, pins, and credential use. No platform policy in this PR.

- admission and publication. Local digest checks do not prove hosted recomputation of all five helpers or publication. Protect this exact head, then run ordinary main-push verification. Issue 36 stays open. No retention change.

## Evidence limits and post-verdict delta

Local source, schema and regeneration checks support the exact-head decision. Hosted PR validation, platform admission, and main-push publication require their own evidence. After the verdict, at 2026-12-02T01:15:08.995258+00:00, the reviewer verified the unchanged local worktree, index, live PR head/base, all changed-file bytes and a fresh rerun of the focused contract and canonical regeneration proof. The delta was empty. No additional ballot was cast for this check. Delta receipt SHA-256 `12ba15060cfa832624592c4bca6bb186b6087944473f2c14d2605ec8edcba122`.

## Review provenance

The adopted v3 communication-contract manifest is `e9125975a81edfb70371d6604bcb9ac9fa6b76b6f61b48c39c87242302984e75`. Each counted member returned the named model in a fresh probe, independent source review, and ballot via response metadata from a source-qualified adapter. This identity is noncryptographic. The shared packet was checked against both consumer commits and both canonical commits. Packet SHA-256 `347e1e196bc1bbc3a0e2a4de4a700bc23ae5ff9a5de3961cc62612477dd391cf`; validation report SHA-256 `2bc1b1d34e7454aae20837cfa5a8f996d41a3faf2fbef2ee194bf736f37be13c`. Independent member responses, raw ballots and the SQLite state are private. The charter used unanimous approval and reserved three rounds. The ledger preserved technical and delivery conditions separately and recorded dissent; no communication-contract change is indicated.

## Standards grounding
- status: verified
- reason: work_start_baseline
- config_origin: installed
- config_provenance: installer-default
- source: verJSON/verjson-docs:governance/architecture-review-context.json@main
- config_sha: bb94a8c83eb48c4e84b46d4910a6394f598f2337
- manifest_sha256: d2ef658ef97dd6478e9cc7b4f6e845c470b16480482d4ba849212561b516f51b (resolver-manifest-v1)
- binding_sha256: 46517561ada2c343832fa74502f23b0dec5e92b69b6552342486a1454fbcd03f (resolver-binding-v1)
- canonical_complete: true
- baseline_eligible: true
- eligibility_reason: work_start_baseline
- work_started_at: 2026-12-02T00:58:55Z
- baseline_observed_at: 2026-12-02T00:57:36Z
- sources:
  - engineering-standards VerJSON/verjson-agents@7dc3fe98295b051896eef56ca5182410cd60ce14:CANON.md [git_commit, available]
  - code-style VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:agents/code-style.md [git_commit, available]
  - ci-tiers VerJSON/.github@ec490eed834663355df7e85fd7310e70c8a9dca7:docs/ci-workflow-tiers.md [git_commit, available]
  - node-workflows VerJSON/.github@ec490eed834663355df7e85fd7310e70c8a9dca7:docs/node-workflows.md [git_commit, available]
  - protected-reviews VerJSON/.github@ec490eed834663355df7e85fd7310e70c8a9dca7:docs/ruleset-conformance.md [git_commit, available]
  - merge-admission-decision VerJSON/.github@ec490eed834663355df7e85fd7310e70c8a9dca7:docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt/README.md [git_commit, available]
  - merge-admission-runbook VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:agents/merge-admission.md [git_commit, available]
  - delivery-workflow VerJSON/verjson-agents@7dc3fe98295b051896eef56ca5182410cd60ce14:rules/workflow.md [git_commit, available]
  - infrastructure-overview VerJSON/.github@ec490eed834663355df7e85fd7310e70c8a9dca7:docs/infrastructure/README.md [git_commit, available]
  - runner-routing VerJSON/.github@ec490eed834663355df7e85fd7310e70c8a9dca7:docs/runner-routing.md [git_commit, available]
  - runner-lanes-decision VerJSON/.github@ec490eed834663355df7e85fd7310e70c8a9dca7:docs/decisions/0040-runner-lanes-and-admission-axes/README.md [git_commit, available]
  - platform-composition VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:architecture/platform-composition.md [git_commit, available]
  - capability-catalog VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:catalog/packages.md [git_commit, available]
  - security-practices VerJSON/verjson-agents@7dc3fe98295b051896eef56ca5182410cd60ce14:rules/security.md [git_commit, available]
  - security-policy VerJSON/.github@ec490eed834663355df7e85fd7310e70c8a9dca7:SECURITY.md [git_commit, available]
  - dependency-principles VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:architecture/dependency-principles.md [git_commit, available]
  - ownership-boundaries VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:architecture/ownership-boundaries.md [git_commit, available]
  - decision-placement VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:governance/decision-placement.md [git_commit, available]
  - agent-message-contracts-decision VerJSON/verjson-agents@7dc3fe98295b051896eef56ca5182410cd60ce14:docs/decisions/0036-versioned-schema-contracts-for-agent-messages/README.md [git_commit, available]
  - agent-message-contracts-adoption VerJSON/verjson-agents@7dc3fe98295b051896eef56ca5182410cd60ce14:contracts/agent-messages/adoption.json [git_commit, available]
  - agile-ai-manifesto VerJSON/agile-ai-manifesto@15d91cb19be0b3889165b7a7ca7bb905afbcd831:public/index.html [git_commit, available]
  - tda-review-guide VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:governance/technical-design-authority.md [git_commit, available]
- gaps: none

The shared-account issue 36 work-start marker was published by pyousefi at 2026-12-02T00:58:55Z. It attests the time of publication, without per-agent identity attestation. https://github.com/verJSON/extreme-operations-dot-ai/issues/36#issuecomment-7331178789

## Post-decision clarification of the main-push secret condition

The original ballot, verdict, validator report, reviewed commit, and canonical fence above are frozen. The original whole-file SHA-256 was `ec3ab91cb033a7a6d1091858ff178380cfc0c55e26896d03bc7ef5797042c7e6`. This supplement records a delivery-condition interpretation that the original Claude member supplied after the decision.

The PM reported a complete metadata-only inventory of zero repository secrets and thirteen organization secrets available to this repository, including `SUBMODULES_TOKEN`. No secret values were read and no credential or grant was added. The existing main caller already maps this configured secret. The new reusable workflow accepts that mapping. On an ordinary main publication GitHub supplies the secret at the reusable-call boundary, while the current empty gitlink proof skips checkout. Actual hosted execution remains to be verified.

The owner delegated technical PM decisions and treats validated board consensus as ratification. Under that delegation the PM elects to preserve the existing route on this exact head. The PM’s publication of this version records its decision. The original Claude member, identified by the response model `claude-opus-5-5`, interpreted its condition as `discharged_under_delegation` on those facts. No individual human confirmation of this particular secret is claimed. This interpretation introduced no new ballot and leaves the historical validator’s delivery-condition status intact.

Protected hosted PR validation, hosted evidence for the five helper digests, and ordinary main-push publication and provenance remain outstanding. Any future gitlink activation requires review of the complete top-level repository set, pins and credential use. Claude also advised revisiting the board if a later change alters credential scope, forwarding, the reusable pin or actual credentialed checkout. That advice concerns a future change outside this approval.

Private clarification evidence: PM metadata and delegation statement SHA-256 `11d553c9cd1675cf5a8f1a0507233377fd9e9df27bb0da9d33738d9ebf2206ec`; received Claude response envelope SHA-256 `ece4e58cfe65fe8121b5d83d60690c7821b141d44679a3955b4ce93541549621`; original response-text SHA-256 `d9e543353472ba401f7f2683ad764337594247feb8a4faa39eb70c118eca7faf`.
