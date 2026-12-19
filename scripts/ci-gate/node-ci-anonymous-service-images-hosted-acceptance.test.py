#!/usr/bin/env python3
"""Real registry/Docker qualification, run only by the explicit hosted CI step."""
from __future__ import annotations

import importlib.util
import hashlib
import json
import os
from pathlib import Path
import re
import signal
import socket
import stat
import struct
import subprocess
import tempfile
import time
import unittest
from unittest import mock

import yaml

ROOT = Path(__file__).resolve().parents[2]
DOCKER = ("/usr/bin/docker", "--host", "unix:///var/run/docker.sock")
CLIENT_ENV = {"PATH": "/usr/local/bin:/usr/bin:/bin", "HOME": "/nonexistent", "DOCKER_CONFIG": "/nonexistent"}
IMAGES = {"database": "docker.io/library/postgres:17", "cache": "docker.io/library/redis:7-alpine"}
SPEC = importlib.util.spec_from_file_location("anonymous_adapter", ROOT / "scripts/ci_anonymous_service_images.py")
adapter = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(adapter)


def require_hosted_environment(environment):
    required = {"VERJSON_CI_ANONYMOUS_SERVICE_HOSTED_ACCEPTANCE": "1", "GITHUB_ACTIONS": "true", "RUNNER_ENVIRONMENT": "github-hosted", "RUNNER_OS": "Linux"}
    if any(environment.get(key) != value for key, value in required.items()):
        raise RuntimeError("anonymous service acceptance requires explicit GitHub-hosted Linux fixture")
    temporary = Path(environment.get("RUNNER_TEMP", ""))
    if not temporary.is_absolute() or not temporary.is_dir():
        raise RuntimeError("anonymous service acceptance requires an existing absolute RUNNER_TEMP")
    return temporary


def created_container(output):
    values = [line.partition("=")[2] for line in output.read_text().splitlines() if line.startswith("container-id=")]
    if not values:
        return ""
    if len(values) != 1 or re.fullmatch(r"[0-9a-f]{64}", values[0]) is None:
        raise RuntimeError("invalid published container identity")
    return values[0]


def docker(arguments):
    result = subprocess.run([*DOCKER, *arguments], env=CLIENT_ENV, capture_output=True, text=True, timeout=30)
    if result.returncode:
        raise RuntimeError("real Docker acceptance command failed: " + arguments[0])
    return result.stdout.strip()


def run_step(source, environment):
    process = subprocess.Popen(["/usr/bin/bash", "-x", "-c", source], cwd=ROOT, env=environment,
                               stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True, start_new_session=True)
    try:
        stdout, stderr = process.communicate(timeout=240)
    except BaseException as error:
        try:
            os.killpg(process.pid, signal.SIGTERM)
        except ProcessLookupError:
            pass
        try:
            process.communicate(timeout=5)
        except subprocess.TimeoutExpired:
            os.killpg(process.pid, signal.SIGKILL)
            process.communicate()
        if isinstance(error, subprocess.TimeoutExpired):
            raise RuntimeError("emitted generic-service step exceeded its bounded deadline") from None
        raise
    return subprocess.CompletedProcess(process.args, process.returncode, stdout, stderr)


def _complete_cleanup(primary_error, exists, remove, label):
    # A successful command is insufficient: verify absence. A failed command
    # still requires scoped removal, even when it raised instead of returning.
    if primary_error is None:
        try:
            if not exists():
                return
            primary_error = RuntimeError(label + " survived primary teardown")
        except BaseException as error:
            primary_error = error
    failures = [primary_error]
    try:
        remove()
    except BaseException as error:
        failures.append(error)
    try:
        if exists():
            failures.append(RuntimeError(label + " survived emergency cleanup"))
    except BaseException as error:
        failures.append(error)
    if len(failures) == 1:
        raise failures[0]
    raise BaseExceptionGroup(label + " primary and cleanup failures", failures)


def cleanup_created_service(output, stop_source, environment):
    identity = created_container(output)
    if not identity:
        return
    primary_error = None
    try:
        result = run_step(stop_source, {**environment, "CONTAINER_ID": identity})
        if result.returncode:
            raise RuntimeError("emitted generic-service teardown failed")
    except BaseException as error:
        primary_error = error
    finally:
        _complete_cleanup(
            primary_error,
            lambda: identity in docker(["ps", "--all", "--quiet", "--no-trunc"]).splitlines(),
            lambda: docker(["rm", "-f", identity]),
            "generic-service container",
        )


