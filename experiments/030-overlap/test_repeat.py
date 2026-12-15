"""Check the construction against actual subsets. No external solver required."""

import csv
from itertools import combinations, combinations_with_replacement, product
from pathlib import Path
import unittest

from repeat import AtLeast, Count, intervals, question, synthetic, witness
from study import COLUMNS, N, read_counts


def possible_sets(n, node):
    """Enumerate sets of people directly without using any interval formulas."""
    if isinstance(node, Count):
        return {frozenset(group) for k in range(node.low, node.high + 1)
                for group in combinations(range(n), k)}
    children = [possible_sets(n, sub) for sub in node.children]
    return {frozenset(i for i in range(n) if sum(i in s for s in choice) >= node.k)
            for choice in product(*children)}


def evaluate(n, node, assigned):
    if isinstance(node, Count):
        people = assigned.pop(node.name)
        if not people <= set(range(n)) or not node.low <= len(people) <= node.high:
            raise AssertionError(f"Wrong set for {node}")
        return people
    sets = [evaluate(n, sub, assigned) for sub in node.children]
    return {p for p in range(n) if sum(p in s for s in sets) >= node.k}


class Repeated(unittest.TestCase):
    def direct(self, n, node):
        lo, hi = intervals(n, node)[node]
        self.assertEqual(possible_sets(n, node), {
            frozenset(s) for k in range(lo, hi + 1) for s in combinations(range(n), k)
        }, node)
        for target in range(lo, hi + 1):
            out = witness(n, node, target)
            self.assertEqual(evaluate(n, node, out), set(range(target)))
            self.assertEqual(out, {})

    def test_small_intervals(self):
        for n in range(4):
            ranges = list(combinations_with_replacement(range(n + 1), 2))
            for d in range(1, 4):
                for sizes in product(ranges, repeat=d):
                    children = tuple(Count(str(i), a, b) for i, (a, b) in enumerate(sizes))
                    for k in range(1, d + 1):
                        self.direct(n, AtLeast(k, children))

    def test_nested(self):
        for values in product(range(4), repeat=4):
            a, b, c, d = [Count(str(i), v, v) for i, v in enumerate(values)]
            for left, right, outer in product((1, 2), repeat=3):
                first = AtLeast(left, (a, b))
                self.direct(3, AtLeast(outer, (first, AtLeast(right, (c, d)))))
                self.direct(3, AtLeast(outer, (AtLeast(right, (first, c)), d)))

    def test_shared_set_cannot_be_treated_as_two_distinct_sets(self):
        a, b, c, other = [Count(i, 1, 1) for i in "abcd"]

        def formula(x):
            return AtLeast(1, (AtLeast(2, (a, b)), AtLeast(2, (x, c))))

        self.assertEqual(intervals(2, formula(other))[formula(other)], (0, 2))
        with self.assertRaisesRegex(ValueError, "distinct"):
            intervals(2, formula(a))
        # With A shared, (A and B) or (A and C) is always a subset of A.
        choices = [{0}, {1}]
        self.assertEqual({len((x & y) | (x & z)) for x, y, z in product(choices, repeat=3)},
                         {0, 1})

    def test_bad_inputs(self):
        a = Count("a", 0, 2)
        for node in (AtLeast(0, (a,)), AtLeast(2, (a,)), AtLeast(1, ()),
                     Count("a", 0, 4), Count("a", -1, 2), Count("a", 2, 1)):
            with self.assertRaises(ValueError):
                intervals(3, node)
        for target in (-1, 3, 1.2):
            with self.assertRaises(ValueError):
                witness(3, a, target)

    def test_lean_inputs(self):
        here = Path(__file__).resolve().parent
        with (here / "counts.csv").open(encoding="utf-8") as f:
            header, *rows = csv.reader(f)
        self.assertEqual(header[3:], list(COLUMNS))
        pole, = [r[3:7] for r in rows if r[1] == "Pole_occipital"]
        front, = [r[7:] for r in rows if r[1] == "G_front_sup"]
        pairs = ", ".join(f"![{a}, {b}]" for a, b in zip(pole, front, strict=True))
        proof = (here.parents[1] / "proof" / "Headcounts.lean").read_text(encoding="utf-8")
        start = proof.index("def counts ")
        end = proof.index("def lo ", start)
        self.assertEqual(proof[start:end], (
            f"def counts : Fin 4 → Fin 2 → ℕ := ![{pairs}]\n"
            f"def paired (i : Fin 4) : Finset (Fin {N}) → Prop :=\n"
            "  gate 2 (fun j : Fin 2 => fun t => #t = counts i j)\n\n"
        ))
        self.assertIn("def lower : Fin 4 → ℕ := ![26, 6, 0, 0]\n", proof)
        self.assertIn("def upper : Fin 4 → ℕ := ![73, 53, 35, 23]\n", proof)

    def test_every_headcount_in_the_study(self):
        data = read_counts()
        for k, pair in enumerate([(26, 73), (6, 53), (0, 35), (0, 23)], 1):
            rule = question(data, k)
            self.assertEqual(intervals(N, rule)[rule], pair)
            for m in range(pair[0], pair[1] + 1):
                example = synthetic(data, k, m)
                self.assertTrue(example["synthetic"])
                self.assertEqual(example["columns"], COLUMNS)
                regions = example["regions"]
                self.assertEqual(regions.keys(), data.keys())
                for name, (_, _, values) in data.items():
                    self.assertEqual(tuple(bits.count("1") for bits in regions[name]), values)
                    for bits in regions[name]:
                        if len(bits) != 73 or not set(bits) <= {"0", "1"}:
                            self.fail("Invalid assignment")
                pole = regions["Pole_occipital"][:4]
                front = regions["G_front_sup"][4:]
                repeats = [sum(a[i] == b[i] == "1" for a, b in zip(pole, front))
                           for i in range(73)]
                self.assertEqual([i for i, hits in enumerate(repeats) if hits >= k],
                                 list(range(m)))
            for m in (pair[0] - 1, pair[1] + 1):
                with self.assertRaises(ValueError):
                    synthetic(data, k, m)


if __name__ == "__main__":
    unittest.main()
