"""Exercise the protected demo client's route and credential boundaries."""
from hashlib import sha256
import json
import os
from pathlib import Path
import subprocess
from urllib.error import HTTPError
import unittest
from unittest.mock import patch

import snapshot_release_policy_oidc as policy
from snapshot_gateway_completion import LIFETIME, encode, sign_completion


OIDC = "https://pipelinesghubeus1.actions.githubusercontent.com/oidc/token?api-version=2"


class SnapshotPolicyOidcTest(unittest.TestCase):
    def test_requests_the_exact_broker_audience(self):
        self.assertEqual(
            policy.assertion_endpoint(OIDC, policy.DEMO_BROKER),
            OIDC + "&audience=https%3A%2F%2Fnonprod.snapshot.verjson.com%2Fv1%2Fpolicy-token",
        )

    def test_unsafe_endpoint_stops_before_using_the_runner_credential(self):
        with patch.object(policy, "request") as request:
            with self.assertRaisesRegex(policy.ReleasePolicyHeld, "endpoint is invalid"):
                policy.resolve_brokered_release_policy(
                    policy.DEMO_REPOSITORY_ID, "https://example.invalid/oidc", "runner",
                )
        request.assert_not_called()

    def test_preselected_audience_is_held(self):
        with self.assertRaisesRegex(policy.ReleasePolicyHeld, "already sets an audience"):
            policy.assertion_endpoint(OIDC + "&audience=other", policy.DEMO_BROKER)

    def test_fixed_phase_uses_distinct_audience_at_same_endpoint(self):
        contract = "3" * 40
        with (patch.object(policy, "request", side_effect=[
            (200, b'{"value":"assertion"}'), (200, b'{"token":"reader"}'), (204, b""),
        ]) as request, patch.object(policy, "resolve_release_policy", return_value=policy.SnapshotReleaseMode.ORDINARY)):
            self.assertEqual(policy.resolve_brokered_release_policy(
                policy.DEMO_REPOSITORY_ID, OIDC, "runner", phase="snapshot", contract_ref=contract,
            ), (policy.SnapshotReleaseMode.ORDINARY, None))
        self.assertTrue(request.call_args_list[0].args[1].endswith(f"%2Fpolicy-token%2Fsnapshot%2F{contract}"))
        self.assertEqual(request.call_args_list[1].args, ("POST", policy.DEMO_BROKER, "assertion"))

    def test_phase_without_an_immutable_contract_holds_before_using_credentials(self):
        with patch.object(policy, "request") as request:
            with self.assertRaisesRegex(policy.ReleasePolicyHeld, "snapshot policy contract is invalid"):
                policy.resolve_brokered_release_policy(policy.DEMO_REPOSITORY_ID, OIDC, "runner", phase="snapshot")
        request.assert_not_called()

    def test_other_repository_is_held_before_using_the_runner_credential(self):
        with patch.object(policy, "request") as request:
            with self.assertRaisesRegex(policy.ReleasePolicyHeld, "no admitted broker route"):
                policy.resolve_brokered_release_policy(123, OIDC, "runner")
        request.assert_not_called()

    def test_checks_policy_with_only_the_child_token_and_revokes_it(self):
        with (patch.object(policy, "request", side_effect=[
            (200, b'{"value":"assertion"}'), (200, b'{"token":"reader"}'), (200, b"{}"), (204, b""),
        ]) as request, patch.object(policy, "resolve_release_policy") as resolve):
            def check(repository, *, api_get):
                self.assertEqual(repository, policy.DEMO_REPOSITORY_ID)
                self.assertEqual(api_get("repositories/1281540063"), b"{}")
                return policy.SnapshotReleaseMode.AUTHENTICATED_HANDOFF

            resolve.side_effect = check
            mode, _ = policy.resolve_brokered_release_policy(policy.DEMO_REPOSITORY_ID, OIDC, "runner")
        self.assertIs(mode, policy.SnapshotReleaseMode.AUTHENTICATED_HANDOFF)
        self.assertEqual([call.args[2] for call in request.call_args_list], [
            "runner", "assertion", "reader", "reader",
        ])
        request.assert_called_with("DELETE", policy.GITHUB_API + "installation/token", "reader")

    def test_revokes_the_grant_even_when_policy_read_fails(self):
        failure = HTTPError(policy.GITHUB_API, 403, "forbidden", {}, None)
        with patch.object(policy, "request", side_effect=[
            (200, b'{"value":"assertion"}'), (200, b'{"token":"reader"}'), failure, (204, b""),
        ]) as request:
            with self.assertRaisesRegex(policy.ReleasePolicyHeld, "GitHub policy read failed"):
                policy.resolve_brokered_release_policy(policy.DEMO_REPOSITORY_ID, OIDC, "runner")
        request.assert_called_with("DELETE", policy.GITHUB_API + "installation/token", "reader")

    def test_successful_classification_remains_held_when_revocation_is_unconfirmed(self):
        with (patch.object(policy, "request", side_effect=[
            (200, b'{"value":"assertion"}'), (200, b'{"token":"reader"}'), (200, b"{}"),
        ]), patch.object(policy, "resolve_release_policy", return_value=policy.SnapshotReleaseMode.ORDINARY)):
            with self.assertRaisesRegex(policy.ReleasePolicyHeld, "did not accept policy-token revocation"):
                policy.resolve_brokered_release_policy(policy.DEMO_REPOSITORY_ID, OIDC, "runner")

    def test_new_release_uses_broker_binding_with_the_pinned_gateway_key(self):
        anchor = json.loads(Path(__file__).with_name("snapshot_completion_route.json").read_bytes())
        binding = {key: value for key, value in anchor.items() if key != "publicKey"}
        binding["scope"] = [*anchor["scope"][:2], "refs/tags/v0.0.1", anchor["scope"][3]]
        binding["tagObject"] = "a" * 40
        key = subprocess.check_output(["openssl", "genpkey", "-algorithm", "Ed25519"])
        anchor["publicKey"] = subprocess.check_output(["openssl", "pkey", "-pubout"], input=key).decode("ascii")
        snapshot = {
            "schemaVersion": 1, "kind": "snapshot-receipt-prototype", "repositoryId": "1281540063",
            "runId": "234", "runAttempt": "1", "producerWorkflow": "workflow@revision",
            "version": "v0.0.1", "tagRef": binding["scope"][2], "tagObject": binding["tagObject"],
            "sourceCommit": "1" * 40, "snapshotCommit": "2" * 40, "snapshotTree": "3" * 40,
            "changelogSha256": "sha256:" + "4" * 64,
        }
        committed = {name: binding[name] for name in ("payloadSha256", "subjectId", "subjectSha256")}
        committed.update(publicationScope=binding["scope"], snapshot=snapshot,
                         operationId="sha256:" + sha256(encode(binding["scope"])).hexdigest())
        now = 1796030000
        evidence = sign_completion({"committedAt": now - 100, "manifest": committed}, key, now=now)
        rules = {
            "id": binding["ruleset"], "target": "tag", "enforcement": "active", "bypass_actors": [],
            "updated_at": binding["ruleRevision"],
            "conditions": {"ref_name": {"exclude": [], "include": [binding["scope"][2]]}},
            "rules": [{"type": "update"}, {"type": "deletion"}],
        }
        checks = [
            (200, b'{"value":"assertion"}'),
            (200, json.dumps({"token": "reader", "completion_policy": binding}).encode()),
            (200, json.dumps(rules).encode()),
            (204, b""),
        ]
        with (patch.object(policy, "request", side_effect=checks) as request,
              patch.object(policy, "resolve_release_policy", return_value=policy.SnapshotReleaseMode.AUTHENTICATED_HANDOFF),
              patch.object(policy.time, "time", return_value=now),
              patch.object(policy.Path, "read_bytes", return_value=json.dumps(anchor).encode())):
            mode, completion = policy.resolve_brokered_release_policy(
                policy.DEMO_REPOSITORY_ID, OIDC, "runner", phase="publish", contract_ref="3" * 40,
                completion_request=("v0.0.1", evidence),
            )

        self.assertIs(mode, policy.SnapshotReleaseMode.AUTHENTICATED_HANDOFF)
        self.assertEqual(completion, (snapshot, now + LIFETIME))
        self.assertEqual(request.call_args_list[2].args, (
            "GET", policy.GITHUB_API + f"repos/verJSON/demo-repository/rulesets/{binding['ruleset']}", "reader",
        ))
        request.assert_called_with("DELETE", policy.GITHUB_API + "installation/token", "reader")

    def test_invalid_broker_binding_revokes_token_before_using_the_ruleset_id(self):
        anchor = json.loads(Path(__file__).with_name("snapshot_completion_route.json").read_bytes())
        version = anchor["scope"][2].removeprefix("refs/tags/")
        binding = {key: value for key, value in anchor.items() if key != "publicKey"} | {"ruleset": True}
        checks = [
            (200, b'{"value":"assertion"}'),
            (200, json.dumps({"token": "reader", "completion_policy": binding}).encode()),
            (204, b""),
        ]
        with (patch.object(policy, "request", side_effect=checks) as request,
              patch.object(policy, "resolve_release_policy", return_value=policy.SnapshotReleaseMode.AUTHENTICATED_HANDOFF),
              patch.object(policy, "verify_completion") as verify):
            with self.assertRaisesRegex(policy.ReleasePolicyHeld, "broker completion binding is invalid"):
                policy.resolve_brokered_release_policy(
                    policy.DEMO_REPOSITORY_ID, OIDC, "runner", phase="preflight", contract_ref="3" * 40,
                    completion_request=(version, "attestation"),
                )
        verify.assert_not_called()
        request.assert_called_with("DELETE", policy.GITHUB_API + "installation/token", "reader")

    def test_legacy_exact_binding_is_confined_to_the_test_branch(self):
        anchor = json.loads(Path(__file__).with_name("snapshot_completion_route.json").read_bytes())
        version = anchor["scope"][2].removeprefix("refs/tags/")
        grant = {"token": "reader"}
        with patch.dict(os.environ, {"GITHUB_REF": "refs/heads/test/1954-policy-broker-release-write"}):
            self.assertEqual(policy.protected_completion_binding(grant, policy.DEMO_REPOSITORY_ID, version), anchor)
        with (patch.dict(os.environ, {"GITHUB_REF": "refs/heads/main"}),
              self.assertRaisesRegex(policy.ReleasePolicyHeld, "broker completion binding is required")):
            policy.protected_completion_binding(grant, policy.DEMO_REPOSITORY_ID, version)


if __name__ == "__main__":
    unittest.main()
