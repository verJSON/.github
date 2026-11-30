"""Authoritative manifest publication store for an isolated snapshot route."""
from __future__ import annotations

from contextlib import contextmanager, nullcontext
from dataclasses import dataclass
import fcntl
import hashlib
import json
import os
from pathlib import Path
import sqlite3
import tempfile
import uuid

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

    def __init__(self, path: Path, *, witness: Path | None = None) -> None:
        self.path = path
        self.witness = witness
        if witness is not None:
            with self._transaction():
                pass
            return
        with self._connect() as db:
            db.execute("PRAGMA journal_mode = WAL").fetchone()
            db.executescript(_SCHEMA)

    @contextmanager
    def _connect(self):
        db = sqlite3.connect(
            self.path.as_uri() + "?mode=rw" if self.witness is not None else self.path,
            isolation_level=None, uri=self.witness is not None,
        )
        try:
            db.execute("PRAGMA foreign_keys = ON")
            db.execute("PRAGMA synchronous = FULL")
            yield db
        finally:
            db.close()

    @classmethod
    def initialize_pilot(cls, path: Path, witness: Path) -> None:
        """Provision an unused route. Never bootstrap continuity from restored data."""
        if witness.exists():
            raise PublicationHeld("publication witness already exists")
        path.touch(mode=0o600, exist_ok=False)
        store = cls(path)
        with store._connect() as db:
            db.execute("""CREATE TABLE continuity (
                id INTEGER PRIMARY KEY CHECK(id=1), token TEXT NOT NULL, clock INTEGER NOT NULL
            ) STRICT""")
            token = uuid.uuid4().hex
            db.execute("INSERT INTO continuity VALUES (1, ?, unixepoch('now'))", (token,))
        with witness.open("x", encoding="ascii") as marker:
            marker.write(token)
            marker.flush()
            os.fsync(marker.fileno())
        cls._sync_parent(witness)

    @staticmethod
    def _sync_parent(path: Path) -> None:
        descriptor = os.open(path.parent, os.O_RDONLY | os.O_DIRECTORY)
        try:
            os.fsync(descriptor)
        finally:
            os.close(descriptor)

    def _advance_witness(self, db: sqlite3.Connection) -> None:
        token = uuid.uuid4().hex
        clock = db.execute("""
            UPDATE continuity SET token = ?, clock = unixepoch('now')
            WHERE id = 1 AND clock <= unixepoch('now') RETURNING clock
        """, (token,)).fetchall()
        if not clock:
            raise PublicationHeld("publication clock moved backwards")
        with tempfile.NamedTemporaryFile(dir=self.witness.parent, delete=False) as marker:
            temporary = Path(marker.name)
            try:
                marker.write(token.encode("ascii"))
                marker.flush()
                os.fsync(marker.fileno())
                os.replace(temporary, self.witness)
                self._sync_parent(self.witness)
            finally:
                temporary.unlink(missing_ok=True)

    @contextmanager
    def _transaction(self, *, checkpoint_before_write: bool = False):
        lock = self._witness_lock() if self.witness is not None else nullcontext()
        with lock, self._connect() as db:
            db.execute("BEGIN IMMEDIATE")
            if self.witness is not None:
                checkpoint = db.execute("SELECT token, clock <= unixepoch('now') FROM continuity WHERE id = 1").fetchone()
                if checkpoint is None or checkpoint[0] != self.witness.read_text(encoding="ascii"):
                    raise PublicationHeld("publication state failed its continuity check")
                if not checkpoint[1]:
                    raise PublicationHeld("publication clock moved backwards")
                if checkpoint_before_write:
                    self._advance_witness(db)
            yield db
            if self.witness is not None and not checkpoint_before_write and db.total_changes:
                # A crash between these two writes holds the route for reconciliation.
                self._advance_witness(db)
            db.execute("COMMIT")

    @contextmanager
    def _witness_lock(self):
        with self.witness.with_suffix(".lock").open("ab") as lock:
            fcntl.flock(lock, fcntl.LOCK_EX)
            yield

    def set_policy(
        self, scope: tuple[str, str, str, str], *, revision: str, tag_object: str, generation: int,
    ) -> None:
        """Install the independently authenticated policy and immutable tag."""
        if type(generation) is not int or not 0 < generation < 2**63:
            raise PublicationHeld("invalid publication policy generation")
        key = _canonical(scope)
        with self._transaction() as db:
            current = db.execute("SELECT revision, tag_object, generation FROM policy WHERE scope = ?", (key,)).fetchone()
            if current == (revision, tag_object, generation):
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
        with self._transaction() as db:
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
        return PublicationClaim(
            scope=scope, payload=receipt.payload_sha256, generation=row[0], fence=row[1], owner=owner,
        )

    def advance_fence(self, claim: PublicationClaim, *, new_owner: str) -> PublicationClaim:
        """Replace a pending executor while the authoritative effect is absent."""
        with self._transaction() as db:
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
        transaction = self._transaction(checkpoint_before_write=True) if self.witness is not None else self._connect()
        with transaction as db:
            clock_floor = db.execute("SELECT clock FROM continuity WHERE id = 1").fetchone()[0] if self.witness else 0
            db.execute("""
                INSERT INTO publication
                SELECT c.scope, c.payload, c.manifest, unixepoch('now')
                FROM claim c JOIN policy p ON p.scope = c.scope AND p.generation = c.generation
                WHERE c.scope = ? AND c.payload = ? AND c.generation = ? AND c.fence = ? AND c.owner = ?
                    AND c.issued_at <= unixepoch('now') AND unixepoch('now') < c.expires_at
                    AND ? <= unixepoch('now')
                ON CONFLICT(scope) DO NOTHING
            """, (claim.scope, claim.payload, claim.generation, claim.fence, claim.owner, clock_floor))
        result = self.reconcile(claim)
        if result is None:
            raise PublicationHeld("publication commit denied by current policy, freshness or fence")
        return result

    def reconcile(self, claim: PublicationClaim) -> dict | None:
        return self.lookup(claim.scope, claim.payload)

    def lookup(self, scope: str, payload: str) -> dict | None:
        with self._transaction() as db:
            row = db.execute("""
                SELECT manifest, committed_at FROM publication WHERE scope = ? AND payload = ?
            """, (scope, payload)).fetchone()
        if row is None:
            return None
        return {"manifest": json.loads(row[0]), "committedAt": row[1]}
