"""Does every interview keep the promise, including on an impossible sheet?"""

import json
from pathlib import Path
import unittest

from audits import interview
from depths import depths
import lottery
import threshold


class Prices(unittest.TestCase):
    def test_every_sheet(self):
        # The all-sheet proof uses this enumeration for 2 through 11.
        for n in range(2, 13):
            threshold.verify(n)
        self.assertEqual(threshold.verify(6), (26, 3, 6))

    def test_each_cutoff_sees_only_the_promised_prices(self):
        # The worst bill missed a needless question on the all-yes path.
        for n in range(2, 24):
            m = n // 2
            for t in range(n + 1):
                for ticket in threshold.tickets(n):
                    seen = []

                    def answer(k):
                        seen.append(k)
                        return k <= t

                    self.assertEqual(threshold.interview(n, ticket, answer), t)
                    selected = set(range(1 + (ticket // m) % 2, n + 1, 2))
                    expected = selected | ({t, t+1} & set(range(1, n+1)))
                    if t in selected and ticket % m < (t-1)//2:
                        expected.add(t-1)
                    if t+1 in selected and ticket % m >= (t+1)//2:
                        expected.add(t+2)
                    self.assertCountEqual(seen, expected)

    def test_alternating_sheet_at_six_prices(self):
        # Asking the whole selected list first costs 4 + 2/3 on this sheet.
        flags = 0
        for ticket in threshold.tickets(6):
            seen = []

            def answer(k):
                seen.append(k)
                return k % 2 == 1

            flags += threshold.interview(6, ticket, answer) is None
            self.assertEqual(len(seen), 4)
        self.assertEqual(flags, 4)

    def test_missed_reversal(self):
        def forget(n, ticket, reply):
            # A working identification rule with no checks.
            for j in range(1, n + 1):
                if not reply(j):
                    return j-1
            return n

        with self.assertRaisesRegex(AssertionError, "detection"):
            threshold.verify(6, forget)

    def test_sheets_beside_the_odd_cutoffs(self):
        for n in range(2, 20):
            model = {(1 << i)-1 for i in range(n+1)}
            group = {(1 << i)-1 for i in range(1, n, 2)}
            m = n // 2
            self.assertEqual(len(lottery.neighbours(group, model, n)), m*(n-2)-(m-1))


class Menus(unittest.TestCase):
    def test_depths(self):
        self.assertEqual(depths(3, 0b10000001), (0, 1, 1))
        self.assertEqual(depths(3, 255), (3, 3, 3))
        self.assertEqual(depths(9, 1), (0, 0, 0))
        self.assertEqual(depths(6, sum(1 << ((1 << i)-1) for i in range(7))), (2, 3, 3))
        with self.assertRaises(ValueError):
            depths(3, 0)

    def test_tiny_families(self):
        best = {}
        for family in range(1, 256):
            xs = [x for x in range(8) if family >> x & 1]
            d = max(sum((x ^ y).bit_count() == 1 for y in xs) for x in xs)
            e = max(interview(3, family, lambda j: x >> j & 1, "even")[1].bit_count()
                    for x in xs)
            moves = [sum(1 << x for x in xs if x & bit) for bit in [1, 2, 4]]
            best[family] = min((1 + max(best[s], best[family - s])
                                for s in moves if 0 < s < family), default=0)
            self.assertEqual(depths(3, family), (d, best[family], e))

    def test_saved_counts(self):
        data = json.loads(Path(__file__).with_name("depths.json").read_text())
        cells = {tuple(map(int, k.split())): v for k, v in data.items()}
        self.assertTrue(all(d <= h <= e <= 9 for d, h, e in cells))
        self.assertEqual(sum(cells.values()), 388)
        self.assertEqual(sum(v for (d, h, _), v in cells.items() if d == h), 353)
        self.assertEqual([sum(k[j]*v for k, v in cells.items()) for j in range(3)],
                         [2497, 2532, 2544])

    def test_witnesses(self):
        rows = lottery.TICKETS.read_text().splitlines()
        lottery.check(rows)
        lottery.check(rows[6::-1] + rows[:6:-1])
        # Same cost and all scripts legal. A repeated ticket loses detection.
        rows[10] = rows[7]
        self.assertEqual(lottery.upper(rows[7:]), (106, 106, 7))
        with self.assertRaisesRegex(ValueError, "detection"):
            lottery.check(rows)

    def test_identification(self):
        for broken in ["!", ".", "a", "aa", "z", lottery.TICKETS.read_text()]:
            with self.assertRaises(ValueError):
                lottery.read(broken)
        words = lottery.MODEL
        transformed = [int(f"{x ^ 42:09b}"[::-1], 2) for x in words]
        self.assertEqual(lottery.canonical(words), lottery.canonical(transformed))
        self.assertNotEqual(lottery.canonical((words - {0}) | {511}), lottery.canonical(words))


if __name__ == "__main__":
    unittest.main()
