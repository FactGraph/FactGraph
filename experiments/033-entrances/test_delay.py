import csv
import io
import unittest

import delay
import outages


def direct(closed, d):
    """Walk the starts in chronological order. No set shifts."""
    failed = {}
    for code, times in closed.items():
        line = bytearray(365 * 1440)
        for t in times:
            line[t] = 1
        failed[code] = line
    east = west = either = 0
    for es, ep, ws, wp in zip(failed["EL611"], failed["EL609"][d:],
                              failed["EL612"], failed["EL610"][d:]):
        e = not (es or ep)
        w = not (ws or wp)
        east += e
        west += w
        either += e or w
    return either - east, either - west


class DelayTests(unittest.TestCase):
    def test_floors_and_ceilings(self):
        for d, free, limited in [(0, 156, 156), (1, 46, 151), (2, 9, 146)]:
            for capped, floor in [(False, free), (True, limited)]:
                self.assertEqual(delay.certify(d, capped), (floor, 2858))
                times = delay.calendar(d, capped)
                self.assertEqual(delay.losses(times, d), direct(times, d))
                self.assertEqual(direct(delay.calendar(d, capped, True), d), (3271, 2858))

    def test_only_the_clock_changes(self):
        same = delay.calendar(2, True)
        delay.check(same, True)
        self.assertEqual(min(delay.losses(same, 2)), 146)
        self.assertGreaterEqual(min(delay.losses(same, 0)), 156)
        # The full December clock still includes the last two minutes.
        end = 365 * 1440
        self.assertIn(end - 1, delay.calendar(2, False)["EL612"])
        self.assertEqual(delay.period_at(end - 1), "other")

    def test_permute_whole_days_then_break_one_interval(self):
        same = delay.calendar(2, True)
        # Swap the first and second day of March on every lift.
        start = 59 * 1440

        def swap(t):
            if start <= t < start + 1440:
                return t + 1440
            if start + 1440 <= t < start + 2880:
                return t - 1440
            return t

        other = {c: set(map(swap, ts)) for c, ts in same.items()}
        self.assertNotEqual(same, other)
        delay.check(other, True)
        self.assertEqual(delay.losses(other, 2), delay.losses(same, 2))
        # Preserve the hour totals but split one platform outage.
        other["EL609"].remove(start + 610)
        other["EL609"].add(start + 703)
        delay.check(other, False)
        with self.assertRaisesRegex(ValueError, "EL609 3 has 3 runs"):
            delay.check(other, True)

    def test_hours_only_witness_breaks_march_cap(self):
        days = delay.calendar(2, True)
        relaxed = delay.calendar(2, False)
        for code in days:
            march = range(59 * 1440, 90 * 1440)
            days[code].difference_update(march)
            days[code].update(t for t in relaxed[code] if t in march)
        delay.check(days, False)
        with self.assertRaisesRegex(ValueError, "EL609 3 has 20 runs"):
            delay.check(days, True)
        with self.assertRaises(ValueError):
            delay.certify(3, True)

    def test_count_consistency_and_previous_source(self):
        def data(row):
            f = io.StringIO()
            writer = csv.writer(f)
            writer.writerow(outages.FIELDS)
            writer.writerow(row)
            return f.getvalue().encode()

        row = ["2025-01-01T00:00:00.000", "EL609", 5, 1, 3, "116", "601"] + [0] * 6
        with self.assertRaisesRegex(ValueError, "Inconsistent counts"):
            outages.extract(data(row))
        row[2] = 4
        with self.assertRaisesRegex(ValueError, "Source SHA-256"):
            outages.extract(data(row))
