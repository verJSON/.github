"""Exercise the scoped request admission and durable one-mint reservation."""
from concurrent.futures import ThreadPoolExecutor
from datetime import datetime, timedelta, timezone
import json
from pathlib import Path
import sqlite3
import sys
import tempfile
import unittest
from unittest.mock import Mock, patch

from signer import Denied, ISSUER, PERMISSIONS, POLICY_WORKFLOW, REPOSITORY, WORKFLOW, Route, mint, reserve


class RouteTests(unittest.TestCase):
    def setUp(self):
        self.now = 1796001592
        self.route = Route("refs/heads/test/1954-policy-broker-durable", "2" * 40,
                           "https://179.236.93.67/v1/policy-token")
        self.claims = {
            "iss": ISSUER, "aud": self.route.audience, "sub": f"repo:{REPOSITORY}:ref:{self.route.ref}",
            "repository": REPOSITORY, "repository_id": "1281540063", "repository_owner_id": "279365001",
            "repository_visibility": "private", "ref": self.route.ref, "sha": self.route.sha,
            "workflow_ref": f"{WORKFLOW}@{self.route.ref}", "workflow_sha": self.route.sha,
            "event_name": "workflow_dispatch", "runner_environment": "github-hosted",
            "iat": self.now - 10, "nbf": self.now - 15, "exp": self.now + 200,
            "run_id": "4567", "run_attempt": "1",
        }

    def test_exact_demo_attempt_is_bound(self):
        self.assertEqual(self.route.bind(self.claims, self.now), ("4567", "1"))

    def test_fresh_assertion_accepts_github_not_before_skew(self):
        claims = {**self.claims, "nbf": self.now - 300}
        self.assertEqual(self.route.bind(claims, self.now), ("4567", "1"))

    def test_wrong_identity_is_held(self):
        for field, value in {
            "repository_id": "456", "repository_owner_id": "989", "aud": [self.route.audience],
            "sub": "different-subject", "sha": "f" * 40, "workflow_sha": "a" * 40,
            "ref": "refs/heads/main", "runner_environment": "self-hosted", "event_name": "pull_request",
        }.items():
            with self.subTest(field=field), self.assertRaisesRegex(Denied, "protected demo route"):
                self.route.bind({**self.claims, field: value}, self.now)

    def test_out_of_window_assertion_is_held(self):
        for changes in ({"exp": self.now}, {"iat": True}, {"nbf": self.now + 20}, {"exp": self.now + 601}):
            with self.subTest(changes=changes), self.assertRaisesRegex(Denied, "allowed time window"):
                self.route.bind({**self.claims, **changes}, self.now)

    def test_malformed_attempt_is_held(self):
        with self.assertRaisesRegex(Denied, "exact attempt"):
            self.route.bind({**self.claims, "run_attempt": "01"}, self.now)

    def test_reusable_workflow_is_pinned_and_each_phase_has_an_audience(self):
        reusable = "3" * 40
        lane = Route(self.route.ref, self.route.sha,
                     "https://nonprod.snapshot.verjson.com/v1/policy-token", reusable)
        claims = {**self.claims, "aud": f"{lane.audience}/publish/{reusable}",
                  "job_workflow_ref": f"{POLICY_WORKFLOW}@{reusable}", "job_workflow_sha": reusable}
        self.assertEqual(lane.bind(claims, self.now), ("4567", "1"))
        self.assertEqual(lane.phase(claims), "publish")
        with self.assertRaisesRegex(Denied, "protected demo route"):
            lane.bind({**claims, "job_workflow_sha": "4" * 40}, self.now)
        with self.assertRaisesRegex(Denied, "admitted policy phase"):
            lane.bind({**claims, "aud": f"{lane.audience}/other/{reusable}"}, self.now)

    def test_policy_audience_requires_the_admitted_contract(self):
        reusable = "3" * 40
        lane = Route(self.route.ref, self.route.sha,
                     "https://nonprod.snapshot.verjson.com/v1/policy-token", reusable)
        claims = {**self.claims, "aud": f"{lane.audience}/snapshot/{'4' * 40}",
                  "job_workflow_ref": f"{POLICY_WORKFLOW}@{reusable}", "job_workflow_sha": reusable}
        with self.assertRaisesRegex(Denied, "admitted policy phase and contract"):
            lane.bind(claims, self.now)

    def test_main_route_requires_generated_caller_and_only_admits_completion_phases(self):
        reusable = "3" * 40
        workflow = f"{REPOSITORY}/.github/workflows/release.yml"
        audience = "https://nonprod.snapshot.verjson.com/v1/policy-token"
        with self.assertRaisesRegex(Denied, "invalid protected demo route"):
            Route("refs/heads/main", self.route.sha, audience, reusable, workflow)
        binding = {"scope": ["https://github.com", "1281540063", "refs/tags/v0.0.1", "approved-destination"]}
        lane = Route("refs/heads/main", self.route.sha, audience, reusable, workflow, completion_policy=binding)
        claims = {**self.claims, "aud": f"{audience}/publish/{reusable}", "ref": lane.ref,
                  "sub": f"repo:{REPOSITORY}:ref:{lane.ref}", "workflow_ref": f"{workflow}@{lane.ref}",
                  "job_workflow_ref": f"{POLICY_WORKFLOW}@{reusable}", "job_workflow_sha": reusable}

        self.assertEqual(lane.bind(claims, self.now), ("4567", "1"))
        self.assertEqual(lane.phase(claims), "publish")
        with self.assertRaisesRegex(Denied, "admitted policy phase"):
            lane.bind({**claims, "aud": f"{audience}/snapshot/{reusable}"}, self.now)
        with self.assertRaisesRegex(Denied, "protected demo route"):
            lane.bind({**claims, "sha": "4" * 40}, self.now)


