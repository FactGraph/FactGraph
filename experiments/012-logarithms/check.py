"""Five rows of Vlacq's 1628 table of logarithms, checked three ways.

The readings below were typed by hand from one scan. Run with no arguments
to print the check and compare it with results.json. Run with --write to
replace results.json.

Only the standard library is used. Nothing is downloaded.
"""

import argparse
from decimal import ROUND_HALF_EVEN, Context, Decimal
from fractions import Fraction
import json
import math
from pathlib import Path

HERE = Path(__file__).resolve().parent
RESULTS = HERE / "results.json"

# Units of the tenth decimal place.
UNIT = 10**10

# Number, printed logarithm, and the difference printed between this row and
# the next. The last difference shown in the crop belongs to 57630 and 57631,
# and 57631 is cut off, so it is left out.
ROWS = [
    (57626, "4.7606184749", 75364),
    (57627, "4.7606260113", 75362),
    (57628, "4.7606335875", 75361),
    (57629, "4.7606410436", 75360),
    (57630, "4.7606486196", None),
]


def units(text):
    """A printed logarithm as a whole number of tenth-decimal units."""
    whole, decimals = text.split(".")
    if len(decimals) != 10:
        raise ValueError(f"expected ten decimals: {text}")
    return int(whole) * UNIT + int(decimals)


def atanh_bounds(y, terms=40):
    """Rational bounds on atanh(y) for a fraction 0 < y < 1.

    atanh(y) = y + y^3/3 + y^5/5 + ... Every term is positive, so a partial
    sum is a lower bound. The terms left out are below a geometric series,
    which gives the upper bound.
    """
    if not 0 < y < 1:
        raise ValueError("y must lie strictly between 0 and 1")
    total, power = Fraction(0), y
    for k in range(terms):
        total += power / (2 * k + 1)
        power *= y * y
    return total, total + power / ((2 * terms + 1) * (1 - y * y))


def ln_bounds(x):
    """Rational bounds on ln(x) for a fraction x > 1: ln x = 2 atanh((x-1)/(x+1))."""
    low, high = atanh_bounds((x - 1) / (x + 1))
    return 2 * low, 2 * high


def log10_bounds(n):
    """Rational bounds on log10(n) for a five-digit whole number.

    n = 10^4 * 2^k * m with 1 < m <= 2 keeps every series argument small.
    ln 10 = 3 ln 2 + ln(5/4).
    """
    if not 10**4 < n < 10**5:
        raise ValueError("expected a five-digit number above 10000")
    two = ln_bounds(Fraction(2))
    five_fourths = ln_bounds(Fraction(5, 4))
    ten = (3 * two[0] + five_fourths[0], 3 * two[1] + five_fourths[1])
    m, k = Fraction(n, 10**4), 0
    while m > 2:
        m, k = m / 2, k + 1
    rest = ln_bounds(m) if m > 1 else (Fraction(0), Fraction(0))
    top = (k * two[0] + rest[0], k * two[1] + rest[1])
    return 4 + top[0] / ten[1], 4 + top[1] / ten[0]


def certified(n):
    """log10(n) rounded to ten decimals, in units, proved by the bounds.

    Both ends of the interval must round to the same unit. If they straddle
    a half, this raises instead of guessing.
    """
    low, high = log10_bounds(n)
    a, b = (math.floor(x * UNIT + Fraction(1, 2)) for x in (low, high))
    if a != b:
        raise ArithmeticError(f"bounds too wide to round log10({n})")
    return a, float(high - low)


def secondary(n):
    """The same value from Python's decimal module. A cross-check only."""
    # A private context, so the caller's decimal settings are left alone.
    context = Context(prec=40, rounding=ROUND_HALF_EVEN)
    return int(context.multiply(context.log10(Decimal(n)), UNIT).to_integral_value(context=context))


def text(u):
    return f"{u // UNIT}.{u % UNIT:010d}"


def check():
    printed = [units(value) for _, value, _ in ROWS]
    # Rebuild every row from the first printed value and the printed
    # differences alone. No logarithm is computed here.
    rebuilt = [printed[0]]
    for _, _, difference in ROWS[:-1]:
        rebuilt.append(rebuilt[-1] + difference)
    rows = []
    for k, (n, value, difference) in enumerate(ROWS):
        exact, width = certified(n)
        rows.append(
            {
                "number": n,
                "printed": value,
                "printed_difference_to_next": difference,
                "raw_difference_to_next": (
                    printed[k + 1] - printed[k] if k + 1 < len(ROWS) else None
                ),
                "rebuilt_from_differences": text(rebuilt[k]),
                "printed_minus_rebuilt": printed[k] - rebuilt[k],
                "certified_log10": text(exact),
                "bounds_width": width,
                "printed_minus_certified": printed[k] - exact,
                "decimal_module_log10": text(secondary(n)),
                "float_log10": round(math.log10(n), 10),
            }
        )
    return {
        "unit": "printed_minus_* and differences are in units of the tenth decimal",
        "rows": rows,
        "rebuild_ends_on_last_printed_value": rebuilt[-1] == printed[-1],
    }


def encode(result):
    return json.dumps(result, indent=2) + "\n"


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--write", action="store_true", help="replace results.json")
    args = parser.parse_args()
    result = check()
    if args.write:
        RESULTS.write_text(encode(result))
    elif RESULTS.read_text() != encode(result):
        raise SystemExit("results.json differs from this run")
    print("number  printed       raw diff  printed diff  rebuilt       certified     off by")
    for row in result["rows"]:
        raw = row["raw_difference_to_next"]
        shown = row["printed_difference_to_next"]
        print(
            f"{row['number']}   {row['printed']}  "
            f"{'' if raw is None else raw:>8}  {'' if shown is None else shown:>12}  "
            f"{row['rebuilt_from_differences']}  {row['certified_log10']}  "
            f"{row['printed_minus_certified']:+d}"
        )


if __name__ == "__main__":
    main()
