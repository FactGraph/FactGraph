"""Exhaust the depot's stories and check concrete joint forecasts."""

from fractions import Fraction as F
from itertools import product
import json
import os
import re
from pathlib import Path
import subprocess
import unittest

from prove import bridge, distinct
from forecast import (POINT, TOTAL, Story, five_independent, independent, independent_reports,
                      limit, marginal, movement, schedule, tally)


ROOT = Path(__file__).resolve().parents[2]
TARGET = Path(os.environ.get("CARGO_TARGET_DIR", ROOT / "target"))
EXAMPLE = os.environ.get("FACTGRAPH_FORECASTS", TARGET / "release/examples/forecasts")
RATES = (90, 90, 90, 60, 70)


def conditional(rows, utc):
    chosen = {s: w for s, w in rows.items() if s.utc == utc}
    return [F(100 * marginal(chosen, lambda s: s[i]), sum(chosen.values())) for i in range(7)]


class Depot(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.graph = json.loads(subprocess.check_output([EXAMPLE, "--json"]))
        cls.stories = {Story(*s) for s in cls.graph["stories"]}

    def test_128_assignments(self):
        stories = {Story(*bits) for bits in product([False, True], repeat=7)}
        self.assertEqual(len(self.graph["stories"]), 75)
        self.assertEqual(self.stories, {s for s in stories if s.allowed()})
        self.assertEqual([sum((s.guard and any(s[:3]), s.log) == (a, b) for s in self.stories)
                          for a, b in product([True, False], repeat=2)], [7, 14, 18, 36])
        for law in [schedule(79000, 51000, 9000), five_independent(), movement(10, 60)]:
            self.assertLessEqual(law.keys(), self.stories)

    def test_bridge_rejects_a_different_question(self):
        rows = self.graph["stories"]
        self.assertIn("theorem stories", bridge(self.graph))
        for key, change in [("columns", self.graph["columns"][::-1]), ("stories", rows*2),
                            ("rates", [0.95]*5), ("stories", [[0]*7]), ("stories", [[True]*8])]:
            with self.assertRaises(ValueError):
                bridge({**self.graph, key: change})
        with self.assertRaises(ValueError):
            json.loads('{"utc":0,"utc":1}', object_pairs_hook=distinct)

    def test_route_probability_can_overlap(self):
        self.assertEqual(self.graph["rates"], [x / 100 for x in RATES])
        probs = self.graph["route_probabilities"]
        self.assertAlmostEqual(probs["utc_after"], 0.7)
        self.assertAlmostEqual(probs["utc_before"], 0.5994)
        self.assertAlmostEqual(probs["local_before"], 0.87982)
        self.assertAlmostEqual(probs["utc_before"] * probs["utc_after"], 0.41958)
        self.assertGreater(probs["utc_before"] + probs["utc_after"], 1)

    def test_repair_choices_at_ninety(self):
        a, b, c, g, l, u, _ = self.graph["columns"]
        clashes = [set(group) for group in self.graph["utc_conflicts"]]
        self.assertCountEqual(clashes, [{r, g, l, u} for r in (a, b, c)])
        repairs = [set(group) for group in self.graph["utc_repairs"]]
        self.assertCountEqual(repairs, [{g}, {l}, {u}, {a, b, c}])
        initial = dict(zip((a, b, c, g, l, u), (*RATES, 90)))

        def excess(rates):
            return max(sum(rates[n] for n in group) - 300 for group in clashes)

        self.assertEqual(excess(initial), 10)
        for change in [*({name: 10 for name in group} for group in repairs),
                       {g: 5, l: 5}, {g: 6, a: 4, b: 4, c: 4}]:
            fixed = {n: v - change.get(n, 0) for n, v in initial.items()}
            self.assertEqual(excess(fixed), 0)
            # The inequalities give necessity. A joint law proves sufficiency.
            z = 100 - fixed[a]
            rows = schedule(fixed[u] * POINT, (fixed[g] - z) * POINT, z * POINT,
                            guard=fixed[g] * POINT, log=fixed[l] * POINT, quote=fixed[a] * POINT)
            rates = tally(rows)
            self.assertEqual([rates[k] for k in Story._fields[:6]],
                             [n * POINT for n in fixed.values()])
            for n in change:
                self.assertGreater(excess({**fixed, n: fixed[n] + 1}), 0)
        self.assertEqual(excess({**initial, a: 0, b: 0}), 10)


class Laws(unittest.TestCase):
    def test_whole_percent_grid(self):
        # Test every (z, t, p) on the grid, including the infeasible points.
        built = rejected = 0
        for z, t, p in product(range(11), range(101), range(101)):
            try:
                summary = tally(schedule(t * POINT, p * POINT, z * POINT))
            except ValueError:
                rejected += 1
                self.assertTrue(p < 60 - z or p + t < 70 or p + t > 130, (z, t, p))
            else:
                built += 1
                self.assertTrue(p >= 60 - z and 70 <= t + p <= 130, (z, t, p))
                self.assertEqual(tuple(summary.values()),
                                 tuple(x * POINT for x in (*RATES, t, p, z, 30 - 3*z)))
                self.assertLessEqual(summary["mixed"], 3 * (80 - t) * POINT)
        self.assertEqual((built, rejected), (25751, 86460))

    def test_when_the_clock_is_almost_at_the_limit(self):
        self.assertEqual(tally(schedule(79000, 51000, 9000))["mixed"], 3000)
        self.assertEqual(tally(schedule(79000, 50000, 10000))["mixed"], 0)
        law = schedule(80000, 50000, 10000)
        self.assertEqual(len(law), 4)
        self.assertEqual(conditional(law, True), [87.5]*3 + [50, 62.5, 100, 37.5])
        self.assertEqual(conditional(law, False), [100]*5 + [0, 100])
        for t in [80001, 100000]:
            with self.assertRaises(ValueError):
                schedule(t, 50000, 10000)

    def test_three_independence_assumptions(self):
        pair, all_three, five = independent_reports(True), independent_reports(), five_independent()
        self.assertTrue(independent(pair, 3, 2))
        self.assertFalse(independent(pair, 3, 3))
        self.assertTrue(independent(all_three, 3, 3))
        self.assertFalse(independent(all_three, 5, 5))
        self.assertTrue(independent(five, 5, 5))
        self.assertFalse(independent(five, 6, 2))
        for law, t, p, z in [(pair, 71000, 59000, 1000), (all_three, 70100, 59900, 100),
                             (five, 58042, 59940, 100)]:
            self.assertEqual(tuple(tally(law).values()),
                             (*[x * POINT for x in RATES], t, p, z, 27000))

    def test_rounding_the_estimates(self):
        lower = dict(guard=59500, log=69500)
        self.assertEqual(tally(schedule(81000, 49500, 10000, **lower))["utc"], 81000)
        lower["quote"] = 89500
        self.assertEqual(tally(schedule(81500, 49000, 10500, **lower))["utc"], 81500)
        self.assertEqual(tally(schedule(80000, 50500, 9000, **lower))["mixed"], 4500)
        with self.assertRaises(ValueError):
            schedule(81501, 49000, 10500, **lower)

    def test_no_rate_or_weight_can_be_smuggled_in(self):
        for args in [(True, 100000, 1), (0, 105000, 0), (0, 70000.0, 0)]:
            with self.assertRaises(ValueError):
                schedule(*args)
        for invalid in [{(True,)*3: 100000}, {(1, 1, 1): 90000}, {(False,)*3: 90000}]:
            with self.assertRaises(ValueError):
                schedule(0, 100000, TOTAL - sum(invalid.values()), reports=invalid)
        for story, weight in [(Story(*([True]*7)), TOTAL), (Story(*([False]*7)), TOTAL-1),
                              (Story(*([False]*7)), float(TOTAL))]:
            with self.assertRaises(ValueError):
                tally({story: weight})


class Conditional(unittest.TestCase):
    def test_two_forecasts_on_the_same_clock(self):
        # The most mixed reports and the smallest changes need different witnesses.
        most = schedule(79000, 51000, 9000)
        least = movement(F(740, 21), 79)
        self.assertEqual(conditional(most, False)[3:5], [100, 100])
        self.assertEqual(marginal(most, lambda s: all(s[:5]) and not s.utc), 18000)
        self.assertEqual(conditional(least, False)[3], F(2000, 21))
        self.assertEqual(tally(least)["mixed"], 0)
        self.assertEqual(tally(most)["utc"], tally(least)["utc"])

    def test_jump_and_saturation(self):
        self.assertEqual(limit(F(20, 3) - F(1, 10**9)), 0)
        self.assertEqual(limit(F(20, 3)), 50)
        self.assertEqual(limit(10), 60)
        self.assertEqual(limit(20), F(500, 7))
        self.assertEqual(limit(30), F(700, 9))
        self.assertEqual(limit(40), limit(100))
        self.assertEqual(limit(40), 80)
        self.assertEqual(limit(F(740, 21)), 79)
        for x in (-1, True, 6.7, 101):
            with self.assertRaises(ValueError):
                limit(x)

    def test_displayed_limits(self):
        html = Path(__file__).with_name("index.html").read_text(encoding="utf-8")
        times = re.findall(r'<div class="t(\d+)"><strong>([^<]+)', html)
        self.assertEqual([int(t) for t, _ in times], [70, 75, 79, 80, 81])
        self.assertEqual(html.count("<i></i>"), 100)
        for time, caption in times:
            total = 100 - int(time)
            self.assertEqual(caption, f"20 of {total}" if total >= 20 else f"20 &gt; {total}")
        caps = re.findall(r'<div class="e(\w+)"><p>[^<]+<strong>([^<]+)', html)
        self.assertEqual([k for k, _ in caps], ["6", "third", "10", "20", "30", "40"])
        for key, shown in caps:
            cap = limit(F(20, 3) if key == "third" else int(key))
            want = f"{cap}%" if cap.denominator == 1 else f"≈{float(cap):.2f}%"
            self.assertEqual(shown, want)

    def test_all_shifts_from_the_joint_law(self):
        for steps in range(151):
            e = F(steps, 3)
            for t in {F(0), limit(e) / 3, limit(e)}:
                law = movement(e, t)
                self.assertEqual(tuple(tally(law).values())[:6],
                                 tuple(x * POINT for x in (*RATES, t)))
                for u in ([True, False] if t else [False]):
                    rates = conditional(law, u)
                    for i, base in enumerate(RATES):
                        self.assertLessEqual(abs(rates[i] - base), e)
                    if u:
                        self.assertEqual(rates[0] + rates[3] + rates[4], 200)
                    else:
                        self.assertGreaterEqual(min(rates[:5]), F(2000, 100-t))


if __name__ == "__main__":
    unittest.main()
