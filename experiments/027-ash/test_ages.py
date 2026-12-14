"""Offline checks on the extract. Rebuild it separately with workbook.py."""

from collections import Counter
from dataclasses import replace
from decimal import Decimal, localcontext
from fractions import Fraction
from itertools import combinations
from unittest import TestCase, main

import ages
import sites


class Results(TestCase):
    @classmethod
    def setUpClass(cls):
        cls.rows = ages.read()
        cls.k = {row.k: row for row in cls.rows if row.k}
        cls.r = {row.r: row for row in cls.rows if row.r}
        cls.shared = [row for row in cls.rows if row.k and row.r]

    def test_sources(self):
        self.assertEqual((len(self.k), len(self.r), len(self.shared)), (192, 194, 191))
        self.assertEqual([row.k for row in self.rows if not row.r], [232])
        self.assertEqual([row.r for row in self.rows if not row.k], [193, 194, 195])
        self.assertIn("Plateau Tuff", self.k[232].label)
        self.assertIn("Z coal", self.r[232].label)
        self.assertIs(self.r[232], self.k[228])
        self.assertNotEqual(self.k[58].label, self.k[61].label)
        self.assertEqual(self.k[58].inputs(), self.k[61].inputs())
        self.assertIn("KBC-144", self.k[171].label)
        self.assertIn("KBC-109", self.k[170].label)
        self.assertEqual(self.k[170].age, self.k[171].age)

    def test_same_line_is_not_an_identity(self):
        locators = sorted(self.k.keys() & self.r.keys())
        self.assertEqual(len(locators), 186)
        self.assertEqual(sum(self.k[n] != self.r[n] for n in locators), 30)
        order = ages.compare([(self.k[n].kuiper, self.r[n].renne) for n in locators])
        self.assertEqual(
            (order["reversed"], order["untied"], order["new tie"]), (652, 2, 1)
        )

    def test_ages(self):
        ages.verify(self.rows)
        # A second implementation using higher precision and a different
        # route through exp and log. Check the workbook's stored numbers.
        with localcontext() as ctx:
            ctx.prec = 55
            for row in self.rows:
                rate = Decimal(row.rate) * Decimal("1e-8")

                def exp1(ma):
                    return (
                        rate * Decimal(ma.numerator) / Decimal(ma.denominator)
                    ).exp() - 1

                ratio = exp1(row.age) / exp1(row.standard)
                for val, (standard, units) in [
                    (row.kuiper, ages.K),
                    (row.renne, ages.R),
                ]:
                    if val is None:
                        continue
                    lam = Decimal(units) * Decimal("1e-8")
                    estimate = (
                        1 + ratio * ((lam * Decimal(standard)).exp() - 1)
                    ).ln() / lam
                    self.assertLess(abs(estimate - Decimal(val)), Decimal("2e-12"))

    def test_common_scale(self):
        ranks = ages.ranks(self.rows)
        self.assertEqual(len(set(ranks)), 184)
        for scale in (ages.K, ages.R, ("27.5", 55000)):
            values = [row.on(scale) for row in self.rows]
            c = ages.compare(zip(ranks, values, strict=True))
            self.assertEqual(c, Counter(kept=18904, tied=11))
        c = ages.compare((row.kuiper, row.renne) for row in self.shared)
        self.assertEqual(c, Counter(kept=18134, tied=11))

    def test_recalibration(self):
        for s in ("kuiper", "renne"):
            counts = ages.compare((row.age, getattr(row, s)) for row in self.shared)
            self.assertEqual(
                counts, Counter(kept=17747, tied=11, untied=4, reversed=383)
            )
        self.assertEqual(
            ages.compare((t.age, t.kuiper) for t in self.k.values())["reversed"], 383
        )
        self.assertEqual(
            ages.compare((t.age, t.renne) for t in self.r.values())["reversed"], 420
        )
        for a, b in combinations(self.shared, 2):
            if (a.standard, a.rate) == (b.standard, b.rate):
                self.assertEqual(a.age < b.age, a.kuiper < b.kuiper)
                self.assertEqual(a.age > b.age, a.kuiper > b.kuiper)
        self.assertLess(self.k[61].age, self.k[170].age)
        self.assertGreater(self.k[61].kuiper, self.k[170].kuiper)
        self.assertGreater(self.k[61].renne, self.k[170].renne)

    def test_exceptions(self):
        cross = [
            row.k for row in self.shared if row.kuiper < ages.SNAKEBITE < row.renne
        ]
        self.assertEqual(cross, [20, 110])
        self.assertTrue(all(row.kuiper < row.renne for row in self.shared))
        rounded = ages.compare(
            (round(t.kuiper, 3), round(t.renne, 3)) for t in self.shared
        )
        self.assertEqual(rounded, Counter(kept=18131, tied=13, **{"new tie": 1}))
        self.assertGreater(self.k[52].renne, self.k[129].renne)
        self.assertEqual(round(self.k[52].renne, 3), round(self.k[129].renne, 3))
        gaps = [
            (a.k, b.k)
            for a, b in combinations(self.shared, 2)
            if (abs(a.kuiper - b.kuiper) < 1) != (abs(a.renne - b.renne) < 1)
        ]
        self.assertEqual(gaps, [(133, 202), (174, 196), (202, 218), (202, 219)])

    def test_locations(self):
        for n, label in [
            (61, "Onefour tuff upper"),
            (62, "DPP tuff upper"),
            (232, "Plateau Tuff"),
        ]:
            self.assertAlmostEqual(sites.age(sites.LEGACY[label]), float(self.k[n].age))
        self.assertAlmostEqual(
            sites.km("Onefour tuff upper", "LCZ2"), 196.889, places=3
        )
        self.assertAlmostEqual(sites.km("DPP tuff upper", "LCZ2"), 0.528, places=3)
        self.assertLess(sites.km("Plateau Tuff", "CD082717-1"), 0.002)
        dated = sites.age(sites.ZIRCON["CD082717-1"])
        self.assertAlmostEqual(float(self.k[232].age) - dated, 0.471)
        self.assertAlmostEqual(self.k[232].kuiper - dated, 1.4596, places=4)
        self.assertAlmostEqual(
            sites.age(sites.ZIRCON["KBC-109"]) - sites.age(sites.ZIRCON["KBC-144"]),
            0.182,
        )

    def test_bad_data(self):
        target = self.k[61]
        with self.assertRaisesRegex(ValueError, "age changed"):
            ages.verify([replace(target, kuiper=target.kuiper + 0.001)])
        with self.assertRaisesRegex(ValueError, "out of range"):
            ages.ranks([replace(target, rate=-1)])
        # Refuse to decide if two distinct inputs are too close for our bound.
        other = replace(target, age=target.age + Fraction(1, 10**20))
        with self.assertRaisesRegex(ValueError, "uncertain order"):
            ages.ranks([target, other])


if __name__ == "__main__":
    main()
