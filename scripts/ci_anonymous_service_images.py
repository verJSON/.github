#!/usr/bin/env python3
"""Trusted command boundary for explicitly anonymous generic CI services."""

from __future__ import annotations

import hashlib
import os
from pathlib import Path
import re
import stat
import subprocess
import sys

PUBLIC_IMAGE_HELPER_SHA256 = "4dc8e72d8e0bc09390b0246b1e24f58fbe8954de92dd68f43eb6ef616af5a4dd"
DOCKER_COMMAND = ("/usr/bin/docker", "--host", "unix:///var/run/docker.sock")
DOCKER_ENVIRONMENT = {"PATH": "/usr/local/bin:/usr/bin:/bin", "HOME": "/nonexistent", "DOCKER_CONFIG": "/nonexistent"}
IMAGE_ID = re.compile(r"sha256:[0-9a-f]{64}\Z")
CONTROL_OPERATIONS = frozenset({"ps", "rm", "run", "port", "exec", "inspect", "logs"})


# Preserve the existing Bash parsing, locale behavior and error contract.
ENVIRONMENT_VALIDATION = r'''
if [[ "$SERVICE_ENV" == *$'\r'* ]]; then
  echo "$SERVICE_PREFIX: carriage returns are not permitted" >&2
  exit 1
fi
while IFS= read -r line; do
  case "${line#"${line%%[![:space:]]*}"}" in
    ''|'#'*) continue ;;
  esac
  case "$line" in
    *=*) ;;
    *)
      if [[ "$SERVICE_PREFIX" == db-env ]]; then
        echo "db-env: '$line' is not a KEY=VALUE pair. Every db-env line" \
             "must be KEY=VALUE; blank lines and #-comments are ignored." >&2
      else
        echo "cache-env: '$line' is not a KEY=VALUE pair" >&2
      fi
      exit 1 ;;
  esac
  key="${line%%=*}"
  if [[ ! "$key" =~ ^[ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz_][ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789_]*$ ]]; then
    echo "$SERVICE_PREFIX: '$key' is not a valid environment variable name" >&2
    exit 1
  fi
  key_upper="${key^^}"
  if [[ "$SERVICE_PREFIX" == cache-env && "$DB_SERVICE_ENABLED" == true && ( "$key_upper" == DB_HOST || "$key_upper" == DB_PORT ) ]]; then
    echo "cache-env: '$key' is reserved while the database service is enabled" >&2
    exit 1
  fi
  case "$key_upper" in
    BASH_ENV|BASH_XTRACEFD|ENV|PS4|SHELLOPTS|BASHOPTS|PATH|\
    NODE_OPTIONS|NODE_PATH|NODE_EXTRA_CA_CERTS|\
    PYTHONPATH|PYTHONHOME|PYTHONSTARTUP|PYTHONUSERBASE|\
    PERL5OPT|PERL5LIB|RUBYOPT|RUBYLIB|JAVA_TOOL_OPTIONS|\
    JDK_JAVA_OPTIONS|_JAVA_OPTIONS|LD_*|DYLD_*|GITHUB_*|RUNNER_*|\
    ACTIONS_*|GH_*|DOCKER_*|\
    GIT_ASKPASS|SSH_ASKPASS|GIT_CONFIG_*|GIT_SSL_CAINFO|\
    GIT_SSL_CAPATH|NPM_CONFIG_*|\
    HTTP_PROXY|HTTPS_PROXY|FTP_PROXY|ALL_PROXY|NO_PROXY|http_proxy|https_proxy|ftp_proxy|\
    all_proxy|no_proxy|SSL_CERT_FILE|SSL_CERT_DIR|CURL_CA_BUNDLE|\
    REQUESTS_CA_BUNDLE|GCONV_PATH)
      echo "$SERVICE_PREFIX: '$key' cannot override runner execution or workflow state" >&2
      exit 1 ;;
  esac
done <<< "$SERVICE_ENV"
'''


class ServiceImageError(ValueError):
    """A bounded operation reason, never a captured client message."""


def require_execution_boundary() -> None:
    if os.environ.get("SERVICE_IMAGES_SECRETLESS_MODE") != "true":
        raise ServiceImageError("secretless-required")
    if os.environ.get("RUNNER_ENVIRONMENT") != "github-hosted" or os.environ.get("RUNNER_OS") != "Linux":
        raise ServiceImageError("hosted-linux-required")


