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
MATCH = "We checked the current worksheet against the current Python recount"
INPUTS = "We accept the transcription of the VITALITY rule and the released inputs"
FORMAL = "Lean checked 65 as the maximum for the supplied numbers"
MARKED = "The marked example uses the counts read from Table 23"
BOUND = "The counts alone permit at most 65 people to need several marked regions"
POPULATION = "The activation percentages refer to the same 73 participants"
CALCULATOR = "The calculator passed the input and output comparison"
EXACT = "Lean proves every extra count through 65 for the supplied numbers"
GENERATED = "The generator passed the recount of all 66 examples"
COUNTS = "The 17 marked rows in the CSV allow every extra count from 0 to 65"
LINKED = "The displayed limit of 65 has a checked route to the study and proof"
OBSERVED = "Exactly 65 participants needed several marked regions"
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

    def test_each_recount_can_stand_without_the_comparison(self):
        readout = "Calc displayed the four totals and the split of 218"
        python = "Python matched the four totals and the split of 218"
        cross = "The worksheet comparison matched the readout and all 16 calculated columns"
        self.assertEqual(p.check(MATCH)["status"], "supported")
        transfer = "All 74138 copied cells matched the pinned source"
        for leaf in (premise("python"), premise("workbook"), premise("transfer"),
                     transfer, readout, python, cross):
            self.assertEqual(p.check(SPLIT, [leaf])["status"], "supported")
            self.assertEqual(ways(p.check(MATCH, [leaf])), {frozenset([leaf])})
        self.assertEqual(ways(p.check(SPLIT, [readout, python, cross])),
                         {frozenset([readout]), frozenset([python])})
        self.assertEqual(ways(p.check(SPLIT, [transfer, python])),
                         {frozenset([transfer]), frozenset([python])})
        self.assertEqual(p.check(MATCH, [INPUTS])["status"], "supported")

    def test_which_part_of_the_65_claim_would_we_have_to_recheck(self):
        # Compare simulated edits to an intact snapshot. An unrelated stale
        # receipt in the checkout should not change this historical exercise.
        for key, targets in [
                (None, set()),
                ("docs/overlap/limits.js", {CALCULATOR, LINKED}),
                ("proof/Overlap.lean", {FORMAL, MARKED, BOUND, LINKED}),
                ("experiments/030-overlap/counts.csv", {MARKED, BOUND, CALCULATOR, LINKED}),
                ("experiments/030-overlap/study.py", {MARKED, BOUND, LINKED}),
                (POPULATION, {BOUND, LINKED})]:
            with self.subTest(key=key):
                if key == POPULATION:
                    absent = [POPULATION]
                else:
                    absent = [v["premise"] for v in p.FILES.values() if key in v["files"]]
                for claim in [FORMAL, MARKED, BOUND, CALCULATOR, LINKED]:
                    expected = "open" if claim in targets else "supported"
                    self.assertEqual(p.check(claim, absent)["status"], expected, claim)
                self.assertEqual(p.check(OBSERVED, absent)["status"], "open")
                if absent:
                    needed = {premise(k) for k in ("source", "marked", "overlap", "calculator")}
                    repairs = set(absent) & (needed | {POPULATION})
                    self.assertEqual(ways(p.check(LINKED, absent)), {frozenset(repairs)})

    def test_both_routes_to_every_interior_count(self):
        for key, lost in [
                ("docs/overlap/lab.js", {LINKED}),
                ("docs/overlap/examples.js", {GENERATED, LINKED}),
                ("experiments/030-overlap/overlap.test.js", {GENERATED}),
                ("proof/Gaps.lean", {EXACT}),
                ("proof/Overlap.lean", {EXACT, LINKED}),
                ("experiments/030-overlap/counts.csv", {GENERATED, COUNTS, LINKED})]:
            with self.subTest(key=key):
                absent = [v["premise"] for v in p.FILES.values() if key in v["files"]]
                for target in [EXACT, GENERATED, COUNTS, LINKED]:
                    expected = "open" if target in lost else "supported"
                    self.assertEqual(p.check(target, absent)["status"], expected, target)
                self.assertEqual(p.check(OBSERVED, absent)["status"], "open")

        # Dropping the population assumption does not change which synthetic
        # records exist. Editing the CSV disables both routes to that claim.
        self.assertEqual(p.check(COUNTS, [POPULATION])["status"], "supported")
        for other in ("gaps", "marked", "overlap"):
            lost = [premise("records"), premise(other)]
            self.assertEqual(ways(p.check(COUNTS, lost)), {frozenset([x]) for x in lost})
        all_lost = [premise(k) for k in ("records", "marked", "gaps")]
        self.assertEqual(ways(p.check(COUNTS, all_lost)),
                         {frozenset([premise("records")]),
                          frozenset([premise("marked"), premise("gaps")])})

    def test_the_guarantee_survives_losing_the_model(self):
        ordering = "Each region uses one ordering across all four categories"
        shuffles = "Each column in the shuffle gets an independent uniform draw"
        groups = "The two signs refer to the same 73 people in all four categories"
        orders = "The two orders are independent uniform permutations"
        transfer = "At most one hit moves within one column of an ordered assignment"
        formal = "The formal headcount range for at least two categories is 6 through 53"
        interval = "The eight counts in Table 23 allow exactly 6 through 53 people to repeat"
        examples = "The generator exhibited every count from 6 through 53 in the CSV"
        identical = "The two groups of 27 must coincide under a strict order in their region"
        exact = "The exact match question can imitate the headcount for the two controls"
        tolerant = "The question about 26 works for a specified model with one transfer allowed"
        for lost, expected in [
                ([], set()),
                ([ordering], {identical, exact}),
                ([orders], {exact}),
                ([transfer], {tolerant}),
                ([shuffles], {exact, tolerant}),
                ([groups], {interval, identical, exact, tolerant}),
                ([premise("source")], {interval, identical, exact, tolerant}),
                ([premise("threshold")], {formal, interval}),
                ([premise("synthetic")], {interval, examples}),
                ([premise("shuffle")], {exact, tolerant})]:
            with self.subTest(lost=lost):
                for target in [formal, interval, examples, identical, exact, tolerant]:
                    want = "open" if target in expected else "supported"
                    self.assertEqual(p.check(target, lost)["status"], want, target)
                for observed in ["The two groups of 27 in the study were identical",
                                 "Exactly six participants had repeated pairs"]:
                    self.assertEqual(p.check(observed, lost)["status"], "open")
        lost = [groups, ordering, transfer, shuffles, orders]
        self.assertEqual(ways(p.check(exact, lost)),
                         {frozenset([groups, ordering, shuffles, orders])})
        self.assertEqual(ways(p.check(tolerant, lost)),
                         {frozenset([groups, transfer, shuffles])})
        self.assertEqual(ways(p.check(interval, lost)), {frozenset([groups])})

    def test_a_proof_match_is_separate_from_a_build_test(self):
        preview = "The current Makefile has a verify preview that includes the study commands"
        tested = "The study target passed on these files and rejected the false equality"
        interval = "The formal headcount range for at least two categories is 6 through 53"
        full = "The eight counts in Table 23 allow exactly 6 through 53 people to repeat"
        failed = "Appending zero equals one to Gaps made Lean fail and Make return 2"
        for path, reopened in [
                ("Makefile", {preview, tested}),
                ("proof/Gaps.lean", {tested, EXACT}),
                ("proof/Overlap.lean", {tested, EXACT}),
                ("proof/Headcounts.lean", {tested, interval, full}),
                ("experiments/004-cyrus/lean-toolchain", {tested, EXACT, interval, full}),
                ("experiments/030-overlap/test_repeat.py", {tested, full}),
                ("experiments/030-overlap/gaps.py", {tested}),
                (None, set())]:
            absent = [v["premise"] for v in p.FILES.values() if path in v["files"]]
            for target in (preview, tested, EXACT, interval, full):
                with self.subTest(path=path, target=target):
                    expected = "open" if target in reopened else "supported"
                    self.assertEqual(p.check(target, absent)["status"], expected)

        # Knowing what the preview printed doesn't tell us the exit code.
        self.assertEqual(p.check(preview, [failed])["status"], "supported")
        self.assertEqual(ways(p.check(tested, [failed])), {frozenset([failed])})
        lost = [premise("gaps"), premise("instructions")]
        self.assertEqual(ways(p.check(tested, lost)), {frozenset(lost)})
        self.assertEqual(ways(p.check(EXACT, lost)), {frozenset([premise("gaps")])})

    def test_bound_and_display_have_different_dependencies(self):
        examples = "The linked examples passed the check for all 1241 settings in the CSV"
        display = "The linked controls passed the browser checks"
        path = "The controls have a checked path to the counts in Table 23"
        for name, expected in [
                ("docs/blog/the-same-27/groups.js", {display, path}),
                ("docs/blog/the-same-27/pairs.js", {examples, display, path}),
                ("experiments/030-overlap/counts.csv", {examples, display, path}),
                ("experiments/030-overlap/linked.test.js", {examples, path}),
                ("experiments/030-overlap/check_linked.cjs", {display, path}),
                ("experiments/030-overlap/study.py", {path}),
                ("experiments/030-overlap/shuffle.py", set()),
                ("proof/Headcounts.lean", set())]:
            with self.subTest(edit=name):
                missing = [group["premise"] for group in p.FILES.values() if name in group["files"]]
                self.assertTrue(missing)
                for claim in [examples, display, path]:
                    self.assertEqual(p.check(claim, missing)["status"],
                                     "open" if claim in expected else "supported")
        self.assertEqual(p.check(path)["status"], "supported")

    def test_which_interview_argument_can_a_reader_still_use(self):
        shared = "We checked what counts as a verdict"
        counts = "We checked the detection bound for integer weights"
        amounts = "We checked the three error terms for real weights"
        both = "The three interview promises are incompatible in the stated model"
        real = "An interview established that someone gives relief absolute priority"
        by_counts = "Accept the deduction using integer weights"
        by_amounts = "Accept the deduction using real weights"
        all_checks = {shared, counts, amounts, both}
        # Different receipts from the same file are different uses of that file.
        for file, lost in [
                ("proof/Interview.lean", all_checks),
                ("proof/InterviewRun.lean", all_checks),
                ("experiments/004-cyrus/lean-toolchain", all_checks),
                ("proof/InterviewCounts.lean", {counts}),
                ("proof/InterviewAmounts.lean", {amounts}),
                ("research/rounds/011/common.md", {both})]:
            with self.subTest(file=file):
                absent = [v["premise"] for v in p.FILES.values() if file in v["files"]]
                self.assertTrue(absent)
                for claim in all_checks:
                    self.assertEqual(p.check(claim, absent)["status"],
                                     "open" if claim in lost else "supported", claim)
        self.assertEqual(p.check(real)["status"], "open")
        for declined in (by_counts, by_amounts):
            self.assertEqual(p.check(both, [declined])["status"], "supported")
        self.assertEqual(ways(p.check(both, [by_counts, by_amounts])),
                         {frozenset([by_counts]), frozenset([by_amounts])})
        # One missing file and one rejected deduction on the other route.
        # Rerunning a proof cannot establish that the deduction is sound.
        absent = [premise("whole"), by_amounts, premise("interview")]
        self.assertEqual(ways(p.check(both, absent)),
                         {frozenset([premise("interview"), premise("whole")]),
                          frozenset([premise("interview"), by_amounts])})

    def test_what_the_reader_shows_and_what_the_engine_returns(self):
        # A visitor can set aside the same evidence on a much smaller page.
        excerpt = p.ROOT / "docs/try/checks.graph"
        self.assertIn(excerpt.read_text(), p.GRAPH.read_text())
        verdict = "We checked the original verdict at every setting"
        reasons = "We checked the reasons shown in both van arguments"
        native = "We compared both van arguments with the Rust reader"
        decision = "An outside reader used the van example to change a decision"
        for path, lost in [
            ("docs/try/app.js", {reasons}),
            ("experiments/032-reader/browser.cjs", {reasons}),
            ("experiments/032-reader/reader.test.js", set()),
            ("src/document.rs", {native}),
            ("examples/rehearsal_graph.rs", {native}),
            ("docs/try/reader.wasm", {verdict, reasons, native}),
            ("docs/try/depot.graph", {verdict, reasons, native}),
        ]:
            with self.subTest(edit=path):
                missing = [v["premise"] for v in p.FILES.values() if path in v["files"]]
                self.assertTrue(missing)
                for claim in [verdict, reasons, native, decision]:
                    result = p.check(claim, missing, graph=excerpt)
                    # Only the full graph echoes unrelated assumptions.
                    full = p.check(claim, missing)
                    self.assertEqual(result["view"], [])
                    self.assertEqual(result, {**full, "view": []})
                    self.assertEqual(result["status"],
                                     "open" if claim in lost or claim == decision else "supported")
        direct, display, common = map(premise, ["reader_math", "reader_page", "reader_web"])
        self.assertEqual(ways(p.check(verdict, [common, direct, display])),
                         {frozenset([common, direct]), frozenset([common, display])})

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
