"""Cross-check every marginal table of several small sizes by enumeration."""

import itertools
import random
import unittest
from collections import defaultdict

from gaps import gap, possible
from overlap import Table


def person(bits, r, c):
    rows = [bits[i:i + c] for i in range(0, r * c, c)]
    same = any(all(row) for row in rows)
    varying = all(any(column) for column in zip(*rows))
    return same, varying, varying and not same


def enumerate_tables(n, r, c):
    # People can be permuted without changing a single count. Enumerate
    # multisets of individual binary matrices, retaining all possible answers.
    patterns = {b: person(b, r, c) for b in itertools.product((0, 1), repeat=r * c)}
    answers = defaultdict(lambda: (set(), set(), set()))
    for sample in itertools.combinations_with_replacement(patterns, n):
        counts = tuple(map(sum, zip(*sample)))
        totals = map(sum, zip(*(patterns[b] for b in sample)))
        for group, total in zip(answers[counts], totals):
            group.add(total)
    return answers


def attained(t, cells):
    # Recompute from each artificial person's binary matrix.
    r, c = len(t.rows), len(t.rows[0])
    counts = [[len(cell) for cell in row] for row in cells]
    if counts != list(map(list, t.rows)):
        raise AssertionError("wrong marginals")
    values = []
    for p in range(t.n):
        flags = [p in cell for row in cells for cell in row]
        values.append(person(flags, r, c))
    return tuple(map(sum, zip(*values)))


class Menus(unittest.TestCase):
    def test_missing_diagonal(self):
        # Each of two people marks one end per edge. The other person
        # must mark the other end, since each count is one.
        edges = [(row, col) for row in range(3) for col in range(3, 6) if col != row + 3]
        answers = set()
        for bits in itertools.product((0, 1), repeat=len(edges)):
            marks = [{edge[bit ^ p] for edge, bit in zip(edges, bits)} for p in (0, 1)]
            answers.add(sum(len(group) == 6 for group in marks))
        self.assertEqual(answers, {0, 2})

    def test_two_repeated_options(self):
        north = list(map(set, itertools.combinations(range(4), 2)))
        switches = {len(first ^ second) for first in north for second in north}
        self.assertEqual(switches, {0, 2, 4})


class Endpoints(unittest.TestCase):
    def check_witnesses(self, t):
        for index, key in enumerate(("same", "varying", "extra")):
            for high in (False, True):
                cells = t.witness(key, high)
                self.assertEqual(attained(t, cells)[index], t.bounds()[key][high])

    def test_all_tables(self):
        for n, r, c in [(6, 2, 2), (3, 2, 3), (3, 3, 2), (2, 3, 3)]:
            results = enumerate_tables(n, r, c)
            self.assertEqual(len(results), (n + 1) ** (r * c))
            for counts, outcomes in results.items():
                t = Table(n, [counts[i:i + c] for i in range(0, r * c, c)])
                expected = {k: (min(vals), max(vals)) for k, vals in
                            zip(("same", "varying", "extra"), outcomes)}
                self.assertEqual(t.bounds(), expected, t)
                for key, actual in zip(("same", "varying", "extra"), outcomes):
                    lo, hi = expected[key]
                    predicted = set(range(lo, hi + 1))
                    if key == "extra":
                        predicted.discard(gap(t))
                    self.assertEqual(predicted, actual, (t, key))
                # Exercise the joint construction on every table.
                for high in (False, True):
                    cells = t.witness("extra", high)
                    self.assertEqual(attained(t, cells)[2], expected["extra"][high])

    def test_not_every_count_between_endpoints_is_possible(self):
        outcomes = enumerate_tables(2, 2, 2)[1, 1, 1, 1]
        self.assertEqual(outcomes[2], {0, 2})

    def test_square_and_its_border(self):
        # The last column is protected in both examples, but the 2 in
        # the second row lets a person miss there. Deleting it loses that.
        for rows, expected in [
                ([[1, 2, 3], [2, 1, 3]], {0, 1, 3}),
                ([[1, 2, 3], [2, 1, 2]], {0, 1, 2, 3})]:
            t = Table(3, rows)
            self.assertEqual({k for k in range(-1, 5) if possible(t, "extra", k)}, expected)
        t = Table(0, [[0]])
        self.assertIsNone(gap(t))
        self.assertTrue(possible(t, "extra", 0))
        with self.assertRaises(ValueError):
            possible(t, "extra", True)
        with self.assertRaises(ValueError):
            possible(t, "missing", 0)

    def test_dependence_tightens_the_separate_bounds(self):
        t = Table(6, [(1, 1), (3, 3)])
        self.assertEqual(t.bounds(), {"same": (0, 4), "varying": (0, 4), "extra": (0, 2)})
        self.check_witnesses(t)

    def test_witnesses_and_duality(self):
        rng = random.Random(508)
        for i in range(120):
            n, r, c = rng.randint(1, 25), rng.randint(1, 8), rng.randint(1, 8)
            t = Table(n, [[rng.randint(0, n) for _ in range(c)] for _ in range(r)])
            self.check_witnesses(t)
            dual = Table(n, [[n - x for x in col] for col in zip(*t.rows)])
            self.assertEqual(dual.bounds()["extra"], t.bounds()["extra"])
            self.assertEqual(dual.bounds()["same"],
                             tuple(n - x for x in reversed(t.bounds()["varying"])))

    def test_empty_population_and_single_dimension(self):
        empty = Table(0, [[0, 0]])
        for rule, limits in empty.bounds().items():
            self.assertEqual(limits, (0, 0))
            for high in (False, True):
                self.assertEqual(empty.witness(rule, high), [[set(), set()]])
        for t in (Table(3, [[1, 3, 2]]), Table(4, [[2], [3]])):
            self.assertEqual(t.bounds()["extra"], (0, 0))
            self.check_witnesses(t)

    def test_invalid_input(self):
        for bad in [[], [[]], [[0], [0, 1]], [[False]], [[3.0]], [[-1]], [[4]]]:
            with self.assertRaises(ValueError):
                Table(3, bad)
        for n in (-1, False, 1.5):
            with self.assertRaises(ValueError):
                Table(n, [[0]])
        t = Table(2, [[1]])
        for bad in ([[{2}]], [[{}]], [[{0, 1}]], []):
            with self.assertRaises(ValueError):
                t.evaluate(bad)
        with self.assertRaises(ValueError):
            t.witness("combined", True)
        with self.assertRaises(ValueError):
            t.witness("extra", 1)


if __name__ == "__main__":
    unittest.main()
