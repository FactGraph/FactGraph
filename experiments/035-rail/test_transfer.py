"""Dutch rail tests. No download, respondent records or nonstandard dependencies."""
from fractions import Fraction
import json
from math import comb
from pathlib import Path
from random import Random
from tempfile import TemporaryDirectory
import unittest

from archive import compare
from choices import Menu, corners, verdict
from dutch import Panel, panel, read
from dutch_check import bit, down
from one_fit import Corners, study
from rivals import price
from subsets import Fits
from transfer import PRICES, ORDERS, counts, hits, rankings


HERE = Path(__file__).resolve().parent


def survey(rows, choices):
    return Panel(rows, tuple(row[:3] + (0, row[3]) for row in rows), choices)


class Subsets(unittest.TestCase):
    def test_all_completions_against_swiss_method(self):
        rng = Random(530)
        for n in range(1, 10):
            for _ in range(4):
                rows = tuple(tuple(rng.randint(-2, 2) for _ in range(4)) for _ in range(n))
                p = rng.randrange(1 << n)
                swiss = Menu(rows)
                dutch = Fits(rows, p)
                called = []
                for s in range(1 << n):
                    labels = [verdict(swiss.extends[s | (1 << j)], p, j)
                              if not (s >> j & 1) else "seen" for j in range(n)]
                    correct = sum(1 << j for j, r in enumerate(labels) if r == "right")
                    call = correct | sum(1 << j for j, r in enumerate(labels) if r == "wrong")
                    self.assertEqual(dutch.calls(s), call)
                    called.append(call)
                    if not swiss.extends[s] >> p & 1:
                        self.assertIsNone(dutch.details(s))
                    else:
                        extra, robust = call & ~called[0], call
                        for j in range(n):
                            if s >> j & 1:
                                extra &= ~called[1 << j]
                                robust &= called[s ^ (1 << j)]
                        self.assertEqual(dutch.details(s), (call, correct, extra, robust))

    def test_unit_step_assumption_can_change_a_prediction(self):
        # The first choice saves one cent and gives up comfort step 1.
        # Paying two cents to avoid step 2 can fit only with distinct prices.
        p = panel([("A", 10, 100, 1, 0, 10, 101, 0, 0),
                   ("B", 10, 100, 2, 0, 10, 102, 1, 0)])
        self.assertEqual(p.rows, ((0, 1, -1, 0), (0, 2, -1, 0)))
        fixed, split = Fits(p.rows, p.choices), Fits(p.split, p.choices)
        self.assertEqual(fixed.details(1), (2, 0, 0, 0))
        self.assertEqual(split.details(1), (0, 0, 0, 0))
        self.assertIsNone(fixed.details(3))
        self.assertIsNotNone(split.details(3))
        self.assertEqual(fixed.calls(2), 1)
        self.assertEqual(split.calls(2), 0)

    def test_unchanged_when_one_step_per_person(self):
        for level in (0, 1):
            p = panel([("A", 10, 100, level+1, 0, 10, 101, level, 0),
                       ("B", 10, 100, level+1, 0, 10, 102, level, 0),
                       ("A", 12, 50, 2, 2, 5, 90, 2, 1)])
            self.assertEqual(Fits(p.rows, p.choices).table, Fits(p.split, p.choices).table)

    def test_solver_subset_encoding(self):
        for m in range(64):
            data = down(m).to_bytes(8, "little")
            for s in range(64):
                self.assertEqual(bit(data, s), int(s & ~m == 0))


class OneFit(unittest.TestCase):
    def test_hidden_comparisons_cannot_supply_extra_rays(self):
        rows = ((1, -1, 0, 0), (1, -1, 0, 0), (-2, 2, 0, 0), (1, -7, 0, 1),
                (3, -2, 1, -6), (0, 1, -2, 3), (-7, 11, 0, 1), (-1, -1, -1, -1))
        all_rows = Corners(rows)
        for s in range(1 << len(rows)):
            shown = tuple(row for i, row in enumerate(rows) if s >> i & 1)
            extreme = [v for v in corners(shown) if all(price(row, v) >= 0 for row in shown)]
            cents, other = all_rows.weights(s)
            self.assertEqual(cents, tuple(sum(v[i] for v in extreme) for i in range(4)))
            # Recompute in guilder units from scratch and compare after scaling.
            changed = tuple((t*100, p, c*100, x*100) for t, p, c, x in shown)
            rays = [v for v in corners(changed) if all(price(row, v) >= 0 for row in changed)]
            t, p, c, x = (sum(v[i] for v in rays) for i in range(4))
            self.assertEqual(other, (100*t, p, 100*c, 100*x))

    def test_rounding_the_grid_can_leave_a_gap(self):
        # 4 <= price of a minute <= 5 cents, with 3.5 as the hidden threshold.
        p = survey(((1, -4, 0, 0), (-1, 5, 0, 0), (2, -7, 0, 0)), 7)
        rank, = rankings([p], PRICES)
        result = study(p, rank, k=2)
        self.assertEqual(result["outside.calls"], 1)
        self.assertEqual(result["outside.calls.single"], 1)
        self.assertEqual(result["outside.calls.grid"], 0)
        self.assertEqual(result["called.switched"], 0)


