#!/usr/bin/env python3
import contextlib
import copy
import importlib.util
import io
import json
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest
from unittest import mock
from datetime import datetime, timezone

import yaml


ROOT = Path(__file__).resolve().parents[1]
SCRIPT = ROOT / "scripts/authn-type-surface-ruleset.py"
SPEC = importlib.util.spec_from_file_location("authn_type_surface_ruleset", SCRIPT)
MODULE = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(MODULE)
SHA = "a" * 40
HEAD = "b" * 40
PREVIOUS = "c" * 40
AUTHN_ID = 1302124584


def actions_state_pages(state):
    """The ADR 0252 paused-state reads for verjson-authn, as gh pages."""
    return {
        "orgs/Verjson/repos?type=all&per_page=100": [[
            {"id": AUTHN_ID, "name": "verjson-authn", "default_branch": "main"},
        ]],
        "orgs/Verjson/properties/values?per_page=100": [[{
            "repository_name": "verjson-authn",
            "properties": [{"property_name": "verjson-actions-state", "value": state}],
        }]],
    }


class AuthnTypeSurfaceRulesetTest(unittest.TestCase):
    def setUp(self):
        self.contract = MODULE.read_contract()

    def test_required_workflow_keeps_acquisition_canonical_and_execution_secretless(self):
        MODULE.validate_workflow()
        workflow = yaml.safe_load(MODULE.WORKFLOW.read_text(encoding="utf-8"))
        job = workflow["jobs"]["type-surface"]
        self.assertEqual(
            "Verjson/.github/.github/workflows/node-ci-protected.yml@"
            "576707fe0be0dabe43ea57c504575f8cda88b0d2",
            job["uses"],
        )
        self.assertEqual("read", workflow["permissions"]["statuses"])
        self.assertTrue(job["with"]["secretless-pr"])
        self.assertEqual(
            {"NODE_AUTH_TOKEN": "${{ secrets.GITHUB_TOKEN }}"},
            job["secrets"],
        )

    def test_required_workflow_is_exact_generator_output(self):
        generated = subprocess.run(
            [
                "python3",
                str(ROOT / "scripts/gen-authn-type-surface-required-workflow.py"),
                MODULE.NODE_CI_SHA,
            ],
            check=True,
            text=True,
            stdout=subprocess.PIPE,
        ).stdout

        self.assertEqual(
            generated,
            MODULE.WORKFLOW.read_text(encoding="utf-8"),
        )

    def test_required_workflow_pin_resolves_to_deferred_ci_contract(self):
        current = MODULE.read_pinned_node_ci_workflow(MODULE.NODE_CI_SHA)
        self.assertIsInstance(current["jobs"]["deferred-ci"], dict)

        with self.assertRaisesRegex(MODULE.ContractError, "canonical workflow"):
            MODULE.read_pinned_node_ci_workflow(
                "c973a841694a41bf0b9bcd70432f64850cba0850"
            )

    def test_required_workflow_rejects_pre_deferred_pin(self):
        workflow = yaml.safe_load(MODULE.WORKFLOW.read_text(encoding="utf-8"))
        workflow["jobs"]["type-surface"]["uses"] = (
            "Verjson/.github/.github/workflows/node-ci-protected.yml@"
            "c973a841694a41bf0b9bcd70432f64850cba0850"
        )
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory) / "required.yml"
            path.write_text(yaml.safe_dump(workflow), encoding="utf-8")
            with self.assertRaisesRegex(MODULE.ContractError, "canonical workflow"):
                MODULE.validate_workflow(path)

    def test_required_workflow_rejects_missing_status_permission(self):
        workflow = yaml.safe_load(MODULE.WORKFLOW.read_text(encoding="utf-8"))
        del workflow["permissions"]["statuses"]
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory) / "required.yml"
            path.write_text(yaml.safe_dump(workflow), encoding="utf-8")
            with self.assertRaisesRegex(MODULE.ContractError, "permissions drifted"):
                MODULE.validate_workflow(path)

    def test_required_baseline_is_allowed_by_the_current_consumer_package_policy(self):
        policy = json.loads((ROOT / "scripts/fixtures/authn-type-surface/package-policy.json").read_text())
        workflow = yaml.safe_load(MODULE.WORKFLOW.read_text(encoding="utf-8"))
        inputs = workflow["jobs"]["type-surface"]["with"]

        self.assertEqual("@verjson/authn", inputs["protected-type-surface-expected-package"])
        self.assertEqual("test:type-surface-compatibility", inputs["protected-type-surface-expected-script"])
        self.assertEqual(["3.0.0"], policy["compatibility"]["@verjson/authn"])
        self.assertNotIn("1.0.3", policy["compatibility"]["@verjson/authn"])

    def test_required_workflow_rejects_the_failed_trial_baseline(self):
        workflow = yaml.safe_load(MODULE.WORKFLOW.read_text(encoding="utf-8"))
        workflow["jobs"]["type-surface"]["with"]["protected-type-surface-expected-package"] = "@verjson/authz"
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory) / "required.yml"
            path.write_text(yaml.safe_dump(workflow), encoding="utf-8")
            with self.assertRaisesRegex(MODULE.ContractError, "type-surface package drifted"):
                MODULE.validate_workflow(path)

    def test_payload_uses_exact_repository_workflow_sha_and_only_release_bypass(self):
        payload = MODULE.render_payload(self.contract, SHA)
        self.assertEqual([{
            "actor_id": 4583107, "actor_type": "Integration", "bypass_mode": "always",
        }], payload["bypass_actors"])
        self.assertEqual(
            {"repository_ids": [1302124584]},
            payload["conditions"]["repository_id"],
        )
        self.assertNotIn("repository_name", payload["conditions"])
        self.assertNotIn("repository_property", payload["conditions"])
        self.assertEqual(
            [{
                "path": ".github/workflows/authn-type-surface-required.yml",
                "repository_id": 1269388380,
                "ref": "refs/heads/main",
                "sha": SHA,
            }],
            payload["rules"][0]["parameters"]["workflows"],
        )
        self.assertFalse(payload["rules"][0]["parameters"]["do_not_enforce_on_create"])

    def test_pull_request_rewritten_check_name_cannot_satisfy_required_workflow(self):
        spoof = {
            "event": "pull_request",
            "id": 43,
            "created_at": "2026-08-28T15:01:00Z",
            "status": "completed",
            "conclusion": "success",
            "head_sha": HEAD,
            "name": "Authn required type surface",
            "path": ".github/workflows/ci.yml",
            "workflow_url": (
                "https://api.github.com/repos/Verjson/verjson-authn/"
                "actions/workflows/ci.yml"
            ),
        }
        with self.assertRaisesRegex(
            MODULE.ContractError,
            "run path is not the protected required workflow",
        ):
            MODULE.validate_required_run(
                spoof,
                self.contract,
                SHA,
                HEAD,
                minimum_run_id=42,
                not_before=datetime(2026, 8, 28, 15, tzinfo=timezone.utc),
            )

    def test_required_workflow_run_must_have_required_workflow_url_and_exact_head(self):
        run = {
            "event": "pull_request",
            "id": 43,
            "created_at": "2026-08-28T15:01:00Z",
            "status": "completed",
            "conclusion": "success",
            "head_sha": HEAD,
            "path": ".github/workflows/authn-type-surface-required.yml",
            "workflow_url": (
                "https://api.github.com/repos/Verjson/verjson-authn/"
                "actions/required_workflows/42"
            ),
        }
        arguments = {
            "minimum_run_id": 42,
            "not_before": datetime(2026, 8, 28, 15, tzinfo=timezone.utc),
        }
        MODULE.validate_required_run(run, self.contract, SHA, HEAD, **arguments)
        stale = copy.deepcopy(run)
        stale["head_sha"] = "c" * 40
        with self.assertRaisesRegex(MODULE.ContractError, "run is stale"):
                MODULE.validate_required_run(
                    stale, self.contract, SHA, HEAD, **arguments
                )
        local = copy.deepcopy(run)
        local["workflow_url"] = (
            "https://api.github.com/repos/Verjson/verjson-authn/actions/workflows/42"
        )
        with self.assertRaisesRegex(MODULE.ContractError, "was not created"):
                MODULE.validate_required_run(
                    local, self.contract, SHA, HEAD, **arguments
                )
        old_id = copy.deepcopy(run)
        old_id["id"] = 42
        with self.assertRaisesRegex(MODULE.ContractError, "trigger snapshot"):
            MODULE.validate_required_run(
                old_id, self.contract, SHA, HEAD, **arguments
            )
        old_time = copy.deepcopy(run)
        old_time["created_at"] = "2026-08-28T14:59:59Z"
        with self.assertRaisesRegex(MODULE.ContractError, "ruleset activation"):
            MODULE.validate_required_run(
                old_time, self.contract, SHA, HEAD, **arguments
            )

    def test_live_identities_compare_case_insensitively_and_refuse_another_owner(self):
        # The organization login became `verJSON` on 2026-10-02 and the API reports
        # that display case; the reviewed contract spells it `Verjson` (#1779).
        # U+017F LATIN SMALL LETTER LONG S case-folds to `s`: `Verjſon` folds to `verjson`.
        homoglyph = "Verjſon"
        expected = MODULE.render_payload(self.contract, SHA)
        organization_rule = expected | {"source_type": "Organization", "id": 1}
        MODULE.validate_live_ruleset(organization_rule | {"source": "verJSON"}, expected)
        retired_expected = self.contract["consumer"]["retired_repository_ruleset"]
        retired = retired_expected | {"source_type": "Repository"}
        MODULE.validate_retired_ruleset(retired | {"source": "verJSON/verjson-authn"}, retired_expected)
        run = {
            "event": "pull_request", "id": 43, "created_at": "2026-10-14T18:08:32Z",
            "status": "completed", "conclusion": "success", "head_sha": HEAD,
            "path": ".github/workflows/authn-type-surface-required.yml",
            "workflow_url": "https://api.github.com/repos/verJSON/verjson-authn/actions/required_workflows/346741024",
        }
        arguments = {"minimum_run_id": 42, "not_before": datetime(2026, 10, 14, tzinfo=timezone.utc)}
        MODULE.validate_required_run(run, self.contract, SHA, HEAD, **arguments)
        for owner in ("Elsewhere", homoglyph):
            with self.subTest(owner=owner):
                with self.assertRaisesRegex(MODULE.ContractError, "source organization drifted"):
                    MODULE.validate_live_ruleset(organization_rule | {"source": owner}, expected)
                with self.assertRaisesRegex(MODULE.ContractError, "repository ruleset source drifted"):
                    MODULE.validate_retired_ruleset(retired | {"source": f"{owner}/verjson-authn"}, retired_expected)
                foreign = run | {"workflow_url": run["workflow_url"].replace("verJSON", owner)}
                with self.assertRaisesRegex(MODULE.ContractError, "was not created"):
                    MODULE.validate_required_run(foreign, self.contract, SHA, HEAD, **arguments)
        with self.assertRaisesRegex(MODULE.ContractError, "was not created"):
            MODULE.validate_required_run(
                run | {"workflow_url": run["workflow_url"].replace("verjson-authn", "verjson-authz")},
                self.contract, SHA, HEAD, **arguments,
            )

    def test_snapshot_counts_required_runs_reported_under_the_renamed_owner(self):
        live = MODULE.render_payload(self.contract, SHA) | {
            "source_type": "Organization", "source": "verJSON", "id": 21750617,
            "updated_at": "2026-10-14T00:00:00Z",
        }
        prefix = "https://api.github.com/repos/{}/actions/required_workflows/7"
        runs = {"workflow_runs": [
            {"id": 90, "path": ".github/workflows/authn-type-surface-required.yml",
             "workflow_url": prefix.format("verJSON/verjson-authn")},
            {"id": 95, "path": ".github/workflows/authn-type-surface-required.yml",
             "workflow_url": prefix.format("Elsewhere/verjson-authn")},
        ]}
        responses = {"orgs/Verjson/rulesets/21750617": live,
                     "repos/Verjson/verjson-authn/actions/runs?event=pull_request&per_page=100": runs}
        with mock.patch.object(MODULE, "validate_workflow"), \
                mock.patch.object(MODULE, "discover_state", return_value=[{"id": 21750617}]), \
                mock.patch.object(MODULE, "gh_json", side_effect=lambda path: responses[path]), \
                mock.patch("builtins.print") as printed:
            self.assertEqual(MODULE.main(["snapshot", "--workflow-sha", SHA]), 0)
        self.assertEqual(json.loads(printed.call_args.args[0])["pre_trigger_max_run_id"], 90)

    def test_live_rule_must_match_every_reviewed_field(self):
        expected = MODULE.render_payload(self.contract, SHA)
        live = expected | {"source_type": "Organization", "source": "Verjson", "id": 1}
        MODULE.validate_live_ruleset(live, expected)
        widened = copy.deepcopy(live)
        widened["bypass_actors"] = [{
            "actor_id": None,
            "actor_type": "OrganizationAdmin",
            "bypass_mode": "always",
        }]
        with self.assertRaisesRegex(MODULE.ContractError, "differs"):
            MODULE.validate_live_ruleset(widened, expected)
        with self.assertRaisesRegex(MODULE.ContractError, "missing required fields"):
            MODULE.validate_live_ruleset(
                {"source_type": "Organization", "source": "Verjson"}, expected
            )

    def test_retiring_repository_ruleset_must_match_the_exact_preimage(self):
        expected = self.contract["consumer"]["retired_repository_ruleset"]
        live = expected | {
            "source_type": "Repository",
            "source": "Verjson/verjson-authn",
        }
        MODULE.validate_retired_ruleset(live, expected)
        mutations = []
        for key, value in (
            ("enforcement", "active"),
            ("bypass_actors", [{
                "actor_id": None,
                "actor_type": "OrganizationAdmin",
                "bypass_mode": "always",
            }]),
            ("target", "tag"),
        ):
            mutation = copy.deepcopy(live)
            mutation[key] = value
            mutations.append(mutation)
        scope = copy.deepcopy(live)
        scope["conditions"]["ref_name"]["include"] = ["~ALL"]
        mutations.append(scope)
        check = copy.deepcopy(live)
        check["rules"][0]["parameters"]["required_status_checks"][0]["context"] = "spoof"
        mutations.append(check)
        integration = copy.deepcopy(live)
        integration["rules"][0]["parameters"]["required_status_checks"][0]["integration_id"] = 1
        mutations.append(integration)
        for mutation in mutations:
            with self.subTest(mutation=mutation):
                with self.assertRaisesRegex(MODULE.ContractError, "preimage drifted"):
                    MODULE.validate_retired_ruleset(mutation, expected)

    def test_activation_rollback_failures_report_only_a_bounded_outcome(self):
        staged = {"enforcement": "disabled"}
        cases = (
            (MODULE.ContractError("secret mutation response"), None, "mutation failed"),
            ({"id": 99}, OSError("secret read response"), "could not be verified"),
        )
        for mutation_result, read_result, outcome in cases:
            with (
                self.subTest(outcome=outcome),
                mock.patch.object(
                    MODULE, "gh_json_input", side_effect=[mutation_result]
                ),
                mock.patch.object(MODULE, "gh_json", side_effect=[read_result]),
            ):
                with self.assertRaisesRegex(MODULE.ContractError, outcome) as raised:
                    MODULE.restore_disabled_after_activation_failure(99, staged)
                self.assertNotIn("secret", str(raised.exception))

    def test_apply_requires_acknowledgement_before_any_mutation(self):
        with (
            mock.patch.object(MODULE, "discover_state", side_effect=[[], []]),
            mock.patch.object(MODULE, "gh_json") as api,
        ):
            with self.assertRaisesRegex(MODULE.ContractError, "acknowledgement"):
                MODULE.main(["apply", "--workflow-sha", SHA])
        api.assert_not_called()

    def live_image(self, sha, **changes):
        return MODULE.render_payload(self.contract, sha) | changes | {
            "id": 21750617, "source_type": "Organization", "source": "Verjson",
        }

    def test_apply_rotates_from_the_admitted_live_predecessor(self):
        # The predecessor is read from the live ruleset, never from a committed record
        # that goes stale after each rotation (#1824).
        previous, rotated = self.live_image(PREVIOUS), self.live_image(SHA)
        with (
            mock.patch.object(MODULE, "discover_state", return_value=[{"id": 21750617}]),
            mock.patch.object(MODULE, "admit_previous_revision") as admit,
            mock.patch.object(MODULE, "gh_json", side_effect=[previous, previous, rotated]),
            mock.patch.object(MODULE, "gh_json_input", return_value={}) as mutate,
            mock.patch("sys.stdout"),
        ):
            self.assertEqual(0, MODULE.main([
                "apply", "--workflow-sha", SHA, "--ack", "ROTATE-AUTHN-TYPE-SURFACE-1154",
            ]))
        admit.assert_called_once_with(PREVIOUS, SHA)
        mutate.assert_called_once_with(
            "PUT", "orgs/Verjson/rulesets/21750617", MODULE.render_payload(self.contract, SHA)
        )

    def test_rotation_and_creation_each_require_their_own_acknowledgement(self):
        self.assertEqual("ROTATE-AUTHN-TYPE-SURFACE-1154",
                         self.contract["rollout"]["rotate_acknowledgement"])
        previous = self.live_image(PREVIOUS)
        for named, ack in (
            ([{"id": 21750617}], "APPLY-AUTHN-TYPE-SURFACE-1154"),
            ([{"id": 21750617}], ""),
            ([], "ROTATE-AUTHN-TYPE-SURFACE-1154"),
        ):
            with (
                self.subTest(named=bool(named), ack=ack),
                mock.patch.object(MODULE, "discover_state", return_value=named),
                mock.patch.object(MODULE, "admit_previous_revision"),
                mock.patch.object(MODULE, "gh_json", return_value=previous),
                mock.patch.object(MODULE, "gh_json_input") as mutate,
                self.assertRaisesRegex(MODULE.ContractError, "acknowledgement"),
            ):
                MODULE.main(["apply", "--workflow-sha", SHA, "--ack", ack])
            mutate.assert_not_called()

    def test_contract_keeps_the_rotation_token_distinct_from_the_create_token(self):
        for value in ("APPLY-AUTHN-TYPE-SURFACE-1154", "ROTATE-AUTHN-TYPE-SURFACE-1", None):
            contract = copy.deepcopy(self.contract)
            contract["rollout"]["rotate_acknowledgement"] = value
            with self.subTest(value=value), tempfile.TemporaryDirectory() as directory:
                path = Path(directory) / "contract.json"
                path.write_text(json.dumps(contract), encoding="utf-8")
                with self.assertRaisesRegex(MODULE.ContractError, "acknowledgement"):
                    MODULE.read_contract(path)

    def test_dry_run_and_apply_refuse_an_unadmitted_or_unreviewed_predecessor(self):
        for name, live, admission in (
            ("not admitted", self.live_image(PREVIOUS),
             MODULE.ContractError("not an ancestor of the rotation target")),
            ("changed bypass", self.live_image(PREVIOUS, bypass_actors=[]), None),
            ("disabled", self.live_image(PREVIOUS, enforcement="disabled"), None),
        ):
            for mode in ("dry-run", "apply"):
                with (
                    self.subTest(name=name, mode=mode),
                    mock.patch.object(MODULE, "discover_state", return_value=[{"id": 21750617}]),
                    mock.patch.object(MODULE, "admit_previous_revision",
                                      side_effect=admission) as admit,
                    mock.patch.object(MODULE, "gh_json", return_value=live),
                    mock.patch.object(MODULE, "gh_json_input") as mutate,
                    self.assertRaises(MODULE.ContractError),
                ):
                    MODULE.main([
                        mode, "--workflow-sha", SHA, "--ack", "ROTATE-AUTHN-TYPE-SURFACE-1154",
                    ])
                mutate.assert_not_called()
                self.assertEqual(admission is not None, admit.called)

    def test_snapshot_and_verify_run_never_accept_a_predecessor(self):
        with (
            mock.patch.object(MODULE, "discover_state", return_value=[{"id": 21750617}]),
            mock.patch.object(MODULE, "admit_previous_revision") as admit,
            mock.patch.object(MODULE, "gh_json", return_value=self.live_image(PREVIOUS)),
            self.assertRaisesRegex(MODULE.ContractError, "differs from the reviewed image"),
        ):
            MODULE.main(["snapshot", "--workflow-sha", SHA])
        admit.assert_not_called()

    def test_apply_is_idempotent_on_the_exact_active_target(self):
        with (
            mock.patch.object(MODULE, "discover_state", return_value=[{"id": 21750617}]),
            mock.patch.object(MODULE, "admit_previous_revision") as admit,
            mock.patch.object(MODULE, "gh_json", return_value=self.live_image(SHA)),
            mock.patch.object(MODULE, "gh_json_input") as mutate,
            mock.patch("sys.stdout"),
        ):
            self.assertEqual(0, MODULE.main([
                "apply", "--workflow-sha", SHA, "--ack", "ROTATE-AUTHN-TYPE-SURFACE-1154",
            ]))
        admit.assert_not_called()
        mutate.assert_not_called()

    def test_failed_rotation_restores_and_verifies_the_live_predecessor(self):
        previous = MODULE.render_payload(self.contract, PREVIOUS)
        expected = MODULE.render_payload(self.contract, SHA)
        live_previous = self.live_image(PREVIOUS)
        partial = self.live_image(SHA, bypass_actors=[])
        for put in ({}, MODULE.ContractError("client lost response")):
            with (
                self.subTest(put=put),
                mock.patch.object(
                    MODULE, "gh_json", side_effect=[live_previous, partial, live_previous],
                ),
                mock.patch.object(MODULE, "gh_json_input", side_effect=[put, {}]) as mutate,
                self.assertRaisesRegex(MODULE.ContractError, "prior reviewed workflow restored"),
            ):
                MODULE.rotate_existing_rule(21750617, previous, expected)
            self.assertEqual(expected, mutate.call_args_list[0].args[2])
            self.assertEqual(previous, mutate.call_args_list[1].args[2])

    def test_rotation_refuses_a_preimage_that_moved_before_the_write(self):
        previous = MODULE.render_payload(self.contract, PREVIOUS)
        with (
            mock.patch.object(MODULE, "gh_json", return_value=self.live_image("d" * 40)),
            mock.patch.object(MODULE, "gh_json_input") as mutate,
            self.assertRaises(MODULE.ContractError),
        ):
            MODULE.rotate_existing_rule(
                21750617, previous, MODULE.render_payload(self.contract, SHA)
            )
        mutate.assert_not_called()

    def test_discovery_refuses_a_target_whose_protected_lane_predates_the_floor(self):
        with (
            mock.patch.object(MODULE, "verify_canonical_bytes"),
            mock.patch.object(MODULE, "canonical_compare", return_value="behind") as compare,
            mock.patch.object(MODULE, "gh_json") as api,
            self.assertRaisesRegex(MODULE.ContractError, "security floor"),
        ):
            MODULE.discover_state(self.contract, SHA)
        compare.assert_called_once_with(
            "21eb48e713bd8304951fb7b26a900d08359af900", MODULE.NODE_CI_SHA,
        )
        api.assert_not_called()

    def test_audit_checks_the_live_revision_read_only(self):
        with (
            mock.patch.object(MODULE, "list_named_rulesets", return_value=[{"id": 21750617}]),
            mock.patch.object(MODULE, "gh_json", return_value=self.live_image(PREVIOUS)),
            mock.patch.object(MODULE, "audit_live_revision") as audit,
            mock.patch.object(MODULE, "validate_workflow") as local,
            mock.patch.object(MODULE, "gh_json_input") as mutate,
            mock.patch("sys.stdout"),
        ):
            self.assertEqual(0, MODULE.main(["audit"]))
        audit.assert_called_once_with(PREVIOUS)
        local.assert_not_called()
        mutate.assert_not_called()
        with (
            mock.patch.object(MODULE, "list_named_rulesets", return_value=[{"id": 21750617}]),
            mock.patch.object(MODULE, "gh_json", return_value=self.live_image(PREVIOUS, bypass_actors=[])),
            mock.patch.object(MODULE, "audit_live_revision") as audit,
            self.assertRaises(MODULE.ContractError),
        ):
            MODULE.main(["audit"])
        audit.assert_not_called()

    def audit_at_evaluate(self, *, state="paused", refusal=None, unreadable=None, **changes):
        live = self.live_image(PREVIOUS, enforcement="evaluate", **changes)
        pages = actions_state_pages(state)

        def read_pages(path):
            if path == unreadable:
                raise RuntimeError(f"GitHub API read failed for {path}")
            return pages[path]

        output = io.StringIO()
        with (
            mock.patch.object(MODULE, "list_named_rulesets", return_value=[{"id": 21750617}]),
            mock.patch.object(MODULE, "gh_json", return_value=live),
            mock.patch.object(MODULE.PAUSED, "gh_json_pages", side_effect=read_pages),
            mock.patch.object(MODULE, "audit_live_revision") as audit,
            mock.patch.object(MODULE, "gh_json_input") as mutate,
            contextlib.redirect_stdout(output),
        ):
            if refusal is None:
                MODULE.main(["audit"])
            else:
                with self.assertRaisesRegex(MODULE.ContractError, refusal):
                    MODULE.main(["audit"])
        mutate.assert_not_called()
        if refusal is None:
            audit.assert_called_once_with(PREVIOUS)
        else:
            audit.assert_not_called()
        return output.getvalue()

    def test_audit_accepts_the_recorded_relaxation_at_evaluate_while_its_repository_is_paused(self):
        output = self.audit_at_evaluate()

        self.assertIn(
            f"verified: organization ruleset 21750617 runs {PREVIOUS}, the reviewed required "
            "workflow on protected main; enforcement=evaluate while verjson-authn is "
            "verjson-actions-state=paused (ADR 0252)",
            output,
        )

    def test_audit_refuses_the_recorded_relaxation_at_evaluate_once_its_repository_is_enabled(self):
        self.audit_at_evaluate(
            state="enabled",
            refusal=(
                r"^enforcement is evaluate but verjson-authn is verjson-actions-state=enabled; "
                r"restore enforcement to active \(ADR 0252\)$"
            ),
        )

    def test_audit_cannot_establish_the_relaxation_at_evaluate_when_its_repository_state_is_unreadable(self):
        # An outage is not drift, so the audit gives no restore advice.
        self.audit_at_evaluate(
            unreadable="orgs/Verjson/properties/values?per_page=100",
            refusal=(
                r"^cannot establish ADR 0252 paused state: enforcement is evaluate but "
                r"verjson-actions-state of verjson-authn cannot be read \(GitHub API read failed for "
                r"orgs/Verjson/properties/values\?per_page=100\)$"
            ),
        )

    def test_audit_refuses_the_recorded_relaxation_at_evaluate_with_any_other_drift(self):
        self.audit_at_evaluate(bypass_actors=[], refusal=r"^live ruleset differs from the reviewed image$")

    def test_regenerate_at_requires_the_generated_header_of_its_own_revision(self):
        workflow = MODULE.WORKFLOW.read_bytes()
        with mock.patch.object(MODULE, "canonical_file",
                               return_value=(ROOT / MODULE.GENERATOR_PATH).read_bytes()):
            self.assertEqual(workflow, MODULE.regenerate_at(PREVIOUS, workflow))
            for forged in (
                workflow.replace(b"# Generated by", b"# Written by", 1),
                b"\n" + workflow,
                workflow.replace(MODULE.NODE_CI_SHA.encode(), b"main", 1),
            ):
                with self.subTest(forged=forged[:60]), self.assertRaises(MODULE.ContractError):
                    MODULE.regenerate_at(PREVIOUS, forged)

    def test_apply_creates_then_reads_back_the_exact_rule(self):
        expected = MODULE.render_payload(self.contract, SHA)
        live = expected | {
            "id": 99,
            "source_type": "Organization",
            "source": "Verjson",
        }
        staged = copy.deepcopy(live)
        staged["enforcement"] = "disabled"
        with (
            mock.patch.object(MODULE, "discover_state", side_effect=[[], []]),
            mock.patch.object(
                MODULE,
                "gh_json_input",
                side_effect=[{"id": 99}, {"id": 99}],
            ) as mutate,
            mock.patch.object(MODULE, "gh_json", side_effect=[staged, live]),
        ):
            result = MODULE.main([
                "apply",
                "--workflow-sha", SHA,
                "--ack", "APPLY-AUTHN-TYPE-SURFACE-1154",
            ])
        self.assertEqual(0, result)
        self.assertEqual("POST", mutate.call_args_list[0].args[0])
        self.assertEqual("disabled", mutate.call_args_list[0].args[2]["enforcement"])
        self.assertEqual("PUT", mutate.call_args_list[1].args[0])
        self.assertEqual("active", mutate.call_args_list[1].args[2]["enforcement"])

    def test_active_postimage_mismatch_restores_the_rule_disabled(self):
        expected = MODULE.render_payload(self.contract, SHA)
        live = expected | {
            "id": 99,
            "source_type": "Organization",
            "source": "Verjson",
        }
        staged = copy.deepcopy(live)
        staged["enforcement"] = "disabled"
        widened = copy.deepcopy(live)
        widened["conditions"]["repository_id"]["repository_ids"] = [1]
        with (
            mock.patch.object(MODULE, "discover_state", side_effect=[[], []]),
            mock.patch.object(
                MODULE,
                "gh_json_input",
                side_effect=[{"id": 99}, {"id": 99}, {"id": 99}],
            ) as mutate,
            mock.patch.object(
                MODULE, "gh_json", side_effect=[staged, widened, staged]
            ),
        ):
            with self.assertRaisesRegex(
                MODULE.ContractError, "restored and verified disabled"
            ):
                MODULE.main([
                    "apply",
                    "--workflow-sha", SHA,
                    "--ack", "APPLY-AUTHN-TYPE-SURFACE-1154",
                ])
        self.assertEqual("disabled", mutate.call_args_list[2].args[2]["enforcement"])

    def test_post_activation_api_outage_attempts_and_verifies_disabled_rollback(self):
        expected = MODULE.render_payload(self.contract, SHA)
        live = expected | {
            "id": 99,
            "source_type": "Organization",
            "source": "Verjson",
        }
        staged = copy.deepcopy(live)
        staged["enforcement"] = "disabled"
        with (
            mock.patch.object(MODULE, "discover_state", side_effect=[[], []]),
            mock.patch.object(
                MODULE,
                "gh_json_input",
                side_effect=[{"id": 99}, {"id": 99}, {"id": 99}],
            ) as mutate,
            mock.patch.object(
                MODULE,
                "gh_json",
                side_effect=[
                    staged,
                    MODULE.ContractError("simulated post-activation API outage"),
                    staged,
                ],
            ),
        ):
            with self.assertRaisesRegex(
                MODULE.ContractError, "restored and verified disabled"
            ) as raised:
                MODULE.main([
                    "apply",
                    "--workflow-sha", SHA,
                    "--ack", "APPLY-AUTHN-TYPE-SURFACE-1154",
                ])
        self.assertNotIn("simulated", str(raised.exception))
        self.assertEqual("disabled", mutate.call_args_list[2].args[2]["enforcement"])

    def test_contract_rejects_missing_or_widened_release_bypass_on_both_rulesets(self):
        release = {"actor_id": 4583107, "actor_type": "Integration", "bypass_mode": "always"}
        invalid = [
            [],
            [release, release],
            [release, release | {"actor_id": 4693283}],
            [release | {"actor_id": 4693283}],
            [release | {"bypass_mode": "pull_request"}],
            [release | {"actor_type": "OrganizationAdmin"}],
        ]
        for target in ("consumer", "ruleset"):
            for actors in invalid:
                with self.subTest(target=target, actors=actors), tempfile.TemporaryDirectory() as directory:
                    contract = copy.deepcopy(self.contract)
                    ruleset = (contract["consumer"]["retired_repository_ruleset"]
                               if target == "consumer" else contract["ruleset"])
                    ruleset["bypass_actors"] = actors
                    path = Path(directory) / "contract.json"
                    path.write_text(json.dumps(contract), encoding="utf-8")
                    with self.assertRaises(MODULE.ContractError):
                        MODULE.read_contract(path)

    def test_evaluate_dry_run_accepts_staged_rule_without_mutation(self):
        staged = self.live_image(SHA, enforcement="evaluate")
        with (
            mock.patch.object(MODULE, "discover_state", return_value=[{"id": 21750617}]),
            mock.patch.object(MODULE, "gh_json", return_value=staged),
            mock.patch.object(MODULE, "gh_json_input") as mutate,
        ):
            self.assertEqual(0, MODULE.main(["dry-run", "--workflow-sha", SHA, "--evaluate"]))
            mutate.assert_not_called()
        with self.assertRaisesRegex(MODULE.ContractError, "read-only modes"):
            MODULE.main(["apply", "--workflow-sha", SHA, "--evaluate"])

    def test_duplicate_contract_key_is_rejected(self):
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory) / "contract.json"
            text = MODULE.CONTRACT.read_text(encoding="utf-8")
            path.write_text(text.replace('"schema_version": 1,',
                                         '"schema_version": 1, "schema_version": 1,'),
                            encoding="utf-8")
            with self.assertRaisesRegex(MODULE.ContractError, "duplicate key"):
                MODULE.read_contract(path)


