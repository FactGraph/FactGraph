import json
import os
import random
import subprocess
import sys
import unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import oracle


class OracleTests(unittest.TestCase):
    def test_three_state_adaptive_beats_every_bundle(self):
        data = {
            "offers": {
                "A": ["supported", "refuted", "refuted"],
                "B": ["refuted", "supported", "refuted"],
                "C": ["refuted", "refuted", "supported"],
            },
            "questions": [
                {"name": "q0", "cost": 1, "replies": [["yes"], ["yes", "no"], ["no"]]},
                {"name": "q1", "cost": 1, "replies": [["yes"], ["no"], ["yes", "no"]]},
                {"name": "q2", "cost": 1, "replies": [["yes", "no"], ["yes"], ["no"]]},
            ],
        }
        self.assertEqual(
            oracle.evaluate(data),
            {
                "adaptive": 2,
                "fixed": 3,
                "coverage": "covered",
                "priced_coverage": "covered",
            },
        )

    def test_four_state_two_offer_adaptive_beats_bundle(self):
        data = {
            "offers": {
                "X": ["supported", "refuted", "supported", "refuted"],
                "Y": ["refuted", "supported", "refuted", "supported"],
            },
            "questions": [
                {"name": "region", "cost": 1, "replies": [["north"], ["north"], ["south"], ["south"]]},
                {"name": "north_check", "cost": 1, "replies": [["yes"], ["no"], ["yes", "no"], ["yes", "no"]]},
                {"name": "south_check", "cost": 1, "replies": [["yes", "no"], ["yes", "no"], ["yes"], ["no"]]},
            ],
        }
        self.assertEqual(
            oracle.evaluate(data),
            {
                "adaptive": 2,
                "fixed": 3,
                "coverage": "covered",
                "priced_coverage": "covered",
            },
        )

    def test_unknown_price_unresolved_vs_priced_blocked(self):
        data = {
            "offers": {
                "X": ["supported", "open", "refuted"],
                "Y": ["refuted", "refuted", "supported"],
            },
            "questions": [
                {"name": "priced_check", "cost": 1, "replies": [["yes"], ["no"], ["yes", "no"]]},
                {"name": "unpriced_check", "cost": None, "replies": [["yes"], ["yes"], ["no"]]},
            ],
        }
        self.assertEqual(
            oracle.evaluate(data),
            {
                "adaptive": None,
                "fixed": None,
                "coverage": "unresolved",
                "priced_coverage": "blocked",
            },
        )

    def test_unknown_price_covered_vs_priced_blocked(self):
        data = {
            "offers": {
                "X": ["supported", "supported", "refuted"],
                "Y": ["refuted", "refuted", "supported"],
            },
            "questions": [
                {"name": "priced_check", "cost": 1, "replies": [["yes"], ["no"], ["yes", "no"]]},
                {"name": "unpriced_check", "cost": None, "replies": [["yes"], ["yes"], ["no"]]},
            ],
        }
        self.assertEqual(
            oracle.evaluate(data),
            {
                "adaptive": None,
                "fixed": None,
                "coverage": "covered",
                "priced_coverage": "blocked",
            },
        )

    def test_unknown_price_covered_vs_priced_unresolved(self):
        data = {
            "offers": {
                "X": ["supported", "open"],
                "Y": ["refuted", "supported"],
            },
            "questions": [
                {"name": "unpriced_check", "cost": None, "replies": [["yes"], ["no"]]},
            ],
        }
        self.assertEqual(
            oracle.evaluate(data),
            {
                "adaptive": None,
                "fixed": None,
                "coverage": "covered",
                "priced_coverage": "unresolved",
            },
        )

    def test_already_covered_and_zero_cost_and_duplicate_labels(self):
        already = {
            "offers": {"A": ["supported", "supported"]},
            "questions": [],
        }
        self.assertEqual(
            oracle.evaluate(already),
            {
                "adaptive": 0,
                "fixed": 0,
                "coverage": "covered",
                "priced_coverage": "covered",
            },
        )

        zero_and_noise = {
            "offers": {
                "A": ["supported", "refuted"],
                "B": ["refuted", "supported"],
            },
            "questions": [
                {"name": "useless", "cost": 0, "replies": [["same", "same"], ["same", "other"]]},
                {"name": "free_split", "cost": 0, "replies": [["yes", "yes"], ["no"]]},
                {"name": "paid_split", "cost": 5, "replies": [["yes"], ["no"]]},
            ],
        }
        self.assertEqual(
            oracle.evaluate(zero_and_noise),
            {
                "adaptive": 0,
                "fixed": 0,
                "coverage": "covered",
                "priced_coverage": "covered",
            },
        )

    def test_triangle_offers_and_unpriced_does_not_lower_priced_cost(self):
        data = {
            "offers": {
                "A": ["supported", "supported", "refuted"],
                "B": ["refuted", "supported", "supported"],
                "C": ["supported", "refuted", "supported"],
            },
            "questions": [
                {"name": "priced", "cost": 4, "replies": [["yes"], ["yes", "no"], ["no"]]},
                {"name": "unknown", "cost": None, "replies": [["a"], ["b"], ["c"]]},
            ],
        }
        self.assertEqual(
            oracle.evaluate(data),
            {
                "adaptive": 4,
                "fixed": 4,
                "coverage": "covered",
                "priced_coverage": "covered",
            },
        )

    def test_cli_accepts_decisions_serialization_with_extra_keys(self):
        decisions_like = {
            "comparison_sha256": "deadbeef",
            "views": [["v0"], ["v1"], ["v2"]],
            "questions": [
                {
                    "name": "q0",
                    "cost": 1,
                    "views": [["v0"], ["v1"], ["v2"]],
                    "replies": [["yes"], ["yes", "no"], ["no"]],
                    "comparison_sha256": "deadbeef",
                },
                {
                    "name": "q1",
                    "cost": 1,
                    "views": [["v0"], ["v1"], ["v2"]],
                    "replies": [["yes"], ["no"], ["yes", "no"]],
                },
                {
                    "name": "q2",
                    "cost": 1,
                    "views": [["v0"], ["v1"], ["v2"]],
                    "replies": [["yes", "no"], ["yes"], ["no"]],
                },
            ],
            "offers": {
                "A": ["supported", "refuted", "refuted"],
                "B": ["refuted", "supported", "refuted"],
                "C": ["refuted", "refuted", "supported"],
            },
            "coverage": "covered",
            "gaps": [],
            "vetoes": [],
            "counterexample": None,
        }
        script = os.path.join(os.path.dirname(os.path.abspath(__file__)), "oracle.py")
        proc = subprocess.run(
            [sys.executable, script],
            input=json.dumps(decisions_like),
            text=True,
            capture_output=True,
            check=True,
        )
        out = json.loads(proc.stdout)
        self.assertEqual(list(out.keys()), ["adaptive", "fixed", "coverage", "priced_coverage"])
        self.assertEqual(
            out,
            {
                "adaptive": 2,
                "fixed": 3,
                "coverage": "covered",
                "priced_coverage": "covered",
            },
        )

    def test_random_small_invariants(self):
        rng = random.Random(7)
        statuses = ["supported", "open", "refuted"]
        for _ in range(150):
            n = rng.randint(1, 4)
            n_offers = rng.randint(1, 3)
            offers = {
                f"O{k}": [rng.choice(statuses) for _ in range(n)]
                for k in range(n_offers)
            }
            m = rng.randint(0, 5)
            questions = []
            for k in range(m):
                cost = rng.choice([None, 0, 1, 2, 4])
                alphabet = ["a", "b", "c"][: rng.randint(1, 3)]
                replies = [rng.sample(alphabet, rng.randint(1, len(alphabet))) for _ in range(n)]
                questions.append({"name": f"q{k}", "cost": cost, "replies": replies})
            res = oracle.evaluate({"offers": offers, "questions": questions})
            if res["priced_coverage"] == "covered":
                self.assertIsNotNone(res["adaptive"])
                self.assertIsNotNone(res["fixed"])
                self.assertLessEqual(res["adaptive"], res["fixed"])
                self.assertEqual(res["coverage"], "covered")
            else:
                self.assertIsNone(res["adaptive"])
                self.assertIsNone(res["fixed"])

    def test_validation_rejects_bad_inputs(self):
        with self.assertRaises(ValueError):
            oracle.evaluate({"offers": {}, "questions": []})
        with self.assertRaises(ValueError):
            oracle.evaluate({"offers": {"A": ["contested"]}, "questions": []})
        with self.assertRaises(ValueError):
            oracle.evaluate(
                {
                    "offers": {"A": ["supported", "refuted"]},
                    "questions": [{"name": "q", "cost": -1, "replies": [["a"], ["b"]]}],
                }
            )
        with self.assertRaises(ValueError):
            oracle.evaluate(
                {
                    "offers": {"A": ["supported", "refuted"]},
                    "questions": [{"name": "q", "cost": True, "replies": [["a"], ["b"]]}],
                }
            )
        with self.assertRaises(ValueError):
            oracle.evaluate(
                {
                    "offers": {"A": ["supported", "refuted"]},
                    "questions": [{"name": "q", "cost": 1, "replies": [["a"], []]}],
                }
            )


if __name__ == "__main__":
    unittest.main()