def acquire_image(image: str) -> str:
    helper = Path(__file__).with_name("ci_public_image_acquisition.py")
    try:
        descriptor = os.open(helper, os.O_RDONLY | os.O_NOFOLLOW | os.O_NONBLOCK)
        with os.fdopen(descriptor, "rb") as source_file:
            metadata = os.fstat(source_file.fileno())
            if not stat.S_ISREG(metadata.st_mode):
                raise ServiceImageError("helper-unavailable")
            if metadata.st_size > 65536:
                raise ServiceImageError("helper-identity-mismatch")
            source = source_file.read(65537)
        if len(source) > 65536 or hashlib.sha256(source).hexdigest() != PUBLIC_IMAGE_HELPER_SHA256:
            raise ServiceImageError("helper-identity-mismatch")
        namespace = {"__name__": "verjson_public_image_acquisition", "__file__": str(helper)}
        exec(compile(source, str(helper), "exec", dont_inherit=True), namespace)
    except (OSError, SyntaxError, ImportError):
        raise ServiceImageError("helper-unavailable") from None
    try:
        identity = namespace["acquire_public_image"](image, runner_temp=os.environ.get("RUNNER_TEMP", ""))
    except namespace["ImageAcquisitionError"] as error:
        reason = str(error)
        raise ServiceImageError(reason if reason in namespace["REASONS"] else "pull-failed") from None
    if not isinstance(identity, str) or IMAGE_ID.fullmatch(identity) is None:
        raise ServiceImageError("image-identity-unavailable")
    return identity


def control_service(arguments: list[str]) -> int:
    if not arguments or arguments[0] not in CONTROL_OPERATIONS:
        raise ServiceImageError("invalid-command")
    if arguments[0] == "run" and ("--pull=never" not in arguments or IMAGE_ID.fullmatch(arguments[-1]) is None):
        raise ServiceImageError("acquired-image-required")
    try:
        completed = subprocess.run([*DOCKER_COMMAND, *arguments], env=dict(DOCKER_ENVIRONMENT), check=False, timeout=30)
    except subprocess.TimeoutExpired:
        raise ServiceImageError("command-timeout") from None
    except OSError:
        raise ServiceImageError("command-unavailable") from None
    return completed.returncode


def validate_environment(family: str, selected_bash: str) -> int:
    if os.environ.get("ANONYMOUS_IMAGES") == "true":
        require_execution_boundary()
    elif not (isinstance(selected_bash, str) and "\0" not in selected_bash
              and os.path.isabs(selected_bash) and os.path.isfile(selected_bash)
              and os.access(selected_bash, os.X_OK)):
        raise ServiceImageError("environment-validation-interpreter-invalid")
    prefix = "db" if family == "database" else "cache"
    environment = {
        "PATH": DOCKER_ENVIRONMENT["PATH"],
        "SERVICE_PREFIX": prefix + "-env",
        "SERVICE_ENV": os.environ.get("DB_ENV" if family == "database" else "CACHE_ENV", ""),
        "DB_SERVICE_ENABLED": os.environ.get("DB_SERVICE_ENABLED", "false"),
    }
    environment.update({key: value for key, value in os.environ.items() if key == "LANG" or key.startswith("LC_")})
    try:
        return subprocess.run([
            "/usr/bin/bash" if os.environ.get("ANONYMOUS_IMAGES") == "true" else selected_bash,
            "-c", ENVIRONMENT_VALIDATION,
        ], env=environment, check=False, timeout=15).returncode
    except (OSError, subprocess.TimeoutExpired):
        raise ServiceImageError("environment-validation-unavailable") from None


def main(argv: list[str] | None = None) -> int:
    arguments = sys.argv[1:] if argv is None else argv
    try:
        if arguments and arguments[0] == "validate-env":
            if len(arguments) not in (2, 3) or arguments[1] not in {"database", "cache"}:
                raise ServiceImageError("invalid-command")
            if len(arguments) == 2:
                raise ServiceImageError("environment-validation-interpreter-required")
            return validate_environment(arguments[1], arguments[2])
        require_execution_boundary()
        if len(arguments) == 2 and arguments[0] == "acquire":
            print(acquire_image(arguments[1]))
            return 0
        if arguments and arguments[0] == "docker":
            return control_service(arguments[1:])
        raise ServiceImageError("invalid-command")
    except ServiceImageError as error:
        print(f"anonymous service image operation failed reason={error}", file=sys.stderr)
        return 1
    except Exception:
        print("anonymous service image operation failed reason=operation-failed", file=sys.stderr)
        return 1


if __name__ == "__main__":
    raise SystemExit(main())
