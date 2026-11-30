"""Mint a demo-only policy token through a socket-activated private signer."""
from __future__ import annotations

import argparse
from dataclasses import dataclass
from datetime import datetime, timezone
import json
import os
from pathlib import Path
import re
import socket
import socketserver
import sqlite3
import time
import urllib.error
import urllib.parse
import urllib.request

ISSUER = "https://token.actions.githubusercontent.com"
GITHUB = "https://api.github.com"
INFISICAL = "https://secrets.verjson.com/api"
CUSTODY_PROJECT = "c412f77e-684b-4a0b-9b7c-789c4c348f3d"
INSTALLATION_ID = 153483031
APP_CLIENT_ID = "Iv23liIrniWY27YJKYDP"
REPOSITORY_ID = 1281540063
REPOSITORY = "verJSON/demo-repository"
WORKFLOW = f"{REPOSITORY}/.github/workflows/snapshot-handoff-demo.yml"
RELEASE_WORKFLOW = f"{REPOSITORY}/.github/workflows/release.yml"
PERMISSIONS = {"metadata": "read", "organization_custom_properties": "read"}
NUMERIC_ID = re.compile(r"[1-9][0-9]{0,19}")
MAX_FRAME = 8192
VAULT_TOKEN_TTL = 120
DEMO_AUDIENCES = {
    "https://nonprod.snapshot.verjson.com/v1/policy-token",
    "https://179.236.93.67/v1/policy-token",
}
POLICY_AUDIENCE = "https://nonprod.snapshot.verjson.com/v1/policy-token"
POLICY_PHASES = ("preflight", "snapshot", "publish")
POLICY_WORKFLOW = "verJSON/.github/.github/workflows/snapshot-release-policy.yml"


class Denied(ValueError):
    """Request does not satisfy the admitted route or its one-mint claim."""


