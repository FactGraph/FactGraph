"""Recount on the menu, then try every yes/no partition of the 11 lists."""

from collections import Counter
from itertools import product
import unittest

import positions as p
import prove


class Chair(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.lists = p.positions()
        cls.report = prove.read_example()

    def test_all_compatible_lists(self):
        actual = [[tuple(d) for d in record] for record in self.report["lists"]]
        self.assertEqual(actual, [sorted(record) for record in self.lists])
        self.assertEqual(len(set(map(frozenset, self.lists))), 11)
        for record in self.lists:
            self.assertTrue(p.matches(record))
            self.assertTrue(record <= set(p.MENU))
        votes = Counter((p.WITH in p.common(s), p.WITHOUT in p.common(s)) for s in self.lists)
        self.assertEqual(votes, {(True, False): 8, (True, True): 2, (False, True): 1})

    def test_the_same_counts_can_hide_opposite_answers(self):
        a, b = p.WITH, p.WITHOUT
        late = (p.OMIT, p.YES, p.OMIT, p.OMIT, "Day 60")
        other = (p.OMIT, p.YES, p.YES, p.OMIT, "Day 60")
        first, = [s for s in self.lists if late in s]
        second = (first - {a, late}) | {b, other}
        self.assertIn(second, self.lists)
        self.assertEqual(p.common(first), {a})
        self.assertEqual(p.common(second), {b})

    def test_each_possible_reply(self):
        triples = zip(self.report["reports"], self.report["outcomes"],
                      ("blocked", "covered", "covered", "blocked"), strict=True)
        for i, (report, outcomes, verdict) in enumerate(triples):
            views, offers, questions = p.expected_inputs(i, self.lists)
            self.assertEqual(report["views"], views)
            self.assertEqual(report["offers"], offers)
            self.assertEqual([(q["name"], q["replies"]) for q in report["questions"]], questions)
            self.assertEqual(report["coverage"], verdict)
            self.assertEqual(len(report["gaps"]), 8)
            self.assertEqual(report["gaps"], report["vetoes"])
            expected = {"yes", "no", "silent", "other"} if i else {"unasked"}
            self.assertEqual(set(outcomes), expected)
            for label in expected:
                remaining = [j for j in range(len(views)) if not i or label in questions[0][1][j]]
                cell = outcomes[label]
                if not remaining:
                    self.assertIsNone(cell)
                    continue
                common = set.intersection(*(p.common(self.lists[j]) for j in remaining))
                names = {p.OFFERS[d] for d in common}
                self.assertEqual(cell["states"], remaining)
                self.assertEqual(cell["supported"], sorted(names))
                self.assertEqual(cell["unresolved"], [])
                self.assertEqual(cell["vetoed"], sorted(offers.keys() - names))
        self.assertEqual(self.report["reports"][3]["counterexample"], ["silent"])

    def test_every_yes_or_no_question(self):
        choices = list(map(p.common, self.lists))
        best = 0
        winners = []
        for row in product((False, True), repeat=len(choices)):
            sides = [[s for s, reply in zip(choices, row) if reply == value]
                     for value in (True, False)]
            if any(not side or not set.intersection(*side) for side in sides):
                continue
            score = min(map(len, sides))
            if score > best:
                winners = []
                best = score
            if score == best:
                winners.append(row)
        self.assertEqual(best, 3)
        # Even allowing arbitrary yes/no assignments, only this split
        # achieves three. The two questions swap the reply labels.
        winner = tuple(p.WITHOUT in s for s in choices)
        self.assertCountEqual(winners, [winner, tuple(not b for b in winner)])

    def test_which_counts_work(self):
        for size in (1, 2):
            self.assertEqual(list(p.questions(self.lists, size)), [])
        found = dict(p.questions(self.lists, 3))
        with_joint = ((0, p.OMIT), (2, p.YES), (4, p.OMIT))
        without = ((0, p.OMIT), (2, p.OMIT), (4, p.OMIT))
        self.assertEqual(found, {
            with_joint: {1: (1, {p.WITHOUT}), 2: (10, {p.WITH})},
            without: {2: (8, {p.WITH}), 3: (3, {p.WITHOUT})},
        })

    def test_bad_proof_inputs(self):
        solutions = self.report["lists"]
        with self.assertRaisesRegex(ValueError, "missing compatible"):
            prove.generate(solutions[1:])
        with self.assertRaisesRegex(ValueError, "repeated list"):
            prove.generate(solutions + [solutions[0][::-1]])
        with self.assertRaisesRegex(ValueError, "repeated draft"):
            prove.encode([[solutions[0][0]] * 2])
        with self.assertRaises(ValueError):
            prove.encode([[["off menu"]]])


if __name__ == "__main__":
    unittest.main()
