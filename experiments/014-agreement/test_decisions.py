"""Check the translation to Lean and the parts of a report checked in Python."""
from copy import deepcopy
import unittest

import prove_decisions as proof


def sample():
    return {
        "views": [["s"], ["t"]],
        "questions": [{"views": [["s"], ["t"]], "replies": [["x", "y"], ["y"]]}],
        "offers": {"A": ["open", "refuted"], "B": ["refuted", "supported"]},
        "gaps": [{"states": [0], "separated_by": []}],
        "vetoes": [{"states": [0, 1], "separated_by": []}],
        "coverage": "blocked", "counterexample": ["y"],
    }


class DecisionReports(unittest.TestCase):
    def test_different_failure_sets_and_no_free_form_text(self):
        d = sample()
        d["offers"]["evil #eval"] = d["offers"].pop("B")
        unsupported, vetoed = proof.examples(d)
        self.assertIn("[[0, 1], [0]] [[0]] false", unsupported)
        self.assertIn("[[1], [0]] [[0, 1]] false", vetoed)
        self.assertNotIn("evil", unsupported + vetoed)

    def test_only_bounded_indices(self):
        for invalid in [[True], [-1], [2], ["0"], [], [1, 0], [0, 0]]:
            with self.subTest(invalid=invalid), self.assertRaises(ValueError):
                d = sample()
                d["gaps"][0]["states"] = invalid
                list(proof.examples(d))
        with self.assertRaises(ValueError):
            proof.distinct([("offers", {}), ("offers", {})])

    def test_look_beyond_the_minimal_group_on_a_counterexample(self):
        d = sample()
        for reply in (None, [], ["unlisted"], ["x"]):
            with self.subTest(reply=reply), self.assertRaises(ValueError):
                list(proof.examples({**d, "counterexample": reply}))
        for coverage in ("unresolved", "covered", "unknown"):
            with self.subTest(coverage=coverage), self.assertRaises(ValueError):
                list(proof.examples({**d, "coverage": coverage}))

    def test_reject_bad_replies_and_separators(self):
        d = sample()
        for field, value in (("views", [["t"], ["s"]]), ("replies", [[], ["y"]])):
            with self.assertRaises(ValueError):
                q = {**d["questions"][0], field: value}
                list(proof.examples({**d, "questions": [q]}))
        d["vetoes"][0]["separated_by"] = [0]
        with self.assertRaises(ValueError):
            list(proof.examples(d))

    def test_an_internally_consistent_report_can_use_the_wrong_question(self):
        for name, inputs in [("clocks", proof.clock_inputs), ("agreement", proof.town_inputs)]:
            views, offers, question, replies = inputs(0)
            report = {"views": views, "offers": offers, "questions": [
                {"name": question, "views": views, "replies": replies}
            ]}
            proof.verify_inputs(name, 0, report)
            changed = deepcopy(report)
            changed["questions"][0]["replies"][0].append("blank")
            with self.assertRaises(ValueError):
                proof.verify_inputs(name, 0, changed)
            changed = deepcopy(report)
            changed["offers"][next(iter(offers))][0] = "open"
            with self.assertRaises(ValueError):
                proof.verify_inputs(name, 0, changed)
