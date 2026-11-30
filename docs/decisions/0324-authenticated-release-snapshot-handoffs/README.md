# 0324 — Propose authenticated release snapshot handoffs

- **Date:** 2026-11-27
- **Status:** Proposed
- **Issue:** [#1954](https://github.com/verJSON/.github/issues/1954)
- **Extends:** ADR 0248 (downstream completion hold) and ADR 0250 (snapshot receipt inspection)

## Context

A successful dispatch run and the release tag currently named by it are two
independent observations. A downstream `workflow_run` delivery needs evidence
from the issuer that actually observed the committed snapshot. A release event,
run title, successful checkout, or retried historical hook cannot supply that
evidence. The [architecture review disposition][review] remains changes
requested. This proposal advances the offline verifier while the publication
hold remains in force.

## Evidence and trust

Use a DSSE envelope with payload type
`application/vnd.verjson.snapshot-handoff.v1+json`. The bounded UTF-8 JSON
payload carries `issuer`, `consumer`, `policyRevision`, `repositoryAuthority`,
`destinationId`, integer Unix seconds `issuedAt` and `expiresAt`, `subjectId`,
`subjectSha256`, and `snapshot`. The nested object uses ADR 0250's schema to bind
repository ID, immutable producer workflow, dispatch run and attempt, source commit, release
version, full tag ref and annotated tag object, snapshot commit and tree, and
changelog digest. SHA-256 digests use the `sha256:` prefix and lowercase hex.
The issuer signs the DSSE pre-authentication encoding of the exact payload
bytes. The envelope carries one signature in standard padded Base64. A `keyid`
hint has no effect on verification. The envelope, decoded payload, and decoded
signature are limited to 48 KiB, 20 KiB, and 8 KiB respectively.

The consumer's protected policy origin supplies the current policy revision,
expected issuer, verifier and signature algorithm, consumer, maximum lifetime,
and the authorized source-to-destination route. The route pins the repository
authority, immutable repository ID, immutable producer workflow, and canonical
destination ID. The signed source must match both the route and the independent
delivery. The signed destination must match protected policy and the publisher
must write to that destination. The policy resolver must authenticate explicit
policy for ordinary consumers and fail closed when authoritative policy cannot be established. A
missing repository flag supplies no classification. Evaluate policy before
checking out a historical tag, running a historical hook, or returning
completion. Revocation and a new policy revision must take effect at the
publication boundary as well as at admission.

The provider adapter independently authenticates a successful explicit
dispatch attempt, immutable producer workflow identity, repository authority
and ID, and the associated subject and envelope artifacts. It must bind the
fully fetched and hashed bytes to those artifacts and the exact attempt. The
subject and the envelope are separate objects. The envelope's transport digest
is verified from the authenticated observation outside the signed payload. A
trusted clock must be inside the signed interval `[issuedAt, expiresAt)`.
`scripts/snapshot_handoff.py` freezes the dispatch observation and enforces these
bindings before Git inspection. The inspector checks the exact tag ref and its
unpeeled object ID in a trusted local repository. The verifier yields
point-in-time evidence with both signed time bounds for the publisher's
acceptance transaction. The tests use an ephemeral Ed25519 issuer.
The wire profile leaves production issuer provisioning and verification to a
separately qualified adapter.

### GitHub attempt and artifact transport

The GitHub artifact API gives the artifact ID, archive digest, and originating
run. It does not identify the run attempt. The transport reader requires a
completed successful `verjson-snapshot-handoff-artifact` check from the App ID
in independently protected policy. Its summary is a `snapshot-handoff-artifact-v1`
claim. The claim binds the repository ID, immutable producer workflow, run ID
and attempt, source commit, version, subject ID and digest, artifact ID, archive
digest, and digest of the envelope inside the archive.

The protected claim writer must independently authenticate the pinned producer
and seal those artifact IDs and digests from its specific upload operation. The
consumer verifies the exact successful dispatch attempt, artifact metadata, and
the downloaded archive against the claim. The archive must contain just the
regular `snapshot-handoff.dsse.json` file. The consumer checks the current run
again before returning the bytes and independent observations to the signature
verifier. The API adapter must use authenticated reads, bound the download, and
keep credentials off the artifact redirect host. The subject and release version
come from independent authenticated observations.

The offline transport reader and verifier still require the protected App
publisher, independently resolved route, and actual publisher transaction for
live qualification. A current run read is a freshness check. Effect-time
fencing and the durable acceptance transaction provide replay protection.

### Operation-bound issuance

`scripts/snapshot_handoff.py` signs only after the protected adapter supplies an
authenticated observation of the recorded atomic push. Persist the intent
before pushing and retain its SHA-256 digest in the operation evidence. That
digest binds the exact snapshot receipt bytes, operation ID, policy revision,
source authority and branch, destination, and immutable subject. The observation
must name the same intent and operation, the exact before and after branch
commits, and creation of the expected annotated tag from an absent ref. A
preexisting tag, an uncertain provider response, or ref readback alone cannot
establish creation. The adapter must return an unresolved outcome in those cases.
Independently authenticated current remote ref observations must also match the
recorded postimage before the issuer signs. The issuer requires the intent and
authenticated dispatch to match the release branch allowed by protected policy.
For the canonical GitHub workflow this branch is the repository's default.

The issuer checks protected policy scope, the independently observed dispatch,
and the local Git snapshot before signing. The authenticated commit timestamp
and current policy lifetime determine the signed time window. If recovery
establishes the committed operation and the provider exposes only its
authenticated start time, the issuer uses that earlier bound to shorten the
window. The adapter persists that bound with the intent and includes it in
every subsequent observation, including if the commit time becomes available.
Reobserving the same operation cannot extend that window. The issuer verifies the returned
signature with the current policy before releasing the envelope. The protected
adapter still needs durable intent storage and provider-authenticated push evidence.

## GitHub repository classification

The GitHub policy adapter uses the organization-managed
`verjson-snapshot-release` custom property keyed by the dispatch repository
ID. The schema permits only `ordinary` and `authenticated-handoff`, requires
no inherited default, and restricts writes to organization actors from
creation. If that custody changes, suspend use of the property until the
organization restores the schema and independently reassigns the values.
The adapter verifies the owning organization ID and holds when the schema,
repository, or value is unavailable. Its reads establish point-in-time
classification for admission.

Run the pinned policy adapter in Python isolated mode with the protected
executor's repository metadata and organization Custom properties read
credential, before the caller obtains a historical snapshot or launches
adopter code.
Until completion is wired, `--require-ordinary` holds the managed route
before checkout. Both fresh and existing-tag paths need the protected
release authority to re-evaluate policy before granting write access.
Existing generated callers continue to carry the interim hold. The custom
property requires provisioning and explicit consumer assignment.

Generated snapshot-only callers require a separate, pinned policy job before
verification and again before GitHub Release writes, including immutable-tag
resumes. A policy-gated snapshot wrapper requires the same policy workflow to
succeed before calling the release App workflow. Only the policy jobs receive
OIDC authority. Adopter code and the write jobs retain their existing
permissions. This integration applies to the verJSON organization. It
requires a runtime GitHub App installation token with organization Custom
properties read and repository Metadata read. Keep the App key in Infisical
under the custody of a protected signer. The signer verifies the requesting
job's GitHub OIDC assertion against protected caller and reusable workflow
identities, repository, run attempt, phase, and immutable contract ref before
minting a short-lived installation token restricted to the approved repository
and permission set. Its response carries the installation token and its
expiration. The policy reader authenticates the organization schema and
repository policy with this grant. The caller and wrapper require successful
policy from the current attempt before checkout or writes. A selective rerun
with a stale policy result must rerun all jobs or start a new dispatch.

The temporary demo broker exercised this boundary with the existing Release
App and a separate Unix signer. The protected workflow held the ordinary
release path for the configured policy and revoked the token. The signer
received HTTP 401 on a fresh API read with that token. The immutable demo and
temporary broker establish the feasibility of the scoped read. Durable
signer deployment, replacement of the staged GitHub policy secret references,
existing immutable caller pins, and publication credential custody still
require rollout.
[Hosted demo evidence](https://github.com/verJSON/.github/issues/1954#issuecomment-7261995918)

## Sonatype Nexus publication

Sonatype Nexus is the registry for the adopter rollout. Protected policy
binds the receipt to the Nexus authority and repository, and the publisher
verifies the resulting OCI digest at that destination before recording
completion. The demo's SQLite manifest verifies the handoff and publication
transaction in isolation. Nexus qualification needs an explicitly approved
nonproduction Nexus target and the scoped publisher path tracked in
[verjson-ci#30](https://github.com/verJSON/verjson-ci/issues/30).

The ratified [nonproduction pilot][oci-pilot] keeps layerless OCI content
private in Nexus and makes the final tag visible through a loopback-only OCI
reader on the dedicated test VPS. The protected release version names the
gateway tag. The publisher's scoped policy authority serializes generation
and ownership changes with the SQLite tag commit. GitHub classification
establishes admission. Advancing the effective policy generation revokes
pending publication authority. Consumers resolve a committed tag through
authenticated GET and HEAD, with digest verification against private Nexus.

The pilot stores its continuity witness outside the database restore set.
Every state-changing transaction advances the witness before database commit.
The publication transaction advances it before the guarded insert, which
evaluates expiry and the clock floor under the same write lock.
A partial internal commit or a stale database restore holds the route for
operator reconciliation. A lost client response after the database commits
can be recovered from the current ledger. Recovery from host replacement or
simultaneous loss of both copies requires a separate continuity authority.
The existing federation service has pre-submit approvals and remains outside
this isolated transaction. Use Infisical-backed scoped credentials and retain
the GitHub Release completion gate for the gateway's committed result.

The protected gateway operator signs a short-lived attestation from the
continuity-checked committed ledger. The approved verification key, repository,
destination, payload, subject, tag object, and tag ruleset revision are pinned
in the canonical contract. The verification job needs current managed policy
and the signed completion before historical checkout. Just before publication,
a separate policy job repeats those checks and records the current attempt and
exact snapshot. The write job checks out the fully qualified tag and compares
both the annotated tag object and peeled commit to those outputs before invoking
the GitHub Release API. This profile resumes an existing protected snapshot.
Fresh snapshot issuance uses its separately authorized producer. A user may
resume an earlier committed result by requesting a fresh attestation of the same
operation. The signer cannot create a publication or use a supplied receipt to
invent a missing outcome. Routes outside the admitted pilot hold until their
protected authority is configured.

## Transaction order and recovery

1. The pinned producer resolves current policy and authenticates the explicit
   dispatch inputs. It produces the snapshot with the pinned release engine and
   durably records the intent before any remote mutation. The intent binds the
   dispatch and operation identity to the exact source branch and tag preimage
   and the intended commit and tag object. The producer atomically updates both
   refs with compare-and-swap preconditions and confirms the exact postimage at
   the authoritative remote before issuing the receipt for that attempt and subject.
   The snapshot-ready run can then succeed and deliver its receipt while the
   GitHub Release remains absent or draft.
2. The publisher verifies the handoff and atomically claims the publication
   scope `(repository authority, repository ID, tag ref, destination ID)`.
   Resolve authority and destination aliases to the same durable IDs before
   issuing or accepting evidence. The scope stays stable across consumer renames,
   policy changes, retries, and ledger recovery. If several source scopes can
   write the same provider resource, enforce conflicts at the destination too.
   Enforce current policy and receipt freshness inside the claim transaction.
   Persist the payload digest, immutable tag object and subject digest with the
   claim. An exact duplicate can retrieve the recorded outcome or join
   its reconciliation. Another payload for that scope cannot start a second
   effect. Any authorized replacement of a pending claim must be fenced and
   reconciled before changing ownership.
3. The publisher must enforce receipt freshness, current policy generation,
   current claim fence, and the same immutable tag at the provider's write
   commit. Enforcement occurs at the provider or through an authoritative
   broker that serializes these checks and effect commitment. An expired pending
   claim requires separately authorized reconciliation before any further write. The tag
   check requires continuously enforced ref immutability from
   creation, or an effect conditioned on an authoritative ref revision that
   detects changes away and back. A read followed by an unconditional write
   cannot supply that guarantee. The downstream effect needs a stable operation
   identity and an independently recoverable outcome across process failure,
   concurrent deliveries, and ledger restore. Confirm the effect at the provider
   before recording completion. Only authenticated completion for the original
   scope and immutable subject can authorize publication of the GitHub Release.
4. If the initial push response is lost, reconcile against the recorded intent,
   exact remote postimage, current policy, and authenticated provider evidence
   linking the update to the original operation. Hold if the provider cannot
   prove which operation performed the update. If the downstream write response
   is lost, query the authority that actually controls the effect. Reissue the
   same operation only under provider-enforced idempotency, or when the provider
   proves the effect is absent and the earlier request can no longer commit.
   Apply current authorization and claim fencing before any retry. An
   ambiguous result stays pending for reconciliation. A restored ledger or a
   repeated local receipt number cannot prove continuity. A historical release
   that lacks authenticated evidence stays held for separately authorized
   recovery. Preserve its original tag and changelog snapshot.

## Qualification

The offline verifier is tested with a real local changelog release, real
signatures, substituted dispatch and artifacts, expiry, and a tag replaced by a
different annotation pointing at the same commit. Previous [restart][restart]
and [concurrency][concurrency] experiments model lost responses, concurrent
claims, and ref changes using disposable SQLite stores. Qualification still
requires an independently enforced policy and issuer, a durable publisher and
reconciliation mechanism, and a separately authorized nonproduction receipt
for dispatch delivery, ref stability at the effect, duplicate suppression, and
recovery of an ambiguous write. The generated caller's hold remains in place.

The [source recovery demo][source-recovery] stored a protected intent before
submitting an atomic branch update, annotated tag creation, and create-only
transaction marker. The marker binds the exact intent. The isolated writer
had exclusive access to those operations, and the pre-push hook checked all
three update tuples from the same Git negotiation. A fresh process recovered
the operation after the Git client lost the provider status. GitHub's rule
suite times describe individual rule evaluations. The recovered-operation
interface accepts an authenticated lower bound when the provider commit time
is unavailable.

The SQLite manifest store qualifies the local authorization transaction. The
database clock, authoritative policy generation, and claim owner and fence
guard the same insert that publishes the manifest. The recovered row grants
readback of that effect. GitHub ref and release writes require their own
effect-time authorization. The store needs exclusive access, authenticated
policy and worker identities, and clock and restore controls before deployment.

For isolated host qualification, the Unix-socket publisher loads a protected
route, the issuer's verification key and Git evidence. Worker credentials map
to claim owners. A separate operator credential controls policy generation
and pending claim transfer. The SQLite database is the destination for this
manifest. A recovered result identifies the existing publication and grants
no authority to write to a registry or create a GitHub Release.

[review]: https://github.com/verJSON/.github/issues/1954#issuecomment-7120662635
[restart]: https://github.com/verJSON/.github/issues/1954#issuecomment-7134496147
[concurrency]: https://github.com/verJSON/.github/issues/1954#issuecomment-7137729220
[source-recovery]: https://github.com/verJSON/.github/issues/1954#issuecomment-7251437237
[oci-pilot]: https://github.com/verJSON/.github/issues/1954#issuecomment-7267061187
