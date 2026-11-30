# Architecture Review Board record for PR #2321

**Run** `arb-dotgithub-2321-delivery-a16eff4a-20261130`
**Exact head** `a16eff4a57f6394427dc26228ca5931d0557024f`
**Standards and merge baseline** `5c222c6d1b38063ebee698a6dce69c01048f9ff5`
**Disposition** Approved for protected source admission for layered OCI verification in the private dedicated nonproduction Nexus route.
**Ledger slate SHA-256** `7cfdd0c97d3421aa0c95b5d9c6f9b70697b258836268db495a5e328e41801ec0`
**Canonical archive slate SHA-256** `80213b59af300383613ae011d3251883a5692183fada9d5b9703e1864766b54f`
**Verified citation packet SHA-256** `4646830c4b2b2a4f33fcfa261742a8c39c44e664591a56a377b5eca4d201e842`

## Scope and evidence

The scope is a private, separately credentialed nonproduction route for one single-platform OCI image. A protected signed subject binds its exact manifest and descriptors. The gateway verifies blob digest and size before visibility and when serving, confines reads to the committed route, and checks all staged objects before the existing freshness- and fence-guarded transaction. The legacy default limits still admit layerless images only. [Proposed ADR 0338](https://github.com/verJSON/.github/blob/a16eff4a57f6394427dc26228ca5931d0557024f/docs/decisions/0338-verify-layered-nexus-snapshot-images/README.md)

The exact earlier head `3d7b62fe171cb87391ae84da8591341c36d173eb` produced two ACCEPT votes and one Codex REVISE on slate `6f0ce9cb8df3f3bcd945584a02aff9b8c66838e43cc68ebb64cac1a5c0816f2a`. The prior board held admission because a private origin could remain in connection, header, or body processing after the deadline checked between reads. This fresh decision adjudicates that dissent on the new bytes. [Prior review baseline](https://github.com/verJSON/.github/pull/2321#issuecomment-7284719853)

The corrected source checks the remaining numeric IPv4 connection budget, then retains the connected socket and can shut it down at the deadline while request, headers and body are in progress. The same budget spans manifest and required blobs for staging or read, while the separate client-send deadline is unchanged. Gateway tests cover header and detached-socket read interruption, shared staging time and pre-connect expiry. A composed check with mocked HTTP and clock advanced a partial blob transfer to expiry, asserted the hold and checked response, spool, connection and slots were released. Source assertions and those offline checks establish modeled behavior. [Origin implementation](https://github.com/verJSON/.github/blob/a16eff4a57f6394427dc26228ca5931d0557024f/scripts/snapshot_oci_gateway.py#L92) · [Regression](https://github.com/verJSON/.github/blob/a16eff4a57f6394427dc26228ca5931d0557024f/scripts/snapshot_oci_gateway_test.py#L222)

All 22 exact-source gateway tests passed. The separately prepared adopter image and internal staging did not establish publication. The isolated hosted adopter observer failed in its issuer job and skipped preparation. Dedicated registry effect, independent reader pull, and repeat delivery remain separate unverified qualification steps. [Adopter observer](https://github.com/terptechpub/self-publish-ai-app/actions/runs/46463632112) · [Separate earlier layerless demonstration](https://github.com/verJSON/.github/issues/1954#issuecomment-7284376904)

## Board

Three required seats accepted the same slate. The runtime probe and assessment and ballot response metadata identified the Claude Code model as `claude-opus-5-5`. Codex and Cursor were required identity-gap seats under the adopted ledger v2. Their assessment and votes ran separately and lack verified served-model identity. Antigravity was callable without verified served-model identity and was not chartered. OpenCode was unavailable in the fresh probe. The chair did not vote.

- **claude on A1** The corrected head resolves the prior origin-timing dissent at source level. At a16eff4a:scripts/snapshot_oci_gateway.py:94, the gateway refuses to open an exchange after the deadline and caps the connect timeout by the remaining budget. The host must be a private numeric IPv4 address (:77), so DNS resolution cannot extend the budget. At :104-107, a Timer keeps the actual connected socket and shuts it down at the deadline. That covers the request, the response headers and the body reads, even after HTTPConnection detaches the socket. Continued partial progress cannot extend the budget, because each read re-caps idle time by the remaining budget (:109, :113, :120). ExitStack plus closing() cancel the watchdog and close the response and connection. OSError and HTTPException after the deadline map to PublicationHeld (:131-133). A single deadline spans the manifest and all staged blobs (:198-201) and the manifest plus the requested blob on read (:240-246). blob() still closes the spool and releases the slot in finally (:181-192). The tests at :222-276 cover interruption during headers and the body, including the detached-socket case. They also cover the shared staging budget shrinking (timeouts 5 then 1) and refusal to connect after expiry. The guarded SQLite publish at 5c222c6d:scripts/snapshot_publication.py:249 is unchanged and remains fail-closed. One residual risk is acceptable for this scope: the deadline is enforced by a cooperative daemon timer and is not a hard real-time guarantee, so a CPU-starved timer could fire late. This evidence is mocked and source-level. Live Nexus writes and pulls, repeated delivery, provider atomicity, production deployment and closure of #1954 are excluded rollout and qualification concerns, not source-admission blockers. Admission is limited to the private dedicated nonproduction Nexus route and does not authorize public exposure or merging.
- **codex on A1** The supplied exact-head source resolves the origin deadline blocker for protected source admission on the private dedicated nonproduction Nexus route. It refuses an expired exchange, bounds numeric IPv4 connect and idle time by the remaining budget, and uses an independent watchdog to shut down the retained socket during request, headers, or body I/O even after HTTPConnection detaches it. Staging shares one deadline across the manifest and every required blob, and committed reads share one across the manifest and requested blob. The modeled expiry checks support response, connection, spool, and slot cleanup, and the guarded SQLite commit remains intact. Normal protected checks still apply. Live registry writes, independent-reader pulls, repeated delivery, and production behavior remain rollout qualification risks outside this ballot. Issue closure is also outside scope. Evidence at a16eff4a57f6394427dc26228ca5931d0557024f is in scripts/snapshot_oci_gateway.py:94, :104, :130, :181, :198, :240 and scripts/snapshot_oci_gateway_test.py:222, :255, :271. The publication guard is in scripts/snapshot_publication.py:249 at 5c222c6d1b38063ebee698a6dce69c01048f9ff5.
- **cursor on A1** Exact head a16eff4a closes the prior origin-timing source-admission gate for private dedicated nonproduction Nexus only: _origin_remaining refuses expired budgets before connect; connect and idle timeouts are capped by remaining budget; a retained-socket Timer watchdog interrupts request, headers, and body even after HTTPConnection detaches the socket; check_staged and the reader path each share one monotonic deadline across manifest and required blobs; blob finally releases the transfer slot; the guarded SQLite publication path is unchanged. Deterministic regressions cover header/body interruption with cleanup, shared staging budget inheritance, and no new exchange after expiry, plus the cited hermetic partial-progress cleanup observation. This is modeled/mocked evidence, not hard real-time or live provider proof. Live deployment, hosted qualification, production, and #1954 closure remain excluded rollout risks outside this ballot.

The private round state revalidated the exact response digests and source citation packet. The existing JSON ballot contract retained verification scope, declared identity gaps, and decision unanimity. No schema change is indicated.

## Standards grounding
- status: grounded
- reason: null
- config_origin: installed
- config_provenance: installer-default
- source: verJSON/verjson-docs:governance/architecture-review-context.json@main
- config_sha: bb94a8c83eb48c4e84b46d4910a6394f598f2337
- manifest_sha256: a799da46f7667cf1917756fb17809f1367aa564b83df2a75965d87507e5e5e4e (resolver-manifest-v1)
- binding_sha256: 232b2911e2f5014556fbc1d86a10a9706753d25dcdf53af6e36dbdabf9bdb715 (resolver-binding-v1)
- canonical_complete: true
- note: Corrected origin-deadline review phase only. The shared maintainer GitHub identity attests publication timing. Per-agent GitHub identity and implementation-phase work-start timing are unverified.
- sources:
  - engineering-standards VerJSON/verjson-agents@7dc3fe98295b051896eef56ca5182410cd60ce14:CANON.md [git_commit, available]
  - code-style VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:agents/code-style.md [git_commit, available]
  - ci-tiers VerJSON/.github@5c222c6d1b38063ebee698a6dce69c01048f9ff5:docs/ci-workflow-tiers.md [git_commit, available]
  - node-workflows VerJSON/.github@5c222c6d1b38063ebee698a6dce69c01048f9ff5:docs/node-workflows.md [git_commit, available]
  - protected-reviews VerJSON/.github@5c222c6d1b38063ebee698a6dce69c01048f9ff5:docs/ruleset-conformance.md [git_commit, available]
  - merge-admission-decision VerJSON/.github@5c222c6d1b38063ebee698a6dce69c01048f9ff5:docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt/README.md [git_commit, available]
  - merge-admission-runbook VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:agents/merge-admission.md [git_commit, available]
  - delivery-workflow VerJSON/verjson-agents@7dc3fe98295b051896eef56ca5182410cd60ce14:rules/workflow.md [git_commit, available]
  - infrastructure-overview VerJSON/.github@5c222c6d1b38063ebee698a6dce69c01048f9ff5:docs/infrastructure/README.md [git_commit, available]
  - runner-routing VerJSON/.github@5c222c6d1b38063ebee698a6dce69c01048f9ff5:docs/runner-routing.md [git_commit, available]
  - runner-lanes-decision VerJSON/.github@5c222c6d1b38063ebee698a6dce69c01048f9ff5:docs/decisions/0040-runner-lanes-and-admission-axes/README.md [git_commit, available]
  - platform-composition VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:architecture/platform-composition.md [git_commit, available]
  - capability-catalog VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:catalog/packages.md [git_commit, available]
  - security-practices VerJSON/verjson-agents@7dc3fe98295b051896eef56ca5182410cd60ce14:rules/security.md [git_commit, available]
  - security-policy VerJSON/.github@5c222c6d1b38063ebee698a6dce69c01048f9ff5:SECURITY.md [git_commit, available]
  - dependency-principles VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:architecture/dependency-principles.md [git_commit, available]
  - ownership-boundaries VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:architecture/ownership-boundaries.md [git_commit, available]
  - decision-placement VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:governance/decision-placement.md [git_commit, available]
  - agent-message-contracts-decision VerJSON/verjson-agents@7dc3fe98295b051896eef56ca5182410cd60ce14:docs/decisions/0036-versioned-schema-contracts-for-agent-messages/README.md [git_commit, available]
  - agent-message-contracts-adoption VerJSON/verjson-agents@7dc3fe98295b051896eef56ca5182410cd60ce14:contracts/agent-messages/adoption.json [git_commit, available]
  - agile-ai-manifesto VerJSON/agile-ai-manifesto@15d91cb19be0b3889165b7a7ca7bb905afbcd831:public/index.html [git_commit, available]
  - tda-review-guide VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:governance/technical-design-authority.md [git_commit, available]
- gaps: none

The [review-phase baseline](https://github.com/verJSON/.github/pull/2321#issuecomment-7284953342) was verified against its unedited publication. The shared maintainer account establishes GitHub publication timing. Implementation-phase start timing and per-agent GitHub identities remain unverified.

## Canonical archive slate

```canonical-slate-json
{"approval_scope":"protected source admission for single-platform layered OCI private dedicated nonproduction Nexus qualification","base_sha":"5c222c6d1b38063ebee698a6dce69c01048f9ff5","board_status":"APPROVED","citation_packet_sha256":"4646830c4b2b2a4f33fcfa261742a8c39c44e664591a56a377b5eca4d201e842","head_sha":"a16eff4a57f6394427dc26228ca5931d0557024f","ledger_schema_version":2,"ledger_slate_sha256":"7cfdd0c97d3421aa0c95b5d9c6f9b70697b258836268db495a5e328e41801ec0","policy_catalog_sha":"bb94a8c83eb48c4e84b46d4910a6394f598f2337","policy_source_shas":["15d91cb19be0b3889165b7a7ca7bb905afbcd831","5c222c6d1b38063ebee698a6dce69c01048f9ff5","7dc3fe98295b051896eef56ca5182410cd60ce14","bb94a8c83eb48c4e84b46d4910a6394f598f2337"],"run_id":"arb-dotgithub-2321-delivery-a16eff4a-20261130","supersedes_review_head":"3d7b62fe171cb87391ae84da8591341c36d173eb","supersedes_review_slate_sha256":"6f0ce9cb8df3f3bcd945584a02aff9b8c66838e43cc68ebb64cac1a5c0816f2a","target":"verJSON/.github#2321","votes":{"claude":"ACCEPT","codex":"ACCEPT","cursor":"ACCEPT"}}
```
