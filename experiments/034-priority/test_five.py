"""The arithmetic runs without Rust. The reader comparison needs rehearsal_graph."""

import json
import os
from pathlib import Path
import subprocess
from tempfile import TemporaryDirectory
import unittest

import five


HERE = Path(__file__).resolve().parent
GRAPH = HERE.parents[1] / "docs/try/five.graph"
READER = Path(os.environ.get("FACTGRAPH_REHEARSAL_GRAPH",
                             HERE.parents[1] / "target/release/examples/rehearsal_graph"))
FIVE = "Five L beat H"
OBS = {k: f"{k}. {left} beats {right}" for k, (left, right) in five.REPLIES.items()}


class Arithmetic(unittest.TestCase):
    def test_every_reply_set(self):
        finite = [s for s in five.subsets() if five.check(s)[FIVE]]
        self.assertEqual(len(finite), 18)
        self.assertEqual(set.intersection(*map(set, finite)), {"C"})
        ways = five.check(five.REPLIES.keys())[FIVE]
        for terms in ways:
            self.assertEqual(len([s for s in finite if set(terms) <= s]), 8)
        self.assertEqual(five.PROOFS[FIVE][:2], ("LLLLL", "H"))
        self.assertEqual(five.LIMIT, (5, 3, 2, 1))
        for x in (five.HIGH, five.LOW):
            self.assertGreater(min(x), 0)
        self.assertLess(five.LOW[0], 4 * five.LOW[3])
        self.assertGreater(five.HIGH[0], 4 * five.HIGH[3])

    def test_membership_cannot_check_multiplicity(self):
        good, bad = "ACCCCDD", "ACCCDD"
        self.assertEqual(set(good), set(bad))
        five.check_sum("LLLLL", "H", good[::-1])
        with self.assertRaisesRegex(ValueError, "fails to prove"):
            five.check_sum("LLLLL", "H", bad)


class Graph(unittest.TestCase):
    def compare(self, file, kept, model):
        drop = [v for k, v in OBS.items() if k not in kept]
        if not model:
            drop.append(five.MODEL)
        cmd = [READER, file, "--reading-json"]
        for premise in drop:
            cmd.extend(["--without", premise])
        snapshot = json.loads(subprocess.check_output(cmd))["snapshot"]
        self.assertCountEqual((x["name"] for x in snapshot["leaves"]),
                              [*OBS.values(), five.MODEL])
        self.assertCountEqual((x["name"] for x in snapshot["claims"]), five.PROOFS)
        sums = five.check(kept)
        for claim in snapshot["claims"]:
            expected = []
            for terms in sums[claim["name"]]:
                if len(terms) == 1:
                    expected.append(frozenset([OBS[terms]]))
                elif model:
                    expected.append(frozenset([*(OBS[k] for k in terms), five.MODEL]))
            self.assertCountEqual(map(frozenset, claim["support"]), expected, claim["name"])
            self.assertEqual(claim["status"], "supported" if expected else "open")
            if claim["name"] == FIVE and len(kept) == 6 and model:
                self.assertCountEqual(map(frozenset, claim["cuts"]),
                                      [frozenset(OBS[k] for k in cut)
                                       for cut in ("C", "AB", "DE")])

    def test_all_switches(self):
        for kept in five.subsets():
            for model in (True, False):
                with self.subTest(kept=sorted(kept), model=model):
                    self.compare(GRAPH, kept, model)

    def test_removing_a_redundant_proof_keeps_verdict_but_loses_explanations(self):
        lines = GRAPH.read_text().splitlines()
        with TemporaryDirectory() as temp:
            broken = Path(temp) / "missing.graph"
            broken.write_text("\n".join(line for line in lines
                                        if not line.startswith("support | Five L beat H | B.")))
            with self.assertRaisesRegex(AssertionError, FIVE):
                self.compare(broken, five.REPLIES.keys(), True)


if __name__ == "__main__":
    unittest.main()
