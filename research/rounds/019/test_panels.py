import unittest

from panels import (chosen, clinician_votes, denominators, possible_patients,
                    qualifies, read, replay, screening, votes)


class TestShortlist(unittest.TestCase):
    def setUp(self):
        self.items = read()
        self.voted = [x for x in self.items if screening(x) == "vote"]

    def test_shortlist(self):
        replay(self.items)
        self.assertEqual(sum(int(r["pool"]) for r in self.items), 10)
        self.assertEqual(sum(screening(r) == "direct" for r in self.items), 6)
        self.assertEqual(len(self.voted), 5)
        self.assertEqual(sum(map(chosen, self.items)), 9)
        extra, = [r for r in self.voted if r["pool"] == "0"]
        self.assertEqual((extra["measure"], extra["groups"]),
                         ("Patient wants more information", "CRL"))
        self.assertEqual(sum("P" in r["groups"] and screening(r) == "stop"
                             for r in self.items), 6)
        self.assertEqual([r["measure"] for r in self.items if chosen(r) and "P" not in r["groups"]],
                         ["Enough time"])

    def test_paired_meetings(self):
        self.assertEqual([votes(r) for r in self.voted], [(6, 2), (7, 3), (1, 8), (0, 0), (4, 8)])
        self.assertFalse(any(min(votes(r)) > 4 for r in self.voted))
        self.assertEqual(sum(max(votes(r)) > 4 for r in self.voted), 4)
        # The same pooled totals can hide different levels of agreement.
        for r in self.voted:
            swapped = dict(r, meeting_1=r["meeting_2"], meeting_2=r["meeting_1"])
            self.assertEqual(chosen(r), chosen(swapped))
        with self.assertRaisesRegex(ValueError, "final list"):
            changed = [dict(r, meeting_1="0") if r["measure"] == "Satisfaction with communication"
                       else r for r in self.items]
            replay(changed)

    def test_bounds(self):
        for r in self.items:
            if r["high"]:
                self.assertEqual(len(denominators(r)), 1)
                self.assertEqual(possible_patients(r), possible_patients(r, strict=True))
        for r, sizes in [(self.voted[0], [(53, 14, 34), (54, 15, 34)]),
                         (self.voted[-1], [(53, 23, 37)])]:
            self.assertEqual({(n, h) for h, _, n in possible_patients(r)},
                             {(n, h) for n, lo, hi in sizes for h in range(lo, hi+1)})
        self.assertTrue(qualifies(14, 3, 20))
        self.assertFalse(qualifies(14, 3, 20, strict=True))

    def test_patient_witnesses(self):
        sizes = (53, 53, 14, 6)
        for highs in ((14, 53, 14, 6), (34, 38, 10, 5)):
            self.assertEqual(sum(highs), 87)
            for high, low, size, passed in zip(highs, (4, 0, 0, 0), sizes,
                                               (False, True, True, True), strict=True):
                self.assertLessEqual(high + low, size)
                self.assertEqual(qualifies(high, low, size), passed)

    def test_professional_majorities(self):
        possibilities = [{2*h > n for h, n in clinician_votes(*votes(r))}
                         for r in self.voted]
        self.assertEqual(possibilities, [{False, True}]*3 + [{False}, {True}])


if __name__ == "__main__":
    unittest.main()
