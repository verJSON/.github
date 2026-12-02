# OpenBao #429: online snapshot and isolated recovery design

Run `arb-openbao-429-design-0bc015e-20261202` approved a bounded implementation contract, using CLI `0bc015ee39f01e45af3015049d7c40b1a4f608a8`, organization catalog and verjson-docs `bb94a8c83eb48c4e84b46d4910a6394f598f2337`, and OpenBao 2.7.3 release `0439ef5812538733afb277b4445a54706edc1db7` as immutable inputs. This is a design review, not review of a future implementation head. **#429 and #417 remain OPEN; migration and live recovery are not qualified by this decision.**

## Decision and canonical slate

All three frontier members ACCEPT all four candidates on revision 3. The adopted v3 validator reports `APPROVED`, `board_consensus=true` and `run_state_verified=true`. Its `delivery_conditions_clear=true` means no pending structured ledger condition; the explicit external prerequisites below remain mandatory. No implementation, host mutation, credential issuance, root/agent bootstrap, listener change, deployment or destructive restore is authorized by this review. The owner retains ratification of enterprise standards; the referenced OpenBao ADRs remain Proposed.

```canonical-slate-json
{"balloted_slate_sha256":"05f7aa21d9f76ed1ca2c7a5c7e27feda90ad8e663bedb64384b3b69239b5d179","board_consensus":true,"candidates":["D-1","D-2","D-3","D-4"],"decisions":{"claude-opus-5-5":"ACCEPT D-1/D-2/D-3/D-4","gpt-6.2-astra":"ACCEPT D-1/D-2/D-3/D-4","grok-4.7-build":"ACCEPT D-1/D-2/D-3/D-4"},"head":"0bc015ee39f01e45af3015049d7c40b1a4f608a8","implementation_reviewed":false,"issue":429,"ledger_sha256":"dd3db6580cfcd6fd308694ecf55f436104334d7464ea414dad55448974f296b7","repository":"verJSON/verjson-cli","review_kind":"design_only","revision":3,"round":3,"run_id":"arb-openbao-429-design-0bc015e-20261202","run_state_verified":true,"source_reference_sha256":"aef1d00cd0a095ad9169cb69a8b8074114fe8091dce3b3024c2f264a29202f79","validator_status":"APPROVED"}
```

Canonical fence-content SHA-256 `a690ae721ebe2cc6a192b93490889312cd4883d5ca00405575398e1e3ff9d131` hashes exactly the single-line JSON, without newline or Markdown delimiters. Actual balloted charter/slate SHA-256 `05f7aa21d9f76ed1ca2c7a5c7e27feda90ad8e663bedb64384b3b69239b5d179` is separate. The full digest-bound charter and ledgers are retained privately for implementation review.

## Accepted implementation contract

**D-1 — Online capture, encryption and authority.** Render one standalone snapshot procedure with a dedicated service/timer for both main and unsealer, separate from the existing quiesced archive. Reuse the digest-pinned Bao image at `src/secrets/openbao-server.ts:19` and stdin-token pattern at `src/secrets/unsealer/scripts.ts:425`; do not install a new host Bao. The ephemeral helper is uid 0, read-only, capability-dropped and no-new-privileges, joins only the inspected running source container network namespace, and uses loopback. Its only writable mount is a fresh root-owned 0700 symlink-free tmpfs stage. Check the existing swap-off invariant (`openbao-host-check.ts:37`), capacity, duration, lifecycle lock and target identity before capture. Never stop OpenBao, copy its Raft volume or use its persistent container layer.

Pinned `operator_raft_snapshot_save.go:83` opens a filename with create/write/truncate; `-` is not a stdout convention. Supply a fresh absent regular filename, then require successful close, one link, nonempty bounded output. Plaintext and ciphertext creation stay on verified tmpfs until checksum-pinned age exits successfully. Only encrypted output may then enter bounded persistent retry storage or leave the host. Systemd-owned cleanup, signal handling and next-run refusal checks bound interrupted stages; shell traps alone do not cover SIGKILL or power loss. Age private identities never reside on either backup source. Configure exactly three distinct enrolled member recipients: **any one age identity decrypts**, unlike the unsealer's separate 2-of-3 Shamir control.

