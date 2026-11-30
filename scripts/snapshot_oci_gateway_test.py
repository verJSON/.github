"""Verify the isolated OCI visibility boundary and independent continuity witness."""
from concurrent.futures import ThreadPoolExecutor
from dataclasses import replace
import hashlib
from http.client import HTTPConnection
from http.server import ThreadingHTTPServer
import json
from pathlib import Path
import sqlite3
import tempfile
from threading import Thread
import time
from types import SimpleNamespace
import unittest
from unittest.mock import patch

from snapshot_handoff import VerifiedSnapshotHandoff
from snapshot_oci_gateway import CONFIG, MANIFEST, NexusImage, OCIReader, OCIRequest, accepts_manifest, basic
from snapshot_publication import PublicationHeld, SnapshotPublicationStore


def digest(body):
    return "sha256:" + hashlib.sha256(body).hexdigest()


class SnapshotOciGatewayTest(unittest.TestCase):
    def setUp(self):
        directory = tempfile.TemporaryDirectory()
        self.addCleanup(directory.cleanup)
        self.root = Path(directory.name)
        self.database = self.root / "publication.db"
        self.witness = self.root / "current"
        SnapshotPublicationStore.initialize_pilot(self.database, self.witness)
        self.store = SnapshotPublicationStore(self.database, witness=self.witness)
        self.config = b'{"rootfs":{"type":"layers","diff_ids":[]}}'
        self.config_digest = digest(self.config)
        self.body = json.dumps({"schemaVersion": 2, "mediaType": MANIFEST, "layers": [], "config": {
            "mediaType": CONFIG, "digest": self.config_digest, "size": len(self.config),
        }}).encode()
        self.expected_digest = digest(self.body)
        now = int(time.time())
        self.receipt = VerifiedSnapshotHandoff(
            repository_authority="https://github.com", consumer="pilot",
            destination_id="pilot:nexus", subject_id=f"oci:demo/image@{self.expected_digest}",
            subject_sha256=self.expected_digest, policy_revision="pilot-1", payload_sha256="sha256:" + "2" * 64,
            issued_at=now - 1, expires_at=now + 60,
            snapshot={"repositoryId": "123", "tagRef": "refs/tags/v1", "tagObject": "3" * 40},
        )
        self.set_policy("pilot-1", 1)
        self.origin = NexusImage("172.18.0.2", 5000, "demo/image", self.expected_digest, basic("nexus", "example"))
        publisher = SimpleNamespace(
            store=self.store, payload=self.receipt.payload_sha256,
            scope_text=json.dumps(self.receipt.publication_scope, separators=(",", ":")),
            delivery=SimpleNamespace(snapshot_context={"version": "v1"}, subject_id=self.receipt.subject_id,
                                     subject_sha256=self.expected_digest),
        )
        self.reader = OCIReader(publisher, self.origin, "v1", basic("reader", "example"))
        self.tag_path = "/v2/demo/image/manifests/v1"

    def set_policy(self, revision, generation):
        self.store.set_policy(self.receipt.publication_scope, revision=revision, generation=generation,
                              tag_object=self.receipt.snapshot["tagObject"])

    def test_uncommitted_tag_and_digest_never_reach_nexus(self):
        self.store.claim(self.receipt, owner="publisher")
        with patch.object(self.origin, "_get") as fetch:
            self.assertIsNone(self.reader.read(self.tag_path, MANIFEST))
            self.assertIsNone(self.reader.read(f"/v2/demo/image/manifests/{self.expected_digest}", MANIFEST))
        fetch.assert_not_called()

    def test_committed_tag_and_associated_config_resolve_by_digest(self):
        self.store.publish(self.store.claim(self.receipt, owner="publisher"))
        with patch.object(self.origin, "_get", side_effect=[self.body, self.body, self.config]) as fetch:
            self.assertEqual(self.reader.read(self.tag_path, MANIFEST), (self.body, MANIFEST, self.expected_digest))
            self.assertEqual(self.reader.read(f"/v2/demo/image/blobs/{self.config_digest}", None)[0], self.config)
            self.assertEqual(fetch.call_args.args[:2], ("blobs", self.config_digest))

    def test_policy_revision_wins_before_tag_commit(self):
        claim = self.store.claim(self.receipt, owner="publisher")
        self.set_policy("revoked", 2)
        with self.assertRaisesRegex(PublicationHeld, "commit denied"):
            self.store.publish(claim)
        self.assertIsNone(self.reader.read(self.tag_path, None))

    def test_stale_database_is_held_by_the_separate_witness(self):
        claim = self.store.claim(self.receipt, owner="publisher")
        stale = self.root / "restored.db"
        with sqlite3.connect(self.database) as current, sqlite3.connect(stale) as backup:
            current.backup(backup)
        published = self.store.publish(claim)
        with self.assertRaisesRegex(PublicationHeld, "continuity check"):
            SnapshotPublicationStore(stale, witness=self.witness)
        restarted = SnapshotPublicationStore(self.database, witness=self.witness)
        self.assertEqual(restarted.reconcile(claim), published)

    def test_interrupted_checkpoint_cannot_restart_with_previous_authority(self):
        claim = self.store.claim(self.receipt, owner="publisher")
        advance = self.store._advance_witness

        def interrupted(db):
            advance(db)
            raise OSError("interrupted before the tag insert")

        with patch.object(self.store, "_advance_witness", side_effect=interrupted):
            with self.assertRaisesRegex(OSError, "interrupted before the tag insert"):
                self.store.publish(claim)
        with self.assertRaisesRegex(PublicationHeld, "continuity check"):
            SnapshotPublicationStore(self.database, witness=self.witness)

    def test_concurrent_identical_delivery_has_one_stable_outcome(self):
        claim = self.store.claim(self.receipt, owner="publisher")
        with ThreadPoolExecutor(max_workers=2) as workers:
            results = list(workers.map(self.store.publish, (claim, claim)))
        self.assertEqual(results[0], results[1])
        with sqlite3.connect(self.database) as db:
            self.assertEqual(db.execute("SELECT count(*) FROM publication").fetchone(), (1,))

    def test_conflicting_payload_cannot_advance_the_claim(self):
        self.store.claim(self.receipt, owner="publisher")
        conflict = replace(self.receipt, payload_sha256="sha256:" + "3" * 64)
        with self.assertRaisesRegex(PublicationHeld, "cannot claim this publication"):
            self.store.claim(conflict, owner="publisher")

    def test_exact_media_type_restriction_overrides_wildcard(self):
        self.assertFalse(accepts_manifest(f"{MANIFEST};q=0, */*"))
        self.assertTrue(accepts_manifest(f"application/json, {MANIFEST};q=0.5"))

    def test_reads_all_accept_fields_sent_by_oci_clients(self):
        self.store.publish(self.store.claim(self.receipt, owner="publisher"))
        with (patch.object(self.origin, "_get", return_value=self.body),
              ThreadingHTTPServer(("127.0.0.1", 0), OCIRequest) as server):
            server.reader = self.reader
            thread = Thread(target=server.serve_forever)
            thread.start()
            connection = HTTPConnection(*server.server_address, timeout=5)
            try:
                connection.putrequest("GET", self.tag_path)
                connection.putheader("Authorization", basic("reader", "example"))
                connection.putheader("Accept", "application/vnd.docker.distribution.manifest.v2+json")
                connection.putheader("Accept", MANIFEST)
                connection.endheaders()
                response = connection.getresponse()
                self.assertEqual(response.status, 200)
                self.assertEqual(response.read(), self.body)
            finally:
                connection.close()
                server.shutdown()
                thread.join()


if __name__ == "__main__":
    unittest.main()
