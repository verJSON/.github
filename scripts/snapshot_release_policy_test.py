"""Exercise the protected GitHub snapshot release classifier."""
from copy import deepcopy
import json
import unittest
from unittest.mock import Mock, patch

from snapshot_release_policy import (
    ORGANIZATION_ID, PROPERTY, ReleasePolicyHeld, SnapshotReleaseMode, main, resolve_release_policy,
)


class SnapshotReleasePolicyTest(unittest.TestCase):
    def setUp(self):
        self.schema_path = f"orgs/verJSON/properties/schema/{PROPERTY}"
        self.repo_path = "repositories/123"
        self.schema = {
            "property_name": PROPERTY, "source_type": "organization",
            "value_type": "single_select", "values_editable_by": "org_actors",
            "required": False, "default_value": None, "allowed_values": ["ordinary", "authenticated-handoff"],
        }
        self.repository = {
            "id": 123, "owner": {"id": ORGANIZATION_ID, "type": "Organization"},
            "custom_properties": {PROPERTY: "authenticated-handoff"},
        }
        self.responses = {self.schema_path: self.schema, self.repo_path: self.repository}
        self.api = Mock(side_effect=lambda path: json.dumps(self.responses[path]).encode())

    def resolve(self):
        return resolve_release_policy(123, api_get=self.api)

    def test_both_explicit_repository_classifications(self):
        for mode in SnapshotReleaseMode:
            with self.subTest(mode=mode):
                self.repository["custom_properties"][PROPERTY] = mode.value
                self.assertIs(self.resolve(), mode)

    def test_missing_property_is_held(self):
        del self.repository["custom_properties"][PROPERTY]
        with self.assertRaisesRegex(ReleasePolicyHeld, "no explicit"):
            self.resolve()

    def test_github_may_omit_the_unset_optional_default(self):
        del self.schema["default_value"]
        self.assertIs(self.resolve(), SnapshotReleaseMode.AUTHENTICATED_HANDOFF)

    def test_enterprise_property_cannot_supply_the_organization_policy(self):
        self.schema["source_type"] = "enterprise"
        with self.assertRaisesRegex(ReleasePolicyHeld, "explicit organization control"):
            self.resolve()

    def test_inherited_ordinary_default_is_held(self):
        self.schema["default_value"] = "ordinary"
        with self.assertRaisesRegex(ReleasePolicyHeld, "explicit organization control"):
            self.resolve()
        self.api.assert_called_once_with(self.schema_path)

    def test_repository_editable_classification_is_held(self):
        self.schema["values_editable_by"] = "org_and_repo_actors"
        with self.assertRaisesRegex(ReleasePolicyHeld, "explicit organization control"):
            self.resolve()

    def test_other_organization_cannot_classify_dispatch(self):
        self.repository["owner"]["id"] += 1
        with self.assertRaisesRegex(ReleasePolicyHeld, "authorized organization or dispatch"):
            self.resolve()

    def test_other_repository_cannot_classify_dispatch(self):
        self.repository["id"] += 1
        with self.assertRaisesRegex(ReleasePolicyHeld, "authorized organization or dispatch"):
            self.resolve()

    def test_schema_change_during_resolution_is_held(self):
        changed = deepcopy(self.schema)
        changed["description"] = "new schema"
        self.api.side_effect = [json.dumps(row).encode() for row in (self.schema, self.repository, changed)]
        with self.assertRaisesRegex(ReleasePolicyHeld, "schema changed"):
            self.resolve()

    def test_unavailable_authority_is_held(self):
        self.api.side_effect = OSError("unavailable")
        with self.assertRaisesRegex(ReleasePolicyHeld, "authenticated GitHub policy read failed"):
            self.resolve()

    def test_ambiguous_property_response_is_held(self):
        raw = json.dumps(self.repository).replace(
            '"authenticated-handoff"', f'"authenticated-handoff", "{PROPERTY}": "ordinary"',
        )
        self.api.side_effect = [json.dumps(self.schema).encode(), raw.encode()]
        with self.assertRaisesRegex(ReleasePolicyHeld, "authenticated GitHub policy read failed"):
            self.resolve()

    @patch("snapshot_release_policy.resolve_release_policy", return_value=SnapshotReleaseMode.AUTHENTICATED_HANDOFF)
    @patch("builtins.print")
    @patch.dict("os.environ", {"GITHUB_REPOSITORY_ID": "123", "RELEASE_POLICY_READ_TOKEN": "fixture"})
    @patch("sys.argv", ["snapshot_release_policy.py", "--require-ordinary"])
    def test_preflight_holds_managed_route_before_ordinary_publication(self, output, resolve):
        self.assertEqual(main(), 1)
        self.assertIn("requires authenticated downstream completion", output.call_args.args[0])

    @patch("snapshot_release_policy.build_opener")
    @patch("builtins.print")
    @patch.dict("os.environ", {"GITHUB_REPOSITORY_ID": "123", "RELEASE_POLICY_READ_TOKEN": "fixture\ninvalid"})
    @patch("sys.argv", ["snapshot_release_policy.py"])
    def test_malformed_credentials_are_held_before_network_use(self, output, opener):
        self.assertEqual(main(), 1)
        self.assertIn("invalid immutable repository ID or protected policy read credential", output.call_args.args[0])
        self.assertNotIn("fixture", output.call_args.args[0])
        opener.assert_not_called()


if __name__ == "__main__":
    unittest.main()
