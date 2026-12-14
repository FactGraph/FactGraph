import unittest

import check
import copies
import letters


class April(unittest.TestCase):
    def test_all_54_possible_changes(self):
        expected = {
            24626: "", 38962: "2", 57628: "01234", 57629: "56789",
            63747: "56789", 67951: "56789",
        }
        rows = letters.letters()
        self.assertEqual([int(row["number"]) for row in rows], list(expected))
        for row in rows:
            n, position = int(row["number"]), int(row["bar_decimal"])
            options = letters.endings(row["april_last_five"], position)
            self.assertEqual(len(options), 9)
            fits = "".join(d for d, answer in options.items()
                           if answer == row["april_middle"][-2:])
            self.assertEqual(fits, expected[n])
            # Independent check against the full ten digits in the May letter.
            # The test in letters.py needed only the last five in April.
            for digit, end in options.items():
                digits = list(row["may_print"])
                digits[position - 1] = digit
                rounded = int("".join(digits[:7])) + (digits[7] >= "5")
                self.assertEqual(str(rounded)[-2:], end)

    def test_moving_the_bar_one_place_changes_the_answer(self):
        on_nine = letters.endings("39751", 7)
        self.assertEqual(set(on_nine.values()), set(map(str, range(31, 40))))
        on_seven = letters.endings("39751", 8)
        self.assertEqual({d for d in on_seven if on_seven[d] == "40"}, set("5689"))

    def test_carry_and_ambiguous_inputs(self):
        self.assertEqual(letters.endings("98999", 7)["9"], "00")
        self.assertEqual(letters.endings("00501", 8)["2"], "00")
        for tail, bar in (("39751", 5), ("39751", 11), ("39?51", 7), ("1234", 7),
                          ("74500", 7)):
            with self.assertRaises(ValueError):
                letters.endings(tail, bar)

    def test_two_reports_and_the_letter(self):
        zurich = {r["number"]: r for r in copies.read()}
        for row in letters.letters():
            printed, fixed = row["may_print"], row["may_correction"]
            n = int(row["number"])
            book = zurich[str(n)]
            self.assertEqual("4." + printed, book["zurich_print"])
            self.assertEqual(row["april_last_five"], printed[-5:])
            self.assertEqual(len(fixed), 10)
            changed = [i for i, (a, b) in enumerate(zip(printed, fixed), 1) if a != b]
            self.assertEqual(changed, [int(row["bar_decimal"])])
            self.assertEqual("4." + fixed, check.text(check.certified(n)[0]))
            # Keep the one abbreviation as printed. Expand it only for comparison.
            middle = row["april_middle"]
            if n == 57629:
                self.assertEqual(middle, "411")
                middle = "7606" + middle
            self.assertEqual(middle, book["notice"])
            self.assertEqual(int(middle) == copies.seven_places(n) % 10**7, n != 24626)
            self.assertEqual((int(printed) + 500) // 1000 == int(middle), n == 24626)


class Differences(unittest.TestCase):
    def test_from_either_end_and_from_the_bounds(self):
        expected = {int(r["number"]): "4." + r["may_correction"] for r in letters.letters()}
        expected[67952] = "4.8322022436"
        rebuilt = {}
        for start, first, steps, last in letters.RUNS:
            run = letters.rebuild(start, first, steps, last)
            self.assertTrue(rebuilt.keys().isdisjoint(run))
            rebuilt.update(run)
            value = check.units(last)
            self.assertEqual(value, check.certified(start + len(steps))[0])
            for i in range(len(steps) - 1, -1, -1):
                value -= steps[i]
                self.assertEqual(value, check.units(run[start + i] if i else first))
                self.assertEqual(value, check.certified(start + i)[0])
        self.assertEqual(rebuilt, expected)

    def test_equal_errors_cancel_in_one_difference(self):
        rows = {int(r["number"]): check.units(r["zurich_print"]) for r in copies.read()}
        self.assertEqual(rows[67952] - rows[67951], 63912)
        for n in (67951, 67952):
            self.assertEqual(rows[n] - check.certified(n)[0], -100)

    def test_wrong_step_and_compensating_slips(self):
        n, first, (left, right), last = letters.RUNS[0]
        with self.assertRaises(ValueError):
            letters.rebuild(n, first, (left + 1000, right), last)
        # Meeting the far end cannot certify the intervening row on its own.
        result = letters.rebuild(n, first, (left + 1000, right - 1000), last)
        self.assertEqual(result[24626], "4.3913939751")


if __name__ == "__main__":
    unittest.main()
