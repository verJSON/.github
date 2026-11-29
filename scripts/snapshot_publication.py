"""Authoritative manifest publication store for an isolated snapshot route."""
from __future__ import annotations

from contextlib import contextmanager
from dataclasses import dataclass
import hashlib
import json
from pathlib import Path
import sqlite3

from snapshot_handoff import VerifiedSnapshotHandoff


class PublicationHeld(Exception):
    """The current policy or claim cannot authorize manifest publication."""


@dataclass(frozen=True, kw_only=True)
class PublicationClaim:
    scope: str
    payload: str
    generation: int
    fence: int
    owner: str


_SCHEMA = """
CREATE TABLE IF NOT EXISTS policy_revision (
    scope TEXT NOT NULL,
    revision TEXT NOT NULL,
    PRIMARY KEY (scope, revision)
) STRICT;
CREATE TABLE IF NOT EXISTS policy (
    scope TEXT PRIMARY KEY,
    revision TEXT NOT NULL,
    tag_object TEXT NOT NULL,
    generation INTEGER NOT NULL CHECK(generation > 0)
) STRICT;
CREATE TABLE IF NOT EXISTS claim (
    scope TEXT PRIMARY KEY REFERENCES policy(scope),
    payload TEXT NOT NULL,
    generation INTEGER NOT NULL,
    fence INTEGER NOT NULL CHECK(fence > 0),
    owner TEXT NOT NULL CHECK(length(owner) BETWEEN 1 AND 256),
    issued_at INTEGER NOT NULL,
    expires_at INTEGER NOT NULL,
    manifest TEXT NOT NULL,
    CHECK(issued_at < expires_at)
) STRICT;
CREATE TABLE IF NOT EXISTS publication (
    scope TEXT PRIMARY KEY,
    payload TEXT NOT NULL,
    manifest TEXT NOT NULL,
    committed_at INTEGER NOT NULL
) STRICT;
"""


def _canonical(value) -> str:
    return json.dumps(value, sort_keys=True, separators=(",", ":"), ensure_ascii=True)


