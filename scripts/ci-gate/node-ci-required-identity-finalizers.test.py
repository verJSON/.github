#!/usr/bin/env python3
"""Unprivileged fixture-finalizer fault injection; never runs the namespace suite."""
import ast
import importlib.util
import os
from pathlib import Path
import signal
import subprocess
import sys
import tempfile
import threading
import types
import unittest
from unittest import mock

PATH = Path(__file__).with_name('node-ci-required-identity.test.py')
SPEC = importlib.util.spec_from_file_location('identity_finalizer_subject', PATH)
identity = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(identity)


class InjectedFixtureFailure(RuntimeError):
    pass


class OwnedChild:
    def __init__(self, process):
        self.process = process
        self.waits = []

    def __getattr__(self, name):
        return getattr(self.process, name)

    def send_signal(self, selected):
        raise InjectedFixtureFailure('failure before ordinary termination wait')

    def communicate(self):
        raise InjectedFixtureFailure('failure before probe communication')

    def wait(self, *, timeout):
        self.waits.append(timeout)
        return self.process.wait(timeout=timeout)


def contained_errors(error):
    seen, pending = set(), [error]
    while pending:
        current = pending.pop()
        if id(current) in seen:
            continue
        seen.add(id(current))
        yield current
        pending.extend(getattr(current, 'exceptions', ()))
        if current.__context__ is not None:
            pending.append(current.__context__)