Each source needs independently verified fresh, non-periodic, nonrenewable, snapshot-read-only authority without default policy, sudo, restore, KV, issuance or seal grants. Scope/expiry/issuer evidence must be real, not merely a policy name or TTL claim; obey the issuer's existing tighter limits. Read credentials only from checked custody outside the render/backups, disable tracing/auto-export first and pass tokens on stdin, never argv or logs. The 768-hour periodic seal token is not a snapshot credential. Missing unsealer snapshot authority refuses; this design adds no issuer machinery.

**D-2 — Durable create-only offhost object and recoverable receipt.** Choose one fixed SSH forced-command Python-stdlib receiver on an approved destination independent of both source hosts. Each source has a distinct enrolled upload key; administrator-owned restrictions disable shell, PTY, forwarding and user rc. The forced command fixes source role/namespace server-side and rejects mismatching manifests, arbitrary paths/options and all read/rename/delete/overwrite operations for uploaders. Strict pinned host-key checking has no TOFU or fallback.

The receiver measures the bounded ciphertext and constructs its own record: object ID, ciphertext digest/length, authenticated source role/namespace and receiver timestamp. Length-delimited receiver metadata, manifest and ciphertext form **one immutable framed object and one publication commit**. An exclusive no-follow partial is validated, fsynced and closed; an exclusive same-filesystem link publishes without replacement, then the directory is fsynced before the exact ID/digest/length acknowledgement. The embedded timestamp is not falsely presented as a post-fsync instant. Collision never alters retained bytes. Torn input, encryption/close/fsync failure, missing/mismatched ACK or lost ACK is nonzero/unknown, never a success marker. Bound local encrypted retry storage; retention/deletion remains separately owned.

A distinct separately enrolled read-only retrieval identity recovers the receiver record and object over the pinned offhost origin after loss of **both** source hosts. Restore verifies enrolled receiver/namespace/source policy, measured bytes, manifest and externally verified replay bindings. The receiver must frame its own record so client bytes cannot impersonate it. Provenance comes from this authenticated protected origin, not an untrusted in-object self-hash. Sender-local ACK copies are advisory and unnecessary for DR. No second metadata publication is introduced. The destination, keys and retrieval custody are not selected or enrolled by this board.

**D-3 — Complete typed revocation replay or refusal.** #429 implements a bounded consumer/validator/fail-closed adapter, not a generic authorization control plane. The required external integrations are the **verjson-access OpenBao revocation coverage export** and a separately qualified **unsealer rotation/root/manual-channel export**, accountable to CLI/Access PM. Neither exists or is qualified in this checkout. Existing SQL replay at `src/secrets/change-scripts.ts:519` and HMAC audit bodies are not substitutes.

A trusted bundle must bind source role/cluster/epoch, snapshot/object identities and digests, a conservative pre-snapshot lower fence **including unresolved earlier intents**, ordered unique events, a closed cutoff and authentic producer/coverage evidence. Signatures and hash chains prove integrity, not coverage. Historical inventory covers every writer and every authority reduction, including root/manual/emergency paths, policies/groups/aliases, role/entity deletion or narrowing and auth-method disable. A class must be covered, proved inactive throughout the interval, or treated as unsupported and NOT COMPLETE; omission proves nothing. Unsealer previous/pending seal-token and root revocations require offhost coverage, not a lost host-local rotation journal. Missing coverage keeps its restored transit endpoint and the main allowlist closed.

