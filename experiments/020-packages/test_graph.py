"""Read the program's evidence and compare it with the independent table."""

from copy import deepcopy
from itertools import product
import unittest

from prove import FIELDS, RULING, generate, read_report
import table


WHO = {"Peer": "A", "Late": "A", "Mandate": "B", "Early": "B", "Scrutiny": "C",
       "Ban": "D", "Note": "D", "Summary": "D"}
PROMISES = {p + "’s promise" for p in table.PARTIES}


def decode(row):
    def option(name):
        return "included" if row[name] else "omitted"

    return dict(M=row["audit"], Q=option("summary"), R=option("joint"), V=option("peer"),
                D="omitted" if row["deadline"] is None else f"Day {row['deadline']}")


def status(case, present):
    if not case["blank"]:
        present = present | {RULING}
    yes = any(set(route) <= present for route in case["pass_premises"])
    no = any(set(route) <= present for route in case["block_premises"])
    if yes and no:
        raise AssertionError("a draft passes and every draft fails")
    return "supported" if yes else "refuted" if no else "open"


class Graph(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.data = read_report()

    def test_every_delegation_on_every_text(self):
        menu = [decode(t) for t in self.data["menu"]]
        self.assertCountEqual(menu, table.coherent_menu())
        for run in self.data["cases"]:
            mode = "allowed" if run["notes"] else "unavailable"
            for t, rules in zip(menu, run["refusals"], strict=True):
                parties = {p[0] for p in table.PARTIES if not table.party_passes(p, t, mode)}
                self.assertEqual(parties, {WHO[r] for r in rules}, t)
            for case in run["cases"]:
                ordinary = table.summary(case["blank"])["by_reservation"][mode]
                self.assertEqual(case["full"], "supported" if ordinary["surviving_count"] else "refuted")
                paths = [{WHO[r] for r in path if r != RULING} for path in case["block_premises"]]
                minimal = [p for p in paths if not any(q < p for q in paths)]
                self.assertCountEqual(minimal, [{p[0] for p in group}
                                                for group in ordinary["minimal_blocking_groups"]])

    def test_status_and_the_chair(self):
        for run in self.data["cases"]:
            for case in run["cases"]:
                all_leaves = PROMISES | set(FIELDS)
                self.assertEqual(case["full"], status(case, all_leaves))
                self.assertEqual(case["without_scrutiny"], status(case, all_leaves - {"Scrutiny"}))
                self.assertEqual(case["without_corva_record"],
                                 status(case, all_leaves - {"Scrutiny", "Corva’s promise"}))
                self.assertEqual(case["refusals_only"], "open" if run["notes"] else "refuted")
                self.assertEqual(case["without_corva_record"],
                                 "open" if run["notes"] or case["blank"] else "refuted")
                if run["notes"]:
                    self.assertEqual(list(map(set, case["pass_premises"])), [PROMISES])
                else:
                    self.assertEqual(case["pass_premises"], [])
        _, unavailable = self.data["cases"]
        loose, strict = unavailable["cases"]
        four = {"Peer", "Mandate", "Scrutiny", "Note"}
        self.assertEqual(list(map(set, loose["block_premises"])), [four])
        self.assertCountEqual(list(map(set, strict["block_premises"])),
                              [four, set(FIELDS) - {"Scrutiny"} | {RULING}])

    def test_every_subset_of_refusals(self):
        # Compare all 256 subsets with a direct test on every draft. For
        # the version comparison, leave the four promises in place.
        for run in self.data["cases"]:
            changes = run["change"]["differences"]
            self.assertEqual(len(changes), 0 if run["notes"] else 1)
            for diff in changes:
                self.assertEqual(diff["without"], ["Scrutiny"])
                self.assertEqual(set(diff["keep"]), set(FIELDS) - {"Scrutiny"})
                self.assertEqual(diff["fixed_witness"], [RULING])
                self.assertEqual((diff["before"], diff["after"]), ("open", "refuted"))
            for flags in product((True, False), repeat=len(FIELDS)):
                present = {r for r, keep in zip(FIELDS, flags) if keep}
                verdicts = []
                for case in run["cases"]:
                    rows = [row for t, row in zip(self.data["menu"], run["refusals"])
                            if case["blank"] or any(v != "omitted" for v in decode(t).values())]
                    blocked = all(present.intersection(row) for row in rows)
                    self.assertEqual(status(case, present), "refuted" if blocked else "open")
                    verdicts.append(status(case, present | PROMISES))
                differs = any(present.isdisjoint(d["without"]) and set(d["keep"]) <= present for d in changes)
                self.assertEqual(verdicts[0] != verdicts[1], differs)

    def test_proof_inputs(self):
        generate(self.data)
        for change in ("chair", "duplicate", "unknown", "missing"):
            data = deepcopy(self.data)
            paths = data["cases"][1]["cases"][1]["block_premises"]
            if change == "chair":
                next(p for p in paths if RULING in p).remove(RULING)
            if change == "duplicate":
                paths.append(paths[0])
            if change == "unknown":
                paths[0].append("something else")
            if change == "missing":
                data["menu"].pop()
            with self.assertRaises(ValueError):
                generate(data)
