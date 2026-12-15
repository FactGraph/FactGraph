import unittest
from collections import Counter
from itertools import product

from cuts import binary, direction, evaluate, exact, terms
from pairing import AGES, counts

# Row = under-five bracket. Column = bracket at the other age.
# This fictional table is a tie on direction and on exact prediction vs the mode.
BASE = (
    (14, 8, 0, 0, 0, 0),
    (3, 13, 18, 0, 0, 0),
    (3, 1, 0, 1, 0, 12),
    (0, 1, 1, 0, 1, 9),
    (0, 0, 1, 1, 0, 6),
    (26, 11, 0, 0, 7, 43),
)
CENTRE = [
    (i, j)
    for i, row in enumerate(BASE, 1)
    for j, n in enumerate(row, 1)
    for _ in range(n)
]
CUTS = set(product(range(1, 6), repeat=2))
NEIGHBOURS = {(i, j) for i, j in CUTS if abs(i - j) == 1}
BAND = NEIGHBOURS | {(i, i) for i in range(1, 6)}


def above(rows, i, j):
    return sum(x > i and y > j for x, y in rows)


def changed(rows):
    return {(i, j) for i, j in CUTS if above(rows, i, j) != above(CENTRE, i, j)}


def total(rows, f):
    return sum(f(x, y) for x, y in rows)


class Thresholds(unittest.TestCase):
    def check_table(self, rows):
        # Any column can be split over the three ages in the reported amounts.
        table = counts()
        x = table["under_5"]
        y = tuple(map(sum, zip(*(table[age] for age in AGES))))
        self.assertEqual(Counter(a for a, _ in rows), dict(enumerate(x, 1)))
        self.assertEqual(Counter(b for _, b in rows), dict(enumerate(y, 1)))
        for f, expected in [(binary, {(5, 5)}), (direction, NEIGHBOURS), (exact, BAND)]:
            asked = []

            def query(i, j):
                asked.append((i, j))
                return above(rows, i, j)

            self.assertEqual(evaluate(f, x, y, query), total(rows, f))
            self.assertCountEqual(asked, expected)

    def test_centre(self):
        self.check_table(CENTRE)
        self.assertEqual(
            [total(CENTRE, f) for f in (direction, exact, binary)], [0, 70, 109]
        )

    def test_change_just_one_answer(self):
        for i, j in BAND:
            rows = CENTRE.copy()
            diag = [(i, j), (i + 1, j + 1)]
            other = [(i + 1, j), (i, j + 1)]
            take, give = (other, diag) if i == j else (diag, other)
            for pair in take:
                rows.remove(pair)
            rows.extend(give)
            self.check_table(rows)
            self.assertEqual(changed(rows), {(i, j)})
            self.assertNotEqual(total(rows, exact), 70)
            self.assertEqual(total(rows, direction) != 0, i != j)
            self.assertEqual(total(rows, binary) > 110, (i, j) == (5, 5))

    def test_keep_unordered_pairs(self):
        for i in range(1, 5):
            rows = CENTRE.copy()
            triangle = [(i, i + 1), (i + 1, i + 2), (i + 2, i)]
            if i == 4:
                triangle = [(y, x) for x, y in triangle]
            for pair in triangle:
                rows.remove(pair)
                rows.append(pair[::-1])
            self.check_table(rows)
            self.assertEqual(
                Counter(map(sorted_pair, rows)), Counter(map(sorted_pair, CENTRE))
            )
            self.assertEqual(changed(rows), {(i, i + 1), (i + 1, i)})
            self.assertEqual(abs(total(rows, direction)), 2)

    def test_rectangles_and_singletons(self):
        for m, n in ((1, 1), (2, 1), (1, 7), (3, 2), (6, 6)):
            for a, b in product(range(1, m + 1), range(1, n + 1)):
                # All elementary scores and all possible one-record inputs.
                def score(x, y):
                    return int((a, b) == (x, y))

                for i, j in product(range(1, m + 1), range(1, n + 1)):
                    xs = [int(x == i) for x in range(1, m + 1)]
                    ys = [int(y == j) for y in range(1, n + 1)]
                    self.assertEqual(
                        evaluate(score, xs, ys, lambda u, v: int(i > u and j > v)),
                        score(i, j),
                    )

    def test_other_margins(self):
        with self.assertRaises(ValueError):
            evaluate(direction, (4, 1), (3, 3), lambda _i, _j: 0)
        self.assertEqual(terms(lambda i, j: i - j, (6, 6)), {})


def sorted_pair(pair):
    return tuple(sorted(pair))
