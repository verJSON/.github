#!/usr/bin/env python3
"""Explicit anonymous service images preserve the legacy default."""

import json
import importlib.util
import io
import contextlib
import os
import shutil
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest
from unittest import mock

import yaml

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "scripts"))
import ci_build_artifacts as artifacts


def workflow(name="node-ci.yml"):
    return yaml.safe_load((ROOT / ".github/workflows" / name).read_text())


class AnonymousServiceContractTests(unittest.TestCase):
    def generate(self, document):
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory) / "ci-levels.json"
            path.write_text(json.dumps(document))
            return subprocess.run([sys.executable, str(ROOT / "scripts/gen-node-ci-caller.py"), "a" * 40, "--levels", str(path)], capture_output=True, text=True, timeout=30)

    def test_typed_input_defaults_false_and_is_in_runtime_identity(self):
        document = workflow()
        inputs = document.get("on", document.get(True))["workflow_call"]["inputs"]
        self.assertIn("anonymous-service-images", inputs)
        self.assertEqual(inputs["anonymous-service-images"]["type"], "boolean")
        self.assertIs(inputs["anonymous-service-images"]["default"], False)
        authorize = next(step for step in document["jobs"]["build-test"]["steps"] if step.get("name") == "Authorize producer or consumer from immutable policy")
        self.assertEqual(authorize["env"]["BUILD_ARTIFACT_RUNTIME_INPUT_ANONYMOUS_SERVICE_IMAGES"], "${{ toJSON(inputs.anonymous-service-images) }}")

    def test_existing_levels_generator_emits_the_opt_in_without_a_new_flag(self):
        document = {"version": 1, "levels": [{"id": "test", "events": ["pull_request"], "inputs": {"secretless-pr": True, "anonymous-service-images": True, "db-image": "postgres:17"}}]}
        result = self.generate(document)
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIs(yaml.safe_load(result.stdout)["jobs"]["test"]["with"]["anonymous-service-images"], True)

    def test_generator_rejects_anonymous_images_without_secretless_mode(self):
        result = self.generate({"version": 1, "levels": [{"id": "test", "inputs": {"anonymous-service-images": True}}]})
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("anonymous-service-images requires a secretless event mode", result.stderr)
        self.assertEqual(result.stdout, "")

    def test_artifact_generator_carries_mode_with_managed_secretless_events(self):
        document = {"version": 1, "secrets": ["NODE_AUTH_TOKEN"], "levels": [
            {"id": "build", "inputs": {"node-version": "24.1.0", "anonymous-service-images": True}},
            {"id": "test", "inputs": {"node-version": "24.1.0", "anonymous-service-images": True, "db-image": "postgres:17"}},
        ], "buildArtifact": {"producer": "build", "consumers": ["test"], "paths": ["dist"]}}
        result = self.generate(document)
        self.assertEqual(result.returncode, 0, result.stderr)
        jobs = yaml.safe_load(result.stdout)["jobs"]
        for job in ("build", "test", "artifact-producer"):
            with self.subTest(job=job):
                self.assertIs(jobs[job]["with"]["anonymous-service-images"], True)
        plan = json.loads(jobs["test"]["with"]["build-artifact-authorization-plan-json"])
        self.assertTrue(all(level["inputs"]["anonymous-service-images"] is True for level in plan["levels"]))

    def test_existing_profile_digest_binds_the_mode_without_another_field(self):
        arguments = dict(repository_name="VerJSON/fixture", workflow_sha="a" * 40, caller_workflow_sha="b" * 40,
                         caller_workflow_path=".github/workflows/ci.yml", caller_workflow_digest="c" * 64,
                         runner_policy="hosted", runner_os="Linux", runner_arch="X64", runner_image_os="ubuntu24",
                         runner_image_version="fixture", package_manager_version="11", build_script="build", build_entries={})
        with mock.patch.object(artifacts, "git_profile_blobs", return_value={"package.json": "fixture-blob"}), mock.patch.object(artifacts, "_read_git_file", return_value=json.dumps({"scripts": {"build": "node build.js"}})):
            profiles = [artifacts._build_profile(ROOT, "d" * 40, {"node-version": "24.1.0", "anonymous-service-images": mode}, (), **arguments) for mode in (False, True)]
        self.assertNotEqual(*profiles)

    def test_generic_only_staging_is_guarded_without_a_postgres_profile(self):
        steps = workflow()["jobs"]["build-test"]["steps"]
        matches = [step for step in steps if step.get("id") == "anonymous-service-images"]
        self.assertEqual(len(matches), 1)
        # Both modes share immutable validation; only Docker routing is opt-in.
        self.assertNotIn("inputs.anonymous-service-images", matches[0]["if"])
        self.assertEqual(matches[0]["if"], "needs.eligibility.outputs.should-run != 'false' && (inputs.db-image != '' || inputs.cache-image != '')")
        self.assertNotIn("postgres-sandbox-profile", matches[0]["if"])
        self.assertLess(steps.index(matches[0]), next(i for i, step in enumerate(steps) if step.get("id") == "db-service"))

    def test_eligibility_rejects_nonsecretless_opt_in_before_service_setup(self):
        matches = [step for step in workflow()["jobs"]["eligibility"]["steps"] if step.get("name") == "Require anonymous service images to use secretless mode"]
        self.assertEqual(len(matches), 1)
        result = subprocess.run(["bash", "-c", matches[0]["run"]], env={"PATH": os.environ["PATH"], "SERVICE_IMAGES_SECRETLESS_MODE": "false"}, capture_output=True, text=True, timeout=5)
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("anonymous-service-images requires secretless mode", result.stderr + result.stdout)

