#!/usr/bin/env python3
"""Local contracts for the real-only anonymous-service hosted fixture."""
import importlib.util
import contextlib
import io
import os
import subprocess
from pathlib import Path
import tempfile
import unittest
from unittest import mock
import yaml
ROOT = Path(__file__).resolve().parents[2]
SPEC = importlib.util.spec_from_file_location("hosted_anonymous", Path(__file__).with_name("node-ci-anonymous-service-images-hosted-acceptance.test.py"))
acceptance = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(acceptance)

class HostedFixtureContracts(unittest.TestCase):
    def test_designated_missing_hosted_context_fails_instead_of_skipping(self):
        valid = {"VERJSON_CI_ANONYMOUS_SERVICE_HOSTED_ACCEPTANCE": "1", "GITHUB_ACTIONS": "true", "RUNNER_ENVIRONMENT": "github-hosted", "RUNNER_OS": "Linux"}
        for name in valid:
            with self.subTest(missing=name):
                values = {**valid, name: ""}
                with self.assertRaisesRegex(RuntimeError, "anonymous service acceptance requires"):
                    acceptance.require_hosted_environment(values)

    def test_cleanup_handle_is_only_the_exact_published_container_id(self):
        identity = "a" * 64
        with tempfile.TemporaryDirectory() as directory:
            output = Path(directory) / "output"
            output.write_text("port=12345\ncontainer-id=" + identity + "\n")
            self.assertEqual(acceptance.created_container(output), identity)
            output.write_text("container-id=foreign-name\n")
            with self.assertRaisesRegex(RuntimeError, "invalid published container identity"):
                acceptance.created_container(output)

    def test_hosted_step_is_registered_separately_from_fixed_postgres(self):
        workflow = yaml.safe_load((ROOT / ".github/workflows/actions-ci.yml").read_text())
        job = workflow["jobs"]["hosted-compatibility-tests"]
        matching = [s for s in job["steps"] if s.get("name") == "Run generic anonymous service hosted acceptance"]
        self.assertEqual(len(matching), 1)
        self.assertEqual(job["runs-on"], "ubuntu-24.04")
        self.assertEqual(matching[0]["env"]["VERJSON_CI_ANONYMOUS_SERVICE_HOSTED_ACCEPTANCE"], "1")
        self.assertIn("node-ci-anonymous-service-images-hosted-acceptance.test.py", matching[0]["run"])
        self.assertTrue(any(s.get("name") == "Run Postgres sandbox hosted acceptance" for s in job["steps"]))

    def test_cleanup_passes_only_published_id_to_emitted_stop(self):
        identity = "a" * 64
        with tempfile.TemporaryDirectory() as directory:
            output = Path(directory) / "output"
            output.write_text("container-id=" + identity + "\n")
            with mock.patch.object(acceptance, "run_step", return_value=subprocess.CompletedProcess([], 0)) as run, mock.patch.object(acceptance, "docker", return_value="") as docker:
                acceptance.cleanup_created_service(output, "production stop", {"fixture": "value"})
            run.assert_called_once_with("production stop", {"fixture": "value", "CONTAINER_ID": identity})
            docker.assert_called_once_with(["ps", "--all", "--quiet", "--no-trunc"])

    def test_failed_emitted_teardown_is_not_hidden_by_emergency_removal(self):
        identity = "b" * 64
        with tempfile.TemporaryDirectory() as directory:
            output = Path(directory) / "output"
            output.write_text("container-id=" + identity + "\n")
            with mock.patch.object(acceptance, "run_step", return_value=subprocess.CompletedProcess([], 1)), mock.patch.object(acceptance, "docker", return_value="") as docker:
                with self.assertRaisesRegex(RuntimeError, "emitted generic-service teardown failed"):
                    acceptance.cleanup_created_service(output, "production stop", {})
            self.assertEqual(docker.call_args_list, [mock.call(["rm", "-f", identity]), mock.call(["ps", "--all", "--quiet", "--no-trunc"])])

