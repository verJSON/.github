#!/usr/bin/env python3
"""Receipt suite routing and exact behavior census, including precision-only cases."""
from collections import Counter
import json
from pathlib import Path
import re
import subprocess
import sys
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
ENTRY = ROOT / 'scripts/assert-mergeable-head.review-receipt.test.sh'
CENSUS = ROOT / 'scripts/fixtures/review-receipt-case-census.json'
SUITES = ('receipt/core', 'citation/refetch', 'citation/archive', 'archive/lane',
          'receipt/refetch', 'companion/io', 'diagnostics/helper', 'diagnostics/caller')


def expected_labels(suite, precision):
    if precision not in ('rounded', 'exact'):
        raise ValueError('unknown receipt precision mode')
    census = json.loads(CENSUS.read_text())
    if suite not in census['suites']:
        raise ValueError('unknown receipt suite')
    entry = census['suites'][suite]
    return entry['baseline'] + (entry['precision_only'] if precision == 'exact' else [])


def validate_labels(suite, labels, precision):
    expected, actual = Counter(expected_labels(suite, precision)), Counter(labels)
    missing, extra = expected - actual, actual - expected
    if missing or extra:
        raise ValueError(f'receipt case census mismatch for {suite}: missing={dict(missing)}, extra={dict(extra)}')


class ReceiptShardContracts(unittest.TestCase):
    def test_baseline_and_precision_census_are_distinct_and_complete(self):
        data = json.loads(CENSUS.read_text())
        self.assertEqual(tuple(data['suites']), SUITES)
        self.assertEqual([len(data['suites'][s]['baseline']) for s in SUITES], [26, 36, 19, 34, 36, 13, 14, 24])
        labels = [x for s in SUITES for x in expected_labels(s, 'exact')]
        self.assertEqual((len(labels), len(set(labels))), (210, 210))
        self.assertEqual(sum(len(data['suites'][s]['precision_only']) for s in SUITES), 8)

    def test_each_suite_has_one_unbudgeted_merge_gate_row_and_exact_dispatch(self):
        lines = (ROOT / 'scripts/actions-ci-groups.tsv').read_text().splitlines()
        rows = [line for line in lines if 'scripts/assert-mergeable-head.review-receipt.test.sh' in line]
        self.assertEqual(Counter(rows), Counter(f'merge-gate\tbash scripts/assert-mergeable-head.review-receipt.test.sh --suite {s}' for s in SUITES))
        dispatch = re.findall(r'^  ([a-z/]+)\) (suite_[a-z_]+) ;;$', ENTRY.read_text(), re.M)
        self.assertEqual(dispatch, [(s, 'suite_' + s.replace('/', '_')) for s in SUITES])
        self.assertIn('merge-gate\tpython3 scripts/assert-mergeable-head.review-receipt-shards.test.py', lines)

    def test_listing_suites_creates_no_fixture(self):
        with tempfile.TemporaryDirectory() as temporary:
            result = subprocess.run(['bash', str(ENTRY), '--list-suites'], env={'PATH': '/usr/bin:/bin', 'TMPDIR': temporary}, capture_output=True, text=True, timeout=5)
            self.assertEqual(result.returncode, 0, result.stderr)
            self.assertEqual(tuple(result.stdout.splitlines()), SUITES)
            self.assertEqual(list(Path(temporary).iterdir()), [])

    def test_invalid_selector_fails_before_fixture_setup(self):
        for arguments in (['--suite', 'unknown'], ['--suite'], ['--suite', 'receipt/core', 'extra'], ['--list-suites', 'extra'], ['--unknown']):
            with self.subTest(arguments=arguments), tempfile.TemporaryDirectory() as temporary:
                result = subprocess.run(['bash', str(ENTRY), *arguments], env={'PATH': '/usr/bin:/bin', 'TMPDIR': temporary}, capture_output=True, text=True, timeout=5)
                self.assertEqual(result.returncode, 2)
                self.assertEqual(result.stdout, '')
                self.assertEqual(list(Path(temporary).iterdir()), [])

    def test_missing_case_is_rejected(self):
        labels = expected_labels('receipt/core', 'rounded')[1:]
        with self.assertRaisesRegex(ValueError, 'missing='):
            validate_labels('receipt/core', labels, 'rounded')

    def test_duplicate_case_is_rejected(self):
        labels = expected_labels('receipt/core', 'rounded')
        with self.assertRaisesRegex(ValueError, 'extra='):
            validate_labels('receipt/core', labels + labels[:1], 'rounded')

    def test_precision_case_loss_is_rejected(self):
        with self.assertRaisesRegex(ValueError, 'missing='):
            validate_labels('citation/refetch', expected_labels('citation/refetch', 'rounded'), 'exact')

    def test_failure_only_assertions_still_guard_real_calls(self):
        source = ENTRY.read_text()
        diagnostic = source.split('run_without_receipt_diagnostics() {', 1)[1].split('\n}\n', 1)[0]
        self.assertIn('    if [ ! -e "$started" ]; then\n      fail "$scenario did not start the real verifier"\n    fi', diagnostic)
        self.assertIn('  else\n    run\n', diagnostic)
        exact = source.split('expect_large_integral_refetch_id() {', 1)[1].split('\n}\n', 1)[0]
        self.assertIn('    if ! grep -Fq "repos/$REPO/pulls/$PR/reviews/$review_id" "$CALLS"; then', exact)
        self.assertIn('      fail "the $description re-fetch did not request exact id $review_id"', exact)
        self.assertIn('    run\n', exact)


if __name__ == '__main__':
    if sys.argv[1:2] == ['--check-suite']:
        try:
            if len(sys.argv) != 5:
                raise ValueError('receipt census expects suite, labels file and precision mode')
            validate_labels(sys.argv[2], Path(sys.argv[3]).read_text().splitlines(), sys.argv[4])
        except (OSError, ValueError, KeyError) as error:
            print(error, file=sys.stderr)
            raise SystemExit(1)
    else:
        unittest.main()
