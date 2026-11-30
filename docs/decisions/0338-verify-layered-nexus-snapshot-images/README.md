# 0338 — Verify layered OCI images through the protected Nexus snapshot gateway

- **Date:** 2026-11-30
- **Status:** Proposed
- **Issue:** [#1954](https://github.com/verJSON/.github/issues/1954)
- **Extends:** [ADR 0324](../0324-authenticated-release-snapshot-handoffs/README.md)

## Context

The isolated Nexus pilot verifies and publishes a layerless OCI manifest. The
adopter image includes layers, and the gateway must decide which blobs are
visible from the signed image digest before a GitHub Release can consume the
committed publication evidence.

## Decision

The operator installs a route per environment with a private Nexus Docker
connector, a dedicated image repository and an independent Nexus read identity.
In `oci.json`, `host`, `port` and `repository` identify the origin, `digest` must
match the signed OCI subject, and `nexusUser` must match the encrypted
`oci-reader` credential. `listenPort` remains loopback-only. Leaving
`nexusUser`, `maxLayerBytes` and `maxImageBytes` absent preserves the layerless
pilot and its original read identity.

An operator opts into layers by setting both byte limits. The gateway supports
a single OCI image manifest and tar, gzip or zstd layer descriptors. The signed
manifest digest binds the complete descriptor set. The gateway rejects external
URLs and embedded data and enforces exact descriptor size and SHA-256 before any
blob is visible. The total size limit covers the compressed layers and config.
Absolute ceilings are 2 GiB per layer and 4 GiB per image. The manifest and
image config retain the existing 64 KiB ceiling.

Nexus retains the staged content by digest in the dedicated hosted repository.
Before the existing guarded publication transaction, the gateway streams and
verifies the manifest, config and every distinct layer from that origin. The
existing claim, fence, current policy, freshness and continuity witness still
govern the transaction. Once committed, a reader can fetch only that manifest
and its descriptors. Blob GET writes to an anonymous temporary file with
bounded memory and verifies the full object before sending response headers.
HEAD verifies bytes without spooling them. At most four concurrent blob
operations hold slots through verification and delivery. A monotonic client
send deadline bounds how long a reader can retain a verified spool, independently
of the origin verification deadline. Origin verification uses one monotonic
budget across the manifest and required blobs. Each numeric private-origin
exchange caps the connect and idle timeout by the remaining budget. A watchdog
shuts down the retained socket at the deadline to interrupt reads even when the
origin continues to send partial data.

## Qualification

Repository privileges must confine staging writes and the independent origin
reader to the dedicated repository. The operator preserves staged objects for
the publication lifetime and provisions a separate gateway service, database,
continuity witness and reader credential for the adopter. Hosted qualification
uses a single-platform OCI image and confirms the actual registry pull, stable
commit under repeated delivery and original pilot readback. Image indexes and
independently published production images are outside this route's qualification.
