"""Tiny interviews, a broken conflict and all 255 nonempty three-bit models."""

from collections import Counter
from fractions import Fraction
from itertools import combinations
import json
import os
from pathlib import Path
import unittest

from audits import CHECKS, ORDERS, interview, miss, outcome
from choices import sheets
import orders


HERE = Path(__file__).resolve().parent
READER = os.getenv("FACTGRAPH_REHEARSAL_GRAPH")
FARES = tuple((1, -i, 0, 0) for i in range(1, 7))


class Interviews(unittest.TestCase):
    def test_incompatible_answer_cannot_be_heard(self):
        family, _ = sheets(FARES)
        # Decline to pay one, agree to pay two through six.
        seen = []

        def reply(j):
            seen.append(j)
            return j != 0

        self.assertEqual(interview(6, family, reply, "first"), (0, 1))
        self.assertEqual(seen, [0])
        self.assertEqual(orders.endings(6, family, 62), {1, 62})
        self.assertEqual(set(orders.conflicts(6, family, 62)), {3, 5, 9, 17, 33})
        reverse, _ = sheets(FARES[::-1])
        self.assertEqual(interview(6, reverse, lambda j: j != 5, "first"), (63, 1))

    def test_all_endings_are_exactly_minimal_changes(self):
        for family in range(1, 256):
            for actual in range(8):
                diffs = {p ^ actual for p in range(8) if family & (1 << p)}
                want = {d for d in diffs if not any(e != d and e & d == e for e in diffs)}
                self.assertEqual(orders.endings(3, family, actual), want)
                for rule in ORDERS:
                    seen = []

                    def answer(j):
                        seen.append(j)
                        return actual >> j & 1

                    result, asked = interview(3, family, answer, rule)
                    self.assertEqual(asked.bit_count(), len(seen))
                    self.assertEqual((result ^ actual) & asked, 0)
                    self.assertIn(result ^ actual, want)

    @unittest.skipUnless(READER, "Set FACTGRAPH_REHEARSAL_GRAPH for the Rust check")
    def test_reader_finds_both_endings_and_rejects_a_lost_conflict(self):
        family, _ = sheets(FARES)
        self.assertEqual(orders.verify(6, family, 62, READER), {1, 62})
        groups = orders.conflicts(6, family, 62)
        self.assertNotEqual(orders.repairs(6, groups[:-1], READER), {1, 62})
        self.assertEqual(orders.repairs(6, groups[::-1], READER), {1, 62})

    def test_impossible_inputs(self):
        with self.assertRaises(ValueError):
            interview(1, 0, lambda j: False, "first")
        with self.assertRaises(ValueError):
            interview(1, 1, lambda j: False, "fixed")
        with self.assertRaises(ValueError):
            miss(3, 4, "half")

    def test_coin_flips_and_samples_by_direct_enumeration(self):
        for m in range(10):
            choices = {k: list(combinations(range(m), k)) for k in range(m + 1)}
            for h in range(m + 1):
                def avoided(s):
                    return all(i >= h for i in s)

                all_sets = [s for group in choices.values() for s in group]
                fair = Fraction(sum(map(avoided, all_sets)), len(all_sets))
                self.assertEqual(miss(m, h, "independent"), fair)

                def draw(k):
                    return Fraction(sum(map(avoided, choices[k])), len(choices[k]))

                self.assertEqual(miss(m, h, "sheet"), (draw(0) + draw(m)) / 2)
                half = (draw(m//2) + draw(m - m//2)) / 2
                self.assertEqual(miss(m, h, "half"), half)
                self.assertLessEqual(half, fair)
                self.assertLessEqual(fair, miss(m, h, "sheet"))

    def test_saved_aggregates(self):
        saved = json.loads((HERE / "audits.json").read_text())
        for name in ORDERS:
            row = saved[name]
            counts = Counter({tuple(map(int, k.split(", "))): c
                              for k, c in row["skipped, wrong"].items()})
            self.assertEqual(outcome(counts), row)
            self.assertEqual((row["people"], row["people with errors"]), (388, 77))
            for check in CHECKS:
                self.assertLessEqual(Fraction(row[check]["contradictions"]), 77)
        graph = json.loads((HERE / "orders.json").read_text())
        lohi = [(*map(int, k.split(", ")), c) for k, c in graph["fewest, most"].items()]
        totals = graph["totals"]
        self.assertEqual(sum(c for a, b, c in lohi), 77)
        self.assertEqual(sum(a*c for a, b, c in lohi), totals["fewest"])
        self.assertEqual(sum(b*c for a, b, c in lohi), totals["most"])
        self.assertEqual(sum(c for a, b, c in lohi if a != b), totals["different error counts"])
        self.assertEqual(sum(graph["most if just one single change works"].values()), 27)
        self.assertEqual(totals["single changes"], 121)


if __name__ == "__main__":
    unittest.main()
