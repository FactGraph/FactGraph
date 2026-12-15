import unittest
from collections import Counter
from fractions import Fraction
from itertools import product

from pairing import (
    AGES,
    BRACKETS,
    Scores,
    check,
    counts,
    examples,
    histogram,
    popular,
    positive,
    score,
    shuffled,
)


def labels(i):
    return int(i == 6), (i if i in (1, 6) else 2), i


def anonymous(rows):
    return Counter((a, min(i, j), max(i, j)) for a, i, j in rows)


class Pairing(unittest.TestCase):
    def setUp(self):
        self.source = counts()
        self.tables = examples()
        self.x = self.source["under_5"]
        self.y = tuple(map(sum, zip(*(self.source[a] for a in AGES))))

    def test_four_charts(self):
        # Independent transcription from the report, with an implicit zero at 16.
        self.assertEqual(
            self.source,
            {
                "under_5": (22, 34, 17, 12, 8, 87),
                "16": (9, 12, 7, 0, 3, 24),
                "30": (14, 11, 5, 1, 3, 17),
                "60": (23, 11, 8, 1, 2, 29),
            },
        )
        self.assertEqual(self.y, (46, 34, 20, 2, 8, 70))
        for a, n, p in zip(self.source, (180, 55, 51, 74), (48, 44, 33, 39)):
            self.assertEqual(sum(self.source[a]), n)
            self.assertEqual(round(Fraction(100 * self.source[a][-1], n)), p)

    def test_fictional_age_groups(self):
        for name, rows in self.tables.items():
            check(rows, self.source)
            for age in AGES:
                group = [i for a, i, _ in rows if a == age]
                for n, m in zip(histogram(group), self.x):
                    self.assertLess(abs(n * 180 - m * len(group)), 180)
            self.assertEqual(positive(rows), name != "majority")

    def test_detect_changed_labels(self):
        damaged = self.tables["exact"].copy()
        with self.assertRaises(ValueError):
            check(damaged[:-1], self.source)
        a, i, _ = damaged[0]
        damaged[0] = a, i, 6
        with self.assertRaises(ValueError):
            check(damaged, self.source)

    def test_scores(self):
        self.assertEqual(
            [popular(self.source, lambda i: labels(i)[k]) for k in range(3)],
            [110, 73, 70],
        )
        self.assertEqual(
            {k: score(v) for k, v in self.tables.items()},
            {
                "exact": Scores(103, 80, 64, 36, 40),
                "cycle": Scores(123, 59, 60, 61, 50),
                "reversed": Scores(123, 59, 61, 60, 50),
                "majority": Scores(81, 29, 58, 93, 29),
            },
        )
        for name, three in (("exact", 87), ("cycle", 88)):
            rows = self.tables[name]
            self.assertEqual(
                sum(labels(i)[1] == labels(j)[1] for _, i, j in rows), three
            )

    def test_shuffle_control(self):
        for k, mean, upper in [
            (0, Fraction(553496, 6105), 100),
            (2, Fraction(10001863, 207570), 56),
        ]:

            def label(i):
                return labels(i)[k]

            for rows in self.tables.values():
                self.assertEqual(shuffled(rows, label), mean)
            # Give each guess its best age group even if the totals don't fit.
            bound = sum(
                n
                * max(
                    Fraction(
                        sum(
                            m
                            for j, m in enumerate(self.source[a], 1)
                            if label(i) == label(j)
                        ),
                        sum(self.source[a]),
                    )
                    for a in AGES
                )
                for i, n in enumerate(self.x, 1)
            )
            self.assertTrue(mean < bound < upper)

    def test_same_binary_score_opposite_exact_verdict(self):
        rows = self.tables["cycle"].copy()
        for age, number in zip(AGES, (1, 2, 3)):
            for _ in range(number):
                rows.remove((age, 1, 2))
                rows.remove((age, 2, 1))
                rows.extend([(age, 1, 1), (age, 2, 2)])
        check(rows, self.source)
        self.assertTrue(positive(rows))
        self.assertEqual(score(rows), Scores(123, 71, 54, 55, 50))

    def test_cycle(self):
        before, after = self.tables["cycle"], self.tables["reversed"]
        self.assertEqual(anonymous(before), anonymous(after))
        self.assertEqual(sum((Counter(before) - Counter(after)).values()), 3)
        for a in AGES:
            self.assertEqual(
                Counter(i for age, i, _ in before if age == a),
                Counter(i for age, i, _ in after if age == a),
            )
        for cuts in product((0, 1), repeat=5):

            def matches(rows):
                return sum(
                    not any(cuts[min(i, j) - 1 : max(i, j) - 1]) for _, i, j in rows
                )

            self.assertEqual(matches(before), matches(after))

    def test_direction(self):
        self.assertEqual(
            [sum(self.x[k:]) - sum(self.y[k:]) for k in range(1, 6)],
            [24, 24, 27, 17, 17],
        )
        # Each individual lies between two sums of row and column prices.
        for i, j in product(BRACKETS, repeat=2):
            gap = int(i > j) - int(i < j)
            self.assertLessEqual(int(j <= 2) - (i < 6) - (i == 1), gap)
            self.assertLessEqual(gap, 1 - (i == 1) - (j == 6))
        self.assertEqual(sum(self.y[:2]) - sum(self.x[:-1]) - self.x[0], -35)
        self.assertEqual(sum(self.x) - self.x[0] - self.y[-1], 88)
        for a in AGES:
            rows = [(age, i, j) for age, i, j in self.tables["majority"] if age == a]
            self.assertGreater(2 * score(rows).other_higher, len(rows))

    def test_endpoints(self):
        # Split the aggregate tables over the three ages in column order.
        for target, matrix in [
            (
                Scores(143, 72, 98, 10, 60),
                [
                    [12, 0, 0, 0, 0, 10],
                    [34, 0, 0, 0, 0, 0],
                    [0, 17, 0, 0, 0, 0],
                    [0, 7, 5, 0, 0, 0],
                    [0, 0, 8, 0, 0, 0],
                    [0, 10, 7, 2, 8, 60],
                ],
            ),
            (
                Scores(163, 153, 27, 0, 70),
                [
                    [22, 0, 0, 0, 0, 0],
                    [0, 34, 0, 0, 0, 0],
                    [0, 0, 17, 0, 0, 0],
                    [10, 0, 0, 2, 0, 0],
                    [0, 0, 0, 0, 8, 0],
                    [14, 0, 3, 0, 0, 70],
                ],
            ),
            (
                Scores(23, 0, 110, 70, 0),
                [
                    [0, 0, 0, 0, 0, 22],
                    [0, 0, 0, 0, 0, 34],
                    [0, 3, 0, 0, 0, 14],
                    [0, 7, 5, 0, 0, 0],
                    [0, 0, 8, 0, 0, 0],
                    [46, 24, 7, 2, 8, 0],
                ],
            ),
        ]:
            rows = []
            for j, column in enumerate(zip(*matrix), 1):
                xs = [i for i, n in enumerate(column, 1) for _ in range(n)]
                ages = [a for a in AGES for _ in range(self.source[a][j - 1])]
                rows.extend((a, i, j) for a, i in zip(ages, xs, strict=True))
            check(rows, self.source)
            self.assertEqual(score(rows), target)
