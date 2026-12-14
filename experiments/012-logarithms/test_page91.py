"""Independent checks on page 91. The absolute values here never enter the graph."""

from fractions import Fraction
from hashlib import sha256
import json
from pathlib import Path
import unittest

import check
import copies

HERE = Path(__file__).parent
SCAN = "https://archive.org/details/india.history.resource.37569/page/n112/mode/1up"
CROP = "ed4f2350a5cfb2fb8d7471f8dbec39a8976e4d2f4a32781307e68de5029115e3"


class Page91(unittest.TestCase):
    def setUp(self):
        self.data = json.loads((HERE / "readings.json").read_text())
        self.entries = self.data["entries"]
        self.assertEqual([r["n"] for r in self.entries], [52922, 52931, 52942, 52943, 52944])

    def test_transcription_and_crop(self):
        self.assertEqual(self.data["scan"], SCAN)
        self.assertEqual(sha256((HERE.parents[1] / "docs/check/page91.jpg").read_bytes()).hexdigest(), CROP)
        printed = {52922: 6362}
        for line in copies.read("bombay.csv"):
            if line["page"] == "91":
                printed.update({int(line["first"]) + i: int(line[str(i)]) for i in range(10)})
        for row in self.entries:
            self.assertEqual(row["ending"], printed[row["n"]])
        self.assertEqual([e["dot"] for e in self.entries], [None, True, False, None, None])

    def test_offsets_from_independently_bounded_absolute_logs(self):
        low, high = check.log10_bounds(52943)
        for row in self.entries:
            n = row["n"]
            left, right = row["offset"]
            if n == 52943:
                self.assertEqual((left, right), (0, 0))
            else:
                lo, hi = check.log10_bounds(n)
                self.assertLess(left, (low - hi) * 10**9)
                self.assertLess((high - lo) * 10**9, right)

    def test_three_heights_in_the_counting_argument(self):
        # Shift every value by the same amount. Check the digits and mark
        # separately, including cases where the digits alone would agree.
        low, high = check.log10_bounds(52943)
        for height, wrong, marks in [
            ("8085.51", {52922, 52944}, {52931}),
            ("8084.49", {52931, 52942, 52943}, set()),
            ("8084.99", {52943}, {52942}),
            ("8085.25", {52943}, set()),
        ]:
            digits_wrong = set()
            only_mark = set()
            for row in self.entries:
                n = row["n"]
                a, b = check.log10_bounds(n)
                answers = set()
                for shift in (a - high, b - low):
                    exact = Fraction(height) + shift * 10**7
                    digits = int(exact + Fraction(1, 2))
                    answers.add((digits, digits > exact))
                self.assertEqual(len(answers), 1)
                (digits, dot), = answers
                if digits != row["ending"]:
                    digits_wrong.add(n)
                elif row["dot"] is not None and dot != row["dot"]:
                    only_mark.add(n)
            self.assertEqual((digits_wrong, only_mark), (wrong, marks), height)

    def test_prediction_and_the_two_marks_against_the_true_values(self):
        wrong = {}
        for row in self.entries:
            n = row["n"]
            actual = set()
            for bound in check.log10_bounds(n):
                value = bound * 10**7
                rounded = int(value + Fraction(1, 2))
                self.assertEqual(rounded // 10000, 4723)
                actual.add((rounded % 10000, rounded > value))
            self.assertEqual(len(actual), 1)
            digits, rounded_up = actual.pop()
            if row["ending"] != digits:
                wrong[n] = (digits, rounded_up)
            if row["dot"] is not None:
                self.assertIs(row["dot"], rounded_up)
        self.assertEqual(wrong, {52943: (8085, False)})


if __name__ == "__main__":
    unittest.main()
