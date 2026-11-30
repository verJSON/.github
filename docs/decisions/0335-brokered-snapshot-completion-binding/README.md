# 0335 — Broker exact completion bindings for fresh demo snapshots

- **Date:** 2026-11-30
- **Status:** Proposed
- **Issue:** [#1954](https://github.com/verJSON/.github/issues/1954)
- **Extends:** [ADR 0324](../0324-authenticated-release-snapshot-handoffs/README.md)

## Context

The isolated Nexus pilot pinned one exact publication in the canonical completion
policy. A fresh snapshot has a different annotated tag object and receipt digest.
Those values are available only after the protected issuer commits the snapshot.
Re-pinning generated callers for each publication would change the source inputs
to the snapshot the new pin was meant to authorize.

## Decision

For the private `verJSON/demo-repository` only, allow the protected policy broker
operator to install an exact completion binding after issuance and publication.
The new broker profile is limited to `refs/heads/main`, one immutable caller
commit for the generated `release.yml`, the pinned reusable policy workflow,
and the preflight and publication phases on GitHub-hosted runners. The operator
checks the frozen tag, committed gateway outcome, and source commit before
installing a route. Each phase continues to reserve a durable mint for the run
and attempt.

The policy job takes the binding from the authenticated broker response. It
keeps the existing gateway verification key, destination, and OCI subject
namespace in the pinned contract. Both phases independently resolve current
GitHub policy and the exact frozen-tag ruleset revision. The attestation must
bind the exact repository, version, tag object, receipt digest, and subject
digest. The reader revokes the scoped GitHub token on both success and refusal.
The prior branch-scoped pilot can still use its exact pinned binding.
The generated publisher checks the completion deadline again after looking up
the GitHub Release, immediately before requesting creation or editing.

## Consequences

The dedicated broker operator now controls admission of an individual committed
demo publication. Operator configuration and the mint ledger must be protected
through route updates and restarts. The broker profile authorizes completion
checks for an existing snapshot. Source issuance and registry publication keep
their separate custody and recovery contracts. Additional repositories require
separate admission and live qualification.

The managed Release caller resolves the explicitly requested existing snapshot
without selecting unreleased fragments. The issuer already consumed the
selection. The caller still checks the authoritative tag and authenticated
snapshot commit before verification or publication.
