import unittest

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

    def test_two_rows_in_five_copies(self):
        books = copies.read("impressions.csv")
        self.assertEqual(len(books), 5)
        self.assertEqual(len({r["volume"] for r in books}), 5)
        self.assertEqual(sorted(int(r["year"]) for r in books), [1827, 1827, 1831, 1834, 1841])
        self.assertEqual(self.rows[52943]["rounded_true"], 47238085)
        self.assertEqual(self.rows[52943]["rounded_print"], 47238086)
        for book in books:
            with self.subTest(volume=book["volume"]):
                self.assertTrue(book["p35"] and book["p91"] and book["title_page"])
                self.assertEqual(book["tail_52943"], self.rows[52943]["babbage_tail"])
                if book["year"] == "1827":
                    self.assertEqual(copies.two_rows(book, self.rows), [24626, 52943])
                    self.assertEqual(book["tail_24626"], self.rows[24626]["babbage_tail"])
                    self.assertTrue(book["errata_page"])
                    self.assertEqual(book["errata_24626"], self.rows[24626]["errata"])
                else:
                    self.assertEqual(copies.two_rows(book, self.rows), [52943])
                    self.assertEqual(book["tail_24626"], "3939")
                    self.assertFalse(book["errata_page"] or book["errata_24626"])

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
