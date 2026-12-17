#!/usr/bin/env python3
"""Anonymous acquisition and all Postgres controls share one hosted daemon."""

import contextlib
import importlib.util
import io
import json
import os
from pathlib import Path
import stat
import subprocess
import sys
import tempfile
import unittest
from unittest import mock

import yaml

ROOT = Path(__file__).resolve().parents[2]


def load(name, path):
    specification = importlib.util.spec_from_file_location(name, path)
    module = importlib.util.module_from_spec(specification)
    specification.loader.exec_module(module)
    return module


acquisition = load("public_image_acquisition", ROOT / "scripts/ci_public_image_acquisition.py")
postgres = load("postgres_profile", ROOT / "scripts/ci_postgres_sandbox.py")
IMAGE = "docker.io/library/postgres@sha256:" + "a" * 64
IMAGE_ID = "sha256:" + "b" * 64
SECRET = "NEVER-EXPOSE-fixture-token-or-url"


class PublicImageAcquisitionTests(unittest.TestCase):
    def setUp(self):
        temporary = tempfile.TemporaryDirectory()
        self.addCleanup(temporary.cleanup)
        self.root = Path(temporary.name)
        self.calls = []
        self.environment = {
            "RUNNER_ENVIRONMENT": "github-hosted", "RUNNER_OS": "Linux",
            "RUNNER_TEMP": str(self.root), "HOME": SECRET, "DOCKER_CONFIG": SECRET,
            "DOCKER_HOST": SECRET, "DOCKER_CONTEXT": SECRET,
            "DOCKER_TLS_VERIFY": SECRET, "DOCKER_CERT_PATH": SECRET,
            "NODE_AUTH_TOKEN": SECRET, "BASH_ENV": SECRET, "PATH": SECRET,
        }

    def docker(self, command, **options):
        self.calls.append((command, options))
        self.assertEqual(command[:3], list(acquisition.DOCKER_COMMAND))
        environment = options["env"]
        self.assertEqual(set(environment), {"PATH", "HOME", "DOCKER_CONFIG"})
        self.assertNotIn(SECRET, environment.values())
        config = Path(environment["DOCKER_CONFIG"])
        self.assertEqual(stat.S_IMODE(config.stat().st_mode), 0o700)
        self.assertEqual(stat.S_IMODE((config / "config.json").stat().st_mode), 0o600)
        self.assertEqual(json.loads((config / "config.json").read_text()), {})
        self.assertIs(options["stdin"], subprocess.DEVNULL)
        return subprocess.CompletedProcess(command, 0, IMAGE_ID + "\n", SECRET)

    def acquire(self, side_effect=None):
        with mock.patch.dict(os.environ, self.environment, clear=True):
            with mock.patch.object(acquisition.subprocess, "run", side_effect=side_effect or self.docker):
                return acquisition.acquire_public_image(IMAGE, runner_temp=str(self.root), platform="linux/amd64")

    def test_pull_and_identity_lookup_use_private_configuration_and_identical_daemon(self):
        self.assertEqual(self.acquire(), IMAGE_ID)
        self.assertEqual(self.calls[0][0], [*acquisition.DOCKER_COMMAND, "pull", "--platform", "linux/amd64", "--", IMAGE])
        self.assertEqual(self.calls[0][1]["timeout"], 90)
        self.assertEqual(self.calls[1][1]["timeout"], 15)
        self.assertEqual(self.calls[1][0], [*acquisition.DOCKER_COMMAND, "image", "inspect", "--format={{.Id}}", "--", IMAGE])
        self.assertEqual(list(self.root.iterdir()), [])

    def test_postgres_loads_the_exact_sibling_source_and_uses_the_real_acquisition(self):
        profile = postgres.resolve_profile("postgres-17.11")
        with mock.patch.dict(os.environ, self.environment, clear=True):
            with mock.patch.object(postgres.subprocess, "run", side_effect=self.docker):
                postgres._acquire_public_image(profile, self.root)
        self.assertEqual(len(self.calls), 2)
        self.assertEqual(self.calls[0][0][-1], profile["image"])
        self.assertEqual(list(self.root.iterdir()), [])

    def test_postgres_refuses_a_mismatched_helper_before_any_subprocess(self):
        profile = postgres.resolve_profile("postgres-17.11")
        with mock.patch.object(postgres, "PUBLIC_IMAGE_HELPER_SHA256", "0" * 64):
            with mock.patch.object(postgres.subprocess, "run") as run:
                with self.assertRaisesRegex(postgres.PostgresSandboxError, "^Postgres public image acquisition helper identity mismatch$"):
                    postgres._acquire_public_image(profile, self.root)
                run.assert_not_called()

    def test_postgres_refuses_a_missing_helper_before_any_subprocess(self):
        profile = postgres.resolve_profile("postgres-17.11")
        with mock.patch.object(postgres, "__file__", str(self.root / "ci_postgres_sandbox.py")):
            with mock.patch.object(postgres.subprocess, "run") as run:
                with self.assertRaisesRegex(postgres.PostgresSandboxError, "^Postgres public image acquisition helper unavailable$"):
                    postgres._acquire_public_image(profile, self.root)
                run.assert_not_called()

    def test_postgres_refuses_a_symlink_helper_before_any_subprocess(self):
        (self.root / "ci_public_image_acquisition.py").symlink_to(
            ROOT / "scripts/ci_public_image_acquisition.py"
        )
        profile = postgres.resolve_profile("postgres-17.11")
        with mock.patch.object(postgres, "__file__", str(self.root / "ci_postgres_sandbox.py")):
            with mock.patch.object(postgres.subprocess, "run") as run:
                with self.assertRaisesRegex(postgres.PostgresSandboxError, "^Postgres public image acquisition helper unavailable$"):
                    postgres._acquire_public_image(profile, self.root)
                run.assert_not_called()

    def test_postgres_refuses_a_fifo_helper_without_blocking(self):
        os.mkfifo(self.root / "ci_public_image_acquisition.py")
        program = "\n".join((
            "import importlib.util, pathlib, sys",
            "spec = importlib.util.spec_from_file_location('postgres_fifo_probe', sys.argv[1])",
            "module = importlib.util.module_from_spec(spec)",
            "spec.loader.exec_module(module)",
            "module.__file__ = str(pathlib.Path(sys.argv[2]) / 'ci_postgres_sandbox.py')",
            "try:",
            "    module._acquire_public_image({}, pathlib.Path(sys.argv[2]))",
            "except module.PostgresSandboxError as error:",
            "    print(str(error))",
            "    raise SystemExit(0)",
            "raise SystemExit('nonregular helper was accepted')",
        ))
        try:
            result = subprocess.run(
                [sys.executable, "-I", "-c", program,
                 str(ROOT / "scripts/ci_postgres_sandbox.py"), str(self.root)],
                capture_output=True, text=True, timeout=2,
            )
        except subprocess.TimeoutExpired:
            self.fail("helper FIFO loader blocked before refusing nonregular source")
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(result.stdout, "Postgres public image acquisition helper unavailable\n")

    def test_acquisition_failure_creates_no_database_state_or_runtime_tree(self):
        def result(command, **options):
            self.docker(command, **options)
            return subprocess.CompletedProcess(command, 1, SECRET, "unauthorized " + SECRET)
        with mock.patch.dict(os.environ, self.environment, clear=True):
            with mock.patch.object(postgres.subprocess, "run", side_effect=result):
                with self.assertRaisesRegex(postgres.PostgresSandboxError, "^Postgres public image acquisition failed reason=pull-auth-rejected$"):
                    postgres.provision_profile("postgres-17.11", runner_temp=self.root, state_file=self.root / "state.json")
        self.assertEqual(len(self.calls), 1)
        self.assertEqual(list(self.root.iterdir()), [])

    def test_auth_failure_has_specific_reason_and_never_exposes_captured_output(self):
        def result(command, **options):
            self.docker(command, **options)
            return subprocess.CompletedProcess(command, 1, SECRET, "unauthorized " + SECRET)
        with self.assertRaisesRegex(acquisition.ImageAcquisitionError, "^pull-auth-rejected$") as failure:
            self.acquire(result)
        self.assertNotIn(SECRET, str(failure.exception))
        self.assertEqual(len(self.calls), 1)
        self.assertEqual(list(self.root.iterdir()), [])

    def test_timeouts_and_spawn_failures_cleanup_and_keep_their_specific_reason(self):
        for error, reason in (
            (subprocess.TimeoutExpired(SECRET, 90, SECRET, SECRET), "pull-timeout"),
            (OSError(SECRET), "pull-unavailable"),
        ):
            with self.subTest(reason=reason):
                with self.assertRaisesRegex(acquisition.ImageAcquisitionError, "^" + reason + "$"):
                    self.acquire(lambda *_args, **_kwargs: (_ for _ in ()).throw(error))
                self.assertEqual(list(self.root.iterdir()), [])

    def test_nonidentity_inspect_output_is_not_returned_as_a_success(self):
        def result(command, **options):
            self.docker(command, **options)
            return subprocess.CompletedProcess(command, 0, SECRET, SECRET)
        with self.assertRaisesRegex(acquisition.ImageAcquisitionError, "^image-identity-unavailable$"):
            self.acquire(result)
        self.assertEqual(list(self.root.iterdir()), [])

    def test_hosted_admission_precedes_every_subprocess(self):
        with mock.patch.dict(os.environ, {"RUNNER_ENVIRONMENT": "self-hosted"}, clear=True):
            with mock.patch.object(acquisition.subprocess, "run") as run:
                with self.assertRaisesRegex(acquisition.ImageAcquisitionError, "^hosted-linux-required$"):
                    acquisition.acquire_public_image(IMAGE, runner_temp=str(self.root))
                run.assert_not_called()

    def test_option_shaped_or_multiline_image_is_rejected_before_docker(self):
        for image in ("--config=" + SECRET, "postgres\n--host=" + SECRET, "https://example.invalid/image", "postgres;echo"):
            with self.subTest(image=image):
                with mock.patch.dict(os.environ, self.environment, clear=True):
                    with mock.patch.object(acquisition.subprocess, "run") as run:
                        with self.assertRaisesRegex(acquisition.ImageAcquisitionError, "^invalid-image$"):
                            acquisition.acquire_public_image(image, runner_temp=str(self.root))
                        run.assert_not_called()

    def test_signal_failure_unwinds_private_configuration(self):
        with self.assertRaisesRegex(acquisition.ImageAcquisitionError, "^interrupted$"):
            self.acquire(lambda *_args, **_kwargs: acquisition.interrupted(15, None))
        self.assertEqual(list(self.root.iterdir()), [])

    def test_cli_prints_only_closed_reason_codes_and_restores_handlers(self):
        output, error = io.StringIO(), io.StringIO()
        before = {sig: acquisition.signal.getsignal(sig) for sig in (acquisition.signal.SIGINT, acquisition.signal.SIGTERM)}
        with mock.patch.object(acquisition, "acquire_public_image", side_effect=acquisition.ImageAcquisitionError(SECRET)):
            with contextlib.redirect_stdout(output), contextlib.redirect_stderr(error):
                status = acquisition.main([IMAGE])
        self.assertEqual(status, 1)
        self.assertEqual(output.getvalue(), "")
        self.assertEqual(error.getvalue(), "public image acquisition failed reason=pull-failed\n")
        self.assertEqual(before, {sig: acquisition.signal.getsignal(sig) for sig in before})