# A controlled integration fixture executes the emitted shell steps. The Python
# adapter's subprocess boundary is mocked; no real Docker daemon is contacted.
DOCKER_FIXTURE = r'''
import json, os, subprocess
from pathlib import Path
ORIGINAL_RUN = subprocess.run

def docker(command, **options):
    if command[0] in ("/usr/bin/bash", os.environ.get("FIXTURE_SELECTED_BASH")):
        if command[0] == "/usr/bin/bash" and os.environ.get("FORBID_FIXED_VALIDATION"):
            raise FileNotFoundError("fixture has no fixed validation Bash")
        if os.environ.get("VALIDATION_EXEC_LOG"):
            with open(os.environ["VALIDATION_EXEC_LOG"], "a") as output:
                output.write(json.dumps(command[0]) + "\n")
        return ORIGINAL_RUN(command, **options)
    outer = os.environ
    environment = options.get("env", dict(outer))
    with open(outer["DOCKER_LOG"], "a") as output:
        output.write(json.dumps({"command": command, "environment": environment, "timeout": options.get("timeout")}) + "\n")
    arguments = list(command[1:])
    while arguments and arguments[0] in ("--host", "--config"):
        del arguments[:2]
    operation = arguments[0] if arguments else ""
    status, stdout, stderr = 0, "", ""
    if operation == "pull" and outer.get("FAIL_PULL"):
        status, stderr = 1, "unauthorized SYNTHETIC-AUTH-MUST-NOT-LEAK"
    elif operation == "image":
        stdout = "sha256:" + "a" * 64 + "\n"
    elif operation == "run":
        stdout = "b" * 64 + "\n"
    elif operation == "port":
        stdout = "127.0.0.1:49157\n"
    elif operation == "inspect":
        stdout = "172.18.0.2\n"
    elif operation == "ps" and outer.get("STALE_CONTAINER"):
        stdout = "stale-id 2000-01-01 00:00:00 +0000 UTC\n"
    elif operation == "exec":
        if outer.get("FAIL_HEALTH"):
            status = 1
        elif "redis-cli" in arguments:
            stdout = "PONG\n"
    elif operation == "rm" and outer.get("FAIL_REMOVE"):
        status, stderr = 1, "fixture removal failed"
    capture = options.get("capture_output")
    if stdout and not capture and options.get("stdout") not in (subprocess.PIPE, subprocess.DEVNULL):
        print(stdout, end="")
    if stderr and not capture and options.get("stderr") not in (subprocess.PIPE, subprocess.DEVNULL):
        print(stderr, file=__import__("sys").stderr)
    return subprocess.CompletedProcess(command, status,
        stdout if capture or options.get("stdout") == subprocess.PIPE else None,
        stderr if capture or options.get("stderr") == subprocess.PIPE else None)
'''