class SnapshotPublicationStore:
    """Store the manifest and its authorization in the same durable database.

    Only the policy authority may configure routes or advance a pending fence.
    This store commits the manifest itself. Copying that manifest to a different
    provider would require authority enforcement at the other provider.
    """

    def __init__(self, path: Path) -> None:
        self.path = path
        with self._connect() as db:
            db.execute("PRAGMA journal_mode = WAL").fetchone()
            db.executescript(_SCHEMA)

    @contextmanager
    def _connect(self):
        db = sqlite3.connect(self.path, isolation_level=None)
        try:
            db.execute("PRAGMA foreign_keys = ON")
            db.execute("PRAGMA synchronous = FULL")
            yield db
        finally:
            db.close()

    def set_policy(
        self, scope: tuple[str, str, str, str], *, revision: str, tag_object: str, generation: int,
    ) -> None:
        """Install the independently authenticated policy and immutable tag."""
        if type(generation) is not int or not 0 < generation < 2**63:
            raise PublicationHeld("invalid publication policy generation")
        key = _canonical(scope)
        with self._connect() as db:
            db.execute("BEGIN IMMEDIATE")
            current = db.execute("SELECT revision, tag_object, generation FROM policy WHERE scope = ?", (key,)).fetchone()
            if current == (revision, tag_object, generation):
                db.execute("COMMIT")
                return
            if current and current[2] >= generation:
                raise PublicationHeld("publication policy generation is not current")
            added = db.execute("""
                INSERT INTO policy_revision VALUES (?, ?) ON CONFLICT DO NOTHING
            """, (key, revision))
            if added.rowcount != 1:
                raise PublicationHeld("publication policy revision cannot be reused")
            db.execute("""
                INSERT INTO policy VALUES (?, ?, ?, ?)
                ON CONFLICT(scope) DO UPDATE SET
                    revision = excluded.revision,
                    tag_object = excluded.tag_object,
                    generation = excluded.generation
            """, (key, revision, tag_object, generation))
            db.execute("COMMIT")

    def claim(self, receipt: VerifiedSnapshotHandoff, *, owner: str) -> PublicationClaim:
        scope = _canonical(receipt.publication_scope)
        manifest = _canonical({
            "operationId": "sha256:" + hashlib.sha256(scope.encode("ascii")).hexdigest(),
            "publicationScope": receipt.publication_scope,
            "payloadSha256": receipt.payload_sha256,
            "snapshot": dict(receipt.snapshot),
            "subjectId": receipt.subject_id,
            "subjectSha256": receipt.subject_sha256,
        })
        with self._connect() as db:
            db.execute("BEGIN IMMEDIATE")
            row = db.execute("""
                INSERT INTO claim
                SELECT scope, ?, generation, 1, ?, ?, ?, ?
                FROM policy
                WHERE scope = ? AND revision = ? AND tag_object = ?
                    AND ? <= unixepoch('now') AND unixepoch('now') < ?
                ON CONFLICT(scope) DO NOTHING
                RETURNING generation, fence
            """, (receipt.payload_sha256, owner, receipt.issued_at, receipt.expires_at, manifest,
                  scope, receipt.policy_revision, receipt.snapshot["tagObject"],
                  receipt.issued_at, receipt.expires_at)).fetchone()
            if row is None:
                row = db.execute("""
                    SELECT c.generation, c.fence
                    FROM claim c JOIN policy p ON p.scope = c.scope AND p.generation = c.generation
                    WHERE c.scope = ? AND c.payload = ? AND c.manifest = ? AND c.owner = ?
                        AND c.issued_at <= unixepoch('now') AND unixepoch('now') < c.expires_at
                """, (scope, receipt.payload_sha256, manifest, owner)).fetchone()
            if row is None:
                raise PublicationHeld("receipt cannot claim this publication under current policy")
            db.execute("COMMIT")
        return PublicationClaim(
            scope=scope, payload=receipt.payload_sha256, generation=row[0], fence=row[1], owner=owner,
        )

    def advance_fence(self, claim: PublicationClaim, *, new_owner: str) -> PublicationClaim:
        """Replace a pending executor while the authoritative effect is absent."""
        with self._connect() as db:
            row = db.execute("""
                UPDATE claim SET fence = fence + 1, owner = ?
                WHERE scope = ? AND payload = ? AND generation = ? AND fence = ? AND owner = ?
                    AND NOT EXISTS (SELECT 1 FROM publication p WHERE p.scope = claim.scope)
                    AND EXISTS (SELECT 1 FROM policy p WHERE p.scope = claim.scope
                                AND p.generation = claim.generation)
                    AND issued_at <= unixepoch('now') AND unixepoch('now') < expires_at
                RETURNING fence
            """, (new_owner, claim.scope, claim.payload, claim.generation, claim.fence, claim.owner)).fetchall()
        if len(row) != 1:
            raise PublicationHeld("pending publication fence cannot advance")
        return PublicationClaim(
            scope=claim.scope, payload=claim.payload, generation=claim.generation, fence=row[0][0], owner=new_owner,
        )

    def publish(self, claim: PublicationClaim) -> dict:
        """Authorize and commit a manifest with one guarded write statement."""
        with self._connect() as db:
            db.execute("""
                INSERT INTO publication
                SELECT c.scope, c.payload, c.manifest, unixepoch('now')
                FROM claim c JOIN policy p ON p.scope = c.scope AND p.generation = c.generation
                WHERE c.scope = ? AND c.payload = ? AND c.generation = ? AND c.fence = ? AND c.owner = ?
                    AND c.issued_at <= unixepoch('now') AND unixepoch('now') < c.expires_at
                ON CONFLICT(scope) DO NOTHING
            """, (claim.scope, claim.payload, claim.generation, claim.fence, claim.owner))
        result = self.reconcile(claim)
        if result is None:
            raise PublicationHeld("publication commit denied by current policy, freshness or fence")
        return result

    def reconcile(self, claim: PublicationClaim) -> dict | None:
        with self._connect() as db:
            row = db.execute("""
                SELECT manifest, committed_at FROM publication WHERE scope = ? AND payload = ?
            """, (claim.scope, claim.payload)).fetchone()
        if row is None:
            return None
        return {"manifest": json.loads(row[0]), "committedAt": row[1]}
