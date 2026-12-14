"""Offline tests. No fitted data beyond the small handoff."""

from fractions import Fraction
from itertools import product
from unittest import TestCase, main

from checklist import FILE, PAD, SCALE, read, review, verdict
from families import certify
from questions import Adversary, branches, next_step, verify_tree

# Deliberately close to a flag threshold and a grid tie respectively.
NEAR_FLAG = tuple(
    map(
        int,
        (
            "168 302 354 166 542 409 180 803 791 443 419 810 780 "
            "444 772 782 794 441 563 653 614 561 692 378 309"
        ).split(),
    )
)
NEAR_TIE = tuple(
    map(
        int,
        (
            "721 711 570 794 692 803 730 706 773 168 653 616 123 717 542 738 "
            "742 737 752 670 669 286 716 750 810 820 608 755 772 362 614"
        ).split(),
    )
)


class Handoff(TestCase):
    def setUp(self):
        self.card = read(FILE.read_bytes())

    def test_endpoints(self):
        old, new = review(self.card, use=[]), review(self.card, undo=[])
        self.assertEqual(old["applied"], 0)
        self.assertEqual(new["applied"], 113)
        self.assertEqual(len(old["flagged"]), 11)
        self.assertEqual(set(old["flagged"]) - set(new["flagged"]), {124})
        self.assertEqual(set(new["flagged"]) - set(old["flagged"]), {584})
        self.assertEqual(new, review(self.card, offset=self.card["last_offset"]))
        for result in old, new:
            self.assertEqual(result["open"], [])
            self.assertEqual(result["clear"], 1579)
        self.assertEqual(
            review(self.card, cids=["2007ca"]), review(self.card, use=[166, 167, 168])
        )

    def test_higher_score_wins(self):
        # Reversing the score convention changes a flag even with whole CIDs.
        self.assertEqual(self.card["rules"]["ticks_per_unit"], SCALE)
        self.assertEqual(self.card["rules"]["error_ticks"], PAD)
        cases = review(self.card, undo=[166, 167, 168])
        self.assertEqual(cases["points"], [153])
        self.assertIn(124, cases["flagged"])
        _, a0, a1, *_ = self.card["start"]
        shift = sum(a for _, cid, _, _, a, _ in self.card["changes"] if cid != "2007ca")
        self.assertEqual(verdict([a0, a1], shift, [0]), "clear")
        self.assertEqual(verdict([a0, a1], shift, [0, 1]), "open")

    def test_wrong_question(self):
        with self.assertRaises(ValueError):
            read(FILE.read_bytes().replace(b"1997bq", b"1997bp"))
        for choices in (
            {},
            dict(offset="0.62"),
            dict(offset="-1"),
            dict(offset=0.55),
            dict(cids=["1997bq"]),
            dict(undo=[124]),
            dict(use=[100]),
            dict(use=[302], cids=["2007ca"]),
        ):
            with self.subTest(choices=choices), self.assertRaises(ValueError):
                review(self.card, **choices)

    def test_open(self):
        self.assertEqual(review(self.card, use=NEAR_FLAG)["open"], [300])
        tie = review(self.card, use=NEAR_TIE)
        self.assertEqual(tie["points"], [152, 153])
        self.assertEqual(tie["open"], [])
        self.assertEqual(verdict([0, 4 * SCALE], 0, [0, 1]), "open")
        for sign in (-1, 1):
            for step, status in ((-PAD, "clear"), (PAD, "open"), (PAD + 1, "flag")):
                self.assertEqual(verdict([sign * (3 * SCALE + step)], 0, [0]), status)

    def test_questions(self):
        lines, depth, worst = verify_tree(self.card)
        self.assertEqual(lines, [166, 167, 616, 618, 670, 711, 721])
        self.assertEqual(depth, 6)
        self.assertLess(worst, -3.00039)
        self.assertEqual(len(list(branches())), 19)
        for choices in product([True, False], repeat=len(lines)):
            selected = {line for line, take in zip(lines, choices, strict=True) if take}
            replies = ""
            while True:
                action, n = next_step(replies)
                if action == "flag":
                    break
                self.assertLess(len(replies), 6)
                replies += "y" if n in selected else "n"
            self.assertIn(n, review(self.card, use=selected)["flagged"])
            self.assertIn(n, review(self.card, undo=set(lines) - selected)["flagged"])
        game = Adversary(self.card)
        self.assertEqual(len(game.costs), 51)
        self.assertEqual(game.six_fixed(), 26)
        game.five_adaptive()

    def test_interrupted_import(self):
        # If an import stopped partway down the file the choices form a prefix.
        lines = sorted(row[0] for row in self.card["changes"])
        changes = []
        last = ()
        for i in range(len(lines) + 1):
            result = review(self.card, use=lines[:i])
            self.assertFalse(result["open"])
            self.assertIn(300, result["flagged"])
            flags = tuple(n for n, _ in self.card["targets"] if n in result["flagged"])
            if last != flags:
                changes.append((i, flags))
            last = flags
        self.assertEqual(
            changes, [(0, (124, 300)), (59, (124, 300, 584)), (106, (300, 584))]
        )

    def test_sweep(self):
        states = certify(self.card)["sweep"]
        self.assertEqual(
            states,
            [
                (None, 0, (124, 300)),
                (Fraction("0.2934"), 53, (124, 300, 584)),
                (Fraction("0.55549"), 108, (300, 584)),
            ],
        )
        on = review(self.card, offset="0.55549")
        above = review(self.card, offset="0.555490001")
        self.assertEqual((on["applied"], above["applied"]), (105, 108))
        self.assertIn(124, on["flagged"])
        self.assertNotIn(124, above["flagged"])

    def test_groups(self):
        proof = certify(self.card)
        self.assertLess(proof["joint"], -6.005)
        self.assertLess(proof["tied"], -3.0049)
        self.assertLess(proof["limit"], -3.0004)
        self.assertEqual(
            set(proof["split"]), {("2007ca",), ("2007co", "2008ar", "2008hj")}
        )
        self.assertEqual([p for p in proof["by_row"] if 300 in p], proof["by_name"])
        self.assertEqual(
            [p for p in proof["by_row"] if 300 not in p], [(124,), (124, 584)]
        )


if __name__ == "__main__":
    main()
