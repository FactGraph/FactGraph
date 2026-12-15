"""Check the figures and every possible reading, independently of the page."""
from fractions import Fraction as F
from itertools import product
import json
import os
from pathlib import Path
import subprocess
import tempfile
import unittest

from replay import GRAPH, MARCH, NEW, NOV, OLD, chart, rates, read, share


DATA = read()
TARGETS = [(DATA[t, "buybacks", "target"], DATA[t, "measures", "target"])
           for t in (OLD, NEW)]
DELIVERED = DATA[MARCH, "buybacks", "settled"], DATA[MARCH, "measures", "activities_completed"]
APPROVED = DATA[NOV, "measures", "grants_approved"]
FINISHED = DATA[NOV, "measures", "works_completed"]
READER = os.getenv("FACTGRAPH_REHEARSAL_GRAPH")
HALF = F(1, 2)


class Results(unittest.TestCase):
    def test_milestones_and_dates(self):
        self.assertEqual(len(DATA), 11)
        self.assertEqual(TARGETS, [(1345, 420), (1000, 600)])
        self.assertEqual(DELIVERED, (793, 54))
        self.assertEqual((APPROVED, FINISHED), (415, 229))
        self.assertEqual([DATA[NOV, "buybacks", unit]
                          for unit in ("offers_made", "offers_accepted", "settled")],
                         [1008, 912, 888])
        self.assertNotIn((NOV, "buybacks", "offers_approved"), DATA)
        self.assertNotIn((MARCH, "measures", "grants_approved"), DATA)

    def test_chart_diagnostic(self):
        upper = ("531.5908", "196.52", 1200)
        lower = ("142.8168", "180.34", 350)
        for value, count in [
            (chart("643.2597", "18.198", *upper), DELIVERED[0]),
            (chart("142.8167", "27.824", *lower), DELIVERED[1]),
            (chart("683.1", "6.526", *upper), 965),
            (chart("143.332", "153.032", *lower), 298)
        ]:
            self.assertLess(abs(value - count), F(1, 100))
        self.assertLess(F(301, 420), F(965, 1345))
        self.assertGreater(F(302, 420), F(965, 1345))

    def test_three_ways_to_score_the_same_delivery(self):
        old, new = TARGETS
        for t in TARGETS:
            b, m = rates(DELIVERED, t)
            self.assertTrue(m < HALF < b < 1)
            self.assertLess((b + m) / 2, HALF)
        self.assertLess(share(DELIVERED, old, 1), HALF)
        self.assertGreater(share(DELIVERED, new, 1), HALF)
        for t, limit in [(old, F(241, 312)), (new, F(293, 246))]:
            self.assertEqual(share(DELIVERED, t, limit), HALF)
            self.assertLess(share(DELIVERED, t, limit + F(1, 1000)), HALF)
        # At this exchange rate the two target baskets weigh the same.
        for values in (DELIVERED, (888, FINISHED), (0, 1), (1, 0)):
            self.assertEqual(share(values, old, F(23, 12)), share(values, new, F(23, 12)))

    def test_unlinked_totals(self):
        # Hypothetical group of 100 among the 415. Both extremes fit.
        possible = lambda h: range(max(0, h + FINISHED - APPROVED), min(h, FINISHED) + 1)
        self.assertEqual(list(possible(100)), list(range(101)))
        self.assertEqual([h for h in range(1, APPROVED + 1) if min(possible(h)) * 2 >= h],
                         list(range(372, 416)))


NAMES = ("Count approvals", "Count completions",
         "Use the earlier target of 420", "Use the revised target of 600",
         "415 grants approved", "229 works completed")
CLAIMS = ("Resilient measures reached at least halfway",
          "Resilient measures fell short of halfway",
          "At least half the households that needed a waiver finished the work")


def expected(active):
    yes, no = set(), set()
    for i, count in enumerate([APPROVED, FINISHED]):
        for j, (_, target) in enumerate(TARGETS):
            path = frozenset((NAMES[i], NAMES[j + 2], NAMES[i + 4]))
            if path <= active:
                (yes if 2 * count >= target else no).add(path)
    return [yes, no, set()]


@unittest.skipUnless(READER, "Set FACTGRAPH_REHEARSAL_GRAPH to check the graph")
class Readings(unittest.TestCase):
    def check_reading(self, path, active):
        doc = json.loads(subprocess.check_output([READER, path, "--reading-json"]))
        self.assertEqual(doc["opposites"], {CLAIMS[0]: CLAIMS[1], CLAIMS[1]: CLAIMS[0]})
        snapshot = doc["snapshot"]
        self.assertEqual({v["name"] for v in snapshot["leaves"] if v["in"]}, active)
        supports = expected(active)
        self.assertEqual(tuple(c["name"] for c in snapshot["claims"]), CLAIMS)
        for i, c in enumerate(snapshot["claims"]):
            against = supports[1 - i] if i < 2 else set()
            verdict = ("contested" if against else "supported") if supports[i] else (
                "refuted" if against else "open")
            self.assertEqual(c["status"], verdict)
            self.assertEqual({frozenset(route) for route in c["support"]}, supports[i])

    def test_every_reading(self):
        self.check_reading(GRAPH, set(NAMES) - {NAMES[0], NAMES[2]})
        lines = [s for s in GRAPH.read_text().splitlines() if not s.startswith("without")]
        with tempfile.TemporaryDirectory() as d:
            path = Path(d) / "case.graph"
            for bits in product([0, 1], repeat=len(NAMES)):
                active = {name for name, b in zip(NAMES, bits) if b}
                without = ["without | " + name for name in NAMES if name not in active]
                path.write_text("\n".join(lines + without) + "\n")
                with self.subTest(bits=bits):
                    self.check_reading(path, active)
