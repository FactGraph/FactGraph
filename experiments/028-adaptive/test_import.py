"""Compare the Rust plans, a separate exhaustive solver, and the input arithmetic."""

import json
import os
from pathlib import Path
import subprocess
import unittest

from first import A, B, FILE, GROUPS, five_after_no, only_shortcut, read, verify_groups
import oracle

ROOT = Path(__file__).resolve().parents[2]
BIN = os.environ.get("FACTGRAPH_ADAPTIVE", ROOT / "target/release/examples/adaptive")


class Import(unittest.TestCase):
    def test_first_question(self):
        card = read(FILE.read_bytes())
        self.assertEqual(only_shortcut(card), [(167, 1, B)])
        five_after_no(card)

    def test_compression(self):
        policies = verify_groups(read(FILE.read_bytes()))
        self.assertEqual([list(p.values()).count(A) for p in policies.values()], [32, 31])
        self.assertEqual(policies["exception"]["0100010"], A)
        self.assertEqual(policies["shortcut"]["0100010"], B)

    def test_actual_plans(self):
        runs = json.loads(subprocess.check_output([BIN, "--json"]))
        policies = verify_groups(read(FILE.read_bytes()))
        lines = list(map(str, GROUPS["lines"]))
        self.assertEqual(runs.keys(), policies.keys())
        for key, policy in policies.items():
            run = runs[key]
            report = run["report"]
            groups = GROUPS["common"] + GROUPS[key]
            self.assertEqual(report["views"], [[p] for p, _ in groups])
            self.assertEqual(set(report["offers"]), {A, B})
            for flag, row in report["offers"].items():
                self.assertEqual(row, ["supported" if f == flag else "open" for _, f in groups])
            self.assertEqual([q["name"] for q in report["questions"]], lines)
            labels = {"1": {"yes"}, "0": {"no"}, "?": {"yes", "no"}}
            for i, q in enumerate(report["questions"]):
                self.assertEqual(q["cost"], 1)
                self.assertEqual([set(r) for r in q["replies"]], [labels[p[i]] for p, _ in groups])
            self.assertEqual(run["fixed"], {"cost": 7, "questions": lines})
            self.assertEqual(run["adaptive"], 6 if key == "exception" else 7)
            self.assertEqual(
                oracle.evaluate(report),
                dict(
                    coverage="covered", priced_coverage="covered", fixed=7, adaptive=run["adaptive"]
                ),
            )
            worst = 0
            for signature, answer in policy.items():
                node = run["tree"]
                seen = set()
                while "line" in node:
                    line = node["line"]
                    self.assertNotIn(line, seen)
                    seen.add(line)
                    node = node["yes" if signature[lines.index(line)] == "1" else "no"]
                self.assertEqual(node["flag"], answer)
                worst = max(worst, len(seen))
            self.assertEqual(worst, run["adaptive"])


if __name__ == "__main__":
    unittest.main()
