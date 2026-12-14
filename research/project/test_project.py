"""Run with the rehearsal_graph example built, or use make research."""

from hashlib import sha256
from pathlib import Path
from tempfile import TemporaryDirectory
import unittest
from unittest.mock import patch

import check_project as p

PROVED = "Lean checked the answers produced by this code"
PAGE = "The page has a checked path from Lean to the browser"
BROWSER = "This page passed the browser comparison"
CSS = "These CSS rules match the Rust answers"
SPLIT = "A checked route to the split of 218 remains"
INPUTS = "We accept the transcription of the VITALITY rule and the released inputs"
SUGGESTION = "A public suggestion influenced the reading list"
CREDIT = "The reply credits this suggestion for the wiki edit"
INTEREST = "We recorded public interest before the invitation"
STARS = "Three retained stars at the December snapshot"
TRY = "An outside reader reported trying a 2026 result"
USE = "An outside reader used a 2026 result to change a decision"
HELP = "The change helped the people affected"


def premise(key):
    return p.FILES[key]["premise"]


def ways(report):
    return {frozenset(opt["assumptions"] + opt["observations"])
            for opt in report["support"]["additions"]}


class History(unittest.TestCase):
    def test_inputs_have_observations(self):
        text = p.GRAPH.read_text()
        for receipt in p.FILES.values():
            self.assertIn("observation | " + receipt["premise"] + "\n", text)
            self.assertRegex(receipt["revision"], "^[0-9a-f]{40}$")
            self.assertTrue(receipt["files"])
            for digest in receipt["files"].values():
                self.assertRegex(digest, "^[0-9a-f]{64}$")
        # File edits may legitimately make a previous check inapplicable.
        # Compare current bytes in the CLI, not as a condition for merging.

    def test_changed_and_absent_files(self):
        with TemporaryDirectory() as d:
            root = Path(d)
            path = root / "data"
            one = {"premise": "a match", "files": {"data": sha256(b"ok").hexdigest()}}
            with patch.object(p, "FILES", {"one": one}):
                missing = {"a match": ["data"]}
                self.assertEqual(p.compare(root), missing)
                path.write_bytes(b"ok")
                self.assertEqual(p.compare(root), {})
                self.assertEqual(p.compare(root, ["data"]), missing)
                self.assertEqual(path.read_bytes(), b"ok")
                path.write_bytes(b"no")
                self.assertEqual(p.compare(root), missing)
                with self.assertRaises(ValueError):
                    p.compare(root, ["untracked"])

    def test_proof_and_browser_have_different_dependencies(self):
        self.assertEqual(p.check(PAGE)["status"], "supported")
        self.assertEqual(p.check(BROWSER, [premise("proof")])["status"], "supported")
        self.assertEqual(p.check(PAGE, [premise("proof")])["status"], "open")
        removed = [premise("browser"), premise("comparison")]
        self.assertEqual(p.check(PROVED, removed)["status"], "supported")
        for target in [BROWSER, CSS, PAGE]:
            self.assertEqual(p.check(target, removed)["status"], "open")
        self.assertEqual(ways(p.check(PAGE, removed)), {frozenset(removed)})
        for key in ("browser", "comparison"):
            self.assertIn("docs/check/rules.css", p.FILES[key]["files"])

    def test_two_recounts_and_one_shared_assumption(self):
        a, b = premise("python"), premise("workbook")
        for loss in [a, b]:
            self.assertEqual(p.check(SPLIT, [loss])["status"], "supported")
        self.assertEqual(ways(p.check(SPLIT, [a, b])), {frozenset([a]), frozenset([b])})
        self.assertEqual(ways(p.check(SPLIT, [INPUTS])), {frozenset([INPUTS])})
        both = p.check(SPLIT, [a, b, INPUTS])
        self.assertEqual(ways(both), {frozenset([a, INPUTS]), frozenset([b, INPUTS])})

    def test_interest_does_not_establish_reuse(self):
        self.assertEqual(p.check(INTEREST, [STARS])["status"], "supported")
        self.assertEqual(p.check(SUGGESTION)["status"], "supported")
        self.assertEqual(p.check(SUGGESTION, [CREDIT])["status"], "open")
        for target in (TRY, USE, HELP):
            for absent in ([], [STARS, CREDIT]):
                self.assertEqual(p.check(target, absent)["status"], "open")

    def test_hypothetical_use_without_attention_or_a_benefit_claim(self):
        with TemporaryDirectory() as d:
            graph = Path(d) / "fiction.graph"
            graph.write_text(p.GRAPH.read_text() + f"""
observation | A hypothetical reader used the worksheet
observation | The hypothetical reader names a changed decision
assumption | Accept this hypothetical report
support | {TRY} | A hypothetical reader used the worksheet
support | A report identifies a decision changed by the result | The hypothetical reader names a changed decision
support | We accept the account of that decision | Accept this hypothetical report
""")
            no_interest = [STARS, "Issue 2 mentioned four projects"]
            self.assertEqual(p.check(INTEREST, no_interest, graph)["status"], "open")
            self.assertEqual(p.check(USE, no_interest, graph)["status"], "supported")
            self.assertEqual(p.check(HELP, no_interest, graph)["status"], "open")
            lost = ["Accept this hypothetical report"]
            self.assertEqual(p.check(TRY, lost, graph)["status"], "supported")
            self.assertEqual(p.check(USE, lost, graph)["status"], "open")


if __name__ == "__main__":
    unittest.main()
