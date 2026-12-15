"""No travel data or third-party packages needed."""

from fractions import Fraction
from itertools import combinations
from random import Random
import unittest

from choices import answering_left, sheets
import budget
import design


# Each row states the costs of B minus those of A. In order:
# minutes, fare, headway, first change, additional changes.
CHAIN = ((1, -1, 0, 0, 0), (0, 1, -1, 0, 0),
         (0, 0, 1, -1, 0), (-2, 0, 0, 0, 1))


class Design(unittest.TestCase):
    def test_four_answers_really_needed(self):
        self.assertEqual(design.screen(CHAIN), tuple((j, True) for j in range(4)))
        self.assertEqual(design.possible(CHAIN), 65535)
        self.assertEqual(design.possible(design.collapse(CHAIN)), 32767)
        for short in combinations(CHAIN, 3):
            self.assertIsNone(design.screen(short))

    def test_tie_and_one_more_minute(self):
        rows = ((1, 0, 0, -1, 0), (-1, 0, 0, 0, 1))
        self.assertEqual(design.rank(rows), 2)
        # At equal rates a tie on both questions permits all four sheets.
        self.assertIsNone(design.screen(rows))
        changed = (rows[0], (-2, 0, 0, 0, 1))
        self.assertEqual(design.screen(changed), ((0, True), (1, True)))
        self.assertEqual(design.screen(tuple(tuple(-x for x in r) for r in changed)),
                         ((0, False), (1, False)))

    def test_equalising_different_kinds_of_change_hides_the_witness(self):
        wrong = CHAIN[:3] + ((-2, 0, 0, 1, 0),)
        self.assertEqual(design.collapse(wrong), design.collapse(CHAIN))
        self.assertIsNone(design.screen(wrong))
        self.assertIsNotNone(design.screen(CHAIN))

    def test_levels(self):
        self.assertEqual(design.separate((20, 11, 4, 0), (21, 9, 4, 3)),
                         (1, -2, 0, 1, 2))
        self.assertEqual(design.separate((20, 11, 4, 2), (21, 9, 4, 1)),
                         (1, -2, 0, 0, -1))
        for bad in (-1, 1.5):
            with self.assertRaises(ValueError):
                design.separate((10, 2, 4, bad), (8, 1, 2, 1))

    def test_reject_cancellation_and_bad_size(self):
        for rows in ((), CHAIN*5, ((1, 2, 3, 1, -1),), ((1, 2, 3, 0.5, 0),)):
            with self.assertRaises(ValueError):
                design.screen(rows)
        with self.assertRaises(ValueError):
            design.separating_answers(2, 15, 7)

    def test_masks(self):
        for n in range(10):
            for i, mask in enumerate(answering_left(n)):
                direct = sum(1 << p for p in range(1 << n) if p >> i & 1)
                self.assertEqual(mask, direct)
        for j, mask in enumerate(answering_left(19)):
            self.assertEqual(mask.bit_count(), 1 << 18)
            self.assertFalse(mask & ((1 << (1 << j)) - 1))
            self.assertTrue(mask >> (1 << j) & 1)

    def test_rank_shortcut_and_shortest_with_every_small_projection(self):
        rng = Random(20261215)
        for i in range(50):
            n = rng.randint(2, 5)
            def route():
                return (*(rng.randrange(4) for _ in range(3)), rng.randrange(2 + i % 2))
            rows = tuple(design.separate(route(), route()) for _ in range(n))
            flat = design.collapse(rows)
            new = design.possible(rows)
            old, _ = sheets(flat)
            self.assertEqual(old, design.possible(flat))
            # Forget questions by projecting literal sheets onto the retained bits.
            def smaller(mask):
                def project(family):
                    return {p & mask for p in range(1 << n) if family >> p & 1}
                return project(old) < project(new)
            size = min((m.bit_count() for m in range(1 << n) if smaller(m)), default=0)
            witness = design.screen(rows)
            self.assertEqual(size, len(witness or ()))
            if witness:
                bits = sum(1 << j for j, _ in witness)
                answers = sum(1 << j for j, y in witness if y)
                for family, expected in ((old, False), (new, True)):
                    self.assertEqual(any(family >> p & 1 and p & bits == answers
                                         for p in range(1 << n)), expected)

    def test_shuffles_keep_total_and_sign(self):
        rows = CHAIN + ((1, 0, 0, 1, 1), (2, 0, 0, 0, -1))
        trials = list(design.placements(rows))
        self.assertIn(rows, trials)
        self.assertEqual(len(set(trials)), 3)
        for trial in trials:
            self.assertEqual(trial[4], rows[4])
            self.assertEqual(design.collapse(trial), design.collapse(rows))
            self.assertEqual(sum(bool(x[3]) for x in trial), 2)

    def test_pair_certificate(self):
        zero = (0,)*4
        self.assertTrue(budget.fits_pair(zero, zero))
        self.assertFalse(budget.fits_pair(zero, (0, 0, -1, 0)))
        self.assertTrue(budget.fits_pair((2, -1, 0, 0), (-4, 2, 0, 0)))
        self.assertFalse(budget.fits_pair((2, -1, -1, 0), (-4, 2, 0, 0)))
        rng = Random(397)
        for _ in range(120):
            pair = tuple(tuple(rng.randint(-2, 2) for _ in range(4)) for _ in range(2))
            self.assertEqual(budget.fits_pair(*pair), bool(sheets(pair)[0] >> 3 & 1))

    def test_cheap_decision_can_stop_or_stay_open(self):
        yes = ((1, 0, 0, -1, 0), (-2, 0, 0, 0, 1))
        no = CHAIN[:3]
        self.assertEqual(budget.quick([yes, no]), "score")
        self.assertEqual(budget.quick([yes, no, no]), "skip")
        self.assertEqual(budget.quick([CHAIN]), "open")
        self.assertEqual(budget.exact([CHAIN]), "score")
        self.assertEqual(budget.direct([CHAIN, yes]), 6)

    def test_independent_draws(self):
        self.assertEqual(design.distribution([Fraction(1, 2), Fraction(1, 3)]),
                         [Fraction(1, 3), Fraction(1, 2), Fraction(1, 6)])
        totals, moves = design.replay([(CHAIN, design.collapse(CHAIN), 15)])
        self.assertEqual(totals["new fits"], 1)
        self.assertEqual(totals["always"], 1)
        self.assertEqual(totals["tail"], 1)
        self.assertEqual(moves, {("wrong", "open"): 4})


if __name__ == "__main__":
    unittest.main()