The only replay operations are entity-ID disable with GET verification, mount/role-bound AppRole SecretID-accessor destruction, and token-accessor revocation/lookup. Exact routes/handlers are checked against release `0439ef5`: `identity/entity/id/<id>`, `auth/<mount>/role/<role>/secret-id-accessor/destroy`, and `auth/token/revoke-accessor` with their bounded lookup profiles. Strict typed selectors and fixed endpoint profiles reject client-supplied URLs, unknown kinds/fields/targets and wildcard/root shortcuts. An absent accessor is not uniformly idempotent across the pinned handlers. Generic 403/404, permission denial, transport failure or unknown outcome never proves absence; actual pinned-provider authorization and final-state/error profiles must qualify every accepted case. No blanket invalidation/revoke-all is approved.

Before recovered traffic, an enforced old-writer fence accounts for in-flight intents and remains held through final export, replay/readback and verified recovered-authority handoff. A timestamp alone races. A drill never opens ingress or takes production authority. Restore overwrites the auth store: the fresh-init token is not assumed valid afterwards. A **separately approved, provider-qualified custodian ceremony** must establish a fresh exact-scope grant in the recovered realm. #429 consumes/checks that grant; it does not issue root/agent credentials or enable generate-root. The disabled unauthenticated generate-root setting is at `src/secrets/openbao-server.ts:59`. Missing producer, scope, fence, cutoff, readback or recovered-realm grant means refusal and no live recovery qualification.

**D-4 — Executable isolated restore and evidence.** Follow accepted ADR 0039 and `tests/secrets-scripts.test.ts:27`: ship tested executable operator scripts, with generated documentation describing them. Verify fresh target identity, snapshot binding and network isolation **before startup/decryption/restore** so restored lease and rotation managers cannot contact managed databases, consumers or observability. Decrypt only on verified swap-free tmpfs. Main restore requires the original transit seal/key context, documented fresh initialization, forced snapshot restore and original recovery custody; force bypasses key consistency, not encryption. Unsealer restore requires its original Shamir shares followed by a main auto-unseal rehearsal. A main-only drill does not qualify loss of the unsealer.

A separately authorized temporary transit credential/allowlist route is the sole main-drill exception, time-boxed and recorded; do not silently extend production seal-token custody to the drill. Verify route/credential cleanup even on failure. Only the exact drill target may be destroyed; identity or cleanup uncertainty escalates/quarantines without production mutation. Test locks, policy/TTL refusal, tmpfs/swap/links/capacity, partial capture/encryption, collisions/torn publication/fsync/ACK loss, signals, invalid exports/gaps/pending fences/wrong targets/unsupported classes, failed replay with ingress closed and cleanup uncertainty. PATH stubs are modeled behavior, not proof of durable storage, route isolation or live recovery.

## Reuse and alternatives

Reuse the pinned image, strict options/outside-render custody, root ancestry checks, lifecycle locks, rendered units and behavioral fixture conventions. The current `backup.sh` deliberately excludes Bao Raft and cannot implement this requirement. The GitHub placement journal (`src/github-app/journal.ts:60`) allows sequence gaps and is local/domain-specific; it does not establish OpenBao all-channel coverage. Plain scp/rsync permit replacement; versioning/no-delete is not create-only. No generic provider abstraction, object-store/R2 locking or new backup product is needed or authorized. A small fixed receiver is the chosen bounded integration contract; real destination qualification remains outstanding.

## Actual live-use blockers

- Independent destination, strict host-key/upload/read-only retrieval enrollment, receipt custody and real create-only/durability/ACK-loss proof.
- Three-member age enrollment/escrow, checksum-pinned tooling, both source-specific bounded snapshot grants and verifier enrollment, without changing existing issuer/custody restrictions.
- Qualified all-class/all-channel exports for both sources, including unsealer seal/root revocations and a complete fenced handoff; integrity-only or first-bootstrap evidence is insufficient for future coverage.
- Separately approved recovered-realm authorization ceremony, actual pinned-provider endpoint/seal-sequence tests and representative offhost retrieval plus isolated main/unsealer/auto-unseal/replay drills with measured cleanup proof.

These remain blockers even when bounded implementation tests pass. A future sensitive implementation needs its versioned ADR, independent code review and normal protected delivery gates. No source review or mock result closes #429/#417 or authorizes migration.

