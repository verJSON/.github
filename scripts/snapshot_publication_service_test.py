import unittest
from unittest.mock import Mock, patch

from snapshot_publication_service import Publisher
from snapshot_publication import PublicationHeld


class PublisherBoundaryTest(unittest.TestCase):
    def setUp(self):
        self.publisher = Publisher.__new__(Publisher)
        self.publisher.actors = {"worker": "a" * 64, "operator": "b" * 64}
        self.publisher.scope = ("github", "123", "refs/tags/v1", "demo")
        self.publisher.scope_text = '["github","123","refs/tags/v1","demo"]'
        self.publisher.store = Mock()
        self.publisher.check_staged = None
        self.permit = {"generation": 1, "fence": 1, "payload": "sha256:" + "0" * 64, "owner": "another worker"}
        self.publisher.payload = self.permit["payload"]

    def test_unknown_credential_never_reaches_store(self):
        with self.assertRaisesRegex(PermissionError, "authorization required"):
            self.publisher.apply({"credential": "c" * 64, "method": "publish", "claim": self.permit})
        self.assertEqual(self.publisher.store.mock_calls, [])

    def test_worker_cannot_install_publication_policy(self):
        with self.assertRaisesRegex(PermissionError, "worker is restricted"):
            self.publisher.apply({"credential": "a" * 64, "method": "policy"})
        self.publisher.store.set_policy.assert_not_called()

    def test_operator_cannot_publish(self):
        with self.assertRaisesRegex(PermissionError, "operator is restricted"):
            self.publisher.apply({"credential": "b" * 64, "method": "publish", "claim": self.permit})
        self.publisher.store.publish.assert_not_called()

    def test_publish_uses_the_authenticated_identity_and_pinned_destination(self):
        self.publisher.apply({"credential": "a" * 64, "method": "publish", "claim": self.permit})
        claim = self.publisher.store.publish.call_args.args[0]
        self.assertEqual(claim.owner, "worker")
        self.assertEqual(claim.scope, self.publisher.scope_text)

    def test_claim_from_a_previous_route_is_held_before_write(self):
        previous = {**self.permit, "payload": "sha256:" + "1" * 64}
        with self.assertRaisesRegex(PublicationHeld, "claim differs from the protected receipt"):
            self.publisher.apply({"credential": "a" * 64, "method": "publish", "claim": previous})
        self.publisher.store.publish.assert_not_called()

    @patch("snapshot_publication_service.verify_snapshot_handoff")
    def test_invalid_delivery_does_not_reach_claim(self, verify):
        from pathlib import Path
        from snapshot_receipt_inspect import ReceiptError

        self.publisher.route = Path("protected-route")
        self.publisher.delivery = object()
        self.publisher.policy = object()
        verify.side_effect = ReceiptError("handoff envelope differs from authenticated delivery digest")
        with self.assertRaisesRegex(ReceiptError, "authenticated delivery digest"):
            self.publisher.apply({"credential": "a" * 64, "method": "deliver", "envelope": "YWJj"})
        self.publisher.store.claim.assert_not_called()


if __name__ == "__main__":
    unittest.main()
