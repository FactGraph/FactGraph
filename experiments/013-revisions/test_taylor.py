"""Compare the graph with arithmetic on the seven transcribed Taylor rows."""

from decimal import Decimal, localcontext
from itertools import product
import unittest
from pathlib import Path
from tempfile import TemporaryDirectory

import taylor as t

FOUR = [57628, 57629, 63747, 67951]
ERRATUM = "The errata replace 6413 at 38962 with 6412"
FULL = "The 38962 margin reads 6412"


class Taylor(unittest.TestCase):
    def test_sources_and_rounding(self):
        data = t.rows()
        self.assertEqual([n for n in data if data[n]["babbage"]], [24626, 38962] + FOUR)
        self.assertEqual([n for n in data if data[n]["glaisher"]], [38962, 52943] + FOUR)
        # Check the last four by a different method from the rational bounds.
        with localcontext() as ctx:
            ctx.prec = 45
            for n, row in data.items():
                answer = f"{Decimal(n).log10():.7f}"[-4:]
                self.assertEqual(f"{t.copies.seven_places(n) % 10000:04d}", answer)
                if row["babbage"]:
                    self.assertEqual((row["errata"] or row["printed"])[-2:], row["babbage"])
                self.assertEqual(row["printed"] != answer, row["glaisher"] == "yes")

    def test_two_lists_and_three_policies(self):
        expected = {
            "babbage": [[38962] + FOUR, FOUR, FOUR],
            "glaisher": [[38962, 52943] + FOUR, [52943] + FOUR, FOUR],
        }
        for source, variants in expected.items():
            for policy, mismatches in zip(t.POLICIES, variants, strict=True):
                self.assertEqual(t.tally(source, policy), (mismatches, []))

    def test_alternate_supports_and_loss_of_a_mark(self):
        graph = t.audit(t.rows(), t.MARKS)
        target = t.claim(38962)
        self.assertEqual(len(graph.run(evidence=True)[target][2]), 2)
        # A missing instruction never counts as an instruction to use the type.
        for flags in product((False, True), repeat=4):
            hidden = [name for name, flag in zip((ERRATUM, FULL, t.INK, t.LINK), flags) if flag]
            status = graph.run(hidden)
            self.assertEqual(status[target], "Open" if all(flags[:2]) else "Refuted")
            self.assertEqual(status[t.claim(52943)], "Open" if any(flags[2:]) else "Refuted")
            for n in FOUR:
                self.assertEqual(status[t.claim(n)], "Supported")

    def test_a_single_ink_digit_needs_the_type_but_four_can_stand_alone(self):
        graph = t.audit(t.rows(), t.MARKS)
        without = ["Type at 38962 ends in 6413", "Type at 52943 ends in 8086"]
        result = graph.run(without, evidence=True)
        status, _, routes = result[t.claim(38962)]
        self.assertEqual(status, "Refuted")
        self.assertEqual(len(routes), 1)
        self.assertIn(FULL, routes[0])
        self.assertNotIn(ERRATUM, routes[0])
        self.assertEqual(result[t.claim(52943)], ("Open", [], []))

    def test_same_set_then_different_questions_reopen(self):
        self.assertEqual(t.tally("babbage", t.MARKS, [t.INK]), (FOUR, []))
        self.assertEqual(t.tally("glaisher", t.MARKS, [t.INK]), (FOUR, [52943]))
        self.assertEqual(t.tally("glaisher", t.ERRATA, [t.INK]), ([52943] + FOUR, []))

    def test_restoring_the_claim_needs_the_mark_and_its_location(self):
        graph = t.audit(t.rows(), t.MARKS)
        missing = [t.INK, t.LINK]
        result = graph.missing(t.claim(52943), missing, without=missing)
        self.assertEqual(result["status"], "open")
        self.assertFalse(result["support"]["additions"])
        fix, = result["opposite"]["additions"]
        self.assertEqual(fix["observations"], [t.INK])
        self.assertEqual(fix["assumptions"], [t.LINK])
        self.assertEqual(fix["status"], "refuted")

    def test_a_disagreeing_note_cannot_certify_a_count(self):
        data = t.rows()
        # Hypothetical replacement. The errata still support the correct ending.
        data[38962]["margin"] = "6411"
        result = t.audit(data, t.MARKS).run()
        self.assertEqual(result[t.claim(38962)], "Contested")
        self.assertEqual(t.tally("babbage", t.MARKS, data=data), (FOUR, [38962]))

    def test_damage_to_the_source_is_not_a_switch_to_print(self):
        text = Path(__file__).with_name("taylor.csv").read_text(encoding="utf-8")
        with TemporaryDirectory() as tmp:
            path = Path(tmp) / "taylor.csv"
            for old, new, reason in [
                (",8086,,5,", ",8086,,,", "margin at 52943"),
                (",8086,,5,", ",8086,,５,", "margin at 52943"),
                ("38962,", "38963,", "seven Taylor rows"),
                ("24626,3939", "24626,3939,", "six Taylor columns"),
            ]:
                with self.subTest(change=new):
                    path.write_text(text.replace(old, new), encoding="utf-8")
                    with self.assertRaisesRegex(ValueError, reason):
                        t.rows(path)


if __name__ == "__main__":
    unittest.main()