class Scoring(unittest.TestCase):
    def test_hold_the_person_out_and_use_only_visible_replies(self):
        rows = ((1, -5, 0, 0), (-1, 10, 0, 0), (2, -12, 0, 0), (0, -1, 1, -3))
        for options, priority in ((PRICES, False), (ORDERS, True)):
            others = [survey(rows, a) for a in (1, 8, 9)]
            ordered = sorted(options, key=lambda w: -sum(hits(p, w, priority).bit_count()
                                                         for p in others))
            previous = None
            for choice in range(0, 16, 2):
                focal = survey(rows, choice)
                rank = next(rankings([focal] + others, options, priority))
                self.assertEqual(rank, tuple(dict.fromkeys(hits(focal, w, priority)
                                                           for w in ordered)))
                personal = max(rank, key=lambda score: (1 & score).bit_count())
                # Only the first answer is visible. The predicted sheet must stay put.
                predictions = tuple(15 ^ choice ^ h for h in (rank[0], personal))
                if previous is not None:
                    self.assertEqual(predictions, previous)
                previous = predictions

    def test_each_hidden_question_gets_one_vote(self):
        rows = ((1, 0, 0, 0), (1, -10, 0, 0), (0, 1, -5, 0),
                (1, -20, 0, 1), (4, -100, 1, 0))
        p = survey(rows, 23)
        prices, = rankings([p], PRICES)
        orders, = rankings([p], ORDERS, True)
        for size in range(5):
            result = counts(Fits(rows, 23), Fits(p.split, 23), orders, prices, 1, size)
            self.assertEqual(result["all"], 5)
            self.assertEqual(result["all.published"], 1)
            self.assertEqual(result["training_sets"], comb(5, size))
            self.assertEqual(result["holdouts"], 5*comb(4, size))
            self.assertEqual(result["gained"] + result["lost"], 0)
            self.assertEqual(result["called.right"] - result["called.personal"],
                             result["wins.personal"] - result["losses.personal"])

    def test_no_silent_recode(self):
        with TemporaryDirectory() as scratch:
            path = Path(scratch)/"Train.rda"
            path.write_bytes(b"changed")
            with self.assertRaises(ValueError):
                read(path)
        record = (1, 2, 3, 19, 2, 0, 0, 12, 5, 0, 1)
        row = (1, "A", *record[3:])
        self.assertEqual(compare([record], [row]), {1: 1})
        with self.assertRaises(ValueError):
            compare([record, record], [row, row])
        with self.assertRaises(ValueError):
            compare([record], [(1, "B", *record[3:])])
        with self.assertRaises(ValueError):
            panel([("?", *record[3:])])
        with self.assertRaises(ValueError):
            panel([("A", 5, 5, 3, 0, 5, 5, 2, 0)])

    def test_saved_scores(self):
        scores = json.loads((HERE/"dutch.json").read_text())
        d = {k: Fraction(x) for k, x in scores["eight"].items()}
        r = {k: Fraction(x) for k, x in json.loads((HERE/"one_fit.json").read_text()).items()}
        self.assertEqual((d["people"], d["all"], d["holdouts"]), (218, 2804, 8148663))
        self.assertEqual((d["people.ahead"], d["people.equal"], d["people.behind"]), (129, 62, 27))
        self.assertEqual((d["called"], d["called.right"]),
                         (Fraction(1999118063, 1531530), Fraction(62576632, 51051)))
        self.assertEqual(d["called"], r["called"])
        self.assertEqual(d["no_fit"], r["no_fit"])
        self.assertEqual(d["called.right"], r["called.single"])
        self.assertEqual(d["called.right"], r["called.guilders"])
        self.assertEqual(d["all"], r["called"] + r["open"] + r["no_fit"])
        self.assertEqual(d["all"], sum(r[key] for key in ("grid", "outside", "ties", "no_fit")))
        self.assertEqual(r["grid.calls.single"], r["grid.calls.grid"])
        self.assertEqual(d["all.personal"] - d["called.personal"] + d["called.right"],
                         r["all.single"] - r["single.win"] + r["single.loss"])
        self.assertEqual(r["called.switched"], 0)
        self.assertEqual(r["open.switched"], r["all.switched"])
        self.assertGreater(r["all.switched"], 0)
        self.assertEqual(r["single.win"] / r["single.loss"], Fraction(70594495, 49970686))
        for data in scores.values():
            self.assertEqual(data["no_fit"], data["split_no_fit"])
            self.assertEqual(data["called"], data["kept"])
            self.assertEqual([data["gained"], data["lost"]], ["0", "0"])


if __name__ == "__main__":
    unittest.main()
