"""Checks for the finite solution, the proof translator and the 510 events."""

import json
from fractions import Fraction
from pathlib import Path
import unittest

import events
import prove
import solve

HERE = Path(__file__).resolve().parent
WEIGHTS = (80, 40, 280)


def read(name):
    return json.loads((HERE / name).read_bytes(), object_pairs_hook=prove.distinct)


class Receipt(unittest.TestCase):
    def test_replay(self):
        answer = solve.solve(read("forecast.json"))
        self.assertEqual(solve.encode(answer), (HERE / "bounds.json").read_bytes())
        source = "\n".join(prove.obligations(prove.EXPECTED, answer))
        self.assertEqual(source.count("#print axioms"), 26)
        self.assertEqual(source.count("let t : Table :="), 20)
        self.assertIn("Sharp (fun t => Scores t ∧ Indicators t) 16 16 16 34", source)

    def test_fails_closed_on_unchecked_forecasts(self):
        for scores in ([-1, 0, True], [0, 0, 1], [-1, 0, 1.0]):
            different = dict(prove.EXPECTED, scores=scores)
            with self.assertRaises(ValueError):
                solve.solve(different)
            with self.assertRaises(ValueError):
                list(prove.obligations(different, read("bounds.json")))

    def test_only_natural_numbers_can_become_numerals(self):
        for bad in (-1, 401, True, None, "10", 10.0):
            answer = read("bounds.json")
            answer["rows"][4]["negative"]["upper"]["table"][1][1] = bad
            with self.assertRaises(ValueError):
                list(prove.obligations(prove.EXPECTED, answer))
        with self.assertRaises(ValueError):
            json.loads('{"a":1,"a":2}', object_pairs_hook=prove.distinct)

    def test_theorem_must_match_conditions(self):
        answer = read("bounds.json")
        answer["rows"][3]["requires"] = ["scores"]
        with self.assertRaisesRegex(ValueError, "wrong conditions"):
            list(prove.obligations(prove.EXPECTED, answer))


class Events(unittest.TestCase):
    def valid(self, t, conditions):
        self.assertTrue(all(x > 0 for x in t))
        for j, n in enumerate(WEIGHTS):
            self.assertEqual(sum(t[3*j:3*j+3]), n)
            self.assertEqual(sum(t[j::3]), n)
        if "scores" in conditions:
            self.assertEqual(t[0] + t[8] - t[2] - t[6], 100)
        if "indicators" in conditions:
            self.assertEqual(t[0], 16)

    def identity(self, event, conditions, k):
        # Independently show event - k * loss is a linear combination
        # of the fixed rows, columns and permitted test statistics.
        # Subtract a row and column effect to zero the last row/column.
        def residual(x):
            return [x[i] - x[i//3*3+2] - x[6+i%3] + x[8] for i in range(9)]

        diff = residual([int(i in event) - k * int(i in (0, 1, 3)) for i in range(9)])
        if "scores" in conditions:
            product = residual([a*b for a in (-1, 0, 1) for b in (-1, 0, 1)])
            # The central coefficient of the residual product is one.
            diff = [a - diff[4]*b for a, b in zip(diff, product)]
        if "indicators" in conditions:
            diff[0] = 0
        self.assertEqual(diff, [0]*9)

    def test_every_event_has_an_identity_or_a_counterexample(self):
        all_events = list(events.events())
        self.assertEqual(len(set(all_events)), 510)
        self.assertTrue(all(0 < len(e) < 9 for e in all_events))
        for conditions, total in zip(events.CASES, (12, 12, 24, 124), strict=True):
            self.valid(events.BASE, conditions)
            self.assertEqual(events.mass(events.LOSS, events.BASE), 32)
            good = []
            for event in all_events:
                k, other = events.certificate(event, conditions)
                if k is not None:
                    self.assertNotEqual(k, 0)
                    self.identity(event, conditions, k)
                    good.append(event)
                else:
                    self.valid(other, conditions)
                    self.assertEqual(events.mass(event, other), events.mass(event, events.BASE))
                    self.assertGreater(other[0] + other[1] + other[3], 32)
            self.assertEqual(len(good), total)
            self.assertEqual([x for x in good if len(x) == 1],
                             [(4,), (8,)] if total == 124 else [])

    def test_grid_and_boundary_exceptions(self):
        # An interior target on a nonconvex domain.
        worlds = [(a, 3*a+b) for a in (0, 1) for b in (0, 1, 2)]
        self.assertTrue(all((a == 0) == (y <= Fraction(5, 2)) for a, y in worlds))
        self.assertEqual(len({y for a, y in worlds if a == 0}), 3)
        # A boundary target on a convex domain. x+2y detects zero but
        # does not recover x+y, even with an exact unrounded reply.
        pair = [(1, 0), (0, Fraction(1, 2))]
        self.assertEqual({x+2*y for x, y in pair}, {1})
        self.assertEqual(len({x+y for x, y in pair}), 2)

    def test_the_off_grid_reply_lost_by_rounding(self):
        # In quarters of a count, all margins and both tests hold.
        t = [Fraction(n, 4) for n in (64, 33, 223, 33, 12, 115, 223, 115, 782)]
        self.valid(t, ("scores", "indicators"))
        self.assertEqual(t[4], 3)
        self.assertEqual(events.mass(events.LOSS, t), Fraction(65, 2))


if __name__ == "__main__":
    unittest.main()
