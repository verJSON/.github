#!/usr/bin/env python3
"""Exercise the exact embedded diagnostic, without Docker or external network."""

import contextlib
import io
import json
import os
from pathlib import Path
import stat
import subprocess
import tempfile
import types
import unittest
from unittest import mock

import yaml


ROOT = Path(__file__).resolve().parents[2]
WORKFLOW = ROOT / ".github/workflows/docker-hosted-acquisition-canary.yml"
DOCUMENT = yaml.safe_load(WORKFLOW.read_text())
BODY = DOCUMENT["jobs"]["observe"]["steps"][0]["run"]
CANARY = types.ModuleType("docker_observation")
exec(compile(BODY, str(WORKFLOW), "exec"), CANARY.__dict__)
SECRET = "NEVER-EXPOSE-fixture-token-or-url"


class HostedAcquisitionObservationTests(unittest.TestCase):
    def setUp(self):
        temporary = tempfile.TemporaryDirectory()
        self.addCleanup(temporary.cleanup)
        self.root = Path(temporary.name)
        self.runner = self.root / "runner"
        self.runner.mkdir()
        home = self.root / "ambient-home"
        (home / ".docker").mkdir(parents=True)
        (home / ".docker/config.json").write_text(json.dumps({
            "auths": {SECRET: {"auth": SECRET}}, "credsStore": SECRET,
        }))
        self.environment = {
            "RUNNER_ENVIRONMENT": "github-hosted", "RUNNER_OS": "Linux",
            "RUNNER_TEMP": str(self.runner), "HOME": str(home),
            "DOCKER_HOST": SECRET, "DOCKER_CONTEXT": SECRET,
            "DOCKER_TLS_VERIFY": SECRET, "DOCKER_CERT_PATH": SECRET,
            "NODE_AUTH_TOKEN": SECRET, "BASH_ENV": SECRET, "PATH": SECRET,
        }
        self.calls = []

    def response(self, command, **options):
        self.calls.append((command, options))
        self.assertEqual(command[:3], [CANARY.DOCKER, "--host", CANARY.ENDPOINT])
        self.assertEqual(options["env"]["PATH"], CANARY.FIXED_PATH)
        self.assertTrue(set(options["env"]) <= {"PATH", "HOME", "DOCKER_CONFIG"})
        self.assertNotIn(SECRET, options["env"].values())
        self.assertIs(options["stdin"], subprocess.DEVNULL)
        self.assertGreater(options["timeout"], 0)
        self.assertLessEqual(options["timeout"], 90)
        config = options["env"].get("DOCKER_CONFIG")
        if config:
            directory = Path(config)
            self.assertEqual(stat.S_IMODE(directory.stat().st_mode), 0o700)
            self.assertEqual(stat.S_IMODE((directory / "config.json").stat().st_mode), 0o600)
            self.assertEqual(json.loads((directory / "config.json").read_text()), {})
        if command[3] == "info":
            stdout = json.dumps("daemon-identity-" + SECRET) + "\n" + json.dumps({"Mirrors": [SECRET]})
        else:
            self.assertEqual(command[3:6], ["pull", "--platform", "linux/amd64"])
            self.assertIn(command[-1], CANARY.IMAGES.values())
            stdout = SECRET
        return subprocess.CompletedProcess(command, 0, stdout, SECRET)

    def run_diagnostic(self, side_effect=None):
        actual_stat = os.stat
        with mock.patch.object(CANARY.os, "stat", wraps=os.stat) as metadata:
            metadata.side_effect = lambda path, *args, **kwargs: (
                types.SimpleNamespace(st_mode=stat.S_IFSOCK)
                if str(path) == CANARY.SOCKET else actual_stat(path, *args, **kwargs)
            )
            with mock.patch.object(CANARY.subprocess, "run", side_effect=side_effect or self.response):
                return CANARY.diagnose(self.environment)

    def test_equal_successes_emit_only_sanitized_metadata_without_retries(self):
        handlers = {sig: CANARY.signal.getsignal(sig) for sig in (CANARY.signal.SIGINT, CANARY.signal.SIGTERM)}
        report = self.run_diagnostic()
        self.assertNotIn(SECRET, json.dumps(report))
        self.assertTrue(report["same_daemon"])
        self.assertEqual(report["registry_mirror_count"], 1)
        self.assertEqual(report["default_config_presence"], {
            "config_exists": True, "auths_present": True, "credential_helper_present": True,
        })
        self.assertEqual(len(report["observations"]), 6)
        self.assertTrue(all(row["reason"] == "success" and not row["reverse_control"] for row in report["observations"]))
        self.assertEqual(len(self.calls), 8)
        self.assertEqual(list(self.runner.iterdir()), [])
        self.assertEqual(handlers, {sig: CANARY.signal.getsignal(sig) for sig in handlers})

    def test_each_failure_is_classified_without_returning_the_original_text(self):
        for error, expected in (
            ("Unauthorized: incorrect username or password", "auth-rejected"),
            ("TOOMANYREQUESTS: limit exceeded", "rate-limited"),
            ("manifest unknown", "manifest-unavailable"),
            ("no matching manifest for linux/amd64", "manifest-unavailable"),
            ("Cannot connect to the Docker daemon", "daemon-unavailable"),
            ("permission denied while trying to connect", "daemon-unavailable"),
            ("unrecognized failure", "nonzero-unknown"),
        ):
            with self.subTest(expected=expected, error=error):
                self.assertEqual(CANARY.classify(1, error + SECRET), expected)

    def test_only_one_differing_pair_is_repeated_in_reverse_order(self):
        def result(command, **options):
            response = self.response(command, **options)
            if command[3] == "pull" and "DOCKER_CONFIG" not in options["env"]:
                return subprocess.CompletedProcess(command, 1, SECRET, "unauthorized " + SECRET)
            return response
        report = self.run_diagnostic(result)
        reversed_rows = [row for row in report["observations"] if row["reverse_control"]]
        self.assertEqual([(row["image"], row["mode"]) for row in reversed_rows], [
            ("age", "isolated-config"), ("age", "default-config"),
        ])
        self.assertEqual(len(report["observations"]), 8)
        self.assertNotIn(SECRET, json.dumps(report))

    def test_timeout_output_is_discarded_and_timeout_remains_observable(self):
        def result(command, **options):
            response = self.response(command, **options)
            if command[3] == "pull":
                raise subprocess.TimeoutExpired(command, options["timeout"], SECRET, SECRET)
            return response
        report = self.run_diagnostic(result)
        self.assertTrue(all(row["timed_out"] and row["exit_status"] is None for row in report["observations"]))
        self.assertEqual(len(report["observations"]), 6)
        self.assertNotIn(SECRET, json.dumps(report))
        self.assertEqual(list(self.runner.iterdir()), [])

    def test_capture_failure_is_loud_and_still_removes_private_configuration(self):
        def result(command, **options):
            response = self.response(command, **options)
            if command[3] == "pull":
                raise OSError(SECRET)
            return response
        with self.assertRaisesRegex(CANARY.DiagnosticError, "^docker-capture-failed$"):
            self.run_diagnostic(result)
        self.assertEqual(list(self.runner.iterdir()), [])

    def test_malformed_info_is_not_counted_as_no_mirrors(self):
        for stdout in (SECRET, '"id"\n{"Mirrors":false}', '"id"\n[]'):
            with self.subTest(stdout=stdout):
                with self.assertRaisesRegex(CANARY.DiagnosticError, "^daemon-info-malformed$"):
                    self.run_diagnostic(lambda command, **options: subprocess.CompletedProcess(command, 0, stdout, SECRET))
                self.assertEqual(list(self.runner.iterdir()), [])

    def test_changed_daemon_identity_refuses_the_comparison(self):
        infos = 0
        def result(command, **options):
            nonlocal infos
            response = self.response(command, **options)
            if command[3] == "info":
                infos += 1
                response.stdout = json.dumps(str(infos)) + '\n{"Mirrors":[]}'
            return response
        with self.assertRaisesRegex(CANARY.DiagnosticError, "^daemon-changed-during-observation$"):
            self.run_diagnostic(result)
        self.assertEqual(list(self.runner.iterdir()), [])

    def test_exhausted_total_budget_refuses_instead_of_starting_another_call(self):
        with mock.patch.object(CANARY.time, "monotonic", return_value=100):
            with self.assertRaisesRegex(CANARY.DiagnosticError, "^experiment-budget-exhausted$"):
                CANARY.remaining_timeout(104, 90)

    def test_config_malformed_or_symlink_is_a_failure_not_an_absent_config(self):
        config = Path(self.environment["HOME"]) / ".docker/config.json"
        config.write_text(SECRET)
        with self.assertRaisesRegex(CANARY.DiagnosticError, "^config-malformed$"):
            CANARY.config_presence(self.environment)
        config.unlink()
        outside = self.root / "outside"
        outside.write_text("{}")
        config.symlink_to(outside)
        with self.assertRaisesRegex(CANARY.DiagnosticError, "^config-unreadable$"):
            CANARY.config_presence(self.environment)
        self.assertEqual(outside.read_text(), "{}")

    def test_nonhosted_execution_refuses_before_starting_any_process(self):
        self.environment["RUNNER_ENVIRONMENT"] = "self-hosted"
        with mock.patch.object(CANARY.subprocess, "run") as run:
            with self.assertRaisesRegex(CANARY.DiagnosticError, "^hosted-linux-required$"):
                CANARY.diagnose(self.environment)
            run.assert_not_called()

    def test_main_sanitizes_unexpected_exceptions_and_returns_failure(self):
        output = io.StringIO()
        with mock.patch.object(CANARY, "diagnose", side_effect=RuntimeError(SECRET)):
            with contextlib.redirect_stdout(output):
                status = CANARY.main()
        self.assertEqual(status, 1)
        self.assertEqual(json.loads(output.getvalue()), {"schema_version": 1, "error": "diagnostic-internal-failure"})

    def test_signal_interruption_unwinds_cleanup_and_is_not_silently_successful(self):
        def result(command, **options):
            response = self.response(command, **options)
            if command[3] == "pull":
                CANARY.interrupted(CANARY.signal.SIGTERM, None)
            return response
        with self.assertRaisesRegex(CANARY.DiagnosticError, "^interrupted$"):
            self.run_diagnostic(result)
        self.assertEqual(list(self.runner.iterdir()), [])

    def test_workflow_has_one_bounded_secretless_pr_only_job_without_checkout(self):
        self.assertEqual(DOCUMENT["permissions"], {})
        triggers = DOCUMENT.get("on", DOCUMENT.get(True))
        self.assertEqual(set(triggers), {"pull_request"})
        self.assertEqual(set(DOCUMENT["jobs"]), {"observe"})
        job = DOCUMENT["jobs"]["observe"]
        self.assertEqual(job["permissions"], {})
        self.assertEqual(job["timeout-minutes"], 15)
        self.assertIn("diag/2281-docker-hosted", job["if"])
        self.assertIn("head.repo.full_name == github.repository", job["if"])
        self.assertIn("github.event.repository.private != true", job["if"])
        self.assertNotIn("secrets.", WORKFLOW.read_text())
        self.assertEqual(len(job["steps"]), 1)
        self.assertNotIn("uses", job["steps"][0])
        self.assertEqual(job["steps"][0]["shell"], "/usr/bin/python3 -I {0}")


if __name__ == "__main__":
    unittest.main()