class PostgresDockerAuthorityTests(unittest.TestCase):
    def test_every_control_command_uses_fixed_daemon_and_explicit_password_only(self):
        environment = {"POSTGRES_PASSWORD": "explicit-fixture-password", "DOCKER_CONTEXT": SECRET, "NODE_AUTH_TOKEN": SECRET}
        completed = subprocess.CompletedProcess([], 0, "observable-output\n", SECRET)
        with mock.patch.object(postgres.subprocess, "run", return_value=completed) as run:
            self.assertEqual(postgres._run_docker(["docker", "inspect", "a" * 64], environment=environment), "observable-output")
        self.assertEqual(run.call_args.args[0][:3], list(acquisition.DOCKER_COMMAND))
        self.assertEqual(run.call_args.kwargs["env"], {
            "PATH": acquisition.FIXED_PATH, "HOME": "/nonexistent", "DOCKER_CONFIG": "/nonexistent",
            "POSTGRES_PASSWORD": "explicit-fixture-password",
        })

    def test_cleanup_uses_the_same_daemon_as_acquisition_and_control(self):
        completed = subprocess.CompletedProcess([], 0, "", SECRET)
        with mock.patch.object(postgres.subprocess, "run", return_value=completed) as run:
            postgres._remove_container("verjson-postgres-0123456789ab")
        self.assertEqual(run.call_args.args[0], [*acquisition.DOCKER_COMMAND, "rm", "--force", "verjson-postgres-0123456789ab"])
        self.assertEqual(run.call_args.kwargs["env"], {
            "PATH": acquisition.FIXED_PATH, "HOME": "/nonexistent", "DOCKER_CONFIG": "/nonexistent",
        })

    def test_profile_container_refuses_an_implicit_pull_and_retains_the_exact_digest(self):
        profile = postgres.resolve_profile("postgres-17.11")
        with tempfile.TemporaryDirectory() as temporary:
            command = postgres.build_container_args(profile, container_name="verjson-postgres-0123456789ab", socket_dir=temporary)
        self.assertIn("--pull=never", command)
        self.assertIn(profile["image"], command)
        self.assertEqual(command[command.index("--network") + 1], "none")
        self.assertEqual(command[command.index("--user") + 1], "999:999")


