"""Checks for the four response measures options and the separate general call."""

import json
import os
from pathlib import Path
import subprocess
import tempfile
import unittest
from unittest.mock import patch

import check as c
import drafts
import replay


class TextTests(unittest.TestCase):
    def test_option_intersections(self):
        views, submit, committee, products, *_ = c.FEATURES
        self.assertEqual(c.common(set()), [])
        self.assertEqual(c.common({1, 2, 3, 4}), [])
        self.assertEqual(c.common({1, 2, 3}), [views])
        self.assertEqual(c.common({1, 2}), [views, committee, products])
        self.assertEqual(c.common({1, 3}), [views])
        self.assertEqual(c.common({2, 3}), [views, submit])

    def test_earliest_deadline_only_when_all_invite_views(self):
        for kept in c.subsets(c.KEEP):
            day = c.ready_by(kept)
            if not kept or 4 in kept:
                self.assertIsNone(day)
            else:
                self.assertEqual(day.isoformat(), "2027-01-31" if 1 in kept else "2027-02-28")

    def test_option_numbers_can_repeat_only_across_options(self):
        a, b = "Option 1:\n12. foo\n", "Option 2.\n12. bar\n13. example\n"
        parts = drafts.parse(a + b + "Option 4: No text\n16. shared")
        self.assertEqual(parts[1]["12"], "foo")
        self.assertEqual(parts[2]["12"], "bar")
        self.assertEqual(parts[0], {"16": "shared"})
        self.assertFalse(parts[4])
        with self.assertRaisesRegex(ValueError, "Duplicate paragraph"):
            drafts.parse(a + "12. repeat")

    def test_refuse_other_editions_before_extraction(self):
        with tempfile.TemporaryDirectory() as name:
            pdf = Path(name) / "rm19.pdf"
            pdf.write_bytes(b"not this edition")
            with self.assertRaisesRegex(ValueError, "Check the version"):
                drafts.read(pdf)

    def test_bad_binary_override_never_falls_back(self):
        with tempfile.TemporaryDirectory() as name:
            path = Path(name) / "absent"
            with patch.dict(os.environ, FACTGRAPH_REHEARSAL_GRAPH=str(path)):
                with self.assertRaises(FileNotFoundError):
                    c.find_runner()


class GraphTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.runner = c.find_runner()

    def test_draft_only_vs_all_sources(self):
        narrow = c.read(self.runner, set(c.KEEP), {c.DRAFT, c.PROPOSAL})
        self.assertEqual(narrow[c.TIMING], "Supported")
        self.assertEqual(narrow[c.ADOPTED], "Open")
        self.assertEqual(narrow[c.GENERAL], "Open")
        full = c.read(self.runner, set(c.KEEP), set(c.BASIS))
        self.assertEqual(full[c.ADOPTED], "Refuted")
        self.assertEqual(full[c.GENERAL], "Supported")
        self.assertNotIn("Active", full.values())

    def test_removing_the_call_loses_the_date_even_with_the_same_proposed_date(self):
        result = c.read(self.runner, {2, 3}, set(c.BASIS) - {c.CALL})
        self.assertEqual(result[c.GENERAL], "Open")
        self.assertEqual(result[c.TOPIC], "Supported")
        self.assertEqual(c.ready_by({2, 3}), c.FEB)

    def test_permitted_is_different_from_requested(self):
        past = c.read(self.runner, {4}, set(c.BASIS) - {c.JULY})
        self.assertEqual(past[c.PERMITTED], "Supported")
        self.assertEqual(past[c.TOPIC], "Open")
        self.assertEqual(past[c.GENERAL], "Open")
        reports = c.read(self.runner, {4}, {c.JULY, c.CALL})
        self.assertEqual(reports[c.PERMITTED], "Open")
        self.assertEqual(reports[c.GENERAL], "Supported")

    def test_the_call_and_question_are_both_needed(self):
        cmd = [self.runner, c.GRAPH, "--missing", c.GENERAL, "--json"]
        for source in (c.CALL, c.DECISION, c.JULY):
            cmd += ["--without", source, "--allow", source]
        result = json.loads(subprocess.check_output(cmd))
        routes = {frozenset(x["observations"]) for x in result["support"]["additions"]}
        self.assertEqual(routes, {frozenset({c.CALL, c.JULY})})

    def test_replay_of_the_shortcut_covers_only_one_of_eight_cases(self):
        result = replay.compare(self.runner)
        self.assertIn("Replay", result["replay"])
        report = result["comparison"]
        self.assertEqual(report["target"], c.GENERAL)
        self.assertEqual((report["before"], report["after"]), ("supported", "supported"))
        self.assertEqual(report["differences"], [dict(
            without=[c.JULY], keep=sorted([c.DECISION, c.CALL]), fixed_witness=[],
            before="supported", after="open", side=c.GENERAL, survives="before",
        )])
        with tempfile.TemporaryDirectory() as tmp:
            shortcut = Path(tmp) / "shortcut.graph"
            shortcut.write_text(c.GRAPH.read_text() + "\n" + replay.RULE + "\n")
            for basis in c.subsets(replay.SOURCES):
                statuses = []
                for file in (shortcut, c.GRAPH):
                    cmd = [self.runner, file, "--missing", c.GENERAL, "--json"]
                    for source in set(replay.SOURCES) - basis:
                        cmd.extend(["--without", source])
                    statuses.append(json.loads(subprocess.check_output(cmd))["status"])
                self.assertEqual(statuses[0] != statuses[1], basis == {c.DECISION, c.CALL})

    def test_compare_grants_only_explicit_assumptions(self):
        cmd = [self.runner, c.GRAPH, "--compare", c.GRAPH, c.ADOPTED]
        ungranted = json.loads(subprocess.check_output(cmd + ["--json"]))
        self.assertEqual(ungranted["before"], "open")
        self.assertEqual(ungranted["differences"], [])
        grant = ["--grant", c.RELY, "--vary", c.RELY]
        granted = json.loads(subprocess.check_output(cmd + grant + ["--json"]))
        self.assertEqual(granted["before"], "refuted")
        text = subprocess.check_output(cmd + grant, text=True)
        self.assertIn("Initially Refuted / Refuted", text)
        for extra in (["--missing", c.ADOPTED], ["--without", c.RELY], ["--grant", c.DECISION],
                      ["--vary", c.RELY], ["--vary", c.ADOPTED], ["--vary"], ["--grant"]):
            self.assertNotEqual(subprocess.run(cmd + extra, capture_output=True).returncode, 0)

    def test_all_2048_views(self):
        self.assertEqual(c.verify(self.runner), 2048)
