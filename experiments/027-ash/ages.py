"""Recheck the two age columns and compare orders. Python 3.10+, standard library."""

import argparse
from collections import Counter
import csv
from dataclasses import dataclass
from fractions import Fraction
from functools import cache
from itertools import combinations
from math import expm1, factorial, log1p
from pathlib import Path

DATA = Path(__file__).with_name("ages.csv")
# Standard ages in Ma, decay rates in units of 10^-14 per year.
K = ("28.201", 54630)
R = ("28.294", 55305)
SNAKEBITE = 72.5  # G6, uranium-lead. No formula in O6.


def check(condition, why):
    if not condition:
        raise ValueError(why)


@dataclass(frozen=True)
class Row:
    k: int | None
    r: int | None
    label: str
    age: Fraction
    standard: Fraction
    rate: int
    kuiper: float | None
    renne: float | None

    def inputs(self):
        # Convert Ma to years. Keep the decimal inputs exact for the order check.
        per_ma = Fraction(self.rate, 100_000_000)
        return self.age * per_ma, self.standard * per_ma

    def on(self, scale):
        x, y = self.inputs()
        fcs, rate = scale
        per_ma = rate / 100_000_000
        ratio = expm1(x) / expm1(y)
        return log1p(ratio * expm1(float(fcs) * per_ma)) / per_ma


def read(path=DATA):
    rows = []
    with path.open(newline="", encoding="utf-8") as f:
        for item in csv.DictReader(f):

            def cell(name, kind):
                return kind(item[name]) if item[name] else None

            label = " / ".join(
                item[k] for k in ("reference", "sample", "info", "unit") if item[k]
            )
            row = Row(
                cell("k_row", int),
                cell("r_row", int),
                label,
                Fraction(item["legacy_ma"]),
                Fraction(item["equivalent_ma"]),
                int(item["rate_1e-14"]),
                cell("k_ma", float),
                cell("r_ma", float),
            )
            check((row.k is None) == (row.kuiper is None), "incomplete Kuiper row")
            check((row.r is None) == (row.renne is None), "incomplete Renne row")
            check(row.k or row.r, "missing both locators")
            rows.append(row)
    for sheet in ("k", "r"):
        keys = [getattr(row, sheet) for row in rows if getattr(row, sheet)]
        check(len(keys) == len(set(keys)), "duplicate worksheet row")
    return rows


@cache
def envelope(x, terms=7):
    """Rational bounds for exp(x) - 1. See Recalibration.exponential."""
    check(
        isinstance(x, Fraction) and 0 < x <= 1 and terms > 0,
        "Taylor bound out of range",
    )
    p = sum(x**i / factorial(i) for i in range(1, terms))
    e = x**terms * Fraction(terms + 1, factorial(terms) * terms)
    return p - e, p + e


def ranks(rows):
    """Separate every distinct input pair using only rational arithmetic."""
    bands = []
    for args in {row.inputs() for row in rows}:
        x, y = args
        low, high = envelope(x)
        a, b = envelope(y)
        check(low > 0 and a > 0, "bound too wide for positive ratio")
        bands.append((low / b, high / a, args))
    bands.sort()
    for left, right in zip(bands, bands[1:]):
        check(left[1] < right[0], "uncertain order, refine the bounds")
    order = {key: i for i, (_, _, key) in enumerate(bands)}
    return [order[row.inputs()] for row in rows]


def compare(pairs):
    """Count strict reversals separately from ties lost and gained."""

    def sign(a, b):
        return (a > b) - (a < b)

    changes = Counter()
    for (a, b), (c, d) in combinations(pairs, 2):
        before = sign(a, c)
        after = sign(b, d)
        if before == after:
            changes["kept" if before else "tied"] += 1
        elif not before:
            changes["untied"] += 1
        elif not after:
            changes["new tie"] += 1
        else:
            changes["reversed"] += 1
    return changes


def verify(rows):
    order = ranks(rows)
    for attr, scale in [("kuiper", K), ("renne", R)]:
        data = []
        for row, rank in zip(rows, order, strict=True):
            value = getattr(row, attr)
            if value is not None:
                check(
                    abs(row.on(scale) - value) < 2e-12, f"age changed for {row.label}"
                )
                data.append((rank, value))
        counts = compare(data)
        check(
            counts["kept"] + counts["tied"] == counts.total(),
            "cached ages disagree with ratio order",
        )


def report(rows):
    verify(rows)
    k = {row.k: row for row in rows if row.k}
    r = {row.r: row for row in rows if row.r}
    common = [row for row in rows if row.k and row.r]
    both = [(row.kuiper, row.renne) for row in common]
    same_line = [(k[n].kuiper, r[n].renne) for n in sorted(k.keys() & r.keys())]
    tests = {
        "Same line number (wrong)": same_line,
        "Same entries": both,
        "Same entries, three decimals": [(round(x, 3), round(y, 3)) for x, y in both],
        "Include fixed uranium-lead age": both + [(SNAKEBITE, SNAKEBITE)],
        "Legacy to Kuiper, matched": [(row.age, row.kuiper) for row in common],
        "Legacy to Renne, matched": [(row.age, row.renne) for row in common],
        "Legacy to Kuiper, whole tab": [(row.age, row.kuiper) for row in k.values()],
        "Legacy to Renne, whole tab": [(row.age, row.renne) for row in r.values()],
    }
    print(
        "Comparison                        Rows    Pairs  Reversed  Ties lost  New ties"
    )
    for name, pairs in tests.items():
        c = compare(pairs)
        print(
            f"{name:33} {len(pairs):4} {c.total():8} {c['reversed']:9} {c['untied']:10} {c['new tie']:9}"
        )
    print("Kuiper only", sorted(row.k for row in k.values() if not row.r))
    print("Renne only", sorted(row.r for row in r.values() if not row.k))
    print("Pairs crossing a gap of one million years (Kuiper row numbers)")
    for a, b in combinations(common, 2):
        first, second = abs(a.kuiper - b.kuiper), abs(a.renne - b.renne)
        if (first < 1) != (second < 1):
            print(f"  {a.k:3} and {b.k:3}   {first:.6f} to {second:.6f} Ma")


def show(row):
    print(row.label)
    print(f"  Original {float(row.age):.6f} Ma")
    for name, number, value, scale in (
        ("Kuiper", row.k, row.kuiper, K),
        ("Renne", row.r, row.renne, R),
    ):
        source = f"O{number}" if number else "our calculation, absent from this tab"
        age = value if number else row.on(scale)
        print(f"  {name} {age:.6f} Ma ({source})")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "cells", nargs="*", help="K61 for Kuiper row 61 or R193 for Renne row 193"
    )
    args = parser.parse_args()
    rows = read()
    if not args.cells:
        report(rows)
        return
    index = {
        f"{tag}{n}": row for row in rows for tag, n in (("K", row.k), ("R", row.r)) if n
    }
    for key in args.cells:
        if key.upper() not in index:
            parser.error(f"{key} is not an argon output in the extract")
        show(index[key.upper()])


if __name__ == "__main__":
    main()