class ReservationTests(unittest.TestCase):
    def test_duplicate_delivery_reserves_once_across_connections(self):
        with tempfile.TemporaryDirectory() as directory:
            database = Path(directory) / "attempts.sqlite3"

            def reserve_once(_):
                try:
                    reserve(database, "4567", "1")
                    return "reserved"
                except Denied as failure:
                    self.assertEqual(str(failure), "GitHub attempt already reserved")
                    return "held"

            with ThreadPoolExecutor(max_workers=2) as workers:
                self.assertCountEqual(workers.map(reserve_once, range(2)), ["reserved", "held"])
            with self.assertRaisesRegex(Denied, "already reserved"):
                reserve(database, "4567", "1")
            reserve(database, "4567", "2")
            with sqlite3.connect(database) as result:
                rows = result.execute("SELECT run, attempt FROM reservations ORDER BY attempt").fetchall()
            self.assertEqual(rows, [("4567", "1"), ("4567", "2")])

    def test_reusable_workflow_reservations_are_per_authorized_phase(self):
        with tempfile.TemporaryDirectory() as directory:
            database = Path(directory) / "attempts.sqlite3"
            reserve(database, "4567", "1")
            reserve(database, "4567", "1", "preflight")
            reserve(database, "4567", "1", "publish")
            with self.assertRaisesRegex(Denied, "already reserved"):
                reserve(database, "4567", "1", "publish")
            with self.assertRaisesRegex(Denied, "already reserved"):
                reserve(database, "4567", "1")


class MintTests(unittest.TestCase):
    def setUp(self):
        directory = self.enterContext(tempfile.TemporaryDirectory())
        self.credentials = Path(directory) / "vault"
        self.credentials.write_text(json.dumps({"clientId": "fixture", "clientSecret": "fixture"}))
        self.jwt = Mock()
        self.jwt.encode.return_value = "app-proof"
        self.enterContext(patch.dict(sys.modules, jwt=self.jwt))
        self.session = {"tokenType": "Bearer", "expiresIn": 120, "accessTokenMaxTTL": 120,
                        "accessToken": "vault-token"}
        self.key = {"secret": {"secretKey": "RELEASE_APP_PRIVATE_KEY", "secretValue": "fixture-key"}}
        self.grant = {"token": "child", "permissions": PERMISSIONS,
                      "expires_at": (datetime.now(timezone.utc) + timedelta(minutes=59)).isoformat()}
        self.repos = {"total_count": 1, "repositories": [{"id": 1281540063}]}

    def test_mint_requests_only_the_demo_read_scope(self):
        with patch("signer.request", side_effect=[self.session, self.key, self.grant, self.repos]) as provider:
            self.assertEqual(mint(self.credentials), {"token": "child", "expires_at": self.grant["expires_at"]})
        self.assertEqual(provider.call_args_list[2].kwargs["body"], {
            "repository_ids": [1281540063], "permissions": PERMISSIONS,
        })

    def test_longer_vault_lease_stops_before_key_read(self):
        with patch("signer.request", return_value={**self.session, "expiresIn": 121}) as provider:
            with self.assertRaisesRegex(Denied, "signer lease"):
                mint(self.credentials)
            provider.assert_called_once()

    def test_unexpected_installation_scope_is_revoked(self):
        extra = {**self.grant, "permissions": {**PERMISSIONS, "contents": "write"}}
        with patch("signer.request", side_effect=[self.session, self.key, extra, self.repos, None]) as provider:
            with self.assertRaisesRegex(Denied, "different installation scope"):
                mint(self.credentials)
        self.assertEqual(provider.call_args.kwargs, {"method": "DELETE", "bearer": "child"})


if __name__ == "__main__":
    unittest.main()
