import csv
import io
import unittest
from itertools import product

from choices import ALL, SIXTH, apart, bounds, check, extra, limits, losses, periods, together
from hours import Block, FIELDS, HERE, encode, minute, partition, saved, verify


def from_schedule(masks, pairs, length):
    """Look at actual choices in each slot, independently of the bitset formulas."""
    missed = [0] * len(pairs)
    for t in range(length):
        down = {i for i, m in enumerate(masks) if m & (1 << t)}
        works = [not down.intersection(route) for route in pairs]
        if any(works):
            for i, ok in enumerate(works):
                missed[i] += int(not ok)
    return tuple(missed)


class ChoiceTests(unittest.TestCase):
    def test_every_three_minute_history(self):
        # Each of the five components has eight possible histories.
        for pairs in (SIXTH, ALL):
            by_totals = {}
            for masks in product(range(8), repeat=5):
                down = tuple(m.bit_count() for m in masks)
                score = from_schedule(masks, pairs, 3)
                self.assertEqual(losses(masks, pairs), score)
                by_totals.setdefault(down, set()).add(score)
            self.assertEqual(len(by_totals), 4**5)
            for down, scores in by_totals.items():
                block = Block(3, down)
                lo, hi = limits(block, pairs)
                self.assertEqual(lo, tuple(map(min, zip(*scores))))
                self.assertIn(lo, scores)  # All the minima can hold together.
                witness = together(block, pairs)
                check(block, witness)
                self.assertEqual(from_schedule(witness, pairs, 3), lo)
                if sum(down) <= 3:
                    self.assertEqual(hi, tuple(map(max, zip(*scores))))
                    self.assertIn(hi, scores)
                    self.assertEqual(from_schedule(apart(block), pairs, 3), hi)

    def test_not_enough_minutes_to_stagger(self):
        block = Block(2, (1, 1, 1, 1, 0))
        with self.assertRaisesRegex(ValueError, "Disjoint"):
            bounds([block], SIXTH)

    def test_shared_lift(self):
        # EL610 down makes both west routes unavailable.
        self.assertEqual(losses((0, 1, 0, 0, 0), ALL), (0, 1, 1))
        self.assertEqual(extra([Block(10, (2, 1, 1, 0, 0))]), (0, 0))

    def test_in_hindsight(self):
        # A different corner wins each block. One choice for the whole period.
        east = Block(10, (0, 1, 0, 0, 0))
        west = Block(10, (2, 0, 0, 0, 0))
        self.assertEqual(min(bounds([east, west], SIXTH)[0]), 1)

    def test_record(self):
        rows = saved()
        self.assertEqual(encode(rows), (HERE / "minutes.csv").read_text())
        views = dict(periods(rows))
        self.assertEqual(views["Year"], [Block(525600, (1226, 1331, 2045, 1527, 3257))])
        for key, low2, low3, high2 in (
            ("Year", (0, 0), (0, 0, 399), (3271, 2858)),
            ("Months", (250, 0), (261, 3, 1877), (3271, 2858)),
            ("Split", (512, 156), (535, 186, 2070), (3271, 2858)),
            ("AM only", (147, 112), (147, 112, 463), (147, 112)),
        ):
            self.assertEqual(bounds(views[key], SIXTH), (low2, high2))
            a, b = bounds(views[key], ALL)
            self.assertEqual((a, b[:2]), (low3, high2))
        self.assertEqual(extra(views["Split"]), (0, 1432))
        self.assertEqual(extra(views["AM only"]), (0, 0))
        self.assertEqual(sum(b.minutes for b in views["AM only"]), 87600)
        self.assertTrue(all(sum(v > 0 for v in b.down[:4]) <= 1 for b in views["AM only"]))

    def test_same_five_records_support_three_histories(self):
        totals = []
        for schedule in (lambda b: together(b, SIXTH), lambda b: together(b, ALL), apart):
            masks = [schedule(b) for b in saved().values()]
            totals.append(tuple(
                min(map(sum, zip(*(losses(m, routes) for m in masks))))
                for routes in (SIXTH, ALL)
            ))
        self.assertEqual(totals, [(156, 284), (186, 186), (2858, 2858)])

    def test_different_comparisons(self):
        december = saved()[12, "PM"]
        self.assertEqual(december.down, (0, 0, 96, 37, 20))
        self.assertEqual(bounds([december], ALL)[0], (76, 17, 0))
        self.assertEqual(extra([december]), (0, 37))
        # With just 20 simultaneous failures, Seventh never adds a minute.
        masks = together(december, ALL)
        self.assertEqual(losses(masks, SIXTH)[1], 17)
        self.assertEqual(losses(masks, ALL)[1], 17)


def synthetic():
    # All 60 records on a complete clock. Construct them from the compact file.
    rows = saved()
    result = [FIELDS]
    for month in range(1, 13):
        am, pm, other = [rows[month, k] for k in ("AM", "PM", "other")]
        for j, code in enumerate(("EL609", "EL610", "EL611", "EL612", "EL615")):
            row = [f"2025-{month:02}-01T00:00:00.000", code, "322" if j == 4 else "116", "601"]
            for group in ((am,), (pm,), (am, pm, other)):
                clock = sum(b.minutes for b in group)
                row.extend(((clock - sum(b.down[j] for b in group)) / 60, clock / 60))
            result.append(row)
    return result


def raw(records):
    buf = io.StringIO()
    csv.writer(buf).writerows(records)
    return buf.getvalue().encode()


class HourTests(unittest.TestCase):
    def test_fields(self):
        rows = synthetic()
        self.assertEqual(partition(raw(rows)), saved())
        self.assertEqual(partition(raw(rows[:1] + rows[:0:-1])), saved())
        with self.assertRaisesRegex(ValueError, "SHA-256"):
            verify(raw(rows))

    def test_wrong_clocks_even_if_ratio_unchanged(self):
        rows = synthetic()
        rows[1][4:6] = (120, 120)
        with self.assertRaisesRegex(ValueError, "Clock"):
            partition(raw(rows))

    def test_bad_records(self):
        rows = synthetic()
        for bad in (rows[:-1], rows + [rows[-1]], rows[1:]):
            with self.assertRaises(ValueError):
                partition(raw(bad))
        rows[1][8] = 744  # More PM downtime than whole-month downtime.
        with self.assertRaises(ValueError):
            partition(raw(rows))
        for text in ("0.0001", "", "NaN", "Infinity"):
            with self.assertRaises(ValueError):
                minute(text)
        self.assertEqual(minute("123.99999999999999"), 7440)
