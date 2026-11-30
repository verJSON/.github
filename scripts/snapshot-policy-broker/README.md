# Nonproduction snapshot policy broker

The deployed route at `https://nonprod.snapshot.verjson.com/v1/policy-token`
admits a single protected demo workflow revision for #1954. Cloudflare
provides DNS and Caddy obtains and renews the hostname certificate through
Let's Encrypt. The IP listener retains its separate short-lived certificate.
The signer accepts only the audience in the installed route. The
credential-free gateway listens on loopback. The signer accepts bounded
requests over its systemd-activated Unix socket and verifies GitHub's OIDC
signature and exact route before reserving one mint per run, attempt, and
policy phase. Legacy demo routes reserve one mint per run and attempt.
The SQLite reservation lives under `/var/lib/verjson-policy-signer` across
restarts. A reserved attempt stays held when GitHub's answer is ambiguous.
Use a fresh authorized attempt to retry.

The signer uses the project-scoped Infisical identity
`snapshot-policy-broker-nonprod-1954` and the `prod` environment in
`release-authorization-custody`. Its host-encrypted Universal Auth credential
is supplied through `LoadCredentialEncrypted`. The App private key is only
read into signer memory after admission. The Infisical access token lasts at
most 120 seconds. Replace the host credential before its 90-day expiration.
The current Infisical plan excludes source-IP restrictions for Universal Auth.
The dedicated identity has a no-access organization role and viewer access to
the one-key custody project.

Installation requires Debian's `python3-jwt` and `python3-cryptography`,
Caddy 2.11, and a populated encrypted credential at
`/etc/verjson-policy-broker/infisical-universal.cred`. Protect the exact demo
ref against updates and deletions, verify its commit, and pass a reviewed JSON
file with `ref`, `sha`, and `audience` to `install.sh` as root on the dedicated
nonproduction VPS. For a reusable workflow route, add `policy_workflow_sha`
with the reviewed canonical commit and set `workflow` to the admitted caller
path when it differs from `snapshot-handoff-demo.yml`. Use the HTTPS endpoint
above as the base audience. Each reusable policy phase appends its name and
the immutable contract SHA to the signed audience.
For a fresh completion run on demo `main`, set `ref` to `refs/heads/main`,
`workflow` to `verJSON/demo-repository/.github/workflows/release.yml`, and
`sha` to the exact admitted caller commit. Set `completion_policy` to the
reviewed committed publication binding with `scope`, `subjectId`,
`subjectSha256`, `payloadSha256`, `tagObject`, `ruleset`, and `ruleRevision`.
The canonical contract supplies the gateway public key and verifies that the
binding uses the pinned destination and subject namespace. The main profile
only grants access to the preflight and publish phases.
The installer checks the isolated Nexus container, installs the services, and
restarts the signer and gateway so a route update takes effect. Stop the
gateway and signer socket to withdraw service. Preserve the ledger through
rollbacks.

The job checks the grant's repository scope, uses it for the policy check,
and revokes it. The signer revokes a grant it cannot return on its own socket.
An ambiguous upstream mint or a disconnect beyond the signer can leave a
read-only grant valid until GitHub's expiry, bounded at about one hour.
Credentials are excluded from the SQLite ledger and logs.