class PostgresWorkflowBindingTests(unittest.TestCase):
    def test_actual_validation_step_fetches_all_sources_at_one_pin_and_stops_on_missing_helper(self):
        workflow = yaml.safe_load((ROOT / ".github/workflows/node-ci.yml").read_text())
        step = next(item for item in workflow["jobs"]["build-test"]["steps"] if item.get("name") == "Validate Postgres sandbox profile request")
        for missing in (False, True):
            with self.subTest(missing=missing), tempfile.TemporaryDirectory() as temporary:
                root = Path(temporary)
                binary, runner = root / "bin", root / "runner"
                binary.mkdir()
                runner.mkdir()
                curl = binary / "curl"
                curl.write_text(
                    "#!/usr/bin/python3\nimport os,sys,shutil\nfrom pathlib import Path\n"
                    "url=sys.argv[sys.argv.index('--location')+1]\n"
                    "destination=Path(sys.argv[sys.argv.index('-o')+1])\n"
                    "with open(os.environ['CURL_RECEIPT'],'a') as receipt: receipt.write(url+'\\n')\n"
                    "if destination.name=='ci_public_image_acquisition.py' and os.environ['MISSING_HELPER']=='true': sys.exit(22)\n"
                    "relative='config/ci-sandbox-profiles.json' if destination.suffix=='.json' else 'scripts/'+destination.name\n"
                    "shutil.copyfile(Path(os.environ['SOURCE_ROOT'])/relative,destination)\n"
                )
                curl.chmod(0o755)
                script = root / "step.sh"
                script.write_text(step["run"])
                pin = "a" * 40
                environment = {
                    "PATH": str(binary) + os.pathsep + os.environ["PATH"],
                    "RUNNER_TEMP": str(runner), "RUNNER_ENVIRONMENT": "github-hosted",
                    "JOB_WORKFLOW_SHA": pin, "POSTGRES_PROFILE": "postgres-17.11",
                    "POSTGRES_DB_IMAGE": "", "POSTGRES_CACHE_IMAGE": "", "POSTGRES_ARTIFACT_ROLE": "",
                    "POSTGRES_COMPATIBILITY_RANGES": "", "POSTGRES_SECRETLESS_MODE": "true",
                    "SOURCE_ROOT": str(ROOT), "CURL_RECEIPT": str(root / "urls"),
                    "MISSING_HELPER": str(missing).lower(),
                }
                result = subprocess.run(["/bin/bash", "-e", str(script)], env=environment, capture_output=True, text=True, timeout=15)
                urls = (root / "urls").read_text().splitlines()
                expected = [
                    f"https://raw.githubusercontent.com/Verjson/.github/{pin}/scripts/ci_postgres_sandbox.py",
                    f"https://raw.githubusercontent.com/Verjson/.github/{pin}/scripts/ci_public_image_acquisition.py",
                ]
                if missing:
                    self.assertEqual(result.returncode, 22)
                    self.assertEqual(urls, expected)
                else:
                    self.assertEqual(result.returncode, 0, result.stderr)
                    self.assertEqual(urls, expected + [f"https://raw.githubusercontent.com/Verjson/.github/{pin}/config/ci-sandbox-profiles.json"])
                    self.assertTrue((runner / "ci_public_image_acquisition.py").is_file())


if __name__ == "__main__":
    unittest.main(verbosity=2)
