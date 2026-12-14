"""Check the reconstruction, the Rust graph, and the limits of the triple test."""

from collections import Counter, defaultdict
from fractions import Fraction
from itertools import combinations
import json
from pathlib import Path
import os
import re
import subprocess
import unittest

from reconstruct import PAIRS, audit, catalogue, census, counts, groups, reconstruct, separating_triples

ROOT = Path(__file__).resolve().parents[2]
TARGET = Path(os.environ.get("CARGO_TARGET_DIR", ROOT / "target"))
EXAMPLE = Path(os.environ.get("FACTGRAPH_SHARED", TARGET / "release/examples/shared"))


def all_small_layouts():
    """Independently enumerate multisets of inputs, ignoring observed overlaps."""
    options = [c for n in range(1, 5) for c in combinations(range(1, 5), n)]

    def extend(remaining, start):
        if not any(remaining):
            yield ()
            return
        for k in range(start, len(options)):
            g = options[k]
            if all(remaining[j-1] for j in g):
                rest = tuple(r - int(i in g) for i, r in enumerate(remaining, 1))
                for tail in extend(rest, k):
                    yield (g,) + tail

    for layout in extend((3,) * 4, 0):
        yield tuple(sorted(layout))


def losing_sets(paths):
    """Try all 4,096 sets of failed letters. A check survives if untouched."""
    for size in range(13):
        for broken in combinations("ABCDEFGHIJKL", size):
            if all(set(path).intersection(broken) for path in paths):
                yield "".join(broken)


def failure(counts, q):
    """All inputs other than F fail independently with probability 1/2."""
    return ((1-q) * counts[0] + q * counts[1]) / 2048


class Reconstruction(unittest.TestCase):
    def test_against_all_862_small_layouts_including_repeated_groups(self):
        index = defaultdict(set)
        for layout in all_small_layouts():
            seen = counts(layout)
            index[(frozenset(seen), False)].add(layout)
            if all(n == 1 for n in seen.values()):
                index[(frozenset(seen), True)].add(layout)
        edges = list(combinations(range(1, 5), 2))
        self.assertEqual(sum(len(v) for (pairs, exact), v in index.items() if not exact), 862)
        for n in range(7):
            for pairs in combinations(edges, n):
                for exact in [False, True]:
                    key = (frozenset(pairs), exact)
                    self.assertCountEqual(reconstruct(4, key[0], exact), index[key])

    def test_identify_layouts_without_assuming_number_of_inputs(self):
        self.assertEqual(len(PAIRS), 36)
        self.assertEqual(set(census(True)), {"X", "Y"})
        self.assertEqual(set(census(False)), {"X", "Y", "U", "V"})
        for name, paths in catalogue().items():
            self.assertEqual(len(paths), 12)
            self.assertTrue(all(len(set(p)) == len(p) == 3 for p in paths))
            self.assertEqual(set("".join(paths)), set("ABCDEFGHIJKL"))
            seen = counts(groups(paths))
            self.assertEqual(set(seen), PAIRS)
            if name in ("X", "Y"):
                self.assertEqual(set(seen.values()), {1})
                self.assertEqual(set(map(len, groups(paths))), {3})
            else:
                self.assertEqual(Counter(seen.values()), {1: 34, 2: 2})

    def test_the_three_input_limit_matters(self):
        # The same pair counts and the same answer for 1, 2, 3 as X. Use one
        # input for that triple and one for each remaining overlapping pair.
        triple = (1, 2, 3)
        layout = [triple, *sorted(PAIRS - set(combinations(triple, 2)))]
        self.assertEqual(counts(layout), counts(groups(catalogue()["X"])))
        self.assertIn(triple, groups(catalogue()["X"]))
        self.assertEqual(len(layout), 34)
        self.assertEqual(sum(sorted(map(len, layout))[-4:]), 9)
        self.assertEqual(audit(groups(catalogue()["X"]))[4], 1)


