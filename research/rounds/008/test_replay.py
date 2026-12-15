"""Tests of the message match and of what each shorter record loses."""

import json
import os
from pathlib import Path
import subprocess
from tempfile import TemporaryDirectory
import unittest
from itertools import combinations
from operator import itemgetter

from replay import ALLOW, HERE, KINDS, classify, count, events, load, origin, required

ROWS = load()


def by_number(key):
    return next(pair for pair in ROWS if pair[0][1] == key)


class Records(unittest.TestCase):
    def test_samples(self):
        for name, expected in [
            ("first", ((1, 8, 45), (54, 45, 49, 50), (50, 43, 46, 46), [])),
            ("second", ((0, 24, 85), (109, 85, 100, 102), (99, 80, 93, 95), ["439702", "437257"])),
        ]:
            dates, votes, changes, losses = count(pair for pair in ROWS if pair[0][0] == name)
            self.assertEqual(dates["later", False] + dates["tie", True] + dates["earlier", True], 0)
            totals = itemgetter("listed", "current", "whole", "last")
            self.assertEqual(
                (
                    (dates["earlier", False], dates["tie", False], dates["later", True]),
                    totals(votes),
                    totals(changes),
                    losses,
                ),
                expected,
            )

    def test_there_can_be_no_entry(self):
        self.assertEqual(by_number("76022")[1], [])
        self.assertIsNone(required([], [], 1))
        self.assertEqual(required([], [1], 1), set())

    def test_the_date_cannot_choose_the_patch(self):
        t = "2024-01-01T01:00:00"
        # A new vote dated at upload would defeat the predicted shortcut.
        self.assertEqual(classify(2, t, t, 2, ["REWORK"])[0], "tie")
        self.assertIn("current", classify(2, t, t, 2, ["REWORK"])[1])
        self.assertNotIn("current", classify(2, t, t, 1, ["REWORK"])[1])

    def test_change_the_middle_and_keep_the_last_step(self):
        row, entries = by_number("439702")
        newer = row.copy()
        steps = row[5].split()
        self.assertEqual(steps[-3:], ["NO_CODE_CHANGE", "REWORK", "NO_CODE_CHANGE"])
        steps[-2] = "TRIVIAL_REBASE"
        newer[5] = " ".join(steps)
        self.assertEqual(count([(row, entries)])[3], ["439702"])
        self.assertEqual(count([(newer, entries)])[3], [])

    def test_another_voter_can_keep_the_change(self):
        _, votes, changes, lost = count([by_number("444381")])
        self.assertEqual((votes["whole"], votes["last"]), (1, 2))
        self.assertEqual((changes["whole"], changes["last"], lost), (1, 1, []))

    def test_only_the_last_action_before_submission_by_the_same_person(self):
        stamp = "2024-11-01 13:42:13.000000000"
        submitted = "2024-11-01T13:42:14"
        action = dict(
            _revision_number=3,
            author={"_account_id": 7},
            date=stamp,
            message="Patch Set 3: Code-Review+2",
        )
        earlier = dict(action, _revision_number=2, date=stamp.replace(":13.", ":12."))
        other = dict(action, author={"_account_id": 8})
        later = dict(
            action, date=stamp.replace(":13.", ":15."), message="Patch Set 3: -Code-Review"
        )
        quoted = dict(action, message="Patch Set 3: Verified+1\n\nCode-Review+2")
        extra = [other, earlier, later, quoted]
        for records in ([action], [action] + extra, extra[::-1] + [action]):
            self.assertEqual(
                origin(7, list(events(records)), submitted), ("2024-11-01T13:42:13", "3")
            )
        for records in (
            [other],
            [action, action],
            [action, dict(later, date=stamp)],
            [earlier, dict(later, date=stamp)],
            [dict(action, _revision_number=None)],
        ):
            with self.assertRaises(ValueError):
                origin(7, list(events(records)), submitted)

    def test_all_common_policies_and_quorums(self):
        policies = [set(s) for k in range(len(KINDS) + 1) for s in combinations(KINDS, k)]
        self.assertIn(ALLOW, policies)
        for row, entries in ROWS:
            steps = row[5].split()
            patches = [int(v[3]) for v in entries]
            for q in range(1, len(patches) + 2):
                need = required(steps, patches, q)
                for allow in policies:
                    # Independent chronological count. Reset before adding votes on a new patch.
                    n = patches.count(1)
                    for i, step in enumerate(steps, start=2):
                        if step not in allow:
                            n = 0
                        n += patches.count(i)
                    self.assertEqual(need is not None and need <= allow, n >= q, (row, q, allow))

    def test_missing_step_isnt_a_permission(self):
        with self.assertRaises(ValueError):
            classify(3, "a", "a", 1, ["TRIVIAL_REBASE"])
        with self.assertRaises(ValueError):
            classify(2, "a", "a", 1, ["UNKNOWN"])

    def test_the_short_record_loses_multiplicity(self):
        for number, length in (("438601", 1), ("437821", 2)):
            row, entries = by_number(number)
            steps = row[5].split()
            self.assertEqual(steps, ["NO_CODE_CHANGE"] * length)
            patches = [int(v[3]) for v in entries]
            self.assertEqual(patches, [1, 1])
            self.assertEqual(required(steps, patches, 2), {"NO_CODE_CHANGE"})


class Graph(unittest.TestCase):
    def test_the_middle_step_matters_to_only_one_rule(self):
        row, entries = by_number("439702")
        self.assertEqual([v[3] for v in entries], ["12"])
        self.assertEqual(row[4], "15")
        graph = HERE / "439702.graph"
        text = graph.read_text()
        for i, kind in enumerate(row[5].split()[-3:], start=13):
            self.assertIn(f"observation | Set {i} is {kind}\n", text)
        runner = os.environ.get("FACTGRAPH_REHEARSAL_GRAPH") or (
            HERE.parents[2] / "target/release/examples/rehearsal_graph"
        )
        whole = "A listed vote qualifies under the whole path rule"
        last = "A listed vote passes the last step test"
        copied = "Gerrit recorded a copy on the last upload"

        def statuses(path, *absent):
            args = [runner, path, "--reading-json"]
            for name in absent:
                args.extend(["--without", name])
            answer = json.loads(subprocess.check_output(args))
            actual = {r["name"]: r["status"] for r in answer["snapshot"]["claims"]}
            return actual[whole], actual[last], actual[copied]

        require = "Require a new vote after REWORK"
        self.assertEqual(statuses(graph), ("refuted", "supported", "supported"))
        for missing in (require, "Set 14 is REWORK"):
            self.assertEqual(statuses(graph, missing), ("open", "supported", "supported"))
        self.assertEqual(
            statuses(graph, "The upload of set 15 records a copied +2"),
            ("refuted", "supported", "open"),
        )
        with TemporaryDirectory() as d:
            allow = Path(d) / "both.graph"
            allow.write_text(text.replace("without | Carry through REWORK", ""))
            self.assertEqual(statuses(allow), ("contested", "supported", "supported"))
            self.assertEqual(statuses(allow, require), ("supported", "supported", "supported"))
            self.assertEqual(
                statuses(allow, require, "Set 13 is NO_CODE_CHANGE"),
                ("open", "supported", "supported"),
            )