## Verification and board history

**Claim:** The four bounded architecture candidates reached validated advisory consensus; no implementation or runtime success is claimed.

**Evidence:** `review_rounds.py submit` and `validate_ledger.py ledger.json --state run.sqlite --format json` verify the final ballots/state. `check_review_packet.py` verifies native Git citation coverage at final packet SHA-256 `e926ba7c49dcea214d64496cc5bf640f7cc928c9b29a7203a09e4d2c028a9bde`. Supplementary release Go/API excerpts were fetched at exact commit and their Git blob identities recomputed manually; they are not falsely included in the native packet check. Ledger SHA-256 `dd3db6580cfcd6fd308694ecf55f436104334d7464ea414dad55448974f296b7`; validation SHA-256 `617a6326c463b35b3ae2666451c1c9754cf454d6b4dadebb9e9b6953eda23c2a`; source-reference receipt `aef1d00cd0a095ad9169cb69a8b8074114fe8091dce3b3024c2f264a29202f79`. The local Bao version/help inspection matched 2.7.3; no live snapshot, replay or restore was run, and no implementation tests were authored or executed in this design leg.

**Not verified:** Every real integration listed above. **Check first:** the complete-export/recovered-realm authority boundary in D-3 and atomic receipt/payload publication in D-2.

Round 1 retained Claude's D-2 objection that sender-local receipts cannot support DR; revision 2 adopted offhost receiver-owned co-committed records and separate retrieval custody. Round 2 retained Claude/GPT D-3 evidence objections: the corrected line-59 citation was not in the packet, whose snippet began at 60. The chair missed that failed checker result; no round-2 consensus was claimed. Revision 3 added exact lines 56–62 and explicitly required checker `ok:true` before ballots. All three original dissent entries and raw response hashes are retained with adopted dispositions. The final design is otherwise unchanged. Three rounds were reserved/submitted against the original three-round cap; no reset or membership reduction occurred.

## Member identity and communication assessment

- claude-opus-5-5 (anthropic): ACCEPT D-1–D-4; raw ballot SHA-256 `84a3152e3627a54952493def14ad24ad9d8c1f4632e7261932deaf8722cfc6a6`.
- gpt-6.2-astra (openai): ACCEPT D-1–D-4; raw ballot SHA-256 `43a7b16e872b2ed299d2bf911e467f96fbbbd5d7faa04195523aafb64e04f590`.
- grok-4.7-build (xai): ACCEPT D-1–D-4; raw ballot SHA-256 `1dce57ab6622823434874cb8aac251496d4b8c0f3822215d2d887b7e626bd0ff`.

Fresh standard CLI discovery and separate frontier adapter probes preceded independent review. The same source pins, bounded source/standards packets and common digest reached every member; peer findings followed independent review. Counted model identity came from each successful probe/review/ballot's structured response metadata through the enrolled adapter, not a requested alias. It is noncryptographic evidence. Raw transcripts and SQLite state remain private. No chair vote was counted.

One Claude independent response exhausted a combined reasoning/output cap and was retained as incomplete before re-requesting with a larger output budget on the same model. Initial round-1 ballots used invalid APPROVE/approve enums; each was recorded as a failed call and freshly re-requested without repair. Later prompts gave the exact ACCEPT/REVISE/REJECT enum and example, avoiding those retries. Using that concise example from the outset would save about three full ballot calls per board; no adopted-schema change is indicated. The citation checker verifies bytes/coverage only: the chair must also inspect its status and the meaning of every citation. Both controls are recorded here.

