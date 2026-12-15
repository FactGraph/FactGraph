"""Small public checks. No respondent records, downloads or extra packages."""

from fractions import Fraction
from itertools import permutations
import json
from pathlib import Path
from random import Random
from tempfile import TemporaryDirectory
import unittest

from choices import Menu, Reading, projections, verdict
import rail
import rivals
import source


HERE = Path(__file__).resolve().parent
CHAIN = ((1, -2, 0, 0), (0, 1, -2, 0), (0, 0, 1, -2), (1, 0, 0, -7))


class Logic(unittest.TestCase):
    def test_three_answers_are_necessary(self):
        # x >= 2y >= 4z >= 8t implies x > 7t. Every step is needed.
        m = Menu(CHAIN)
        self.assertEqual(m.read(15, 3), Reading("right", 3, False))
        for j in range(4):
            self.assertEqual(m.read(7, j), Reading("wrong", 3, False))
        for i in range(3):
            smaller = Menu(CHAIN[:i] + CHAIN[i+1:])
            self.assertEqual(smaller.read(7, 2), Reading("open"))

    def test_must_be_positive_but_may_tie(self):
        self.assertEqual(Menu(((0, 0, 0, 1),)).read(0, 0), Reading("wrong", 0, True))
        m = Menu(((1, -1, 0, 0), (-1, 1, 0, 0), (0, 0, 0, 0)))
        self.assertEqual(m.weak, 255)
        self.assertEqual(m.read(7, 2), Reading("open"))
        self.assertEqual(verdict(m.strict[2], 7, 2), "no fit")
        self.assertEqual(verdict(m.strict[2], 6, 2), "open")

    def test_one_bad_prediction_can_survive_every_deletion(self):
        m = Menu(((1, -2, 0, 0), (1, -3, 0, 0), (1, -1, 0, 0)))
        self.assertEqual(m.read(3, 2), Reading("wrong", 1, True))
        self.assertEqual([m.read(3, j).verdict for j in (0, 1)], ["no fit"]*2)
        self.assertEqual(m.read(7, 2), Reading("right", 1, True))

    def test_small_positive_margin(self):
        # An explicit finite precision test. The first two imply x/y > 1
        # with a possible surplus below 1e-20. Reversing the target matters.
        a = 10**21
        m = Menu(((a, -a-1, 0, 0), (-a, a+2, 0, 0), (1, -1, 0, 0)))
        self.assertEqual(m.read(7, 2), Reading("right", 1, False))
        self.assertEqual(m.read(3, 2), Reading("wrong", 1, False))

    def test_projection_matches_direct_agreement(self):
        rng = Random(327)
        for n in range(1, 6):
            for _ in range(8):
                allowed = rng.randrange(1 << (1 << n))
                matches = projections(n, allowed)
                fits = [p for p in range(1 << n) if (allowed >> p) & 1]
                for mask, sheets in enumerate(matches):
                    for p in range(1 << n):
                        self.assertEqual(bool(sheets & (1 << p)),
                                         any(mask & p == mask & q for q in fits))

    def test_interchanging_sides_and_columns(self):
        m = Menu(CHAIN)
        for order in permutations(range(4)):
            altered = [tuple((-1 if j % 2 else 1)*row[i] for i in order)
                       for j, row in enumerate(CHAIN)]
            after = Menu(altered)
            for p in range(16):
                for j in range(4):
                    self.assertEqual(m.read(p, j), after.read(p ^ 10, j))

    def test_wrong_prediction_after_each_deletion_means_one_repair(self):
        rng = Random(911)
        for _ in range(32):
            m = Menu([tuple(rng.randint(-3, 3) for _ in range(4)) for _ in range(5)])
            for p in range(32):
                answers = [m.read(p, j) for j in range(5)]
                right = bool(m.weak & (1 << p))
                self.assertTrue(all((a.verdict in ("right", "open")) == right for a in answers))
                errors = [a for a in answers if a.verdict == "wrong"]
                self.assertLessEqual(len(errors), 4)
                self.assertEqual(sum(a.robust for a in errors), int(len(errors) == 1))

    def test_invalid_rows_and_unexpected_file(self):
        for bad in [[(1, 2, 3)], [(1.0, 0, 0, 0)], [CHAIN[0]]*10]:
            with self.assertRaises(ValueError):
                Menu(bad)
        with TemporaryDirectory() as temp:
            sheet = Path(temp) / "not-the-source"
            sheet.write_bytes(b"")
            with self.assertRaisesRegex(ValueError, "Wrong input"):
                list(source.panels(sheet))


class Counting(unittest.TestCase):
    def test_place_only_the_observed_number_of_left_marks(self):
        self.assertEqual(set(rail.with_position_count(4, 2)), {3, 5, 6, 9, 10, 12})
        self.assertEqual(len(list(rail.with_position_count(9, 4))), 126)
        self.assertEqual(list(rail.with_position_count(9, 0)), [0])
        self.assertEqual(list(rail.with_position_count(9, 9)), [511])

    def test_rival_ignores_the_entire_target_person(self):
        for by_price in (True, False):
            rival = []
            for p in (0, 15):
                data = [(CHAIN, p), (CHAIN, 10), (CHAIN, 5)]
                rival.append(rivals.common(data, by_price)[0])
            self.assertEqual(rival[0], rival[1])
            self.assertEqual(rival[0], (rivals.WEIGHTS if by_price else rivals.ORDERS)[0])

    def test_published_accounting(self):
        totals = json.loads((HERE / "results.json").read_text())
        usual, people = totals["answers"], totals["people"]
        self.assertEqual(usual["right"] + usual["open"], 9 * people["all nine fit"])
        self.assertEqual(usual["no fit"] + usual["wrong"], 9 * (388 - people["all nine fit"]))
        self.assertEqual(usual["robust, wrong"], people["one-answer repairs: 1"])
        self.assertEqual(usual["wrong"], sum(j * people[f"one-answer repairs: {j}"] for j in range(5)))
        for condition in ("answers", "placement", "strict"):
            row = totals[condition]
            self.assertEqual(sum(Fraction(row[k]) for k in ("right", "wrong", "open", "no fit")), 3492)
        for rival in json.loads((HERE / "rivals.json").read_text()).values():
            self.assertEqual(sum(rival["all"].values()), 3492)
            for group in ("forced", "extra", "robust"):
                for tag in ("right", "wrong"):
                    quantity = tag if group == "forced" else f"{group}, {tag}"
                    self.assertEqual(sum(v for k, v in rival[group].items()
                                         if k.startswith(f"ours {tag},")), usual[quantity])


if __name__ == "__main__":
    unittest.main()
