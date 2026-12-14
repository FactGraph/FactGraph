"""Run with: python3 -m unittest test_check.py"""

from fractions import Fraction
import json
import math
import unittest

import check


class Bounds(unittest.TestCase):
    def test_atanh_bounds_bracket_a_known_value(self):
        low, high = check.atanh_bounds(Fraction(1, 3))
        self.assertLess(low, high)
        self.assertLessEqual(float(low), math.atanh(1 / 3) + 1e-15)
        self.assertGreaterEqual(float(high), math.atanh(1 / 3) - 1e-15)
        self.assertLess(high - low, Fraction(1, 10**30))

    def test_few_terms_still_give_true_bounds(self):
        wide = check.atanh_bounds(Fraction(1, 3), terms=2)
        tight = check.atanh_bounds(Fraction(1, 3), terms=40)
        self.assertLessEqual(wide[0], tight[0])
        self.assertGreaterEqual(wide[1], tight[1])

    def test_arguments_outside_the_series_are_refused(self):
        for y in (Fraction(0), Fraction(1), Fraction(-1, 2), Fraction(3, 2)):
            with self.assertRaises(ValueError):
                check.atanh_bounds(y)
        for n in (10**4, 10**5, 9999):
            with self.assertRaises(ValueError):
                check.log10_bounds(n)

    def test_exact_powers_of_two_times_ten_thousand(self):
        # 20000 = 10^4 * 2 takes the path with no remainder series.
        low, high = check.log10_bounds(20000)
        self.assertLessEqual(float(low), math.log10(20000) + 1e-15)
        self.assertGreaterEqual(float(high), math.log10(20000) - 1e-15)
        self.assertEqual(check.text(check.certified(20000)[0]), "4.3010299957")

    def test_certified_values_agree_with_two_other_methods(self):
        for n in (10007, 31416, 57626, 57627, 57628, 57629, 57630, 99991):
            exact, width = check.certified(n)
            self.assertLess(width, 1e-30)
            self.assertEqual(exact, check.secondary(n))
            self.assertEqual(exact, round(math.log10(n) * check.UNIT))


class Decimals(unittest.TestCase):
    def test_the_cross_check_leaves_the_decimal_context_alone(self):
        import decimal

        before = decimal.getcontext().copy()
        decimal.getcontext().prec = 7
        try:
            self.assertEqual(check.text(check.secondary(57628)), "4.7606335475")
            self.assertEqual(decimal.getcontext().prec, 7)
        finally:
            decimal.setcontext(before)


class Reading(unittest.TestCase):
    def test_units_needs_ten_decimals(self):
        self.assertEqual(check.units("4.7606260113"), 47606260113)
        self.assertEqual(check.text(47606260113), "4.7606260113")
        with self.assertRaises(ValueError):
            check.units("4.76062601")

    def test_the_printed_differences_are_right_and_two_logarithms_are_not(self):
        rows = check.check()["rows"]
        self.assertEqual([r["raw_difference_to_next"] for r in rows],
                         [75364, 75762, 74561, 75760, None])
        self.assertEqual([r["printed_difference_to_next"] for r in rows],
                         [75364, 75362, 75361, 75360, None])
        self.assertEqual([r["printed_minus_certified"] for r in rows], [0, 0, 400, -400, 0])
        # The rebuild used no logarithm and lands on the certified values.
        for r in rows:
            self.assertEqual(r["rebuilt_from_differences"], r["certified_log10"])
            self.assertEqual(r["certified_log10"], r["decimal_module_log10"])
            self.assertEqual(r["certified_log10"], f"{r['float_log10']:.10f}")

    def test_the_two_errors_are_one_swap_of_two_digits(self):
        rows = {r["number"]: r for r in check.check()["rows"]}
        a, b = rows[57628], rows[57629]
        differing = lambda r: [
            (i, x, y) for i, (x, y) in enumerate(zip(r["printed"], r["certified_log10"])) if x != y
        ]
        # Same position in both rows: index 9 of the text, the eighth
        # decimal. An 8 stands where a 4 belongs and a 4 where an 8 belongs.
        self.assertEqual(differing(a), [(9, "8", "4")])
        self.assertEqual(differing(b), [(9, "4", "8")])

    def test_the_rebuild_closes_on_the_last_printed_row(self):
        self.assertTrue(check.check()["rebuild_ends_on_last_printed_value"])

    def test_results_file_matches_a_fresh_run(self):
        self.assertEqual(check.RESULTS.read_text(), check.encode(check.check()))
        json.loads(check.RESULTS.read_text())


if __name__ == "__main__":
    unittest.main()
