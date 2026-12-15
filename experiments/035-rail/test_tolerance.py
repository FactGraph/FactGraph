"""Synthetic questions. No rail files, solver or external packages required."""

from itertools import combinations
from random import Random
import os
import unittest

import orders
from design import collapse, possible
from tolerance import Result, compare, nine, within_one


def bits(sheets):
    return sum(1 << p for p in sheets)


class Tolerance(unittest.TestCase):
    def test_one_flip_is_not_transitive(self):
        self.assertEqual(within_one(3, bits([0])), bits([0, 1, 2, 4]))
        self.assertEqual(within_one(3, bits([0, 7])), bits(range(8)))
        self.assertEqual(within_one(3, bits([7])), bits([3, 5, 6, 7]))

    def test_maximum_distance_and_disjoint_arguments(self):
        self.assertEqual(compare(1, 1, 3), {1: Result(1, None, False)})
        self.assertEqual(compare(3, 1, 129), {7: Result(3, 2, True)})
        self.assertEqual(compare(3, 129, 129), {})
        for n, old, new in [(0, 1, 1), (10, 1, 1), (3, 0, 1), (3, 2, 5), (3, 1, 257)]:
            with self.assertRaises(ValueError):
                compare(n, old, new)

    def test_all_nine_needed(self):
        menu = tuple(nine())
        old, new = possible(collapse(menu)), possible(menu)
        data = compare(9, old, new)
        all_left = 511
        self.assertEqual(data[all_left], Result(2, 9, False))
        self.assertEqual([w for w in data if data[w].distance > 1], [all_left])
        # One price vector accounts for all nine replies under the split.
        self.assertTrue(all(sum(a*b for a, b in zip(row, (4, 4, 4, 10, 1))) > 0
                            for row in menu))
        # Each omitted core reply can pair with either private reply in its block.
        for i in range(3):
            for j in (3+2*i, 4+2*i):
                pair = (1 << i) | (1 << j)
                self.assertTrue(old >> (all_left ^ pair) & 1)
        # Any subset lacking two core items has a simple fit even on all six others.
        for i, j in combinations(range(3), 2):
            self.assertTrue(old >> (all_left ^ (1 << i) ^ (1 << j)) & 1)

    @unittest.skipUnless(os.getenv("FACTGRAPH_REHEARSAL_GRAPH"), "Run make research for the Rust check")
    def test_reader_reconstructs_every_repair(self):
        reader = os.environ["FACTGRAPH_REHEARSAL_GRAPH"]
        old = possible(collapse(tuple(nine())))
        conflicts = orders.conflicts(9, old, 511)
        self.assertEqual(len(conflicts), 6)
        self.assertTrue(all(a & b for a, b in combinations(conflicts, 2)))
        repairs = orders.verify(9, old, 511, reader)
        self.assertEqual(sorted(x.bit_count() for x in repairs), [2]*9 + [3])
        self.assertEqual(orders.repairs(9, conflicts[::-1], reader), repairs)
        # Omitting Q1,Q2,Q3,Q5 admits a false three-reply repair. The minimum stays two.
        altered = orders.repairs(9, [g for g in conflicts if g != 0b10111], reader)
        self.assertEqual(altered, repairs | {0b101001000})
        # Omitting Q2,Q3,Q4,Q5 makes the false repair Q1 alone look sufficient.
        altered = orders.repairs(9, [g for g in conflicts if g != 0b11110], reader)
        self.assertIn(1, altered)

    def test_direct_masks_and_relabelling(self):
        rng = Random(20261215)
        for n in range(1, 6):
            columns = range(1 << n)
            for _ in range(15):
                fits = {rng.choice(columns)}
                fits.update(p for p in columns if rng.randrange(7) == 0)
                full = bits(columns)
                result = compare(n, bits(fits), full)
                # Relabelling left and right on any questions must preserve every cost.
                flips = rng.choice(columns)
                swapped = compare(n, bits(w ^ flips for w in fits), full)
                self.assertEqual(swapped, {w ^ flips: r for w, r in result.items()})
                self.assertEqual(set(result), set(columns)-fits)
                for w, r in result.items():
                    def distance(mask):
                        return min(((w ^ p) & mask).bit_count() for p in fits)
                    needed = min((m.bit_count() for m in columns if distance(m) >= 2),
                                 default=None)
                    two = any(distance(m) and distance(~m) for m in columns)
                    self.assertEqual(r, Result(distance(-1), needed, two))
