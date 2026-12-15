"""Check the two summaries and each counterexample in short.md."""

import unittest
from fractions import Fraction
from itertools import product

from replay import aggregate

OBSERVED = aggregate(None)
OTHER = [
    [0, 478, 0, 0],
    [248, 2247, 2831, 0],
    [0, 432, 2589, 2294],
    [0, 0, 295, 1462],
]


def margins(t):
    return list(map(sum, t)), list(map(sum, zip(*t)))


def answers(t):
    return {
        (i, j): sum(sum(row[j:]) for row in t[i:])
        for i, j in product(range(1, 4), repeat=2)
    }


def hits(t):
    return sum(row[k] for k, row in enumerate(t))


def exchange(i, j, n):
    """Trade country ratings for n people on each side of cutoffs i, j."""
    out = [row.copy() for row in OBSERVED]
    out[i - 1][j - 1] -= n
    out[i][j] -= n
    out[i - 1][j] += n
    out[i][j - 1] += n
    return out


class Winner(unittest.TestCase):
    def check_table(self, t):
        self.assertEqual(margins(t), margins(OBSERVED))
        self.assertGreaterEqual(min(map(min, t)), 0)

    def test_whole_percent(self):
        x, y = margins(OBSERVED)
        h = answers(OBSERVED)

        def percent(n):
            return round(Fraction(100 * n, sum(x)))

        local, country = ([percent(n) for n in side] for side in (x, y))
        lower, poor = percent(h[2, 2]), percent(h[3, 3])
        self.assertEqual(local, [4, 41, 41, 14])
        self.assertEqual(country, [2, 25, 44, 29])
        self.assertEqual((lower, poor), (52, 11))

        good_twice = (local[1] - 0.5) + (country[1] - 0.5) - (100 - (lower - 0.5))
        poor_once = (local[3] + 0.5) + (country[3] + 0.5) - 2 * (poor - 0.5)
        guaranteed = good_twice + (lower - 0.5) - poor_once
        self.assertEqual((good_twice, poor_once, guaranteed), (16.5, 23, 45))
        self.assertGreater(guaranteed, max(country) + 0.5)
        self.assertLess(country[3] + 0.5, 50)
        self.assertEqual(2 * (poor - 0.5) - (local[3] + 0.5), 6.5)

    def test_one_cutoff_cannot_settle_both_wins(self):
        full = answers(OBSERVED)
        for i in range(1, 4):
            boundary = 3 if i == 2 else 2
            alt = exchange(boundary, boundary, 774)
            self.check_table(alt)
            for j in range(1, 4):
                self.assertEqual(answers(alt)[i, j], full[i, j])
            mode = max(margins(alt)[1])
            self.assertEqual(hits(alt), mode - 1)
            self.assertGreater(hits(OBSERVED), mode)

    def test_sharp_floor_with_two_exact_answers(self):
        self.check_table(OTHER)
        for t in [OBSERVED, OTHER]:
            x, y = margins(t)
            a, b = answers(t)[2, 2], answers(t)[3, 3]
            self.assertEqual((a, b), (6640, 1462))
            good = x[1] + y[1] - (sum(x) - a)
            low = a - x[3] - y[3] + 2 * b
            self.assertEqual((good, low), (2247, 4051))
            self.assertGreaterEqual(t[1][1], good)
            self.assertGreaterEqual(t[2][2] + t[3][3], low)
        self.assertEqual(hits(OTHER), 6298)

    def test_every_term_needed_for_exact_score_on_actual_counts(self):
        before = answers(OBSERVED)
        needed = set()
        for i, j in before:
            alt = exchange(i, j, 1)
            self.check_table(alt)
            after = answers(alt)
            self.assertEqual({k for k in before if before[k] != after[k]}, {(i, j)})
            if hits(OBSERVED) != hits(alt):
                needed.add((i, j))
        self.assertEqual(
            needed, {(1, 1), (1, 2), (2, 1), (2, 2), (2, 3), (3, 2), (3, 3)}
        )
