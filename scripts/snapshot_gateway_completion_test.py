"""Exercise the canonical consumer's signed gateway completion contract."""
import base64
from copy import deepcopy
from hashlib import sha256
import json
from pathlib import Path
import subprocess
import unittest

from snapshot_gateway_completion import LIFETIME, encode, require_frozen_tag, sign_completion, verify_completion
from snapshot_receipt_inspect import ReceiptError


NOW = 1796030000


class GatewayCompletionTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.key = subprocess.check_output(["openssl", "genpkey", "-algorithm", "Ed25519"])
        cls.public_key = subprocess.check_output(["openssl", "pkey", "-pubout"], input=cls.key).decode("ascii")

    def setUp(self):
        self.policy = json.loads(Path(__file__).with_name("snapshot_completion_route.json").read_bytes())
        self.policy["publicKey"] = self.public_key
        self.repository = self.policy["scope"][1]
        self.version = self.policy["scope"][2].removeprefix("refs/tags/")
        self.result = {"committedAt": NOW - 100, "manifest": {
            "operationId": "sha256:" + sha256(encode(self.policy["scope"])).hexdigest(),
            "payloadSha256": self.policy["payloadSha256"], "publicationScope": self.policy["scope"].copy(),
            "subjectId": self.policy["subjectId"], "subjectSha256": self.policy["subjectSha256"],
            "snapshot": {"schemaVersion": 1, "kind": "snapshot-receipt-prototype", "repositoryId": self.repository,
                         "runId": "234", "runAttempt": "1", "producerWorkflow": "workflow@revision",
                         "version": self.version, "tagRef": self.policy["scope"][2], "tagObject": self.policy["tagObject"],
                         "sourceCommit": "1" * 40, "snapshotCommit": "2" * 40, "snapshotTree": "3" * 40,
                         "changelogSha256": "sha256:" + "4" * 64},
        }}

    def verify(self, evidence, **changes):
        arguments = {"repository": self.repository, "version": self.version, "now": NOW} | changes
        return verify_completion(evidence, self.policy, **arguments)

    def test_authenticates_a_prior_committed_publication_for_the_same_tag(self):
        evidence = sign_completion(self.result, self.key, now=NOW)
        snapshot, expires = self.verify(evidence)
        self.assertEqual(snapshot["snapshotCommit"], "2" * 40)
        self.assertEqual(expires, NOW + LIFETIME)

    def test_absent_completion_holds(self):
        with self.assertRaisesRegex(ReceiptError, "completion is required"):
            self.verify("")

    def test_substituted_signature_holds(self):
        envelope = json.loads(base64.b64decode(sign_completion(self.result, self.key, now=NOW)))
        envelope["signature"] = base64.b64encode(b"unrelated signature").decode("ascii")
        with self.assertRaisesRegex(ReceiptError, "signature is invalid"):
            self.verify(base64.b64encode(encode(envelope)).decode("ascii"))

    def test_replay_into_another_repository_or_version_holds(self):
        evidence = sign_completion(self.result, self.key, now=NOW)
        for target in ({"repository": "20"}, {"version": "v20"}):
            with self.subTest(target=target), self.assertRaisesRegex(ReceiptError, "no protected gateway route"):
                self.verify(evidence, **target)

    def test_freshness_is_checked_again_before_publication(self):
        evidence = sign_completion(self.result, self.key, now=NOW)
        with self.assertRaisesRegex(ReceiptError, "completion is stale"):
            self.verify(evidence, now=NOW + LIFETIME)

    def test_other_immutable_tag_object_holds_even_when_signed(self):
        self.result["manifest"]["snapshot"]["tagObject"] = "f" * 40
        with self.assertRaisesRegex(ReceiptError, "protected immutable tag"):
            self.verify(sign_completion(self.result, self.key, now=NOW))

    def test_other_publication_digest_holds_even_when_signed(self):
        self.result["manifest"]["subjectSha256"] = "sha256:" + "f" * 64
        with self.assertRaisesRegex(ReceiptError, "scope, receipt and subject"):
            self.verify(sign_completion(self.result, self.key, now=NOW))

    def test_ruleset_revision_preserves_the_independently_frozen_tag(self):
        rules = {"id": self.policy["ruleset"], "target": "tag", "enforcement": "active",
                 "updated_at": self.policy["ruleRevision"],
                 "conditions": {"ref_name": {"exclude": [], "include": [self.policy["scope"][2]]}},
                 "rules": [{"type": "update"}, {"type": "deletion"}]}
        require_frozen_tag(rules, self.policy)
        for changes in ({"enforcement": "disabled"}, {"updated_at": "2026-01-01T00:00:00Z"},
                        {"bypass_actors": [{"actor_id": 1}]}):
            with self.subTest(changes=changes), self.assertRaisesRegex(ReceiptError, "ruleset no longer matches"):
                require_frozen_tag(deepcopy(rules) | changes, self.policy)


if __name__ == "__main__":
    unittest.main()
