"""Exercise snapshot manifest authorization at the SQLite write boundary."""
from concurrent.futures import ThreadPoolExecutor
from contextlib import contextmanager
from dataclasses import replace
import multiprocessing
import os
from pathlib import Path
import sqlite3
import tempfile
from threading import Event
import time
import unittest

from snapshot_handoff import VerifiedSnapshotHandoff
from snapshot_publication import PublicationHeld, SnapshotPublicationStore


class InterruptBeforeResponse(SnapshotPublicationStore):
    def reconcile(self, claim):
        os._exit(75)


def publish_and_exit(database, claim, start):
    store = InterruptBeforeResponse(database)
    if not start.wait(10):
        os._exit(74)
    store.publish(claim)
    os._exit(76)


class SnapshotPublicationTest(unittest.TestCase):
    def setUp(self):
        work = tempfile.TemporaryDirectory()
        self.addCleanup(work.cleanup)
        self.database = Path(work.name) / "publication.db"
        self.store = SnapshotPublicationStore(self.database)
        now = int(time.time())
        self.receipt = VerifiedSnapshotHandoff(
            repository_authority="https://github.com", consumer="demo-publisher",
            destination_id="demo:manifest", subject_id="demo.json", subject_sha256="sha256:" + "1" * 64,
            policy_revision="p1", payload_sha256="sha256:" + "2" * 64, issued_at=now - 1, expires_at=now + 90,
            snapshot={"repositoryId": "123", "tagRef": "refs/tags/v1", "tagObject": "3" * 40},
        )
        self.set_policy("p1", generation=1)

    def set_policy(self, revision, *, generation):
        self.store.set_policy(
            self.receipt.publication_scope, revision=revision, tag_object=self.receipt.snapshot["tagObject"],
            generation=generation,
        )

    def assert_write_held(self, claim):
        with self.assertRaisesRegex(PublicationHeld, "publication commit denied"):
            self.store.publish(claim)
        self.assertIsNone(self.store.reconcile(claim))

    def test_blocks_claim_for_a_different_immutable_tag_object(self):
        wrong_tag = replace(self.receipt, snapshot={**self.receipt.snapshot, "tagObject": "4" * 40})
        with self.assertRaisesRegex(PublicationHeld, "cannot claim this publication"):
            self.store.claim(wrong_tag, owner="worker")

    def test_different_owner_cannot_acquire_existing_claim_by_redelivery(self):
        self.store.claim(self.receipt, owner="first-worker")
        with self.assertRaisesRegex(PublicationHeld, "cannot claim this publication"):
            self.store.claim(self.receipt, owner="second-worker")

    def test_rejects_old_claim_after_policy_generation_changes(self):
        claim = self.store.claim(self.receipt, owner="worker")
        self.set_policy("p2", generation=2)
        self.assert_write_held(claim)

    def test_rejects_reuse_of_a_retired_policy_revision(self):
        self.set_policy("p2", generation=2)
        with self.assertRaisesRegex(PublicationHeld, "policy revision cannot be reused"):
            self.set_policy("p1", generation=3)
        with self.assertRaisesRegex(PublicationHeld, "cannot claim this publication"):
            self.store.claim(self.receipt, owner="worker")

    def test_rejects_delayed_policy_with_an_older_source_generation(self):
        self.set_policy("p3", generation=3)
        with self.assertRaisesRegex(PublicationHeld, "policy generation is not current"):
            self.set_policy("p2", generation=2)

    def test_rejects_old_executor_after_pending_claim_changes_owner(self):
        claim = self.store.claim(self.receipt, owner="previous-worker")
        replacement = self.store.advance_fence(claim, new_owner="current-worker")
        self.assert_write_held(claim)
        self.assertEqual(self.store.publish(replacement)["manifest"]["payloadSha256"], claim.payload)

    def test_rejects_expiration_while_waiting_for_the_authoritative_write_lock(self):
        statement_entered = Event()

        class ObservedStore(SnapshotPublicationStore):
            @contextmanager
            def _connect(self):
                with super()._connect() as db:
                    db.set_trace_callback(
                        lambda statement: statement_entered.set() if "INSERT INTO publication" in statement else None,
                    )
                    yield db

        writer = ObservedStore(self.database)
        expires_at = int(time.time()) + 4
        claim = self.store.claim(replace(self.receipt, expires_at=expires_at), owner="worker")
        with ThreadPoolExecutor(max_workers=1) as pool, sqlite3.connect(self.database) as lock:
            lock.execute("BEGIN IMMEDIATE")
            pending = pool.submit(writer.publish, claim)
            self.assertTrue(statement_entered.wait(2))
            self.assertLess(time.time(), expires_at)
            while time.time() < expires_at + 0.1:
                time.sleep(0.05)
            self.assertFalse(pending.done())
            lock.rollback()
            with self.assertRaisesRegex(PublicationHeld, "publication commit denied"):
                pending.result(timeout=10)
        self.assertIsNone(self.store.reconcile(claim))

    def test_concurrent_delivery_and_lost_ack_recover_one_manifest(self):
        with sqlite3.connect(self.database) as db:
            db.executescript("""
                CREATE TABLE audit (event TEXT NOT NULL);
                CREATE TRIGGER count_publication AFTER INSERT ON publication
                    BEGIN INSERT INTO audit VALUES ('insert'); END;
                CREATE TRIGGER count_revision AFTER UPDATE ON publication
                    BEGIN INSERT INTO audit VALUES ('update'); END;
                CREATE TRIGGER count_deletion AFTER DELETE ON publication
                    BEGIN INSERT INTO audit VALUES ('delete'); END;
            """)
        claim = self.store.claim(self.receipt, owner="delivery-worker")
        ctx = multiprocessing.get_context("spawn")
        start = ctx.Event()
        workers = [ctx.Process(target=publish_and_exit, args=(self.database, claim, start)) for _ in range(2)]
        for worker in workers:
            worker.start()
        try:
            start.set()
            for worker in workers:
                worker.join(15)
            self.assertEqual([worker.exitcode for worker in workers], [75, 75])
        finally:
            for worker in workers:
                if worker.is_alive():
                    worker.terminate()
                    worker.join(5)
        first = SnapshotPublicationStore(self.database).reconcile(claim)
        second = SnapshotPublicationStore(self.database).reconcile(claim)
        self.assertEqual(first, second)
        self.assertEqual(first["manifest"]["payloadSha256"], claim.payload)
        with sqlite3.connect(self.database) as db:
            self.assertEqual(db.execute("SELECT count(*) FROM publication").fetchone(), (1,))
            self.assertEqual(db.execute("SELECT event FROM audit").fetchall(), [("insert",)])


if __name__ == "__main__":
    unittest.main()
