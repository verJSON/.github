#!/usr/bin/env python3
"""Acquire an anonymous image on the standard hosted Docker daemon."""

from __future__ import annotations

import json
from contextlib import contextmanager
import os
from pathlib import Path
import re
import signal
import subprocess
import sys
import tempfile


DOCKER_COMMAND = ("/usr/bin/docker", "--host", "unix:///var/run/docker.sock")
FIXED_PATH = "/usr/local/bin:/usr/bin:/bin"
IDENTITY = re.compile(r"sha256:[0-9a-f]{64}\Z")
REASONS = frozenset({
    "hosted-linux-required", "invalid-image", "invalid-platform", "invalid-runner-temp",
    "pull-timeout", "pull-unavailable", "pull-auth-rejected", "pull-rate-limited",
    "pull-manifest-unavailable", "pull-failed", "image-identity-unavailable", "interrupted",
})


class ImageAcquisitionError(ValueError):
    """An application-owned fixed code, never a captured Docker message."""


@contextmanager
def _anonymous_environment(directory: Path):
    handlers = {sig: signal.signal(sig, interrupted) for sig in (signal.SIGINT, signal.SIGTERM)}
    try:
        with tempfile.TemporaryDirectory(prefix="verjson-public-image-", dir=directory) as temporary:
            root = Path(temporary)
            root.chmod(0o700)
            home, config = root / "home", root / "config"
            home.mkdir(mode=0o700)
            config.mkdir(mode=0o700)
            descriptor = os.open(config / "config.json", os.O_WRONLY | os.O_CREAT | os.O_EXCL, 0o600)
            with os.fdopen(descriptor, "w") as configuration:
                json.dump({}, configuration)
            yield {"PATH": FIXED_PATH, "HOME": str(home), "DOCKER_CONFIG": str(config)}
    finally:
        for sig, previous in handlers.items():
            signal.signal(sig, previous)


def acquire_public_image(image: str, *, runner_temp: str, platform: str = "") -> str:
    if os.environ.get("RUNNER_ENVIRONMENT") != "github-hosted" or os.environ.get("RUNNER_OS") != "Linux":
        raise ImageAcquisitionError("hosted-linux-required")
    if not image or len(image) > 1024 or re.fullmatch(r"[A-Za-z0-9][A-Za-z0-9_.:/@+-]*", image) is None or "://" in image:
        raise ImageAcquisitionError("invalid-image")
    if platform not in ("", "linux/amd64"):
        raise ImageAcquisitionError("invalid-platform")
    directory = Path(runner_temp)
    if not directory.is_absolute() or not directory.is_dir():
        raise ImageAcquisitionError("invalid-runner-temp")
    with _anonymous_environment(directory) as environment:
        command = [*DOCKER_COMMAND, "pull"]
        if platform:
            command.extend(("--platform", platform))
        command.extend(("--", image))
        try:
            completed = subprocess.run(
                command, env=environment, stdin=subprocess.DEVNULL,
                stdout=subprocess.DEVNULL, stderr=subprocess.PIPE,
                check=False, text=True, timeout=90,
            )
        except subprocess.TimeoutExpired:
            raise ImageAcquisitionError("pull-timeout") from None
        except (OSError, UnicodeError):
            raise ImageAcquisitionError("pull-unavailable") from None
        if completed.returncode != 0:
            message = completed.stderr.lower()
            if "unauthorized" in message or "incorrect username or password" in message:
                reason = "pull-auth-rejected"
            elif "toomanyrequests" in message or "too many requests" in message or "rate limit" in message:
                reason = "pull-rate-limited"
            elif "manifest unknown" in message or "manifest not found" in message or "no matching manifest" in message:
                reason = "pull-manifest-unavailable"
            else:
                reason = "pull-failed"
            raise ImageAcquisitionError(reason)
        try:
            selected = subprocess.run(
                [*DOCKER_COMMAND, "image", "inspect", "--format={{.Id}}", "--", image],
                env=environment, stdin=subprocess.DEVNULL, capture_output=True,
                check=False, text=True, timeout=15,
            )
        except (OSError, subprocess.TimeoutExpired, UnicodeError):
            raise ImageAcquisitionError("image-identity-unavailable") from None
        identity = selected.stdout[:-1] if selected.stdout.endswith("\n") else selected.stdout
        if selected.returncode != 0 or IDENTITY.fullmatch(identity) is None:
            raise ImageAcquisitionError("image-identity-unavailable")
        return identity


def interrupted(_signum, _frame):
    raise ImageAcquisitionError("interrupted")


def main(argv: list[str] | None = None) -> int:
    arguments = sys.argv[1:] if argv is None else argv
    try:
        if len(arguments) != 1:
            raise ImageAcquisitionError("invalid-image")
        identity = acquire_public_image(
            arguments[0], runner_temp=os.environ.get("RUNNER_TEMP", ""),
            platform=os.environ.get("PUBLIC_IMAGE_PLATFORM", ""),
        )
    except ImageAcquisitionError as error:
        reason = str(error)
        if reason not in REASONS:
            reason = "pull-failed"
        print(f"public image acquisition failed reason={reason}", file=sys.stderr)
        return 1
    except Exception:
        print("public image acquisition failed reason=pull-failed", file=sys.stderr)
        return 1
    print(identity)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
