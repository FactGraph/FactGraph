"""Checks on the finite reconstruction, independent of the public downloads."""

import json
from math import exp, log, sqrt
from pathlib import Path
import unittest

import reconstruct as r


class Reconstruction(unittest.TestCase):
    def test_link_to_recount(self):
        path = Path(__file__).resolve().parents[3] / "experiments/029-retractions/checks.json"
        self.assertEqual(json.loads(path.read_text())["joint_deciders"], [["43_5", 5]])

    def test_remaining_study(self):
        # Ordinary one-study risk ratio and variance, without MH pooling.
        ratio = (3 / 24) / (2 / 20)
        error = sqrt(1 / 3 + 1 / 2 - 1 / 24 - 1 / 20)
        fit = r.summary(r.OTHER)
        self.assertAlmostEqual(fit[0], ratio)
        self.assertAlmostEqual(fit[2], ratio * exp(1.95996398454 * error))
        self.assertTrue(r.matches(fit, r.AFTER))

    def test_separate_inversions(self):
        self.assertEqual(r.recover(r.BIRTHS, r.SINGLE), [(11, 23)])
        self.assertEqual(r.recover(r.ENROLLED, r.SINGLE), [])
        self.assertEqual(r.recover(r.BIRTHS, r.BEFORE, r.OTHER), [])
        self.assertEqual(r.recover(r.ENROLLED, r.BEFORE, r.OTHER), [(11, 23)])

    def test_both_sides(self):
        fits = dict(r.compatible_totals(11, 23))
        self.assertEqual(set(fits), {(n, n + 1) for n in range(74, 87)}
                         | {(n, n) for n in range(87, 91)})
        self.assertAlmostEqual(fits[90, 90][3], 0.04884197377)
        self.assertAlmostEqual(fits[78, 79][3], 0.05016294869)
        self.assertEqual(sum(p < .05 for _, _, _, p in fits.values()), 8)
        for fit in fits.values():
            self.assertEqual(tuple(round(x, 2) for x in fit), r.BEFORE)
            self.assertEqual(fit[3] < .05, fit[2] < 1)
            self.assertAlmostEqual(2 * log(fit[0]), log(fit[1]) + log(fit[2]))

    def test_refuse_unmodelled_cells_and_ties(self):
        with self.assertRaises(ValueError):
            r.summary((0, 90, 23, 90))
        with self.assertRaises(ArithmeticError):
            r.matches((0.545,), (0.55,))


if __name__ == "__main__":
    unittest.main()