class TimestampParsingTest(unittest.TestCase):
    # GitHub reports run timestamps as `...Z` and ruleset `updated_at` in an
    # offset form; both must parse and compare in UTC (#1630).
    def parse(self, value):
        return MODULE.parse_timestamp(value, "ruleset updated_at")

    def test_z_and_offset_forms_compare_as_the_same_instant_in_utc(self):
        zulu = self.parse("2026-09-27T00:16:20Z")
        offset = self.parse("2026-09-26T20:16:20.000-04:00")
        self.assertEqual(zulu, offset)
        self.assertEqual(str(zulu.tzinfo), "UTC")
        self.assertLess(offset, self.parse("2026-09-27T00:16:39Z"))

    def test_naive_empty_and_malformed_values_are_rejected(self):
        for value in ("2026-09-27T00:16:20", "", "not-a-time", "2026-13-40T00:00:00Z", None, 7):
            with self.subTest(value=value), self.assertRaisesRegex(MODULE.ContractError, "ruleset updated_at is invalid"):
                self.parse(value)


class AiTypeSurfaceGeneratorTest(unittest.TestCase):
    def generate(self, *arguments):
        return subprocess.run(
            [sys.executable, "-I", str(ROOT / "scripts/gen-authn-type-surface-required-workflow.py"), *arguments],
            text=True, capture_output=True, check=False,
        )

    def test_ai_caller_is_repository_scoped_and_uses_protected_acquisition(self):
        result = self.generate(SHA, "--consumer", "ai")
        self.assertEqual(0, result.returncode, result.stderr)
        workflow = yaml.safe_load(result.stdout)
        self.assertEqual({"pull_request": None}, workflow[True])
        self.assertEqual("AI required type surface", workflow["name"])
        job = workflow["jobs"]["type-surface"]
        self.assertEqual("github.repository == 'verJSON/verjson-ai'", job["if"])
        self.assertEqual(f"Verjson/.github/.github/workflows/node-ci-protected.yml@{SHA}", job["uses"])
        self.assertEqual({"NODE_AUTH_TOKEN": "${{ secrets.GITHUB_TOKEN }}"}, job["secrets"])
        inputs = job["with"]
        self.assertEqual("26.13.1", inputs["node-version"])
        self.assertTrue(inputs["secretless-pr"])
        self.assertEqual("@verjson/ai", inputs["protected-type-surface-expected-package"])
        self.assertEqual("test:type-surface-compatibility", inputs["protected-type-surface-expected-script"])
        self.assertEqual(".github/ci/type-surface-baseline.json", inputs["protected-type-surface-declaration-path"])
        self.assertEqual({"@verjson/ai", "@verjson/document-contracts", "@verjson/identity-contracts", "@verjson/observability", "@verjson/tsconfig"}, set(inputs["approved-internal-packages"].split()))
        self.assertEqual(["build"], json.loads(inputs["secretless-ci-script-plan"]))
        self.assertEqual("${{ github.event.pull_request.head.sha }}", inputs["head-sha"])
        self.assertEqual("${{ github.event.pull_request.head.repo.full_name }}", inputs["head-repository"])

    def test_unknown_consumer_is_rejected_without_emitting_workflow(self):
        result = self.generate(SHA, "--consumer", "unknown")
        self.assertNotEqual(0, result.returncode)
        self.assertIn("invalid choice", result.stderr)
        self.assertEqual("", result.stdout)

    def test_ai_caller_rejects_mutable_workflow_pin(self):
        result = self.generate("main", "--consumer", "ai")
        self.assertNotEqual(0, result.returncode)
        self.assertIn("immutable commit SHA", result.stderr)
        self.assertEqual("", result.stdout)


if __name__ == "__main__":
    unittest.main()
