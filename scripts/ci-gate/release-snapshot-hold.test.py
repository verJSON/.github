#!/usr/bin/env python3
import os
from pathlib import Path
import subprocess
import tempfile
import time
import unittest

ROOT = Path(__file__).resolve().parents[2]
GENERATOR = ROOT / 'scripts/gen-changelog-caller.sh'
PIN = subprocess.check_output(['git', '-C', str(ROOT), 'rev-parse', 'HEAD'], text=True).strip()
FLAG = '--require-downstream-completion'


def generate(mode, *options):
    return subprocess.check_output(['bash', str(GENERATOR), mode, PIN, *options], text=True)


class SnapshotCompletionHold(unittest.TestCase):
    def test_protected_policy_is_pinned_before_checkout_and_release_writes(self):
        workflow = generate('release-snapshot')
        verify = workflow.split('\n  verify:\n', 1)[1].split('\n  snapshot:\n', 1)[0]
        snapshot = workflow.split('\n  snapshot:\n', 1)[1].split('\n  policy-publish:\n', 1)[0]
        publish = workflow.split('\n  publish:\n', 1)[1]
        self.assertIn("needs: policy-preflight", verify)
        self.assertIn(f"uses: verJSON/.github/.github/workflows/changelog-snapshot-policy.yml@{PIN}", snapshot)
        self.assertIn("needs: [verify, snapshot, policy-publish]", publish)
        self.assertIn("needs.policy-publish.result == 'success'", publish)
        self.assertIn("needs.snapshot.result == 'skipped' && needs.verify.outputs.snapshot-exists == 'true'", publish)
        for phase, job in (('preflight', verify), ('publish', publish)):
            with self.subTest(phase=phase):
                self.assertIn(f"if: needs.policy-{phase}.outputs.checked_attempt != github.run_attempt", job)
                self.assertLess(job.index('Require snapshot policy from this attempt'), job.index('uses: actions/checkout@'))
        self.assertNotIn("id-token: write", verify)
        self.assertNotIn("id-token: write", publish)
        self.assertNotIn("SNAPSHOT_RELEASE_POLICY_READ_TOKEN", workflow)

    def test_managed_caller_requires_completion_before_verification_and_publication(self):
        workflow = generate('release-snapshot', FLAG)
        preflight = workflow.split('\n  policy-preflight:\n', 1)[1].split('\n  verify:\n', 1)[0]
        verify = workflow.split('\n  verify:\n', 1)[1].split('\n  snapshot:\n', 1)[0]
        snapshot = workflow.split('\n  snapshot:\n', 1)[1].split('\n  policy-publish:\n', 1)[0]
        policy = workflow.split('\n  policy-publish:\n', 1)[1].split('\n  publish:\n', 1)[0]
        publish = workflow.split('\n  publish:\n', 1)[1]
        self.assertIn('gateway_completion:\n        description:', workflow)
        for gate in (preflight, policy):
            self.assertIn('require_completion: true', gate)
            self.assertIn('gateway_completion: ${{ inputs.gateway_completion }}', gate)
        self.assertIn("outputs.snapshot-exists != 'true' && false", snapshot)
        self.assertIn('ref: refs/tags/${{ needs.verify.outputs.version }}', publish)
        bind = '      - name: Bind the release to the authenticated gateway completion'
        self.assertIn('ref: refs/tags/${{ steps.release-version.outputs.version }}', verify)
        self.assertLess(verify.index(bind), verify.index('Run the release verification suite'))
        self.assertLess(publish.index(bind), publish.index('      - name: Publish the snapshot release notes'))
        self.assertIn('TAG_OBJECT: ${{ needs.policy-publish.outputs.tag_object }}', publish)
        self.assertIn('SNAPSHOT_COMMIT: ${{ needs.policy-publish.outputs.snapshot_commit }}', publish)
        self.assertIn('COMPLETION_EXPIRES: ${{ needs.policy-publish.outputs.completion_expires }}', publish)
        command = publish.split(bind, 1)[1].split('        run: |\n', 1)[1].split('\n      - name:', 1)[0]
        script = "\n".join(line.removeprefix("          ") for line in command.splitlines())
        with tempfile.TemporaryDirectory() as temp:
            def git(*args):
                return subprocess.check_output(['git', '-C', temp, *args], text=True).strip()

            git('init', '-q')
            git('-c', 'user.name=Fixture', '-c', 'user.email=fixture@example.com', 'commit', '-qm', 'fixture', '--allow-empty')
            git('-c', 'user.name=Fixture', '-c', 'user.email=fixture@example.com', 'tag', '-am', 'v1', 'v1')
            tag, commit = git('rev-parse', 'refs/tags/v1'), git('rev-parse', 'HEAD')
            now = int(time.time())
            for case, tag_object, snapshot_commit, expires, accepted in (
                ('exact', tag, commit, now + 60, True), ('missing', '', commit, now + 60, False),
                ('different annotation', commit, commit, now + 60, False),
                ('different commit', tag, '0' * 40, now + 60, False),
                ('expired after policy', tag, commit, now - 10, False),
            ):
                with self.subTest(case=case):
                    env = {**os.environ, 'VERSION': 'v1', 'TAG_OBJECT': tag_object, 'SNAPSHOT_COMMIT': snapshot_commit,
                           'COMPLETION_EXPIRES': str(expires)}
                    result = subprocess.run(['bash', '-e', '-c', script], cwd=temp, env=env, capture_output=True)
                    self.assertEqual(result.returncode == 0, accepted)

    def test_ordinary_snapshot_has_no_completion_binding(self):
        self.assertNotIn('Bind the release to the authenticated gateway completion', generate('release-snapshot'))

    def test_managed_resume_selects_committed_snapshot_with_no_pending_fragments(self):
        workflow = generate('release-snapshot', FLAG)
        step = workflow.split('      - name: Resolve the release selection and version\n', 1)[1]
        command = step.split('        run: |\n', 1)[1].split('\n      - name:', 1)[0]
        script = "\n".join(line.removeprefix("          ") for line in command.splitlines())
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            (root / "CHANGELOG").mkdir()
            (root / "CHANGELOG" / "v0.0.1.md").write_text("Immutable notes\n")
            (root / ".changelog-contract").symlink_to(ROOT, target_is_directory=True)
            output = root / "github-output"
            env = {**os.environ, "COMPONENT": "", "EXPECTED_SELECTOR_DIGEST": "", "FRAGMENTS": "",
                   "INPUT_VERSION": "v0.0.1", "PREFIX": "v", "GITHUB_WORKSPACE": tmp,
                   "RUNNER_TEMP": tmp, "GITHUB_OUTPUT": str(output), "GITHUB_STEP_SUMMARY": str(root / "summary"),
                   "GITHUB_SHA": PIN}
            result = subprocess.run(["bash", "-e", "-c", script], cwd=root, env=env, capture_output=True)
            self.assertEqual(result.returncode, 0, result.stderr)
            self.assertIn("selected=true\nversion=v0.0.1\n", output.read_text())
            self.assertIn("Resuming the immutable changelog snapshot", (root / "summary").read_text())

    def test_release_write_uses_deadline_after_github_lookup(self):
        workflow = generate('release-snapshot', FLAG)
        step = workflow.split('      - name: Publish the snapshot release notes\n', 1)[1]
        command = step.split('        run: |\n', 1)[1]
        script = "\n".join(line.removeprefix("          ") for line in command.splitlines())
        shell = """
gh() {
    case "$2" in
        view) touch looked-up; printf '%s' "$EXISTING_TAG" ;;
        create|edit) printf '%s' "$2" > written ;;
        *) return 90 ;;
    esac
}
date() {
    if [ -e looked-up ]; then printf '%s' "$AFTER_LOOKUP"; else printf 100; fi
}
""" + script
        for existing_tag, operation in (("", "create"), ("v1", "edit")):
            for after_lookup, expected in (("119", operation), ("120", None)):
                with self.subTest(operation=operation, after_lookup=after_lookup), tempfile.TemporaryDirectory() as tmp:
                    root = Path(tmp)
                    (root / "CHANGELOG").mkdir()
                    (root / "CHANGELOG" / "v1.md").write_text("Immutable notes\n")
                    env = {**os.environ, "VERSION": "v1", "EXISTING_TAG": existing_tag,
                           "AFTER_LOOKUP": after_lookup, "COMPLETION_EXPIRES": "120"}
                    result = subprocess.run(["bash", "-e", "-c", shell], cwd=root, env=env, capture_output=True)
                    self.assertTrue((root / "looked-up").exists())
                    if expected is None:
                        self.assertIn(b"Gateway completion expired before the GitHub Release write", result.stdout)
                        self.assertNotEqual(result.returncode, 0)
                        self.assertFalse((root / "written").exists())
                    else:
                        self.assertEqual(result.returncode, 0, result.stderr)
                        self.assertEqual((root / "written").read_text(), expected)

    def test_policy_flag_rejected_for_unrelated_modes_and_duplicates(self):
        for args in [('release-node', FLAG), ('release-snapshot', FLAG, FLAG)]:
            result = subprocess.run(['bash', str(GENERATOR), args[0], PIN, *args[1:]], capture_output=True)
            self.assertNotEqual(result.returncode, 0)
            self.assertEqual(result.stdout, b'')


if __name__ == '__main__':
    unittest.main()