class AnonymousServiceStepTests(unittest.TestCase):
    def setUp(self):
        temporary = tempfile.TemporaryDirectory()
        self.addCleanup(temporary.cleanup)
        self.root = Path(temporary.name)
        binary = self.root / "bin"
        binary.mkdir()
        self.log = self.root / "docker.jsonl"
        self.log.write_text("")
        fixture = self.root / "docker_fixture.py"
        fixture.write_text(DOCKER_FIXTURE)
        (binary / "docker").write_text("#!" + sys.executable + "\n" + DOCKER_FIXTURE + '\nimport sys\nresult = docker(["docker", *sys.argv[1:]])\nraise SystemExit(result.returncode)\n')
        (binary / "python3").write_text("#!" + sys.executable + "\n" + r'''
import importlib.util, os, sys
from unittest import mock
sys.path.insert(0, os.environ["FIXTURE_ROOT"])
from docker_fixture import docker
arguments = sys.argv[1:]
if arguments[:1] == ["-I"]:
    arguments.pop(0)
if arguments and arguments[0].endswith("ci_anonymous_service_images.py"):
    spec = importlib.util.spec_from_file_location("service_images", arguments[0])
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    with mock.patch.object(module.subprocess, "run", side_effect=docker):
        raise SystemExit(module.main(arguments[1:]))
os.execv(sys.executable, [sys.executable, *sys.argv[1:]])
''')
        (binary / "sleep").write_text("#!/bin/sh\nexit 0\n")
        (binary / "timeout").write_text("#!/bin/sh\nexit 0\n")
        for path in binary.iterdir():
            path.chmod(0o755)
        self.environment = {"PATH": str(binary) + os.pathsep + os.environ["PATH"], "LANG": "C.UTF-8",
                            "FIXTURE_ROOT": str(self.root), "DOCKER_LOG": str(self.log),
                            "GITHUB_ENV": str(self.root / "env"), "GITHUB_OUTPUT": str(self.root / "output"),
                            "GITHUB_RUN_ID": "42", "GITHUB_RUN_ATTEMPT": "1", "GITHUB_JOB": "test",
                            "RUNNER_NAME": "fixture", "RUNNER_WORKSPACE": str(self.root),
                            "RUNNER_TEMP": str(self.root), "RUNNER_ENVIRONMENT": "github-hosted", "RUNNER_OS": "Linux",
                            "ANONYMOUS_IMAGES": "true", "SERVICE_IMAGES_SECRETLESS_MODE": "true",
                            "SERVICE_IMAGE_HELPER": str(ROOT / "scripts/ci_anonymous_service_images.py"),
                            "DB_IMAGE": "postgres:17", "DB_HOST_MODE": "loopback", "DB_ENV": "",
                            "CACHE_IMAGE": "redis:7", "CACHE_ENV": "", "DB_SERVICE_ENABLED": "true",
                            "DOCKER_CONTEXT": "synthetic-private-context", "DOCKER_HOST": "tcp://synthetic.invalid:2376",
                            "DOCKER_CONFIG": "/synthetic-auth-config"}
        self.steps = workflow()["jobs"]["build-test"]["steps"]

    def run_step(self, name, *, interpreter="bash", **environment):
        body = next(step["run"] for step in self.steps if step.get("name") == name)
        result = subprocess.run([interpreter, "-c", body], env={**self.environment, **environment}, capture_output=True, text=True, timeout=30)
        calls = [json.loads(line) for line in self.log.read_text().splitlines()]
        return result, calls

    def test_both_service_families_use_acquired_identity_and_fixed_daemon_until_cleanup(self):
        for family in ("database", "cache"):
            with self.subTest(family=family):
                self.log.write_text("")
                result, calls = self.run_step(f"Start {family} service")
                self.assertEqual(result.returncode, 0, result.stderr)
                self.assertEqual(calls[0]["command"][3], "pull")
                runs = [call for call in calls if call["command"][3:4] == ["run"]]
                self.assertEqual(len(runs), 1)
                self.assertIn("--pull=never", runs[0]["command"])
                self.assertIn("sha256:" + "a" * 64, runs[0]["command"])
                result, calls = self.run_step(f"Stop {family} service", CONTAINER_ID="b" * 64)
                self.assertEqual(result.returncode, 0, result.stderr)
                for call in calls:
                    self.assertEqual(call["command"][:3], ["/usr/bin/docker", "--host", "unix:///var/run/docker.sock"])
                    self.assertEqual(set(call["environment"]), {"PATH", "HOME", "DOCKER_CONFIG"})
                    self.assertNotIn("synthetic-private-context", call["environment"].values())
                self.assertEqual(calls[-1]["command"][3:5], ["rm", "-f"])

    def test_legacy_validation_reexecutes_configured_parent_bash_without_fixed_path(self):
        selected = self.root / "configured bash"
        shutil.copy2(shutil.which("bash"), selected)
        validation_log = self.root / "validation.jsonl"
        for family in ("database", "cache"):
            with self.subTest(family=family):
                validation_log.write_text("")
                result, calls = self.run_step(f"Start {family} service", interpreter=str(selected),
                    ANONYMOUS_IMAGES="false", FIXTURE_SELECTED_BASH=str(selected),
                    FORBID_FIXED_VALIDATION="1", VALIDATION_EXEC_LOG=str(validation_log),
                    DB_ENV="BASH=/untrusted-db-executable", CACHE_ENV="BASH=/untrusted-cache-executable")
                self.assertEqual(result.returncode, 0, result.stderr)
                self.assertEqual([json.loads(line) for line in validation_log.read_text().splitlines()], [str(selected)])
                self.assertTrue(calls)

    def test_anonymous_validation_cannot_use_configured_parent_or_service_data_as_executable(self):
        selected = self.root / "configured bash"
        shutil.copy2(shutil.which("bash"), selected)
        validation_log = self.root / "validation.jsonl"
        for family in ("database", "cache"):
            with self.subTest(family=family):
                validation_log.write_text("")
                result, _ = self.run_step(f"Start {family} service", interpreter=str(selected),
                    FIXTURE_SELECTED_BASH=str(selected), VALIDATION_EXEC_LOG=str(validation_log),
                    DB_ENV="BASH=/untrusted-db-executable", CACHE_ENV="BASH=/untrusted-cache-executable")
                self.assertEqual(result.returncode, 0, result.stderr)
                self.assertEqual([json.loads(line) for line in validation_log.read_text().splitlines()], ["/usr/bin/bash"])

    def test_false_keeps_private_image_and_ambient_client_context(self):
        result, calls = self.run_step("Start database service", ANONYMOUS_IMAGES="false", DB_IMAGE="ghcr.io/private/example:current")
        self.assertEqual(result.returncode, 0, result.stderr)
        runs = [call for call in calls if call["command"][1:2] == ["run"]]
        self.assertEqual(len(runs), 1)
        self.assertIn("ghcr.io/private/example:current", runs[0]["command"])
        self.assertNotIn("--pull=never", runs[0]["command"])
        self.assertEqual(runs[0]["environment"]["DOCKER_CONTEXT"], "synthetic-private-context")

    def test_failed_anonymous_pull_never_creates_a_service_or_exposes_registry_text(self):
        for family in ("database", "cache"):
            with self.subTest(family=family):
                self.log.write_text("")
                result, calls = self.run_step(f"Start {family} service", FAIL_PULL="1")
                self.assertNotEqual(result.returncode, 0)
                self.assertIn("pull-auth-rejected", result.stderr)
                self.assertNotIn("SYNTHETIC-AUTH-MUST-NOT-LEAK", result.stdout + result.stderr)
                self.assertFalse(any("run" in call["command"][3:4] for call in calls))

    def test_invalid_service_environment_fails_before_anonymous_acquisition(self):
        for family, key in (("database", "DB_ENV"), ("cache", "CACHE_ENV")):
            with self.subTest(family=family):
                self.log.write_text("")
                result, calls = self.run_step(f"Start {family} service", **{key: "PATH=/untrusted"})
                self.assertNotEqual(result.returncode, 0)
                self.assertIn("PATH", result.stderr)
                self.assertEqual(calls, [])

    def test_failed_health_keeps_the_created_identity_available_for_cleanup(self):
        for family in ("database", "cache"):
            with self.subTest(family=family):
                self.log.write_text("")
                Path(self.environment["GITHUB_OUTPUT"]).write_text("")
                result, calls = self.run_step(f"Start {family} service", FAIL_HEALTH="1")
                self.assertNotEqual(result.returncode, 0)
                self.assertIn("failed health check", result.stderr)
                self.assertIn("container-id=" + "b" * 64, Path(self.environment["GITHUB_OUTPUT"]).read_text())
                self.assertTrue(any(call["command"][3:4] == ["logs"] for call in calls))
                result, calls = self.run_step(f"Stop {family} service", CONTAINER_ID="b" * 64)
                self.assertEqual(result.returncode, 0, result.stderr)
                self.assertEqual(calls[-1]["command"], ["/usr/bin/docker", "--host", "unix:///var/run/docker.sock", "rm", "-f", "b" * 64])

    def test_removal_failure_is_loud_on_the_fixed_daemon(self):
        for family in ("database", "cache"):
            with self.subTest(family=family):
                self.log.write_text("")
                result, calls = self.run_step(f"Stop {family} service", CONTAINER_ID="b" * 64, FAIL_REMOVE="1")
                self.assertNotEqual(result.returncode, 0)
                self.assertIn("fixture removal failed", result.stderr)
                self.assertEqual(calls[-1]["command"][:3], ["/usr/bin/docker", "--host", "unix:///var/run/docker.sock"])

    def test_stale_sweep_and_container_endpoint_inspection_keep_the_fixed_daemon(self):
        for family in ("database", "cache"):
            with self.subTest(family=family):
                self.log.write_text("")
                result, calls = self.run_step(f"Start {family} service", STALE_CONTAINER="1", DB_HOST_MODE="container")
                self.assertEqual(result.returncode, 0, result.stderr)
                self.assertTrue(any(call["command"][3:] == ["rm", "-f", "stale-id"] for call in calls))
                if family == "database":
                    self.assertTrue(any(call["command"][3:4] == ["inspect"] for call in calls))
                self.assertTrue(all(call["command"][:3] == ["/usr/bin/docker", "--host", "unix:///var/run/docker.sock"] for call in calls))

    def test_cleanup_without_a_created_container_needs_no_helper(self):
        for family in ("database", "cache"):
            with self.subTest(family=family):
                self.log.write_text("")
                result, calls = self.run_step(f"Stop {family} service", CONTAINER_ID="", SERVICE_IMAGE_HELPER="/nonexistent/helper.py")
                self.assertEqual(result.returncode, 0, result.stderr)
                self.assertEqual(calls, [])

    def test_self_hosted_or_nonsecretless_execution_never_contacts_docker(self):
        for overrides, reason in (({"RUNNER_ENVIRONMENT": "self-hosted"}, "hosted-linux-required"),
                                  ({"RUNNER_OS": "Windows"}, "hosted-linux-required"),
                                  ({"SERVICE_IMAGES_SECRETLESS_MODE": "false"}, "secretless-required")):
            with self.subTest(overrides=overrides):
                self.log.write_text("")
                result, calls = self.run_step("Start cache service", **overrides)
                self.assertNotEqual(result.returncode, 0)
                self.assertIn(reason, result.stderr)
                self.assertEqual(calls, [])

    def test_helper_staging_verifies_both_sources_and_publishes_only_a_complete_directory(self):
        binary = Path(self.environment["PATH"].split(os.pathsep)[0])
        (binary / "curl").write_text("#!" + sys.executable + "\n" + r'''
import os, shutil, sys
from pathlib import Path
arguments = sys.argv[1:]
target = Path(arguments[arguments.index("-o") + 1])
name = target.name
kind = os.environ.get("STAGE_SOURCE_KIND", "valid")
if name == "ci_anonymous_service_images.py" and kind != "valid":
    if kind == "fifo": os.mkfifo(target)
    elif kind == "symlink": target.symlink_to(os.environ["FIXTURE_SOURCE"] + "/" + name)
    elif kind == "missing": raise SystemExit(0)
    else: target.write_text("untrusted-source")
else:
    shutil.copyfile(Path(os.environ["FIXTURE_SOURCE"]) / name, target)
''')
        (binary / "curl").chmod(0o755)
        for kind, anonymous, runner in (("valid", "true", "github-hosted"), ("valid", "false", "self-hosted"),
                                        ("missing", "true", "github-hosted"), ("wrong-hash", "true", "github-hosted"),
                                        ("symlink", "true", "github-hosted"), ("fifo", "true", "github-hosted")):
            with self.subTest(kind=kind, anonymous=anonymous, runner=runner):
                Path(self.environment["GITHUB_OUTPUT"]).write_text("")
                result, calls = self.run_step("Stage anonymous service image helpers", JOB_WORKFLOW_SHA="a" * 40,
                                              FIXTURE_SOURCE=str(ROOT / "scripts"), STAGE_SOURCE_KIND=kind,
                                              ANONYMOUS_IMAGES=anonymous, RUNNER_ENVIRONMENT=runner)
                self.assertEqual(calls, [])
                output = Path(self.environment["GITHUB_OUTPUT"]).read_text()
                if kind == "valid":
                    self.assertEqual(result.returncode, 0, result.stderr)
                    directory = Path(output.strip().split("=", 1)[1])
                    self.assertEqual((directory / "ci_anonymous_service_images.py").read_bytes(), (ROOT / "scripts/ci_anonymous_service_images.py").read_bytes())
                    import shutil
                    shutil.rmtree(directory)
                else:
                    self.assertNotEqual(result.returncode, 0)
                    self.assertIn("helper integrity mismatch", result.stderr)
                    self.assertEqual(output, "")
                    self.assertEqual(list(self.root.glob("verjson-service-images.*")), [])


