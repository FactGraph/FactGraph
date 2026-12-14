"""Run with: python3 -m unittest test_series.py"""

from decimal import ROUND_HALF_EVEN, Context, Decimal
from fractions import Fraction
import math
import unittest

import check
import series

VALUES, WIDTH = series.table()
SHA256 = "85e718212c2a277665dbe696dc5f44296da89574fdff443253131e703718ebbd"


def seven_places_by_fractions(n):
    """The other route: check.py's exact fractions, rounded at the seventh place."""
    low, high = check.log10_bounds(n)
    a, b = (math.floor(x * series.UNITS + Fraction(1, 2)) for x in (low, high))
    assert a == b
    return a


class Bounds(unittest.TestCase):
    def test_atanh_bounds_overlap_the_exact_fractions(self):
        # Two true intervals for one number must share a point. Neither
        # has to contain the other: the fractions are looser for m = 3.
        for m in (3, 9, 20001, 400001):
            low, high = series.atanh_bounds(m)
            exact = check.atanh_bounds(Fraction(1, m))
            self.assertLessEqual(Fraction(low, series.SCALE), exact[1])
            self.assertGreaterEqual(Fraction(high, series.SCALE), exact[0])
            self.assertLess(high - low, 200)

    def test_ln10_is_bracketed(self):
        low, high = series.ln10_bounds()
        self.assertLess(low, high)
        self.assertLess(high - low, 2000)
        self.assertEqual(str(low)[:16], "2302585092994045")

    def test_a_value_on_a_half_is_refused(self):
        # With ln 10 standing at exactly 2 * UNITS, a numerator of 3 is
        # one and a half units. Bounds on either side of it cannot round.
        ten = (2 * series.UNITS, 2 * series.UNITS)
        with self.assertRaises(ArithmeticError):
            series.rounded(2, 4, ten)
        self.assertEqual(series.rounded(4, 4, ten), 2)
        self.assertEqual(series.rounded(1, 2, ten), 1)

    def test_bounds_stay_far_narrower_than_the_nearest_half(self):
        # The closest any logarithm comes to a rounding boundary, measured
        # with the lower bound, against the width of the widest interval.
        ten = series.ln10_bounds()
        low = 4 * ten[0]
        nearest = Fraction(1)
        for n in range(series.FIRST, series.LAST + 1):
            x = Fraction(series.UNITS * low, ten[1])
            nearest = min(nearest, abs(x - math.floor(x) - Fraction(1, 2)))
            low += 2 * series.atanh_bounds(2 * n + 1)[0]
        width = Fraction(series.UNITS * WIDTH, ten[0])
        self.assertGreater(nearest, 10**20 * width)


class Table(unittest.TestCase):
    def test_size_ends_and_digest(self):
        self.assertEqual(len(VALUES), 190_001)
        self.assertEqual(VALUES[0], 40_000_000)
        self.assertEqual(VALUES[100_000 - series.FIRST], 50_000_000)
        self.assertEqual(VALUES[-1], 53_010_300)
        self.assertEqual(series.digest(VALUES), SHA256)
        self.assertEqual(series.digest([1, 23]), series.sha256(b"1\n23\n").hexdigest())

    def test_values_increase(self):
        self.assertTrue(all(a < b for a, b in zip(VALUES, VALUES[1:])))

    def test_agrees_with_exact_fractions_on_a_sample(self):
        sample = list(range(10_001, 100_000, 997)) + [12735, 12736, 12737, 24626, 52943, 99_999]
        for n in sample:
            self.assertEqual(VALUES[n - series.FIRST], seven_places_by_fractions(n), n)

    def test_agrees_with_the_decimal_module_on_a_sample(self):
        context = Context(prec=40, rounding=ROUND_HALF_EVEN)
        for n in list(range(100_003, 200_000, 1009)) + [200_000]:
            value = context.multiply(context.log10(Decimal(n)), series.UNITS)
            self.assertEqual(VALUES[n - series.FIRST], int(value.to_integral_value(context=context)), n)

    def test_agrees_with_floating_point_everywhere(self):
        # Not a proof. A disagreement would still need explaining.
        for n, value in zip(range(series.FIRST, series.LAST + 1), VALUES):
            self.assertEqual(value, round(math.log10(n) * series.UNITS), n)


class Rule(unittest.TestCase):
    def test_one_correct_triple_breaks_the_rule(self):
        self.assertEqual(series.hits(VALUES), [12736])
        (_, a, b, c, verdict) = series.triples(VALUES, 12736)[1]
        self.assertEqual([x % 10_000 for x in (a, b, c)], [9989, 331, 671])
        # The step from 12735 to 12736 carries into the next ten thousand.
        self.assertEqual(b // 10_000, a // 10_000 + 1)
        self.assertEqual(verdict, "even sum, middle does not fit")

    def test_the_wrong_entry_at_52943_fires_twice(self):
        changed = series.with_entry(VALUES, 52943, 8086)
        self.assertEqual(VALUES[52943 - series.FIRST] % 10_000, 8085)
        self.assertEqual(series.hits(changed), [12736, 52943, 52944])
        self.assertEqual(
            [row[4] for row in series.triples(changed, 52943)],
            ["odd sum, rule silent", "even sum, middle does not fit", "even sum, middle does not fit"],
        )

    def test_the_wrong_entry_at_24626_fires_only_beside_it(self):
        changed = series.with_entry(VALUES, 24626, 3940)
        self.assertEqual(VALUES[24626 - series.FIRST] % 10_000, 3939)
        self.assertEqual(series.hits(changed), [12736, 24625])
        self.assertEqual(series.triples(changed, 24626)[1][4], "odd sum, rule silent")

    def test_small_cases(self):
        self.assertEqual(series.hits([10, 20, 30], first=1), [])
        self.assertEqual(series.hits([10, 21, 30], first=1), [2])
        self.assertEqual(series.hits([10, 21, 31], first=1), [])
        self.assertEqual(series.with_entry([47238085], 5, 8086, first=5), [47238086])


if __name__ == "__main__":
    unittest.main()