class FixtureFinalizerContracts(unittest.TestCase):
    def setUp(self):
        self.case = identity.RequiredWorkflowIdentityTest('runTest')
        self.restored = []
        self.owner = f'{os.getuid()}:{os.getgid()}'

    def command(self, arguments, **options):
        if arguments[:3] == ['sudo', '-n', 'chown']:
            if arguments[-2] == self.owner:
                self.restored.append(Path(arguments[-1]).name)
            return subprocess.CompletedProcess(arguments, 0, '', '')
        if arguments[:2] == ['/usr/bin/bash', '-c']:
            return subprocess.CompletedProcess(arguments, 0, '', '')
        raise AssertionError('undeclared external command in fixture contract')

    def stop_test_child(self, child):
        if child.process.poll() is None:
            child.process.kill()
        child.process.wait(timeout=5)
        for stream in (child.process.stdout, child.process.stderr):
            if stream is not None:
                stream.close()

    def test_early_signal_failure_still_kills_and_reaps_only_owned_child(self):
        children = []
        popen = subprocess.Popen
        def start(arguments, **options):
            child = OwnedChild(popen(arguments, **options))
            children.append(child)
            return child
        script = "exec /usr/bin/python3 -c 'import os,signal; from pathlib import Path; Path(\"child.pid\").write_text(str(os.getpid())); signal.pause()'"
        try:
            with mock.patch.object(identity.subprocess, 'run', side_effect=self.command), mock.patch.object(identity.subprocess, 'Popen', side_effect=start), mock.patch.object(self.case, 'candidate_plan_step', return_value={'run': script}), mock.patch.object(self.case, 'stage_candidate_helper', return_value=Path('unused-helper')):
                with self.assertRaisesRegex(InjectedFixtureFailure, 'before ordinary termination'):
                    self.case.test_terminated_candidate_script_removes_cache_and_child_process()
            self.assertEqual(len(children), 1)
            self.assertIsNotNone(children[0].process.returncode, 'owned child was not finalized and reaped')
            self.assertTrue(children[0].waits, 'fixture did not wait for its exact owned child')
        finally:
            for child in children:
                self.stop_test_child(child)

    def fail_after_swapping_tool(self, runner_temp, *args, **kwargs):
        root = runner_temp.parent
        (root / 'tool').rename(root / 'tool-original')
        (root / 'tool').mkdir()
        raise InjectedFixtureFailure('staging failed after owned roots were acquired')

    def test_early_staging_failure_restores_all_owned_swapped_and_pwsh_roots(self):
        with mock.patch.object(identity.subprocess, 'run', side_effect=self.command), mock.patch.object(self.case, 'stage_candidate_helper', side_effect=self.fail_after_swapping_tool):
            with self.assertRaisesRegex(InjectedFixtureFailure, 'staging failed'):
                self.case.run_candidate_plan(lambda baseline: None, 'true', run='true', pwsh_fixture='valid')
        self.assertCountEqual(self.restored, ['tool', 'tool-original', 'usr', 'opt'])

    def test_successful_fixture_restores_each_owned_root_once(self):
        with mock.patch.object(identity.subprocess, 'run', side_effect=self.command), mock.patch.object(self.case, 'stage_candidate_helper', return_value=Path('unused-helper')):
            result, remaining = self.case.run_candidate_plan(lambda baseline: None, 'true', run='true', pwsh_fixture='valid')
        self.assertEqual(result.returncode, 0)
        self.assertEqual(remaining, [])
        self.assertCountEqual(self.restored, ['tool', 'usr', 'opt'])

    def test_fixture_finalization_does_not_hide_the_product_cache_observation(self):
        command = self.command
        def leave_candidate_cache(arguments, **options):
            if arguments[:2] == ['/usr/bin/bash', '-c']:
                Path(options['env']['CANDIDATE_CACHE_ROOT']).mkdir()
            return command(arguments, **options)
        with mock.patch.object(identity.subprocess, 'run', side_effect=leave_candidate_cache), mock.patch.object(self.case, 'stage_candidate_helper', return_value=Path('unused-helper')):
            result, remaining = self.case.run_candidate_plan(lambda baseline: None, 'true', run='true')
        self.assertEqual(result.returncode, 0)
        self.assertEqual(remaining, ['verjson-candidate-caches-test'])

    def test_unstarted_worker_does_not_mask_its_start_failure(self):
        worker = threading.Thread(target=lambda: None)
        failure = InjectedFixtureFailure('worker could not start')
        with mock.patch.object(worker, 'start', side_effect=failure), mock.patch.object(identity.threading, 'Thread', return_value=worker), mock.patch.object(identity.subprocess, 'run', side_effect=self.command):
            with self.assertRaises(BaseException) as raised:
                self.case.run_candidate_plan(lambda baseline: None, 'true', run='true', swap_tool_prefix=True)
        self.assertIs(raised.exception, failure)

    def test_restore_failure_attempts_other_roots_and_keeps_body_failure_visible(self):
        cleanup_error = OSError('owned tool restore failed')
        command = self.command
        def fail_one(arguments, **options):
            result = command(arguments, **options)
            if arguments[:3] == ['sudo', '-n', 'chown'] and arguments[-2] == self.owner and Path(arguments[-1]).name == 'tool':
                raise cleanup_error
            return result
        with mock.patch.object(identity.subprocess, 'run', side_effect=fail_one), mock.patch.object(self.case, 'stage_candidate_helper', side_effect=self.fail_after_swapping_tool):
            with self.assertRaises(BaseException) as raised:
                self.case.run_candidate_plan(lambda baseline: None, 'true', run='true', pwsh_fixture='valid')
        self.assertCountEqual(self.restored, ['tool', 'tool-original', 'usr', 'opt'])
        errors = list(contained_errors(raised.exception))
        self.assertIn(cleanup_error, errors)
        self.assertTrue(any(isinstance(error, InjectedFixtureFailure) for error in errors))

    def test_early_staging_failure_stops_and_joins_its_swap_worker(self):
        workers = []
        thread = threading.Thread
        def start(*args, **kwargs):
            worker = thread(*args, **kwargs)
            workers.append(worker)
            return worker
        try:
            with mock.patch.object(identity.threading, 'Thread', side_effect=start), mock.patch.object(identity.subprocess, 'run', side_effect=self.command), mock.patch.object(self.case, 'stage_candidate_helper', side_effect=InjectedFixtureFailure('staging failed with active worker')):
                with self.assertRaisesRegex(InjectedFixtureFailure, 'active worker'):
                    self.case.run_candidate_plan(lambda baseline: None, 'true', run='true', swap_tool_prefix=True)
            self.assertEqual(len(workers), 1)
            self.assertFalse(workers[0].is_alive(), 'fixture worker outlived its owned fixture')
        finally:
            for worker in workers:
                worker.join(timeout=5)
                self.assertFalse(worker.is_alive(), 'fault-injection harness failed to drain its own worker')

    def test_probe_communication_failure_still_kills_and_reaps_its_owned_child(self):
        parsed = ast.parse(PATH.read_text())
        probe = next(node.value.value for node in ast.walk(parsed) if isinstance(node, ast.Assign) and isinstance(node.value, ast.Constant) and isinstance(node.value.value, str) and node.value.value.startswith('_d1_original_supervisor ='))
        children = []
        popen = subprocess.Popen
        def start(arguments, **options):
            child = OwnedChild(popen([sys.executable, '-c', 'import signal; signal.pause()'], **options))
            children.append(child)
            return child
        try:
            with tempfile.TemporaryDirectory() as directory:
                workspace = Path(directory)
                artifact = workspace / 'app.js'
                artifact.write_bytes(b'verified ArtifactSet bytes')
                with artifact.open('rb') as stream:
                    namespace = {'ci_build_artifacts': types.SimpleNamespace(run_supervised_bubblewrap=lambda *args, **kwargs: None), 'Path': Path, 'workspace': workspace, 'os': os, 'sys': sys, 'subprocess': subprocess, 'ExitStack': identity.ExitStack}
                    exec(compile(probe, '<exact-staged-probe>', 'exec'), namespace)
                    arguments = ['--bind', str(workspace), str(workspace), '--ro-bind', f'/proc/self/fd/{stream.fileno()}', str(artifact)]
                    with mock.patch.object(subprocess, 'Popen', side_effect=start):
                        with self.assertRaisesRegex(InjectedFixtureFailure, 'before probe communication'):
                            namespace['_d1_probe_supervisor'](arguments, environment={}, pass_fds=(stream.fileno(),), host_signals=None)
            self.assertIsNotNone(children[0].process.returncode, 'probe child was not finalized and reaped')
            self.assertTrue(children[0].waits)
            self.assertTrue(children[0].process.stdout.closed, 'probe stdout pipe was not closed')
            self.assertTrue(children[0].process.stderr.closed, 'probe stderr pipe was not closed')
        finally:
            for child in children:
                self.stop_test_child(child)


if __name__ == '__main__':
    unittest.main()
