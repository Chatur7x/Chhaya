import csv
from pathlib import Path
import tempfile
import unittest

from verify_feature_ledger import HEADER, LEDGER, validate


class FeatureLedgerTest(unittest.TestCase):
    def setUp(self):
        with LEDGER.open(newline="", encoding="utf-8") as source:
            self.rows = list(csv.reader(source))

    def validate_fixture(self, rows):
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory) / "ledger.csv"
            with path.open("w", newline="", encoding="utf-8") as target:
                csv.writer(target).writerows(rows)
            return validate(path)

    def test_actual_ledger_and_comma_evidence_remain_in_correct_columns(self):
        rows = validate(LEDGER)
        self.assertEqual(list(rows[0]), HEADER)
        self.assertIn("7, delivery_adversarial_test.dart 4", rows[0]["current_run"])
        self.assertIn("fresh, authenticated, peer-coordinated", rows[76]["assessment_evidence"])
        self.assertEqual(rows[0]["implementation_status"], "partially implemented")
        self.assertEqual(rows[76]["implementation_status"], "partially implemented")

    def test_unquoted_evidence_comma_is_rejected(self):
        self.rows[1].insert(6, "extra unquoted evidence")
        with self.assertRaisesRegex(ValueError, "expected eight fields"):
            self.validate_fixture(self.rows)

    def test_missing_feature_is_rejected(self):
        with self.assertRaisesRegex(ValueError, "exactly 127"):
            self.validate_fixture(self.rows[:-1])

    def test_duplicate_or_reordered_ids_are_rejected(self):
        self.rows[2][0] = "1"
        with self.assertRaisesRegex(ValueError, "unique and ordered"):
            self.validate_fixture(self.rows)

    def test_unknown_status_is_rejected(self):
        for index in (4, 6):
            with self.subTest(column=index):
                previous = self.rows[1][index]
                self.rows[1][index] = "done probably"
                with self.assertRaisesRegex(ValueError, "unknown .* status"):
                    self.validate_fixture(self.rows)
                self.rows[1][index] = previous

    def test_missing_evidence_is_rejected(self):
        self.rows[1][7] = " "
        with self.assertRaisesRegex(ValueError, "empty field"):
            self.validate_fixture(self.rows)


if __name__ == "__main__":
    unittest.main()
