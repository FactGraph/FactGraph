"""An observer can use any subset of the names as a reason to guess yes."""

from copy import deepcopy
from fractions import Fraction as F
from itertools import combinations
import unittest

import check
import guess


def events(menu):
    for k in range(len(menu) + 1):
        yield from map(set, combinations(menu, k))


def forced(event, rows, prior):
    """Score against a sender that knows this guesser and can change every row."""
    def correct(holds):
        eligible = [(w, offers) for _, side, w, offers in rows if side == holds]
        certain = sum(w for w, offers in eligible
                      if (offers <= event if holds else offers.isdisjoint(event)))
        return F(certain, sum(w for w, _ in eligible))

    return prior * correct(True) + (1 - prior) * correct(False)


class OddsTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.calendar = check.read("calendar", "--odds")
        cls.chair = check.read("chair", "--odds")
        cls.models = list(check.models(cls.calendar, cls.chair))

    def test_interior_prior(self):
        self.assertEqual(guess.guess(F(1, 10), F(1, 2)), ("AB", F(3, 4)))
        self.assertEqual(guess.guess(F(2, 3), F(1, 2)), ("AB", F(3, 4)))
        self.assertEqual(guess.guess(F(1, 10), F(1, 5)), ("A", F(22, 25)))
        self.assertEqual(guess.guess(F(2, 3), F(1, 5)), ("none", F(4, 5)))
        self.assertEqual(guess.guess(F(1, 4), F(1, 5)), ("A", F(17, 20)))
        # At 1/4, matching the best possible accuracy forces q = 2/3.
        for i in range(301):
            q = F(i, 300)
            score = guess.guess(q, F(1, 4))[1]
            self.assertEqual(score == F(3, 4), q == F(2, 3))
        with self.assertRaises(ValueError):
            guess.messages(F(3, 2))

    def test_five_calendars(self):
        case = self.models[0]
        self.assertEqual(check.chances(*check.flatten(*case), case[2]), guess.messages(F(2, 3)))
        old = self.calendar["even"]
        check.prove.validate(old, *case[1:])
        self.assertEqual(F(old["gap"], old["scale"]), F(1, 2))
        self.assertEqual(old["comparison_sha256"], case[0]["comparison_sha256"])

    def test_all_public_guesses(self):
        for case in self.models:
            _, _, menu, rows = case
            cols = check.chances(*check.flatten(*case), menu)
            # Test every possible breakpoint of every guesser's score,
            # including those that are irrelevant at the optimum.
            points = [(forced(e, rows, F(0)), forced(e, rows, F(1))) for e in events(menu)]
            priors = {F(0), F(1), F(1, 2)}
            for (a, b), (c, d) in combinations(points, 2):
                if (b-a) != (d-c):
                    p = (c-a) / (b-a-d+c)
                    if 0 <= p <= 1:
                        priors.add(p)
            for p in priors:
                lower = max(forced(e, rows, p) for e in events(menu))
                self.assertEqual(check.accuracy(cols, p, 1-p), lower)

    def test_inputs_to_lean(self):
        text = check.generate(self.calendar, self.chair)
        self.assertEqual(text.count("theorem odds"), 8)
        self.assertEqual(text.count("theorem report"), 9)
        self.assertIn("theorem tie", text)
        for bad in ("repeated", "empty", "choice", "odds", "score", "name"):
            calendar = deepcopy(self.calendar)
            hi = calendar["five"]["bands"][0]
            flexible = next(r for r in hi["rows"] if r["view"] == ["AB"])
            if bad == "repeated":
                hi["rows"].append(flexible)
            if bad == "empty":
                flexible["tickets"] = {"A": 0, "B": 0}
            if bad == "choice":
                flexible["tickets"]["C"] = 1
            if bad == "odds":
                flexible["tickets"] = {"A": 1, "B": 2}
            if bad == "score":
                calendar["guesses"][0][0] += 1
            if bad == "name":
                hi["offers"] = ["A", "B", "C"]
            with self.subTest(bad=bad), self.assertRaises(ValueError):
                check.generate(calendar, self.chair)


if __name__ == "__main__":
    unittest.main()