## Standards grounding
- status: verified
- reason: work_start_baseline
- config_origin: installed
- config_provenance: installer-default
- source: verJSON/verjson-docs:governance/architecture-review-context.json@main
- config_sha: bb94a8c83eb48c4e84b46d4910a6394f598f2337
- manifest_sha256: 642d477de6f9e0f89524b993890c952e0f9c65cce35ac2d82e3b8b70b5558ae4 (resolver-manifest-v1)
- binding_sha256: 63466dd05291ab32b8f860d615bff600dba970aed4ea5e2fbc52a0b0fa793cef (resolver-binding-v1)
- canonical_complete: true
- baseline_eligible: true
- eligibility_reason: work_start_baseline
- work_started_at: 2026-12-02T02:00:09Z
- baseline_observed_at: 2026-12-02T01:59:40Z
- sources:
  - engineering-standards VerJSON/verjson-agents@68fb7d7cb290282c05be1653b7b4439310bd4e38:CANON.md [git_commit, available]
  - code-style VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:agents/code-style.md [git_commit, available]
  - ci-tiers VerJSON/.github@6e92023a65d2f447d696662626f516b4072adca2:docs/ci-workflow-tiers.md [git_commit, available]
  - node-workflows VerJSON/.github@6e92023a65d2f447d696662626f516b4072adca2:docs/node-workflows.md [git_commit, available]
  - protected-reviews VerJSON/.github@6e92023a65d2f447d696662626f516b4072adca2:docs/ruleset-conformance.md [git_commit, available]
  - merge-admission-decision VerJSON/.github@6e92023a65d2f447d696662626f516b4072adca2:docs/decisions/0257-merge-admission-requires-the-exact-head-review-receipt/README.md [git_commit, available]
  - merge-admission-runbook VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:agents/merge-admission.md [git_commit, available]
  - delivery-workflow VerJSON/verjson-agents@68fb7d7cb290282c05be1653b7b4439310bd4e38:rules/workflow.md [git_commit, available]
  - infrastructure-overview VerJSON/.github@6e92023a65d2f447d696662626f516b4072adca2:docs/infrastructure/README.md [git_commit, available]
  - runner-routing VerJSON/.github@6e92023a65d2f447d696662626f516b4072adca2:docs/runner-routing.md [git_commit, available]
  - runner-lanes-decision VerJSON/.github@6e92023a65d2f447d696662626f516b4072adca2:docs/decisions/0040-runner-lanes-and-admission-axes/README.md [git_commit, available]
  - platform-composition VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:architecture/platform-composition.md [git_commit, available]
  - capability-catalog VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:catalog/packages.md [git_commit, available]
  - security-practices VerJSON/verjson-agents@68fb7d7cb290282c05be1653b7b4439310bd4e38:rules/security.md [git_commit, available]
  - security-policy VerJSON/.github@6e92023a65d2f447d696662626f516b4072adca2:SECURITY.md [git_commit, available]
  - dependency-principles VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:architecture/dependency-principles.md [git_commit, available]
  - ownership-boundaries VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:architecture/ownership-boundaries.md [git_commit, available]
  - decision-placement VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:governance/decision-placement.md [git_commit, available]
  - agent-message-contracts-decision VerJSON/verjson-agents@68fb7d7cb290282c05be1653b7b4439310bd4e38:docs/decisions/0036-versioned-schema-contracts-for-agent-messages/README.md [git_commit, available]
  - agent-message-contracts-adoption VerJSON/verjson-agents@68fb7d7cb290282c05be1653b7b4439310bd4e38:contracts/agent-messages/adoption.json [git_commit, available]
  - agile-ai-manifesto VerJSON/agile-ai-manifesto@15d91cb19be0b3889165b7a7ca7bb905afbcd831:public/index.html [git_commit, available]
  - tda-review-guide VerJSON/verjson-docs@bb94a8c83eb48c4e84b46d4910a6394f598f2337:governance/technical-design-authority.md [git_commit, available]
- gaps: none


The unedited work-start anchor is https://github.com/verJSON/verjson-cli/issues/429#issuecomment-7332352424 (pyousefi, 2026-12-02T02:00:09Z). The frozen installed baseline was observed 2026-12-02T01:59:40Z; verification reported baseline_eligible=true and no gaps, and hydration matched that binding. Shared-account timing is verified, without per-agent identity attestation.