def cleanup_owned_tag(tag):
    if re.fullmatch(r"docker\.io/library/redis:verjson-acceptance-missing-[A-Za-z0-9._-]{1,128}", tag) is None:
        raise RuntimeError("invalid scoped test tag")
    remove = lambda: docker(["image", "rm", tag])
    reference = tag.removeprefix("docker.io/library/")
    primary_error = None
    try:
        remove()
    except BaseException as error:
        primary_error = error
    finally:
        _complete_cleanup(
            primary_error,
            lambda: bool(docker(["image", "ls", "--filter", "reference=" + reference, "--quiet", "--no-trunc"])),
            remove,
            "scoped test tag",
        )


def receive_resp_line(client, timeout=5.0, maximum=64):
    deadline = time.monotonic() + timeout
    response = bytearray()
    while not response.endswith(b"\r\n"):
        remaining = deadline - time.monotonic()
        if remaining <= 0:
            raise RuntimeError("Redis response deadline exceeded")
        if len(response) >= maximum:
            raise RuntimeError("Redis response exceeded byte bound")
        client.settimeout(remaining)
        chunk = client.recv(maximum - len(response))
        if not chunk:
            raise RuntimeError("incomplete Redis response at EOF")
        response.extend(chunk)
    return bytes(response)


class AnonymousGenericServiceHostedAcceptance(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.hosted_temporary = require_hosted_environment(os.environ)
        if not Path(DOCKER[0]).is_file() or not Path("/var/run/docker.sock").is_socket():
            raise RuntimeError("anonymous service acceptance requires real local Docker")
        docker(["info", "--format", "{{.ServerVersion}}"])
        cls.steps = yaml.safe_load((ROOT / ".github/workflows/node-ci.yml").read_text())["jobs"]["build-test"]["steps"]

    def setUp(self):
        temporary = tempfile.TemporaryDirectory(prefix="generic-anonymous-acceptance-", dir=self.hosted_temporary)
        self.addCleanup(temporary.cleanup)
        self.temporary = Path(temporary.name)
        output, exported = self.temporary / "output", self.temporary / "env"
        output.touch()
        exported.touch()
        self.output = output
        poison = self.temporary / "poisoned-client"
        poison.mkdir()
        (poison / "config.json").write_text('{"credsStore":"verjson-deliberately-missing"}')
        self.environment = {
            "PATH": CLIENT_ENV["PATH"], "HOME": str(poison), "DOCKER_CONFIG": str(poison),
            "DOCKER_CONTEXT": "verjson-deliberately-missing", "DOCKER_HOST": "tcp://127.0.0.1:1",
            "GITHUB_ACTIONS": "true", "RUNNER_ENVIRONMENT": "github-hosted", "RUNNER_OS": "Linux",
            "GITHUB_RUN_ID": os.environ["GITHUB_RUN_ID"], "GITHUB_RUN_ATTEMPT": os.environ["GITHUB_RUN_ATTEMPT"],
            "GITHUB_JOB": self.id(), "RUNNER_NAME": "generic-acceptance", "RUNNER_WORKSPACE": str(self.temporary),
            "RUNNER_TEMP": str(self.temporary), "GITHUB_OUTPUT": str(output), "GITHUB_ENV": str(exported),
            "ANONYMOUS_IMAGES": "true", "SERVICE_IMAGES_SECRETLESS_MODE": "true",
            "SERVICE_IMAGE_HELPER": str(ROOT / "scripts/ci_anonymous_service_images.py"),
        }

    def step(self, name):
        matches = [step for step in self.steps if step.get("name") == name]
        self.assertEqual(len(matches), 1, name)
        return matches[0]["run"]

    def observe_real_acquisition(self, image):
        original = subprocess.run
        roots, commands = set(), []

        def observe(command, **options):
            self.assertEqual(tuple(command[:3]), DOCKER)
            environment = options["env"]
            self.assertEqual(set(environment), {"PATH", "HOME", "DOCKER_CONFIG"})
            self.assertEqual(environment["PATH"], CLIENT_ENV["PATH"])
            home, config = Path(environment["HOME"]), Path(environment["DOCKER_CONFIG"])
            self.assertEqual(home.parent, config.parent)
            self.assertEqual(home.parent.parent, self.temporary)
            for path in (home.parent, home, config):
                self.assertEqual(stat.S_IMODE(path.stat().st_mode), 0o700)
            self.assertEqual(list(home.iterdir()), [])
            self.assertEqual(json.loads((config / "config.json").read_text()), {})
            self.assertEqual(stat.S_IMODE((config / "config.json").stat().st_mode), 0o600)
            roots.add(home.parent)
            commands.append(command[3])
            return original(command, **options)  # Actual Docker/registry result, never a canned response.

        try:
            with mock.patch.dict(os.environ, self.environment, clear=True), mock.patch.object(subprocess, "run", side_effect=observe):
                identity = adapter.acquire_image(image)
        finally:
            for root in roots:
                self.assertFalse(root.exists(), "private acquisition client survived")
        self.assertEqual(commands, ["pull", "image"])
        self.assertRegex(identity, r"^sha256:[0-9a-f]{64}$")
        return identity

    def exercise_service(self, family):
        image = IMAGES[family]
        environment = dict(self.environment)
        if family == "database":
            environment.update(DB_IMAGE=image, DB_HOST_MODE="auto", DB_ENV="POSTGRES_USER=fixture\nPOSTGRES_DB=fixture\nPOSTGRES_PASSWORD=fixture-password", DB_CONTAINER_PORT="5432", DB_HEALTH_CMD="pg_isready -U fixture -d fixture")
        else:
            environment.update(CACHE_IMAGE=image, CACHE_ENV="", CACHE_HEALTH_CMD="redis-cli ping", DB_SERVICE_ENABLED="false")
            self.observe_real_acquisition(image)
        stop = self.step("Stop " + family + " service")
        # Register before executing start: failed starts can publish an ID too.
        self.addCleanup(cleanup_created_service, self.output, stop, environment)
        result = run_step(self.step("Start " + family + " service"), environment)
        self.assertEqual(result.returncode, 0, "real emitted generic-service startup failed")
        identity = created_container(self.output)
        self.assertTrue(identity, "real start did not publish its container identity")
        expected = docker(["image", "inspect", "--format={{.Id}}", image])
        self.assertRegex(expected, r"^sha256:[0-9a-f]{64}$")
        self.assertEqual(docker(["inspect", "--format={{.Image}}", identity]), expected)
        self.assertEqual(docker(["inspect", "--format={{.Config.Image}}", identity]), expected)
        self.assertIn("--pull=never", result.stderr)
        self.assertIn(expected, result.stderr)
        values = dict(line.split("=", 1) for line in self.output.read_text().splitlines())
        port = int(values["port"])
        self.assertGreater(port, 0)
        self.assertLessEqual(port, 65535)
        with socket.create_connection(("127.0.0.1", port), timeout=5) as client:
            client.settimeout(5)
            if family == "database":
                client.sendall(struct.pack("!II", 8, 80877103))
                self.assertEqual(client.recv(1), b"N", "published port did not speak PostgreSQL")
            else:
                client.sendall(b"*1\r\n$4\r\nPING\r\n")
                self.assertEqual(receive_resp_line(client), b"+PONG\r\n")
        if family == "database":
            self.assertEqual(docker(["exec", identity, "psql", "-U", "fixture", "-d", "fixture", "-tAc", "SELECT 41+1"]), "42")
        self.assertEqual(list(self.temporary.glob("verjson-public-image-*")), [])
        print(json.dumps({"generic_service": family, "image": image, "image_id": expected,
                          "container_id": identity, "published_port": port,
                          "workflow_source_sha256": hashlib.sha256((ROOT / ".github/workflows/node-ci.yml").read_bytes()).hexdigest(),
                          "run_id": os.environ["GITHUB_RUN_ID"], "attempt": os.environ["GITHUB_RUN_ATTEMPT"],
                          "github_sha": os.environ["GITHUB_SHA"]}))

    def test_generic_database_real_acquisition_connectivity_and_lifecycle(self):
        self.exercise_service("database")

    def test_generic_cache_real_acquisition_connectivity_and_lifecycle(self):
        self.exercise_service("cache")

    def test_missing_manifest_fails_before_any_cached_container_fallback(self):
        cached_identity = self.observe_real_acquisition(IMAGES["cache"])
        missing_image = "docker.io/library/redis:verjson-acceptance-missing-" + os.environ["GITHUB_RUN_ID"]
        self.addCleanup(cleanup_owned_tag, missing_image)
        docker(["tag", cached_identity, missing_image])
        environment = {**self.environment, "CACHE_IMAGE": missing_image, "CACHE_ENV": "", "CACHE_HEALTH_CMD": "redis-cli ping", "DB_SERVICE_ENABLED": "false"}
        self.addCleanup(cleanup_created_service, self.output, self.step("Stop cache service"), environment)
        result = run_step(self.step("Start cache service"), environment)
        self.assertNotEqual(result.returncode, 0)
        reasons = re.findall(r"^anonymous service image operation failed reason=([a-z-]+)$", result.stderr, re.M)
        if reasons != ["pull-manifest-unavailable"]:
            raise RuntimeError("registry negative fixture unavailable: " + ",".join(reasons or ["missing-controlled-reason"]))
        self.assertEqual(created_container(self.output), "")
        self.assertEqual(docker(["image", "inspect", "--format={{.Id}}", missing_image]), cached_identity)
        self.assertEqual(list(self.temporary.glob("verjson-public-image-*")), [])


if __name__ == "__main__":
    def interrupted(_signum, _frame):
        raise RuntimeError("hosted anonymous-service acceptance interrupted")
    for selected_signal in (signal.SIGTERM, signal.SIGINT):
        signal.signal(selected_signal, interrupted)
    unittest.main()
