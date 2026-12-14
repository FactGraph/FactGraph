from fractions import Fraction
import unittest
from unittest.mock import patch

import check
import copies


class Pages(unittest.TestCase):
    def setUp(self):
        data = copies.read()
        self.rows = {int(r["number"]): copies.compare(r) for r in data}
        self.assertEqual(len(data), len(self.rows))

    def test_all_six_appear_at_seven_places(self):
        six = {24626, 38962, 57628, 57629, 63747, 67951}
        self.assertEqual(
            {n for n, r in self.rows.items() if r["group"] in {"pair", "comparison"}}, six
        )
        for n in six:
            r = self.rows[n]
            self.assertIs(r["agrees"], True, n)
            self.assertNotEqual(r["rounded_true"], r["rounded_print"], n)
        self.assertEqual(
            [n for n in sorted(six) if self.rows[n]["tail_matches"] is False], [24626]
        )
        self.assertEqual(sum(self.rows[n]["tail_matches"] is True for n in six), 5)
        self.assertEqual(self.rows[24626]["babbage_tail"], "3940")
        self.assertEqual(self.rows[24626]["rounded_true"], 43913939)
        self.assertEqual(self.rows[24626]["rounded_print"], 43913940)

    def test_two_transcriptions_of_the_original_pair_agree(self):
        values = {n: value for n, value, _ in check.ROWS}
        for n in (57628, 57629):
            self.assertEqual(values[n], self.rows[n]["printed"])
            self.assertEqual(self.rows[n]["position"], 8)

    def test_six_printed_endings_with_and_without_the_errata(self):
        six = {24626, 38962, 57628, 57629, 63747, 67951}
        self.assertEqual({n for n, r in self.rows.items() if r["notice"]}, six)
        self.assertEqual({n for n, r in self.rows.items() if r["errata"]}, {24626})
        for n in six:
            r = self.rows[n]
            self.assertIs(r["applied_matches"], True, n)
            self.assertIs(r["notice_matches"], n != 24626, n)
            self.assertEqual(r["babbage_tail"], r["notice"][-4:])
        self.assertEqual(self.rows[24626]["notice"], "3913940")
        self.assertEqual(self.rows[24626]["errata"], "3939")
        self.assertIsNone(self.rows[52943]["notice_matches"])

    def test_three_printed_lines_on_each_page(self):
        lines = copies.read("bombay.csv")
        self.assertEqual([int(r["first"]) for r in lines], [24610, 24620, 24630, 52930, 52940, 52950])
        off = {}
        for row in lines:
            first = int(row["first"])
            self.assertEqual(row["page"], "35" if first < 50000 else "91")
            for i in range(10):
                value = row["prefix"] + row[str(i)]
                self.assertRegex(value, r"^[0-9]{8}$")
                if int(value) != copies.seven_places(first + i):
                    off[first + i] = int(value)
        self.assertEqual(off, {24626: 43913940, 52943: 47238086})

    def test_two_rows_in_dated_copies(self):
        books = copies.read("impressions.csv")
        matches = {
            "sTPQsLhmQ5sC": (1827, [24626, 52943]),
            "piNNAAAAMAAJ": (1827, [24626, 52943]),
            "india.history.resource.37569": (1827, [24626, 52943]),
            "P11HAAAAYAAJ": (1831, [52943]),
            "nzUAAAAAQAAJ": (1834, [52943]),
            "6yXOAAAAMAAJ": (1841, [52943]),
            "tablelogarithms01babbgoog": (1841, [52943]),
            "bub_gb_qD5wRgrz20kC": (1844, [52943]),
            "tableoflogarithm00char": (1889, []),
            "BabbagesLogarithmTables": (1915, []),
        }
        self.assertCountEqual([book["volume"] for book in books], matches.keys())
        self.assertEqual(self.rows[52943]["rounded_true"], 47238085)
        self.assertEqual(self.rows[52943]["rounded_print"], 47238086)
        for book in books:
            volume = book["volume"]
            year, expected = matches[volume]
            with self.subTest(volume=volume):
                self.assertNotIn(None, book)
                self.assertNotIn(None, book.values())
                self.assertTrue(book["p35"] and book["p91"] and book["title_page"])
                self.assertEqual(int(book["year"]), year)
                self.assertEqual(copies.two_rows(book, self.rows), expected)
                if year == 1827:
                    self.assertTrue(book["errata_page"])
                    self.assertEqual(book["errata_24626"], self.rows[24626]["errata"])
                else:
                    self.assertFalse(book["errata_page"] or book["errata_24626"])
                # A third wrong value need not match either of our predictions.
                for n in (24626, 52943):
                    source = "rounded_print" if n in expected else "rounded_true"
                    self.assertEqual(book[f"tail_{n}"], str(self.rows[n][source])[-4:])
                self.assertEqual(book["dot_24626"], "" if volume == "piNNAAAAMAAJ" else "1")
                self.assertEqual(book["dot_52943"], "1" if 52943 in expected else "0")

    def test_dot_carries_information_at_only_one_of_the_two_rows(self):
        def pair(n):
            return self.rows[n]["dot_from_print"], self.rows[n]["dot_from_truth"]

        self.assertEqual(pair(24626), (True, True))
        self.assertEqual(pair(52943), (True, False))

    def test_same_integer_can_have_an_unsettled_mark(self):
        scale = 10**7
        below, above = Fraction(99, 10 * scale), Fraction(101, 10 * scale)
        self.assertEqual(copies.round_and_mark(below), (10, True))
        self.assertEqual(copies.round_and_mark(above), (10, False))
        self.assertEqual(copies.round_and_mark(Fraction(10, scale)), (10, False))
        with patch.object(check, "log10_bounds", return_value=(below, above)):
            with self.assertRaises(ArithmeticError):
                copies.seven_and_mark(24626)

    def test_zurich_differences_independently_give_the_same_digits(self):
        with patch.object(check, "log10_bounds", side_effect=AssertionError):
            value = copies.adjacent()
        self.assertEqual(value, "4.7238085468")
        self.assertEqual(value, self.rows[52943]["correct"])
        self.assertEqual(check.units(self.rows[52943]["printed"]) - check.units(value), 400)

    def test_missing_digits_and_a_third_reading(self):
        book = copies.read("impressions.csv")[0]
        with self.assertRaises(ValueError):
            copies.two_rows(dict(book, tail_24626=""), self.rows)
        # This is wrong, but it does not reproduce the particular error we count.
        self.assertEqual(copies.two_rows(dict(book, tail_24626="3941"), self.rows), [52943])
        with self.assertRaises(ValueError):
            copies.compare(dict(copies.read()[0], notice="3940"))

    def test_67952_would_escape_a_seven_place_check(self):
        a, b = (self.rows[n] for n in (67951, 67952))
        for r in (a, b):
            self.assertEqual(check.units(r["printed"]) - check.units(r["correct"]), -100)
        self.assertIs(b["agrees"], True)
        self.assertEqual(b["rounded_true"], b["rounded_print"])

    def test_errata_and_missing_digit(self):
        for n in (49880, 60400):
            self.assertIs(self.rows[n]["agrees"], True)
        self.assertIsNone(self.rows[60844]["agrees"])
        self.assertEqual(self.rows[60844]["to_digit"], "7")

    def test_bad_readings_can_disagree(self):
        row = copies.read()[0]
        self.assertIs(copies.compare(dict(row, lausanne_digit="9"))["agrees"], False)
        self.assertIs(copies.compare(dict(row, babbage_tail="3939"))["tail_matches"], True)
        with self.assertRaises(ValueError):
            copies.compare(dict(row, zurich_print="4.3913938852"))


if __name__ == "__main__":
    unittest.main()
