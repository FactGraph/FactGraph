"""Replay the answers, then check them under other observers' assumptions."""

from copy import deepcopy
from fractions import Fraction
from itertools import product
import json
import unittest

import days
import prove


def distance(rule, pool):
    """Total variation of announced days on the two sides of D, uniform within each."""
    def chance(day, holds):
        schedules = [s for s in pool if ("D" in s) == holds]
        return sum(rule[s].get(day, 0) for s in schedules) / len(schedules)

    return sum(abs(chance(d, True) - chance(d, False)) for d in days.USABLE) / 2


def rule_for(p, q, r):
    one = Fraction(1)
    return {
        "AD": {"A": one}, "BD": {"B": one}, "CD": {"C": one},
        "AB": {"A": p, "B": 1 - p}, "BC": {"B": q, "C": 1 - q}, "AC": {"C": r, "A": 1 - r},
    }


class AnnouncementTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.calendar = prove.read("calendar", "--json")
        cls.chair = prove.read("chair", "--announcements")

    def test_announcements(self):
        self.assertEqual(prove.generate(self.calendar, self.chair).count("theorem report"), 8)
        reports = [r for r, _ in prove.calendars(self.calendar)] + self.chair
        self.assertEqual([(r["gap"], r["scale"]) for r in reports],
                         [(0, 9), (0, 2), (0, 2), (4, 30), (8, 10), (8, 24), (0, 18), (0, 20)])
        self.assertEqual(self.calendar["weighted"]["event"], ["A"])
        self.assertEqual(self.calendar["busy_a"]["rows"][0]["tickets"], {"B": 1, "C": 1})
        self.assertEqual([r["revealing"] for r in reports],
                         [{}, {}, {}, {}, {"With joint review": True}, {"Without joint review": True}, {}, {}])

    def test_mean_lottery_over_the_two_flexible_lists(self):
        for record, q in zip(self.chair, [1, 0, Fraction(1, 9), Fraction(1, 5)]):
            flex = [r["tickets"] for r in record["rows"] if len(r["tickets"]) == 2]
            self.assertEqual(len(flex), 2)
            self.assertEqual(sum(Fraction(t["Without joint review"], sum(t.values())) for t in flex), 2 * q)

    def test_altered_reports(self):
        for key, bad in [("weight", True), ("holds", 0), ("view", ["BA"]),
                         ("tickets", {"A": 3}), ("tickets", {"A": -1, "B": 4})]:
            data = deepcopy(self.calendar)
            data["uniform"]["rows"][0][key] = bad
            with self.assertRaises(ValueError):
                prove.generate(data, self.chair)
        for key, bad in [("gap", "0"), ("scale", 2**64), ("event", ["A", "A"]),
                         ("totals", {}), ("revealing", {"D": True})]:
            data = deepcopy(self.calendar)
            data["weighted"][key] = bad
            with self.assertRaises(ValueError):
                prove.generate(data, self.chair)
        data = deepcopy(self.calendar)
        data["remaining"][0][2] = [False]
        with self.assertRaises(ValueError):
            prove.generate(data, self.chair)
        with self.assertRaises(ValueError):
            prove.generate(self.calendar, self.chair[::-1])
        with self.assertRaises(ValueError):
            json.loads('{"A": 1, "A": 5}', object_pairs_hook=prove.distinct)

    def test_one_rule_for_seven_observers(self):
        half = Fraction(1, 2)
        for p, q, r in product([Fraction(n, 8) for n in range(9)], repeat=3):
            rule = rule_for(p, q, r)
            known = [distance(rule, [s for s in days.EXACT_TWO if d in s]) for d in days.USABLE]
            busy = [distance(rule, [s for s in days.EXACT_TWO if d not in s]) for d in days.USABLE]
            outsider = distance(rule, days.EXACT_TWO)
            self.assertEqual(sum(known), 3 * half)
            self.assertEqual(outsider, (max(p, q, r) - min(p, q, r)) / 3)
            self.assertEqual(max(busy), max(abs(x - half) for x in (p, q, r)))
            self.assertEqual(max(known + busy + [outsider]) == half, p == q == r)
            self.assertEqual(max(busy) == 0, p == q == r == half)


if __name__ == "__main__":
    unittest.main()
