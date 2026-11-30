"""Verify the isolated OCI visibility boundary and independent continuity witness."""
from concurrent.futures import ThreadPoolExecutor
from contextlib import contextmanager
from dataclasses import replace
import hashlib
from http.client import HTTPConnection, HTTPMessage, RemoteDisconnected
from http.server import ThreadingHTTPServer
from io import BytesIO
import json
from pathlib import Path
from socket import SHUT_RDWR
import sqlite3
import tempfile
from threading import Thread
import time
from types import SimpleNamespace
import unittest
from unittest.mock import Mock, patch

from snapshot_handoff import VerifiedSnapshotHandoff
from snapshot_oci_gateway import (
    CONFIG, MANIFEST, MAX_OBJECT, ORIGIN_READ_SECONDS, NexusImage, OCIReader, OCIRequest, accepts_manifest, basic,
)
from snapshot_publication import PublicationHeld, SnapshotPublicationStore


def digest(body):
    return "sha256:" + hashlib.sha256(body).hexdigest()


def nexus_connection(body, *, requested_digest=None, media_type=MANIFEST):
    response = Mock(status=200, read1=Mock(wraps=BytesIO(body).read1))
    headers = {"Docker-Content-Digest": requested_digest or digest(body), "Content-Type": media_type}
    response.getheader.side_effect = lambda key, default=None: headers.get(key, default)
    connection = Mock()
    connection.getresponse.return_value = response
    return connection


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
        self.configure_reader()
        self.tag_path = "/v2/demo/image/manifests/v1"

    def configure_reader(self, **limits):
        self.expected_digest = digest(self.body)
        self.receipt = replace(self.receipt, subject_id=f"oci:demo/image@{self.expected_digest}",
                               subject_sha256=self.expected_digest)
        self.origin = NexusImage("172.18.0.2", 5000, "demo/image", self.expected_digest, basic("nexus", "example"),
                                 **limits)
        publisher = SimpleNamespace(
            store=self.store, payload=self.receipt.payload_sha256,
            scope_text=json.dumps(self.receipt.publication_scope, separators=(",", ":")),
            delivery=SimpleNamespace(snapshot_context={"version": "v1"}, subject_id=self.receipt.subject_id,
                                     subject_sha256=self.expected_digest),
        )
        self.reader = OCIReader(publisher, self.origin, "v1", basic("reader", "example"))

    def add_layer(self, *, size=None, **descriptor_fields):
        layer = b"layer" * 20000
        manifest = json.loads(self.body)
        descriptor = {
            "mediaType": "application/vnd.oci.image.layer.v1.tar+gzip",
            "digest": digest(layer),
            "size": size if size is not None else len(layer),
        } | descriptor_fields
        manifest["layers"].append(descriptor)
        self.body = json.dumps(manifest).encode()
        self.configure_reader(max_layer_bytes=2 * len(layer), max_image_bytes=3 * len(layer))
        return layer

    def set_policy(self, revision, generation):
        self.store.set_policy(self.receipt.publication_scope, revision=revision, generation=generation,
                              tag_object=self.receipt.snapshot["tagObject"])

    def test_uncommitted_tag_and_digest_never_reach_nexus(self):
        self.store.claim(self.receipt, owner="publisher")
        with patch.object(self.origin, "_get") as fetch:
            for reference in (self.tag_path, f"/v2/demo/image/manifests/{self.expected_digest}"):
                with self.reader.read(reference, MANIFEST) as result:
                    self.assertIsNone(result)
        fetch.assert_not_called()

    def test_committed_tag_and_associated_config_resolve_by_digest(self):
        self.store.publish(self.store.claim(self.receipt, owner="publisher"))
        config = nexus_connection(self.config)
        with patch("snapshot_oci_gateway.HTTPConnection", side_effect=[
            nexus_connection(self.body), nexus_connection(self.body), config,
        ]):
            with self.reader.read(self.tag_path, MANIFEST) as result:
                self.assertEqual(result[:3], (len(self.body), MANIFEST, self.expected_digest))
                self.assertEqual(result[3].read(), self.body)
            with self.reader.read(f"/v2/demo/image/blobs/{self.config_digest}", None) as result:
                self.assertEqual(result[3].read(), self.config)
        self.assertEqual(config.request.call_args.args[:2], ("GET", f"/v2/demo/image/blobs/{self.config_digest}"))

    def test_committed_layer_larger_than_metadata_limit_is_verified_and_streamed(self):
        layer = self.add_layer()
        layer_digest = digest(layer)
        origin = nexus_connection(layer)
        self.store.publish(self.store.claim(self.receipt, owner="publisher"))
        with patch("snapshot_oci_gateway.HTTPConnection", side_effect=[nexus_connection(self.body), origin]):
            with self.reader.read(f"/v2/demo/image/blobs/{layer_digest}", None) as result:
                self.assertEqual(result[:3], (len(layer), "application/octet-stream", layer_digest))
                stream = result[3]
                self.assertEqual(stream.read(), layer)
        self.assertTrue(stream.closed)
        self.assertTrue(all(call.args[0] <= MAX_OBJECT for call in origin.getresponse.return_value.read1.call_args_list))

    def test_http_blob_refuses_origin_corruption_before_sending_a_body(self):
        layer = self.add_layer()
        path = f"/v2/demo/image/blobs/{digest(layer)}"
        self.store.publish(self.store.claim(self.receipt, owner="publisher"))
        corrupt = nexus_connection(layer[:-1] + b"x", requested_digest=digest(layer))
        with (patch("snapshot_oci_gateway.HTTPConnection", side_effect=[nexus_connection(self.body), corrupt]),
              ThreadingHTTPServer(("127.0.0.1", 0), OCIRequest) as server):
            server.reader = self.reader
            thread = Thread(target=server.serve_forever)
            thread.start()
            connection = HTTPConnection(*server.server_address, timeout=5)
            try:
                connection.request("GET", path, headers={"Authorization": basic("reader", "example")})
                response = connection.getresponse()
                self.assertEqual(response.status, 503)
                self.assertIsNone(response.getheader("Docker-Content-Digest"))
                self.assertEqual(response.read(), b"")
            finally:
                connection.close()
                server.shutdown()
                thread.join()

    def test_http_send_deadline_releases_spool_despite_partial_progress(self):
        body = BytesIO(b"x" * (3 * MAX_OBJECT))

        @contextmanager
        def read(*_, **__):
            with body:
                yield len(body.getbuffer()), "application/octet-stream", self.expected_digest, body

        request = object.__new__(OCIRequest)
        request.headers = HTTPMessage()
        request.headers["Authorization"] = basic("reader", "example")
        request.path = f"/v2/demo/image/blobs/{self.config_digest}"
        request.command = "GET"
        request.server = SimpleNamespace(reader=SimpleNamespace(authorization=self.reader.authorization, read=read))
        request.close_connection = False
        request.connection = Mock()
        request.wfile = Mock()
        request._reply = Mock()

        with patch("snapshot_oci_gateway.time.monotonic", side_effect=[0, 0, 1, 119.5, 120]):
            request.do_GET()

        self.assertEqual(request.wfile.write.call_count, 2)
        self.assertEqual([call.args[0] for call in request.connection.settimeout.call_args_list], [10, 10, 0.5])
        request._reply.assert_called_once_with(200, media_type="application/octet-stream",
                                               digest=self.expected_digest, size=3 * MAX_OBJECT)
        self.assertTrue(request.close_connection)
        self.assertTrue(body.closed)

    def test_unlisted_blob_is_never_requested_from_nexus(self):
        self.add_layer()
        self.store.publish(self.store.claim(self.receipt, owner="publisher"))
        with patch("snapshot_oci_gateway.HTTPConnection", return_value=nexus_connection(self.body)) as connect:
            with self.reader.read(f"/v2/demo/image/blobs/sha256:{'7' * 64}", None) as result:
                self.assertIsNone(result)
        connect.assert_called_once()

    def test_legacy_layerless_route_does_not_admit_layers(self):
        self.add_layer()
        self.configure_reader()
        with patch("snapshot_oci_gateway.HTTPConnection", return_value=nexus_connection(self.body)):
            with self.assertRaisesRegex(PublicationHeld, "unauthorized OCI descriptor"):
                self.origin.manifest()

    def test_image_size_limit_includes_the_config(self):
        layer = self.add_layer()
        self.configure_reader(max_layer_bytes=len(layer), max_image_bytes=len(layer))
        with patch("snapshot_oci_gateway.HTTPConnection", return_value=nexus_connection(self.body)):
            with self.assertRaisesRegex(PublicationHeld, "exceeds its protected image size"):
                self.origin.manifest()

    def test_external_blob_urls_are_rejected_before_staging(self):
        self.add_layer(urls=["https://example.invalid/layer"])
        with patch("snapshot_oci_gateway.HTTPConnection", return_value=nexus_connection(self.body)) as connect:
            with self.assertRaisesRegex(PublicationHeld, "unauthorized OCI descriptor"):
                self.origin.check_staged()
        connect.assert_called_once()

    def test_staging_checks_layer_bytes_before_publication(self):
        layer = self.add_layer()
        origin = nexus_connection(layer[:-1] + b"x", requested_digest=digest(layer))
        with patch("snapshot_oci_gateway.HTTPConnection", side_effect=[
            nexus_connection(self.body), nexus_connection(self.config), origin,
        ]):
            with self.assertRaisesRegex(PublicationHeld, "bytes differ from the authorized digest"):
                self.origin.check_staged()
        origin.close.assert_called_once()

    def test_origin_deadline_interrupts_blocked_response_reads(self):
        for phase in ("headers", "body"):
            with self.subTest(phase=phase):
                connection = nexus_connection(self.body)
                connected = connection.sock
                response = connection.getresponse.return_value
                now = [0]
                with (patch("snapshot_oci_gateway.time.monotonic", side_effect=lambda: now[0]),
                      patch("snapshot_oci_gateway.HTTPConnection", return_value=connection),
                      patch("snapshot_oci_gateway.Timer", create=True) as watchdog):
                    def stalled(*_):
                        now[0] = ORIGIN_READ_SECONDS
                        watchdog.assert_called_once()
                        _, shutdown, interrupted = watchdog.call_args.args
                        shutdown(*interrupted)
                        connected.shutdown.assert_called_once_with(SHUT_RDWR)
                        raise RemoteDisconnected("origin connection interrupted")

                    if phase == "headers":
                        connection.getresponse.side_effect = stalled
                    else:
                        def detach_socket():
                            connection.sock = None
                            return response

                        connection.getresponse.side_effect = detach_socket
                        response.read1.side_effect = stalled
                    with self.assertRaisesRegex(PublicationHeld, "verification exceeded its deadline"):
                        self.origin.manifest()
                    watchdog.return_value.cancel.assert_called_once()
                    self.assertEqual(response.close.call_count, int(phase == "body"))
                    connection.close.assert_called_once()

    def test_staging_consumes_one_deadline_across_manifest_and_blobs(self):
        manifest = nexus_connection(self.body)
        clock = [0]
        body = BytesIO(self.body)

        def slow_manifest(size):
            clock[0] = ORIGIN_READ_SECONDS - 1
            return body.read1(size)

        manifest.getresponse.return_value.read1.side_effect = slow_manifest
        with (patch("snapshot_oci_gateway.time.monotonic", side_effect=lambda: clock[0]),
              patch("snapshot_oci_gateway.Timer", create=True),
              patch("snapshot_oci_gateway.HTTPConnection", side_effect=[manifest, nexus_connection(self.config)]) as connect):
            self.origin.check_staged()
        self.assertEqual([call.kwargs["timeout"] for call in connect.call_args_list], [5, 1])

    def test_expired_origin_budget_prevents_a_new_connection(self):
        with (patch("snapshot_oci_gateway.time.monotonic", return_value=1),
              patch("snapshot_oci_gateway.HTTPConnection") as connect,
              self.assertRaisesRegex(PublicationHeld, "verification exceeded its deadline")):
            self.origin.manifest(deadline=1)
        connect.assert_not_called()

    def test_digest_match_with_wrong_descriptor_size_holds_read(self):
        layer = self.add_layer(size=100001)
        self.store.publish(self.store.claim(self.receipt, owner="publisher"))
        with patch("snapshot_oci_gateway.HTTPConnection", side_effect=[nexus_connection(self.body), nexus_connection(layer)]):
            with self.assertRaisesRegex(PublicationHeld, "blob size differs from the authorized manifest"):
                with self.reader.read(f"/v2/demo/image/blobs/{digest(layer)}", None):
                    self.fail("size mismatch reached the response")

    def test_head_checks_layer_without_spooling_a_payload(self):
        layer = self.add_layer()
        self.store.publish(self.store.claim(self.receipt, owner="publisher"))
        with (patch("snapshot_oci_gateway.HTTPConnection", side_effect=[nexus_connection(self.body), nexus_connection(layer)]),
              patch("snapshot_oci_gateway.TemporaryFile") as spool):
            with self.reader.read(f"/v2/demo/image/blobs/{digest(layer)}", None, include_body=False) as result:
                self.assertEqual(result, (len(layer), "application/octet-stream", digest(layer), None))
        spool.assert_not_called()

    def test_policy_revision_wins_before_tag_commit(self):
        claim = self.store.claim(self.receipt, owner="publisher")
        self.set_policy("revoked", 2)
        with self.assertRaisesRegex(PublicationHeld, "commit denied"):
            self.store.publish(claim)
        with self.reader.read(self.tag_path, None) as result:
            self.assertIsNone(result)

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