class SharedChecks(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.report = json.loads(subprocess.check_output([EXAMPLE.resolve(), "--json"], text=True))
        cls.loss = {key: list(losing_sets(paths)) for key, paths in catalogue().items()}

    def test_exhibit_lists_the_verified_inputs_in_the_same_order(self):
        html = Path(__file__).with_name("index.html").read_text(encoding="utf-8")
        rows = re.findall(r'<li class="check ([^"]+)">(.*?)</li>', html)
        expected = catalogue()["X"] + catalogue()["Y"]
        actual = []
        for classes, body in rows:
            names = re.findall(r'<span class="f-([A-L])">([A-L])</span>', body)
            self.assertEqual([a for a, b in names], [b for a, b in names])
            self.assertEqual(classes.split(), ["uses-" + a for a, _ in names])
            actual.append("".join(b for a, b in names))
        self.assertEqual(actual, expected)
        start = re.findall(r'<input id="([A-L])" [^>]*checked>', html)
        self.assertEqual("".join(start), "AEFG")

    def test_cuts_match_every_subset_of_failures(self):
        for name, paths in catalogue().items():
            row = self.report["layouts"][name]
            losses = set(self.loss[name])
            minimal = [s for s in losses if all(s.replace(c, "") not in losses for c in s)]
            self.assertCountEqual(row["minimal_cuts"], minimal)
            self.assertIsNone(row["failure_without_independence"])
            self.assertEqual(row["disjoint"], 4)
            self.assertTrue(any(len(set("".join(subset))) == 12 for subset in combinations(paths, 4)))
            sizes = Counter(map(len, losses))
            self.assertEqual([sizes[k] for k in range(13)], audit(groups(paths)))
        self.assertEqual([s for s in self.loss["X"] if len(s) == 4], ["AEFG"])
        self.assertEqual(min(map(len, self.loss["Y"])), 5)
        self.assertIn("ABEFG", self.loss["Y"])

    def test_renaming_is_different_from_rewiring_the_same_files(self):
        paths = catalogue()
        swap = str.maketrans("CDEF", "DCFE")
        renamed = ["".join(sorted(p.translate(swap))) for p in paths["U"]]
        self.assertCountEqual(renamed, paths["V"])
        self.assertEqual(Counter(map(len, self.loss["U"])), Counter(map(len, self.loss["V"])))
        self.assertEqual(len(self.loss["U"]), 1333)
        self.assertEqual(set(i for i, (u, v) in enumerate(zip(paths["U"], paths["V"]), 1)
                             if u != v), {9, 11})
        self.assertIn("BDEK", self.loss["U"])
        self.assertNotIn("BDEK", self.loss["V"])
        for layout in "UV":
            self.assertIn("BCDEK", self.loss[layout])

    def test_cases_cover_exactly_the_disagreements_in_all_4096_outages(self):
        reports = json.loads(subprocess.check_output([EXAMPLE.resolve(), "--withdrawals"]))
        self.assertEqual(set(reports), {"XY", "UV"})
        for pair, report in reports.items():
            left, right = (set(self.loss[k]) for k in pair)
            self.assertIsNone(report["opposite"])
            self.assertEqual(report["view"], [])
            self.assertEqual(report["withdrawable"], list("ABCDEFGHIJKL"))
            self.assertEqual((report["before"], report["after"]), ("supported", "supported"))
            cells = {"before": set(), "after": set()}
            for case in report["differences"]:
                self.assertEqual(case["side"], report["target"])
                out, keep = set(case["without"]), set(case["keep"])
                self.assertTrue(out.isdisjoint(keep))
                optional = set(report["withdrawable"]) - out - keep
                for size in range(len(optional) + 1):
                    for extra in combinations(optional, size):
                        cells[case["survives"]].add("".join(sorted(out.union(extra))))
                for label, losses in (("before", left), ("after", right)):
                    self.assertEqual(case[label], "open" if "".join(sorted(out)) in losses
                                     else "supported")
            self.assertEqual(cells, {"before": right - left, "after": left - right})
            totals = (len(left - right), len(right - left), len(report["differences"]))
            self.assertEqual(totals, {"XY": (111, 107, 38), "UV": (114, 114, 34)}[pair])

    def test_every_pair_has_the_same_joint_distribution_even_when_f_changes(self):
        # Exponents in P(all these checks survive) = (1-p)^a (1-q)^b.
        # The two marginals and joint survival fix the whole two-by-two table.
        def exponents(paths, subset):
            need = set().union(*(paths[i] for i in subset))
            return len(need - {"F"}), int("F" in need)

        data = catalogue()
        for size in (1, 2):
            for subset in combinations(range(12), size):
                self.assertEqual(exponents(data["X"], subset), exponents(data["Y"], subset))
        first_three = (0, 1, 2)
        self.assertEqual(exponents(data["X"], first_three), (7, 0))
        self.assertEqual(exponents(data["Y"], first_three), (6, 0))

    def test_which_file_changes_matters_to_the_pair_tables(self):
        data = catalogue()
        differences = {}
        for letter in "ABCDEFGHIJKL":
            def pairs(name):
                return {(i, j) for i, j in combinations(range(12), 2)
                        if letter in (data[name][i] + data[name][j])}
            differences[letter] = len(pairs("X") ^ pairs("Y"))
        self.assertEqual([differences[c] for c in "ABCD"], [16] * 4)
        self.assertTrue(all(differences[c] == 0 for c in "EFGHIJKL"))

    def test_the_ranking_switches_when_only_one_input_improves(self):
        diff = Counter(map(len, self.loss["X"]))
        diff.subtract(map(len, self.loss["Y"]))
        self.assertEqual(diff, Counter({4: 1, 5: 2, 6: 1}))
        fixed = {}
        for name, sets in self.loss.items():
            fixed[name] = (sum("F" not in s for s in sets), sum("F" in s for s in sets))
            for key, q in [("failure_f_half", Fraction(1, 2)), ("failure_f_eighth", Fraction(1, 8))]:
                self.assertEqual(self.report["layouts"][name][key], failure(fixed[name], q))
        x, y = fixed["X"], fixed["Y"]
        self.assertEqual((x, y), ((459, 815), (460, 810)))
        self.assertEqual(failure(x, Fraction(1, 6)), failure(y, Fraction(1, 6)))
        self.assertEqual(failure(x, Fraction(1, 8)) - failure(y, Fraction(1, 8)), Fraction(-1, 8192))

    def test_which_single_questions_would_settle_it(self):
        for mode, name, n in [(True, "counted", 8), (False, "yes_no", 3)]:
            options = list(separating_triples(census(mode)))
            self.assertEqual(self.report[name], list(map(list, options)))
            self.assertEqual(len(options), n)
            self.assertIn((1, 2, 3), options)
        self.assertIn([1, 2, 4], self.report["counted"])
        self.assertNotIn([1, 2, 4], self.report["yes_no"])
