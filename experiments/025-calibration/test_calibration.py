"""Checks against both pinned tables. Run make check-calibration from the root."""

import json
import os
from collections import Counter
from fractions import Fraction as F
from pathlib import Path
import subprocess
import unittest

from calibration import audit, checked_files, compare, cubic, shifts, table, DATA

BINARY = Path(os.environ.get("FACTGRAPH_SKY", DATA.parent / "target/release/factgraph"))


class Catalogues(unittest.TestCase):
    def test_positions_and_all_columns(self):
        stats = audit()
        self.assertEqual(stats["text_rows_changed"], 1701)
        self.assertEqual(stats["fit"], dict(rows=713, identifiers=595))
        self.assertEqual(stats["updated"], dict(rows=114, identifiers=102))
        self.assertEqual(stats["sky"], dict(rows=1590, identifiers=1473))
        self.assertEqual(stats["included_updates"], dict(rows=113, identifiers=101))
        self.assertEqual(stats["unused_in_sky"], [100, 105, 106, 110, 111, 112])
        self.assertAlmostEqual(stats["mean_shift"], 0.07220464502818)
        self.assertLess(stats["max_replay_error"], 5e-15)
        self.assertEqual(stats["without_2013cs"]["changed"], 113)
        self.assertAlmostEqual(
            stats["without_2013cs"]["min_abs"], 0.000001109, places=9
        )
        self.assertAlmostEqual(stats["without_2013cs"]["max_abs"], 0.00042873)

    def test_shift_sensitivity(self):
        original, _, _, offsets = checked_files(DATA)
        low, high = offsets["lowz"], offsets["highz"]
        masses = [
            F(row["HOST_LOGMASS"])
            for row in table(original).values()
            if F("0.01") < F(row["zCMB"]) < F("0.15")
        ]

        def count(a, b):
            return sum(10 - (a - b) < m < 10 for m in masses)

        self.assertEqual(count(high["median_ci68_lo"], low["median_ci68_hi"]), 110)
        self.assertEqual(count(high["median_ci68_hi"], low["median_ci68_lo"]), 121)

    def test_column_choice(self):
        base, update, _, _ = checked_files(DATA)
        a, b = table(base), table(update)
        diff, _ = compare(a, b)
        for old, new in zip(a.values(), b.values(), strict=True):
            self.assertEqual(F(old["MU_SH0ES"]), F(new["MU_SH0ES"]))
        for rows, expected in [(a, set()), (b, set(diff))]:
            off = {
                i
                for i, r in rows.items()
                if abs(F(r["MU_SH0ES"]) - F(r["m_b_corr"]) - F("19.253")) > F("0.0001")
            }
            self.assertEqual(off, expected)
        self.assertEqual(sum(F(a[i]["HOST_LOGMASS"]) > F("9.99") for i in diff), 1)
        self.assertEqual(a[693]["CID"], "SN2016ixf")
        self.assertIn(693, diff)
        b[123], b[124] = b[124], b[123]
        with self.assertRaises(ValueError):
            compare(a, b)

    def test_fit_and_strict_mass_boundaries(self):
        rows = {
            j: {
                "c": str(x),
                "biasCor_m_b": str(1 + x**3 + (1 if j >= 4 else 0)),
                "HOST_LOGMASS": mass,
            }
            for j, (x, mass) in enumerate(
                zip([0, 1, 2, 3] * 2, ["9", "9.5", "9.6", "10", "11", "11", "11", "11"])
            )
        }
        self.assertEqual(shifts(rows, F("0.5")), {2: -1})
        with self.assertRaises(ValueError):
            cubic(list(rows.values())[:3])


class Replay(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.scenario = dict(fraction=100, width=0, mask=127, omit=[], split=False)
        cases = [
            dict(edition=edition, scenario=cls.scenario)
            for edition in ("original", "hoyt")
        ]
        raw = subprocess.check_output(
            [BINARY, "batch"],
            input="".join(json.dumps(x) + "\n" for x in cases),
            text=True,
        )
        cls.base, cls.update = map(json.loads, raw.splitlines())

    def test_ranking_and_mask_changes(self):
        a, b = self.base, self.update
        self.assertEqual(a["scenario"], b["scenario"])
        for report, runner_up in [(a, 1), (b, 4)]:
            self.assertEqual(report["out"]["sn_bf"], 0)
            gains = report["gain"]
            order = sorted(range(1, 7), key=gains.__getitem__, reverse=True)
            self.assertEqual(order[:2], [6, runner_up])
        pairs = list(enumerate(zip(a["coalitions"], b["coalitions"], strict=True)))
        self.assertEqual(len(pairs), 128)
        self.assertEqual([i for i, (x, y) in pairs if x == y], [0])
        self.assertEqual([i for i, (x, y) in pairs if x * y < 0], [19, 26, 46, 51, 58])
        self.assertLess(
            max(abs(z) for _, (x, y) in pairs if x * y < 0 for z in (x, y)), 0.25
        )

    def test_unchanged_inputs(self):
        base, update, _, _ = checked_files(DATA)
        a, b = table(base), table(update)
        lines = [i for i, row in a.items() if F(row["zHD"]) > F("0.01")]
        self.assertTrue(all(a[i]["m_b_corr"] == b[i]["m_b_corr"] for i in [124, 125]))
        self.assertEqual((a[124]["CID"], a[584]["CID"]), ("1997bq", "SN2017ciy"))
        results = []
        for report in (self.base, self.update):
            residuals = dict(zip(lines, report["out"]["residual"], strict=True))
            flags = {i for i, r in residuals.items() if abs(r) > 3}
            results.append((residuals, flags))
        (old, left), (new, right) = results
        self.assertEqual((len(left), len(right)), (11, 11))
        self.assertEqual((left - right, right - left), ({124}, {584}))
        self.assertAlmostEqual(old[124], -3.314438, places=5)
        self.assertAlmostEqual(new[124], -2.983436, places=5)
        self.assertAlmostEqual(old[584], 2.780184, places=5)
        self.assertAlmostEqual(new[584], 3.122927, places=5)
        moved = Counter(
            a[i]["m_b_corr"] != b[i]["m_b_corr"]
            for i in lines
            if abs(new[i] - old[i]) > 0.05
        )
        self.assertEqual(moved, {True: 111, False: 254})