class AnonymousServiceAdapterTests(unittest.TestCase):
    def setUp(self):
        specification = importlib.util.spec_from_file_location("service_image_adapter", ROOT / "scripts/ci_anonymous_service_images.py")
        self.module = importlib.util.module_from_spec(specification)
        specification.loader.exec_module(self.module)
        temporary = tempfile.TemporaryDirectory()
        self.addCleanup(temporary.cleanup)
        self.root = Path(temporary.name)
        self.environment = {"RUNNER_ENVIRONMENT": "github-hosted", "RUNNER_OS": "Linux", "RUNNER_TEMP": str(self.root),
                            "SERVICE_IMAGES_SECRETLESS_MODE": "true", "DOCKER_CONTEXT": "synthetic-private"}

    def invoke(self, arguments, side_effect=None):
        output, error = io.StringIO(), io.StringIO()
        with mock.patch.dict(os.environ, self.environment, clear=True), contextlib.redirect_stdout(output), contextlib.redirect_stderr(error):
            with mock.patch.object(self.module.subprocess, "run", side_effect=side_effect,
                                   return_value=subprocess.CompletedProcess([], 0)) as run:
                status = self.module.main(arguments)
        return status, output.getvalue(), error.getvalue(), run

    def selected_bash(self):
        selected = self.root / "selected bash"
        shutil.copy2(shutil.which("bash"), selected)
        return str(selected)

    def test_legacy_validation_uses_explicit_selected_executable(self):
        selected = self.selected_bash()
        self.environment["ANONYMOUS_IMAGES"] = "false"
        status, _, error, run = self.invoke(["validate-env", "cache", selected],
            side_effect=lambda *a, **k: subprocess.CompletedProcess(a[0], 0))
        self.assertEqual(status, 0, error)
        self.assertEqual(run.call_args.args[0][0], selected)

    def test_public_validation_uses_fixed_executable_even_with_valid_alternate_selection(self):
        self.environment["ANONYMOUS_IMAGES"] = "true"
        status, _, error, run = self.invoke(["validate-env", "cache", self.selected_bash()],
            side_effect=lambda *a, **k: subprocess.CompletedProcess(a[0], 0))
        self.assertEqual(status, 0, error)
        self.assertEqual(run.call_args.args[0][0], "/usr/bin/bash")

    def test_public_validation_rejects_nonhosted_boundary_before_execution(self):
        self.environment.update(ANONYMOUS_IMAGES="true", RUNNER_ENVIRONMENT="self-hosted")
        status, _, error, run = self.invoke(["validate-env", "cache", self.selected_bash()])
        self.assertEqual(status, 1)
        self.assertIn("reason=hosted-linux-required", error)
        run.assert_not_called()

    def test_missing_legacy_interpreter_selection_is_specific_and_does_not_execute(self):
        self.environment["ANONYMOUS_IMAGES"] = "false"
        status, _, error, run = self.invoke(["validate-env", "cache"],
            side_effect=lambda *a, **k: subprocess.CompletedProcess(a[0], 0))
        self.assertEqual(status, 1)
        self.assertIn("reason=environment-validation-interpreter-required", error)
        run.assert_not_called()

    def test_invalid_legacy_interpreter_selection_is_specific_and_does_not_execute(self):
        nonexecutable = self.root / "nonexecutable"
        nonexecutable.write_text("untrusted")
        self.environment["ANONYMOUS_IMAGES"] = "false"
        for selected in ("bash", str(self.root / "missing"), str(self.root), str(nonexecutable), "bad\0path"):
            with self.subTest(selected=selected):
                status, _, error, run = self.invoke(["validate-env", "cache", selected])
                self.assertEqual(status, 1)
                self.assertIn("reason=environment-validation-interpreter-invalid", error)
                run.assert_not_called()

    def test_every_control_operation_uses_the_same_endpoint_and_environment(self):
        for operation, arguments in (("ps", ["ps", "-a"]), ("rm", ["rm", "-f", "fixture"]),
                                     ("port", ["port", "fixture", "5432/tcp"]), ("exec", ["exec", "fixture", "pg_isready"]),
                                     ("inspect", ["inspect", "fixture"]), ("logs", ["logs", "fixture"]),
                                     ("run", ["run", "--pull=never", "sha256:" + "a" * 64])):
            with self.subTest(operation=operation):
                status, _, error, run = self.invoke(["docker", *arguments], side_effect=lambda *a, **k: subprocess.CompletedProcess(a[0], 0))
                self.assertEqual(status, 0, error)
                self.assertEqual(run.call_args.args[0], ["/usr/bin/docker", "--host", "unix:///var/run/docker.sock", *arguments])
                self.assertEqual(run.call_args.kwargs["env"], self.module.DOCKER_ENVIRONMENT)
                self.assertNotIn("DOCKER_CONTEXT", run.call_args.kwargs["env"])
                self.assertEqual(run.call_args.kwargs["timeout"], 30)

    def test_control_timeout_is_a_bounded_failure(self):
        status, _, error, _ = self.invoke(["docker", "ps"], side_effect=subprocess.TimeoutExpired("docker", 30))
        self.assertEqual(status, 1)
        self.assertIn("reason=command-timeout", error)

    def test_acquisition_timeout_does_not_expose_a_client_message(self):
        status, output, error, _ = self.invoke(["acquire", "postgres:17"], side_effect=subprocess.TimeoutExpired("SYNTHETIC-AUTH-MUST-NOT-LEAK", 90))
        self.assertEqual(status, 1)
        self.assertEqual(output, "")
        self.assertIn("reason=pull-timeout", error)
        self.assertNotIn("SYNTHETIC-AUTH-MUST-NOT-LEAK", error)
        self.assertEqual(list(self.root.iterdir()), [])

    def test_run_refuses_implicit_pull_or_an_unverified_image(self):
        for arguments in (["run", "sha256:" + "a" * 64], ["run", "--pull=never", "private:latest"]):
            with self.subTest(arguments=arguments):
                status, _, error, run = self.invoke(["docker", *arguments])
                self.assertEqual(status, 1)
                self.assertIn("acquired-image-required", error)
                run.assert_not_called()

    def test_acquirer_loader_refuses_missing_nonregular_and_mismatched_sources(self):
        for kind in ("missing", "fifo", "directory", "symlink", "oversized", "wrong-hash"):
            with self.subTest(kind=kind), tempfile.TemporaryDirectory() as directory:
                root = Path(directory)
                source = root / "ci_public_image_acquisition.py"
                if kind == "fifo": os.mkfifo(source)
                elif kind == "directory": source.mkdir()
                elif kind == "symlink": source.symlink_to(ROOT / "scripts/ci_public_image_acquisition.py")
                elif kind == "oversized": source.write_bytes(b"x" * 65537)
                elif kind == "wrong-hash": source.write_text("untrusted")
                with mock.patch.object(self.module, "__file__", str(root / "ci_anonymous_service_images.py")):
                    status, _, error, run = self.invoke(["acquire", "postgres:17"])
                self.assertEqual(status, 1)
                self.assertIn("helper-", error)
                run.assert_not_called()


if __name__ == "__main__":
    unittest.main()
