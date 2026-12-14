"""Independent checks for the repeated hour and the published interactive table."""

from copy import deepcopy
from datetime import datetime
import json
import os
from pathlib import Path
import re
import subprocess
import unittest

import clock

HERE = Path(__file__).resolve().parent
TARGET = Path(os.environ.get("CARGO_TARGET_DIR", HERE.parents[1] / "target"))
EXAMPLE = Path(os.environ.get("FACTGRAPH_CLOCKS", TARGET / "release/examples/clocks"))


class RepeatedHour(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.pairs = clock.readings()
        cls.output = json.loads(subprocess.check_output([EXAMPLE.resolve(), "--json"], text=True))

    def test_occurrences_in_different_utc_hours(self):
        def at(hour, minute):
            return datetime(2026, 4, 4, hour, minute, tzinfo=clock.UTC)

        self.assertEqual(list(map(clock.instant, self.pairs)), [
            (at(13, 4), at(13, 30)),
            (at(13, 4), at(14, 30)),
            (at(14, 4), at(13, 30)),
            (at(14, 4), at(14, 30)),
        ])
        self.assertEqual([clock.delta(clock.instant(p)) for p in self.pairs], [-26, -86, 34, -26])

    def test_wall_times_collapse_four_histories_to_one(self):
        self.assertTrue(all(v < b and v.tzinfo is b.tzinfo for v, b in self.pairs))
        self.assertEqual({clock.delta(p) for p in self.pairs}, {-26})
        self.assertEqual(len(set(self.pairs)), 1)
        self.assertEqual(len(set(map(clock.instant, self.pairs))), 4)

    def test_checked_cases_and_minimum_cost_bundles(self):
        clock.check(self.pairs, self.output)

    def test_compatible_fields_may_reopen_the_order(self):
        for supplied, expected in [
            ((0, 1, 0), [0, 1, 3]),
            ((0, 1, 1), [0, 1, 2, 3]),
        ]:
            self.assertEqual(clock.possible(self.pairs, supplied, 2), expected)

    def test_a_missing_reply_does_not_spend_the_error_allowance(self):
        self.assertEqual(clock.possible(self.pairs, (1, None, 1), 0), [2])
        self.assertEqual(clock.possible(self.pairs, (None, None, None), 0), list(range(4)))

    def test_checker_rejects_wrong_incomplete_and_repeated_rows(self):
        def change(section, index, name, value):
            result = deepcopy(self.output)
            result[section][index][name] = value
            return result

        bad = [
            change("cases", 0, "reports", [False, 0, 0]),
            change("cases", 0, "possible", [1]),
            change("cases", 0, "order", "bell_first"),
            change("histories", 2, "minutes", -26),
            {**self.output, "cases": self.output["cases"][1:]},
            {**self.output, "cases": self.output["cases"] + self.output["cases"][:1]},
            {**self.output, "one_missing": self.output["available"]},
        ]
        for i, result in enumerate(bad):
            with self.subTest(i=i), self.assertRaises(ValueError):
                clock.check(self.pairs, result)

    def test_all_controls_and_verdicts_are_wired_to_the_checked_cases(self):
        cases = self.output["cases"]
        rules = (HERE / "rules.css").read_text(encoding="utf-8")
        self.assertEqual(rules, clock.stylesheet(cases))
        html = (HERE / "index.html").read_text(encoding="utf-8")
        controls = re.findall(r'<input [^>]*id="([vbre][01x23])"', html)
        self.assertCountEqual(controls, set(re.findall(r"#(\w+):checked", rules)))
        verdicts = re.findall(r'data-fit="(\w+)" data-order="(\w+)"', html)
        self.assertCountEqual(verdicts, {
            ("".join(map(str, c["possible"])) or "none", c["order"]) for c in cases
        })
        for key, _ in verdicts:
            self.assertIn(f"var(--answer-{key},none)", html)