class HardeningContracts(unittest.TestCase):
    identity = "c" * 64
    image = "sha256:" + "a" * 64

    def output(self, directory):
        output = Path(directory) / "output"
        output.write_text("container-id=" + self.identity + "\n")
        return output

    def test_stop_exception_preserves_failure_after_scoped_removal_and_absence(self):
        present, removed, verified = {self.identity}, [], []
        primary = RuntimeError("emitted step deadline")
        def backend(arguments):
            if arguments[0] == "rm":
                removed.append(arguments[-1]); present.discard(arguments[-1]); return ""
            verified.append(not present)
            return "\n".join(present)
        with tempfile.TemporaryDirectory() as directory:
            with mock.patch.object(acceptance, "run_step", side_effect=primary), mock.patch.object(acceptance, "docker", side_effect=backend):
                with self.assertRaises(RuntimeError) as caught:
                    acceptance.cleanup_created_service(self.output(directory), "stop", {})
        self.assertIs(caught.exception, primary)
        self.assertEqual(present, set())
        self.assertEqual(removed, [self.identity])
        self.assertIn(True, verified, "removal must be followed by verified absence")

    def test_zero_return_survivor_is_removed_but_still_fails(self):
        present, removed, verified = {self.identity}, [], []
        def backend(arguments):
            if arguments[0] == "rm":
                removed.append(arguments[-1]); present.discard(arguments[-1]); return ""
            verified.append(not present)
            return "\n".join(present)
        with tempfile.TemporaryDirectory() as directory:
            with mock.patch.object(acceptance, "run_step", return_value=subprocess.CompletedProcess([], 0)), mock.patch.object(acceptance, "docker", side_effect=backend):
                with self.assertRaisesRegex(RuntimeError, "survived"):
                    acceptance.cleanup_created_service(self.output(directory), "stop", {})
        self.assertEqual(present, set())
        self.assertEqual(removed, [self.identity])
        self.assertTrue(verified[-1])

    def test_original_and_emergency_cleanup_errors_remain_visible(self):
        primary = RuntimeError("stop deadline")
        def backend(arguments):
            if arguments[0] == "rm":
                raise RuntimeError("remove timeout")
            return self.identity
        with tempfile.TemporaryDirectory() as directory:
            with mock.patch.object(acceptance, "run_step", side_effect=primary), mock.patch.object(acceptance, "docker", side_effect=backend):
                with self.assertRaises(BaseExceptionGroup) as caught:
                    acceptance.cleanup_created_service(self.output(directory), "stop", {})
        self.assertIn(primary, caught.exception.exceptions)
        self.assertTrue(any("remove timeout" in str(error) for error in caught.exception.exceptions))
        self.assertTrue(any("survived emergency cleanup" in str(error) for error in caught.exception.exceptions))

    def run_fixture(self, directory, name, result_step, docker, socket_client=None):
        cls = acceptance.AnonymousGenericServiceHostedAcceptance
        steps = yaml.safe_load((ROOT / ".github/workflows/node-ci.yml").read_text())["jobs"]["build-test"]["steps"]
        with mock.patch.object(cls, "hosted_temporary", Path(directory), create=True), mock.patch.object(cls, "steps", steps, create=True):
            case = cls(name)
            result = unittest.TestResult()
            with mock.patch.dict(os.environ, {"GITHUB_RUN_ID": "fixture", "GITHUB_RUN_ATTEMPT": "1", "GITHUB_SHA": "b" * 40}), mock.patch.object(case, "observe_real_acquisition", return_value=self.image), mock.patch.object(acceptance, "run_step", side_effect=result_step), mock.patch.object(acceptance, "docker", side_effect=docker), mock.patch.object(acceptance.socket, "create_connection", return_value=socket_client):
                with contextlib.redirect_stdout(io.StringIO()):
                    case.run(result)
        return result

    def test_actual_cache_fixture_accepts_fragmented_pong(self):
        def step(source, environment):
            if "CACHE_IMAGE" in environment:
                Path(environment["GITHUB_OUTPUT"]).write_text("container-id=" + self.identity + "\nport=45678\n")
            return subprocess.CompletedProcess([], 0, "", "--pull=never " + self.image)
        client = mock.MagicMock()
        client.__enter__.return_value = client
        client.recv.side_effect = [b"+PO", b"NG\r\n"]
        with tempfile.TemporaryDirectory() as directory:
            result = self.run_fixture(directory, "test_generic_cache_real_acquisition_connectivity_and_lifecycle", step, lambda arguments: "" if arguments[0] == "ps" else self.image, client)
        self.assertTrue(result.wasSuccessful(), result.failures or result.errors)

    def test_unexpected_registry_failures_are_setup_errors_not_expected_refusals(self):
        for reason in ("pull-rate-limited", "pull-auth-rejected", "pull-timeout", "pull-failed", "unknown"):
            with self.subTest(reason=reason), tempfile.TemporaryDirectory() as directory:
                def step(source, environment):
                    return subprocess.CompletedProcess([], 1, "", "anonymous service image operation failed reason=" + reason)
                result = self.run_fixture(directory, "test_missing_manifest_fails_before_any_cached_container_fallback", step, lambda arguments: self.image if arguments[:2] == ["image", "inspect"] else "")
                self.assertEqual(len(result.failures), 0)
                self.assertEqual(len(result.errors), 1)
                self.assertIn("registry negative fixture unavailable", result.errors[0][1])

    def test_scoped_tag_cleanup_recovers_exception_or_zero_return_survivor(self):
        tag = "docker.io/library/redis:verjson-acceptance-missing-fixture"
        for first_outcome in ("exception", "survivor"):
            present, removed = set(), []
            def backend(arguments):
                if arguments[0] == "tag":
                    present.add(arguments[-1]); return ""
                if arguments[:2] == ["image", "inspect"]:
                    return self.image
                if arguments[:2] == ["image", "rm"]:
                    removed.append(arguments[-1])
                    if len(removed) == 1:
                        if first_outcome == "exception":
                            raise RuntimeError("tag deadline")
                        return ""
                    present.discard(arguments[-1]); return ""
                if arguments[:2] == ["image", "ls"]:
                    if "--quiet" in arguments:
                        return self.image if present else ""
                    return "\n".join(value.removeprefix("docker.io/library/") for value in present)
                raise AssertionError(arguments)
            with self.subTest(first_outcome=first_outcome), tempfile.TemporaryDirectory() as directory:
                result = self.run_fixture(directory, "test_missing_manifest_fails_before_any_cached_container_fallback", lambda source, environment: subprocess.CompletedProcess([], 1, "", "anonymous service image operation failed reason=pull-manifest-unavailable"), backend)
                self.assertEqual(present, set())
                self.assertEqual(removed, [tag, tag])
                self.assertEqual(len(result.errors), 1)
                self.assertIn("tag deadline" if first_outcome == "exception" else "survived", result.errors[0][1])

    def test_resp_eof_and_byte_bound_fail_for_the_specific_reason(self):
        for chunks, reason in (([b"+PO", b""], "incomplete Redis response at EOF"), ([b"X" * 64], "Redis response exceeded byte bound")):
            with self.subTest(reason=reason):
                client = mock.Mock()
                client.recv.side_effect = chunks
                with self.assertRaisesRegex(RuntimeError, reason):
                    acceptance.receive_resp_line(client)

    def test_resp_deadline_is_bounded_without_sleeping(self):
        client = mock.Mock()
        with mock.patch.object(acceptance.time, "monotonic", side_effect=[0, 6]):
            with self.assertRaisesRegex(RuntimeError, "Redis response deadline exceeded"):
                acceptance.receive_resp_line(client, timeout=5)
        client.recv.assert_not_called()

    def test_partial_tag_creation_is_finalized_after_creation_exception(self):
        present, removed = set(), []
        tag = "docker.io/library/redis:verjson-acceptance-missing-fixture"
        def backend(arguments):
            if arguments[0] == "tag":
                present.add(arguments[-1])
                raise RuntimeError("tag-create deadline")
            if arguments[:2] == ["image", "rm"]:
                removed.append(arguments[-1]); present.discard(arguments[-1]); return ""
            if arguments[:2] == ["image", "ls"]:
                return "\n".join(present)
            raise AssertionError(arguments)
        with tempfile.TemporaryDirectory() as directory:
            result = self.run_fixture(directory, "test_missing_manifest_fails_before_any_cached_container_fallback", lambda source, environment: self.fail("startup must not follow failed tag creation"), backend)
        self.assertEqual(present, set())
        self.assertEqual(removed, [tag])
        self.assertEqual(len(result.errors), 1)
        self.assertIn("tag-create deadline", result.errors[0][1])

if __name__ == "__main__":
    unittest.main()
