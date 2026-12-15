"""Small invented examples. The full replay needs both pinned OSF downloads."""

from dataclasses import replace
from itertools import product
import json
from pathlib import Path
from tempfile import TemporaryDirectory
import unittest

from replay import HERE, audit, checked, index, reachable, verify_entries, verify_readout
from tallies import HEADINGS, Row, bounds, classify, count, possible, single


def row(i, **values):
    return replace(Row("paper", i, 2, 1, "RR", .55, .05, 1.25, .61, 2.31, .8), **values)


def empty(i, **values):
    return replace(row(i), exclude_es=0, exclude_lci=0, exclude_uci=0, exclude_p=0, **values)


class Replay(unittest.TestCase):
    def test_strict_crossings(self):
        self.assertFalse(classify(row(1, exclude_es=1)).direction)
        self.assertTrue(classify(row(1, all_es=2, exclude_es=.5)).direction)
        self.assertTrue(classify(row(1, effectsize="Ratio of mean")).direction)
        self.assertTrue(classify(row(1, effectsize="SMD-Hedge", all_es=-2)).direction)
        self.assertFalse(classify(row(1, effectsize="SMD-Hedges", all_es=-2)).direction)
        self.assertFalse(classify(row(1, effectsize="LogOR", all_es=-2)).direction)

    def test_widen_before_comparing(self):
        self.assertGreater(single(.05), .05)
        self.assertEqual(single(.05), .05000000074505806)
        r = row(1, exclude_p=.04)
        self.assertFalse(classify(r).significance)
        self.assertTrue(classify(r.as_single()).significance)
        self.assertFalse(classify(row(1, exclude_p=.05).as_single()).significance)

    def test_empty_code_and_equal_counts_differ(self):
        r = empty(1, noofretraction=2, all_p=.02, all_es=.6)
        self.assertTrue(classify(r).special)
        self.assertTrue(classify(r).both)
        self.assertFalse(classify(replace(r, exclude_lci=.1)).special)
        self.assertFalse(classify(row(1, noofretraction=2)).special)

    def test_second_edit_can_add_or_remove_a_change(self):
        for p, after_first in ((.10, True), (.02, False)):
            r = empty(1, all_p=p)
            self.assertFalse(classify(r).special)
            self.assertFalse(classify(r).direction)
            self.assertEqual(classify(r).significance, after_first)
            self.assertNotEqual(classify(r, saved_test=True).significance, after_first)

    def test_every_total_against_all_entry_assignments(self):
        sheet = [row(1), row(2, all_es=2), row(3, exclude_p=.05),
                 empty(4, noofretraction=2), row(5, all_p=.01)]
        options = [possible(r) for r in sheet]
        self.assertEqual([len(g) for g in options], [2, 2, 2, 1, 1])
        direct = set()
        for a, b, c, d, e in product([.049, .051], repeat=5):
            filled = [replace(sheet[0], all_p=a), replace(sheet[1], all_p=b),
                      replace(sheet[2], all_p=c, exclude_p=d),
                      replace(sheet[3], all_p=e), sheet[4]]
            direct.add(tuple(count(map(classify, filled)).values()))
        self.assertEqual(reachable(options), direct)
        self.assertEqual(bounds(options), {k: [min(v), max(v)]
                                          for k, v in zip(HEADINGS, zip(*direct))})

    def test_keys_and_values_survive_across_files(self):
        sheet = index([row(1), row(2, all_es=2)])
        data = index(r.as_single() for r in reversed(list(sheet.values())))
        result = audit(sheet, data)
        self.assertEqual(result["joint_deciders"], [["paper", 1]])
        self.assertEqual(result["joint_count_vectors"], 4)
        with self.assertRaisesRegex(ValueError, "Duplicate"):
            index([row(1), row(1)])
        with self.assertRaisesRegex(ValueError, "different rows"):
            audit(sheet, index([row(2)]))
        with self.assertRaisesRegex(ValueError, "disagree"):
            audit(sheet, index([row(1).as_single(), row(2).as_single()]))

    def test_missing_values_and_wrong_bytes(self):
        with self.assertRaises(ValueError):
            row(1, all_p=float("nan"))
        with TemporaryDirectory() as temp:
            path = Path(temp) / "other.xlsx"
            path.write_bytes(b"wrong workbook")
            with self.assertRaisesRegex(ValueError, "differs"):
                checked(path)

    def test_readout_includes_the_two_parts_of_both(self):
        result = json.loads((HERE / "checks.json").read_text())
        table = {
            8: ["Complete rows", 3902],
            10: ["Raw counts", "Direction", "Significance", "Both", "Either"],
            11: ["Published comparison", 392, 692, 218, 866],
            12: ["Strict test on sheet values", 392, 625, 218, 799],
            16: ["Special rule", 203],
            17: ["Two numerical crossings", 15],
            22: ["Lowest possible", 392, 625, 218, 799],
            23: ["Highest possible", 392, 756, 219, 929],
            27: ["Input checks", "Four zeros", "Equal counts", "P ties", "P beyond 0 to 1"],
            28: ["Rows", 208, 205, 134, 8],
        }
        rows = [table.get(n, []) for n in range(1, 29)]
        verify_readout(rows, result)
        for n in table:
            for i, cell in enumerate(table[n]):
                with self.subTest(n=n, i=i):
                    table[n][i] = None
                    with self.assertRaisesRegex(ValueError, f"Readout row {n} "):
                        verify_readout(rows, result)
                    table[n][i] = cell
        table[16][1], table[17][1] = 15, 203
        with self.assertRaisesRegex(ValueError, "Readout row 16"):
            verify_readout(rows, result)

    def test_every_calculated_column_and_source_fields(self):
        # One RR changes both. Another has no remaining studies.
        sheet = index([row(1, all_p=.01), empty(2, noofretraction=2)])
        data = index(r.as_single() for r in sheet.values())
        rows = [
            [None, "paper", None, None, None, 1, 2, 1, None, "RR", None,
             .55, None, None, .01, 1.25, .61, 2.31, .8,
             1, 0, 1.25, 0, 1, 1, 1, 1, 1, 0, 0, 0, 1, 0, 0, 1],
            [None, "paper", None, None, None, 2, 2, 2, None, "RR", None,
             .55, None, None, .05, 0, 0, 0, 0,
             1, 1, 0, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 1, 1],
        ]
        verify_entries(rows, sheet, data)
        for i, cell in enumerate(rows[0]):
            if cell is not None:
                with self.subTest(i=i):
                    rows[0][i] = None
                    with self.assertRaises(ValueError):
                        verify_entries(rows, sheet, data)
                    rows[0][i] = cell
        rows[0][31], rows[1][31] = 0, 1  # right total, wrong rows
        with self.assertRaisesRegex(ValueError, "AF2"):
            verify_entries(rows, sheet, data)

    def test_saved_totals(self):
        receipt = json.loads((HERE / "checks.json").read_text())
        self.assertEqual(receipt["binary32_sequential"], dict(zip(HEADINGS, (392, 692, 218, 866))))
        self.assertEqual(receipt["special"] + len(receipt["numerical_both"]), 218)
        self.assertEqual(receipt["joint_deciders"], [["43_5", 5]])
        self.assertEqual(receipt["joint_count_vectors"], 262)
        for form in ("binary32", "workbook"):
            for edits in ("sequential", "saved"):
                total = receipt[f"{form}_{edits}"]
                self.assertEqual(total["either"], total["direction"] + total["significance"] - total["both"])


if __name__ == "__main__":
    unittest.main()