@dataclass(frozen=True)
class Route:
    ref: str
    sha: str
    audience: str
    policy_workflow_sha: str = ""
    workflow: str = WORKFLOW
    completion_policy: dict | None = None

    def __post_init__(self):
        if (not re.fullmatch(r"[0-9a-f]{40}", self.sha)
                or self.audience not in DEMO_AUDIENCES
                or self.workflow not in (WORKFLOW, RELEASE_WORKFLOW)
                or (self.policy_workflow_sha
                    and (not re.fullmatch(r"[0-9a-f]{40}", self.policy_workflow_sha)
                         or self.audience != POLICY_AUDIENCE))):
            raise Denied("invalid protected demo route")
        if self.ref == "refs/heads/main":
            if (self.workflow != RELEASE_WORKFLOW or not self.policy_workflow_sha
                    or not isinstance(self.completion_policy, dict) or not self.completion_policy
                    or len(json.dumps(self.completion_policy)) > MAX_FRAME // 2):
                raise Denied("invalid protected demo route")
        elif (not re.fullmatch(r"refs/heads/test/1954-policy-broker-[a-z0-9-]+", self.ref)
              or self.completion_policy is not None):
            raise Denied("invalid protected demo route")

    def phase_audiences(self) -> dict[str, str]:
        phases = ("preflight", "publish") if self.completion_policy is not None else POLICY_PHASES
        return {f"{self.audience}/{phase}/{self.policy_workflow_sha}": phase for phase in phases}

    def bind(self, claims: dict, now: int) -> tuple[str, str]:
        expected = {
            "iss": ISSUER,
            "aud": claims.get("aud") if self.phase(claims) else self.audience,
            "sub": f"repo:{REPOSITORY}:ref:{self.ref}",
            "repository": REPOSITORY,
            "repository_id": str(REPOSITORY_ID),
            "repository_owner_id": "279365001",
            "repository_visibility": "private",
            "ref": self.ref,
            "sha": self.sha,
            "workflow_ref": f"{self.workflow}@{self.ref}",
            "workflow_sha": self.sha,
            "event_name": "workflow_dispatch",
            "runner_environment": "github-hosted",
        }
        if self.policy_workflow_sha:
            expected.update(
                job_workflow_ref=f"{POLICY_WORKFLOW}@{self.policy_workflow_sha}",
                job_workflow_sha=self.policy_workflow_sha,
            )
        mismatches = [name for name, value in expected.items() if claims.get(name) != value]
        if mismatches:
            raise Denied("GitHub assertion does not match the protected demo route: " + ", ".join(mismatches))
        iat, nbf, exp = (claims.get(name) for name in ("iat", "nbf", "exp"))
        if (any(type(value) is not int for value in (iat, nbf, exp))
                or not now - 600 <= iat <= now + 15
                or not 0 <= nbf <= now + 15
                or not now < exp <= iat + 600):
            raise Denied("GitHub assertion is outside its allowed time window")
        run, attempt = claims.get("run_id"), claims.get("run_attempt")
        if (not isinstance(run, str) or not NUMERIC_ID.fullmatch(run)
                or not isinstance(attempt, str) or not NUMERIC_ID.fullmatch(attempt)):
            raise Denied("GitHub assertion lacks an exact attempt")
        return run, attempt

    def phase(self, claims: dict) -> str:
        if not self.policy_workflow_sha:
            return ""
        audience = claims.get("aud")
        if not isinstance(audience, str) or audience not in self.phase_audiences():
            raise Denied("GitHub assertion lacks an admitted policy phase and contract")
        return self.phase_audiences()[audience]


class NoRedirect(urllib.request.HTTPRedirectHandler):
    def redirect_request(self, request, fp, code, message, headers, newurl):
        return None


def request(url, *, method="GET", bearer=None, body=None):
    headers = {"Accept": "application/json"}
    if bearer is not None:
        headers["Authorization"] = f"Bearer {bearer}"
    if body is not None:
        headers["Content-Type"] = "application/json"
    req = urllib.request.Request(url, method=method, headers=headers,
                                 data=json.dumps(body).encode() if body is not None else None)
    with urllib.request.build_opener(NoRedirect()).open(req, timeout=10) as response:
        data = response.read(131073)
        if len(data) > 131072:
            raise ValueError("provider response exceeded its limit")
        return json.loads(data) if data else None


def reserve(database: Path, run: str, attempt: str, phase: str = "") -> None:
    # Commit before attempting the upstream write. Uncertain mints stay reserved.
    try:
        with sqlite3.connect(database, timeout=2) as connection:
            connection.execute("PRAGMA synchronous=FULL")
            connection.execute(
                "CREATE TABLE IF NOT EXISTS reservations ("
                "run TEXT NOT NULL, attempt TEXT NOT NULL, PRIMARY KEY(run, attempt))"
            )
            if phase:
                connection.execute(
                    "CREATE TABLE IF NOT EXISTS phase_reservations ("
                    "run TEXT NOT NULL, attempt TEXT NOT NULL, phase TEXT NOT NULL,"
                    "PRIMARY KEY(run, attempt, phase))"
                )
                connection.execute("INSERT INTO phase_reservations VALUES (?, ?, ?)", (run, attempt, phase))
            else:
                connection.execute("INSERT INTO reservations VALUES (?, ?)", (run, attempt))
    except sqlite3.IntegrityError:
        raise Denied("GitHub attempt already reserved") from None


def revoke(token: str) -> None:
    try:
        request(f"{GITHUB}/installation/token", method="DELETE", bearer=token)
    except urllib.error.HTTPError as failure:
        if failure.code != 401:
            raise


def mint(credential_file: Path) -> dict:
    import jwt

    credentials = json.loads(credential_file.read_bytes())
    session = request(f"{INFISICAL}/v1/auth/universal-auth/login", method="POST", body=credentials)
    if (session["tokenType"] != "Bearer"
            or any(type(session[field]) is not int or not 0 < session[field] <= VAULT_TOKEN_TTL
                   for field in ("expiresIn", "accessTokenMaxTTL"))):
        raise Denied("vault session exceeds the signer lease")
    query = urllib.parse.urlencode({
        "projectId": CUSTODY_PROJECT, "environment": "prod", "secretPath": "/",
        "includeImports": "false", "expandSecretReferences": "false",
    })
    secret = request(f"{INFISICAL}/v4/secrets/RELEASE_APP_PRIVATE_KEY?{query}", bearer=session["accessToken"])
    value = secret["secret"]
    if value["secretKey"] != "RELEASE_APP_PRIVATE_KEY":
        raise Denied("vault returned a different credential")
    now = int(time.time())
    proof = jwt.encode({"iss": APP_CLIENT_ID, "iat": now - 30, "exp": now + 180},
                       value["secretValue"], algorithm="RS256")
    grant = request(f"{GITHUB}/app/installations/{INSTALLATION_ID}/access_tokens",
                    method="POST", bearer=proof,
                    body={"repository_ids": [REPOSITORY_ID], "permissions": PERMISSIONS})
    token = grant["token"]
    try:
        expires_at = grant["expires_at"]
        expiry = datetime.fromisoformat(expires_at)
        lifetime = (expiry - datetime.now(timezone.utc)).total_seconds()
        scope = request(f"{GITHUB}/installation/repositories", bearer=token)
        if (grant["permissions"] != PERMISSIONS or not 0 < lifetime <= 3660
                or scope["total_count"] != 1
                or [repo["id"] for repo in scope["repositories"]] != [REPOSITORY_ID]):
            raise Denied("GitHub returned a different installation scope")
        return {"token": token, "expires_at": expires_at}
    except Exception:
        revoke(token)
        raise


def serve(route: Route, database: Path, credential: Path) -> None:
    import jwt

    keys = {}
    valid_until = 0.0
    refresh_after = 0.0

    def identify(assertion):
        nonlocal keys, valid_until, refresh_after
        header = jwt.get_unverified_header(assertion)
        if header.get("alg") != "RS256" or set(header) - {"alg", "kid", "typ", "x5t"}:
            raise Denied("unexpected GitHub signing header")
        kid = header["kid"]
        if not isinstance(kid, str) or not re.fullmatch(r"[A-Za-z0-9._-]{1,128}", kid):
            raise Denied("invalid GitHub signing key identifier")
        now = time.monotonic()
        if (now >= valid_until or kid not in keys) and now >= refresh_after:
            refresh_after = now + 60
            rotation = request(f"{ISSUER}/.well-known/jwks")["keys"]
            rsa_keys = [key for key in rotation if key.get("kty") == "RSA"]
            updated = {key["kid"]: key for key in rsa_keys}
            if not updated or len(updated) != len(rsa_keys):
                raise Denied("GitHub signing key set is ambiguous or empty")
            keys, valid_until = updated, now + 300
        if now >= valid_until or kid not in keys:
            raise Denied("GitHub signing key is unavailable")
        key = keys[kid]
        audience = tuple(route.phase_audiences()) if route.policy_workflow_sha else route.audience
        claims = jwt.decode(assertion, jwt.PyJWK.from_dict(key, algorithm="RS256").key, algorithms=["RS256"],
                            issuer=ISSUER, audience=audience,
                            leeway=15, options={"require": ["iss", "aud", "iat", "nbf", "exp"]})
        return (*route.bind(claims, int(time.time())), route.phase(claims))

    class Handler(socketserver.StreamRequestHandler):
        timeout = 5

        def reply(self, status, body):
            response = json.dumps({"status": status, "body": body}).encode() + b"\n"
            if len(response) > MAX_FRAME:
                raise ValueError("policy grant exceeded its frame limit")
            self.wfile.write(response)

        def handle(self):
            frame = self.rfile.readline(MAX_FRAME + 1)
            if not frame.endswith(b"\n") or len(frame) > MAX_FRAME:
                self.reply(403, {})
                return
            try:
                run, attempt, phase = identify(frame[:-1])
                reserve(database, run, attempt, phase)
            except Denied as failure:
                print(f"policy grant denied: {failure}", flush=True)
                self.reply(403, {})
                return
            except (ValueError, KeyError, TypeError, jwt.PyJWTError) as failure:
                print(f"policy assertion verification denied: {type(failure).__name__}", flush=True)
                self.reply(403, {})
                return
            except (OSError, sqlite3.Error):
                self.reply(503, {})
                return
            try:
                grant = mint(credential)
            except (OSError, ValueError, KeyError, TypeError, jwt.PyJWTError):
                print(f"policy grant failed for reserved run {run} attempt {attempt}", flush=True)
                self.reply(502, {})
                return
            try:
                if route.completion_policy is not None:
                    grant["completion_policy"] = route.completion_policy
                self.reply(200, grant)
            except ValueError:
                revoke(grant["token"])
                self.reply(502, {})
                return
            except OSError:
                revoke(grant["token"])
                raise
            print(f"issued scoped policy grant to run {run} attempt {attempt} phase {phase or 'demo'}", flush=True)

    if os.environ.get("LISTEN_PID") != str(os.getpid()) or os.environ.get("LISTEN_FDS") != "1":
        raise RuntimeError("expected one systemd socket")
    listener = socket.socket(fileno=3)
    if listener.family != socket.AF_UNIX or not listener.getsockopt(socket.SOL_SOCKET, socket.SO_ACCEPTCONN):
        raise RuntimeError("expected an activated Unix listener")
    with socketserver.UnixStreamServer("", Handler, bind_and_activate=False) as server:
        server.socket.close()
        server.socket = listener
        # Avoid UnixStreamServer's cleanup of an address owned by systemd.
        server.serve_forever()


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("route", type=Path)
    args = parser.parse_args()
    config = Route(**json.loads(args.route.read_bytes()))
    serve(config, Path(os.environ["STATE_DIRECTORY"]) / "attempts.sqlite3",
          Path(os.environ["CREDENTIALS_DIRECTORY"]) / "infisical-universal")
