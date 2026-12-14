"""Small exact decisions with known answers and a separate search over policy trees."""

from copy import deepcopy
from fractions import Fraction as F
from hashlib import sha256
import json
from pathlib import Path
import random
import unittest

from audit import replay
from plan import Round, result

FIRST = (Path(__file__).parent / "rounds/001/forecast.json").read_bytes()


def simple():
    """Find out which of two competing projects will work, then fund one."""
    spec = json.loads(FIRST)
    spec["jobs"] = spec["jobs"][:3]
    for job in spec["jobs"]:
        job["cap"] = dict(minutes=1 if job["id"] == "screen" else 3, output_k=1, builds=0)
        job["median_minutes"] = 1
        job["outcomes"] = {"yes": [] if job["id"] == "screen" else ["success"], "no": []}
    spec["missions"] = {"success": "result"}
    spec["values"] = {"working": {"success": 10}}
    spec["limits"]["minutes"] = 4
    spec["factors"] = [
        {
            "jobs": ["screen", "contrast", "handoff"],
            "rows": [
                {"answers": ["yes", "yes", "no"], "weight": {"base": 1}},
                {"answers": ["no", "no", "yes"], "weight": {"base": 1}},
            ],
        }
    ]
    return spec


class Planning(unittest.TestCase):
    def test_pencil(self):
        m = Round(json.loads(FIRST))
        self.assertEqual(len(m.worlds), 72)
        r = m.report()
        self.assertEqual((r["next"], r["expected_net"]), ("handoff", F("23.67")))
        self.assertEqual(r["options"]["screen"]["then_best"], F("18.538"))
        self.assertEqual(r["fixed_net"], r["expected_net"])
        self.assertEqual(r["greedy_net"], r["expected_net"])
        for branch in r["policy"]["answers"].values():
            self.assertEqual(branch["then"]["job"], "contrast")
        self.assertEqual(
            Round(json.loads(FIRST), belief="cautious").report()["fixed"], ("handoff",)
        )

    def test_budget_boundary(self):
        spec = json.loads(FIRST)
        spec["limits"]["minutes"] = 26
        r = Round(spec).report()
        self.assertEqual(r["next"], "screen")
        self.assertEqual(r["expected_net"] - r["fixed_net"], F("0.648"))
        spec["limits"]["minutes"] = 29
        r = Round(spec).report()
        self.assertEqual(r["expected_net"] - r["fixed_net"], F("1.608"))

    def test_cost_of_learning(self):
        r = Round(simple()).report()
        self.assertEqual((r["fixed_net"], r["greedy_net"]), (2, 2))
        self.assertEqual((r["next"], r["expected_net"], r["perfect_information"]), ("screen", 6, 7))
        branches = r["policy"]["answers"]
        self.assertEqual(branches["yes"]["then"]["job"], "contrast")
        self.assertEqual(branches["no"]["then"]["job"], "handoff")
        self.assertEqual(r["options"]["screen"]["loss_if_removed"], 4)
        self.assertEqual(r["options"]["contrast"]["loss_first"], 4)
        self.assertEqual(result(simple(), ["screen=no"], "working", "base")["next"], "handoff")

    def test_prerequisite_overrides_order_and_failure_is_charged(self):
        spec = simple()
        spec["jobs"][0]["after"] = ["handoff"]
        spec["jobs"][1]["after"] = ["screen"]
        m = Round(spec)
        r = m.report()
        self.assertEqual((r["next"], r["fixed_net"]), ("handoff", 2))
        self.assertEqual(m.available(frozenset()), ["handoff"])
        state = m.observe(frozenset(), "handoff", "no")
        self.assertEqual(m.remaining(dict(state))["minutes"], 1)
        self.assertIsNone(m.best(state).job)

    def test_overlapping_rewards_do_not_add(self):
        spec = simple()
        spec["limits"]["minutes"] = 20
        spec["factors"][0]["rows"][0]["answers"][2] = "yes"
        spec["factors"][0]["rows"][1]["answers"][2] = "no"
        r = Round(spec).report()
        self.assertEqual(
            (r["fixed_net"], r["expected_net"], r["perfect_information"]), (2, F("2.5"), F("3.5"))
        )

    def test_resource_and_stop(self):
        spec = simple()
        spec["limits"]["output_k"] = 1
        self.assertEqual(Round(spec).report()["expected_net"], 2)
        spec["limits"]["output_k"] = 10
        spec["prices"]["output_k"] = 2
        spec["values"]["working"]["success"] = 8
        self.assertIsNone(Round(spec).best().job)  # pilot then project is a tie with stop
        spec = json.loads(FIRST)
        spec["limits"]["builds"] = 0
        self.assertNotIn("handoff", Round(spec).report()["options"])

    def test_impossible_or_unknown_observation(self):
        for history in (
            ["screen=no", "handoff=no"],
            ["screen=yes", "screen=yes"],
            ["contrast=no", "handoff=yes"],
            ["missing=y"],
            ["screen=other"],
        ):
            with self.subTest(history=history), self.assertRaises(ValueError):
                result(simple(), history, "working", "base")

    def test_bad_specs(self):
        bad = simple()
        bad["jobs"][0]["after"] = ["screen"]
        with self.assertRaises(ValueError):
            Round(bad)
        for key in ("cap", "prices", "working", "weight"):
            spec = simple()
            data = {
                "cap": spec["jobs"][0]["cap"],
                "prices": spec["prices"],
                "working": spec["values"]["working"],
                "weight": spec["factors"][0]["rows"][0]["weight"],
            }
            data[key].popitem()
            with self.assertRaises(ValueError):
                Round(spec)
        for weight in (-1, 0, 1.5, True):
            spec = simple()
            spec["factors"][0]["rows"][0]["weight"]["base"] = weight
            with self.assertRaises(ValueError):
                Round(spec)

    def test_unmemoized_trees(self):
        # Enumerate terminal rewards on complete histories. No cached values,
        # posterior normalization, or incremental credit calculation.
        rng = random.Random(118)
        for _ in range(50):
            spec = simple()
            cap = rng.randrange(8)
            spec["limits"]["minutes"] = cap
            rows = spec["factors"][0]["rows"]
            for _ in range(4):
                rows.append(
                    {
                        "answers": rng.choices(("yes", "no"), k=3),
                        "weight": {"base": rng.randrange(1, 10)},
                    }
                )
            jobs = spec["jobs"]

            def total(history, worlds, left):
                pay = 10 if any(i and answer == "yes" for i, answer in history) else 0
                values = [(pay + left - cap) * sum(r["weight"]["base"] for r in worlds)]
                for i, job in enumerate(jobs):
                    cost = job["cap"]["minutes"]
                    if i not in dict(history) and cost <= left:
                        values.append(
                            sum(
                                total(history + [(i, label)], sub, left - cost)
                                for label in ("yes", "no")
                                if (sub := [r for r in worlds if r["answers"][i] == label])
                            )
                        )
                return max(values)

            value = F(total([], rows, cap), sum(r["weight"]["base"] for r in rows))
            self.assertEqual(Round(spec).report()["expected_net"], value)

    def test_stopped_decision_stays_stopped(self):
        journal = json.loads((Path(__file__).parent / "rounds/001/journal.json").read_text())
        data = replay(FIRST, journal)
        self.assertTrue(data["review"])
        self.assertIsNone(data["next"])
        self.assertEqual(data["policy_next"], "contrast")
        self.assertEqual(data["remaining"], dict(minutes=16, output_k=22, builds=0))
        self.assertEqual(data["unused_actual"], dict(
            seconds=F(1687607, 1000), output_tokens=37775, builds=0,
        ))
        self.assertEqual(len(data["attempts"]), 1)
        for invalid in ({"disposition": "hold"}, {"reason": "   "}):
            with self.assertRaises(ValueError):
                replay(FIRST, journal | invalid)
        closed = replay(FIRST, journal | {"disposition": "closed"})
        self.assertFalse(closed["review"])
        self.assertIsNone(closed["next"])

    def test_audit_from_past_only(self):
        spec = json.dumps(simple()).encode()
        journal = {
            "forecast_sha256": sha256(spec).hexdigest(),
            "belief": "base",
            "values": "working",
            "attempts": [
                {
                    "job": j,
                    "outcome": "yes",
                    "output_tokens": 1000,
                    "builds": 0,
                    "started": f"2026-01-01T12:0{i}:00Z",
                    "finished": f"2026-01-01T12:0{i}:30Z",
                    "evidence": "fixture",
                }
                for i, j in enumerate(("screen", "contrast"))
            ],
        }
        data = replay(spec, journal)
        a, b = data["attempts"]
        self.assertEqual(a["brier"]["base"], F(1, 2))
        self.assertEqual((b["brier"]["base"], b["unconditional_brier"]), (0, F(1, 2)))
        self.assertEqual((b["median_error_seconds"], data["total_net_bid"]), (30, 6))
        self.assertFalse(data["review"])
        with self.assertRaises(ValueError):
            replay(spec + b" ", journal)
        partial = deepcopy(journal)
        partial["attempts"].pop()
        self.assertEqual(replay(spec, partial)["next"], "contrast")
        partial["attempts"][0]["output_tokens"] += 1
        self.assertTrue(replay(spec, partial)["review"])
        self.assertIsNone(replay(spec, partial)["next"])


if __name__ == "__main__":
    unittest.main()
