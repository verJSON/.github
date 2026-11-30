"""Exercise the protected demo client's route and credential boundaries."""
from urllib.error import HTTPError
import unittest
from unittest.mock import patch

import snapshot_release_policy_oidc as policy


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
            self.assertIs(policy.resolve_brokered_release_policy(
                policy.DEMO_REPOSITORY_ID, OIDC, "runner", phase="snapshot", contract_ref=contract,
            ), policy.SnapshotReleaseMode.ORDINARY)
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
            mode = policy.resolve_brokered_release_policy(policy.DEMO_REPOSITORY_ID, OIDC, "runner")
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


if __name__ == "__main__":
    unittest.main()
