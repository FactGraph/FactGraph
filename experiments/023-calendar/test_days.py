"""Tests for the calendar day-booking privacy baseline."""

import json
from pathlib import Path
import subprocess
import sys
import unittest

import days


class TestCalendarDays(unittest.TestCase):
    def test_exact_two_rules_and_pair_leak(self):
        self.assertEqual(days.EXACT_TWO, ("AB", "AC", "AD", "BC", "BD", "CD"))
        rules = days.all_rules(days.EXACT_TWO)
        self.assertEqual(len(rules), 8)
        private = [r for r in rules if days.keeps_private(r, days.EXACT_TWO)]
        self.assertEqual(len(private), 2)
        cycles = [{s: r[s] for s in ("AB", "AC", "BC")} for r in private]
        self.assertCountEqual(cycles, [{"AB": "A", "BC": "B", "AC": "C"}, {"AB": "B", "BC": "C", "AC": "A"}])
        combined = days.pair_reveals(private[0], private[1], days.EXACT_TWO)
        self.assertEqual((combined["leaked_schedules"], len(combined["groups"])), (6, 6))

    def test_exact_two_yes_no_impossible(self):
        self.assertEqual(days.fixed_questions(days.EXACT_TWO), [])
        self.assertIsNone(days.adaptive_tree(days.EXACT_TWO))

    def test_control_separates_adaptive_from_fixed(self):
        self.assertEqual(len(days.CONTROL), 9)
        self.assertEqual(days.fixed_questions(days.CONTROL), [])
        tree = days.adaptive_tree(days.CONTROL)
        self.assertIsNotNone(tree)
        by_leaf = {}
        for s in days.CONTROL:
            node, path = tree, []
            while "ask" in node:
                ans = node["ask"] in s
                path.append((node["ask"], ans))
                node = node["yes"] if ans else node["no"]
            self.assertTrue(node["book"] in s and node["book"] in days.USABLE)
            by_leaf.setdefault(tuple(path), []).append(s)
        self.assertTrue(all(days.hides_d(g) for g in by_leaf.values()))

    def test_observer_side_information(self):
        views = days.observer_views(days.EXACT_TWO)
        self.assertEqual(views["A_unavailable"]["private_rule_count"], 0)
        self.assertFalse(views["A_unavailable"]["adaptive_works"])
        self.assertEqual(views["A_available"]["private_rule_count"], 2)
        self.assertEqual(views["A_available"]["overall_private_surviving"], 0)
        self.assertEqual(views["A_available"]["fixed_question_sets"], [[], ["A"]])

    def test_cli_json_and_hygiene(self):
        folder = Path(__file__).resolve().parent
        data = json.loads(subprocess.check_output([sys.executable, str(folder / "days.py"), "--json"], text=True))
        self.assertEqual((data["exact_two"]["private_rule_count"], data["control_at_most_two"]["private_rule_count"]), (2, 8))
        for name in ("days.py", "test_days.py"):
            txt = (folder / name).read_text(encoding="utf-8")
            self.assertNotIn("\u2014", txt)
            self.assertNotIn("\u2013", txt)


if __name__ == "__main__":
    unittest.main()
