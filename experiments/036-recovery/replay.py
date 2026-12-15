"""Replay the Northern Rivers targets. Only the four written comparisons enter the graph."""
from csv import DictReader
from fractions import Fraction
from pathlib import Path


HERE = Path(__file__).resolve().parent
GRAPH = HERE.parents[1] / "docs/try/recovery.graph"
OLD, NEW = "before_revision", "2025-08"
MARCH, NOV = "2026-03-31", "2026-11-30"


def read(path=HERE / "record.csv"):
    data = {}
    with path.open(encoding="utf-8", newline="") as source:
        for row in DictReader(source):
            key = row["as_of"], row["stream"], row["unit"]
            count = int(row["count"])
            if key in data or count < 0 or not row["source"]:
                raise ValueError(row)
            data[key] = count
    return data


def rates(counts, targets):
    b, m = counts
    buybacks, measures = targets
    return Fraction(b, buybacks), Fraction(m, measures)


def share(counts, targets, weight):
    """Price one activity in units of one settlement. No conversion is official."""
    if weight < 0:
        raise ValueError(weight)
    b, m = counts
    buybacks, measures = targets
    return Fraction(b + weight * m, buybacks + weight * measures)


def chart(base, rise, axis, height, top):
    # PDF coordinates as strings keep the reported precision.
    return (Fraction(base) + Fraction(rise) - Fraction(axis)) * top / Fraction(height)


def report(data):
    old, new = [(data[t, "buybacks", "target"], data[t, "measures", "target"])
                for t in (OLD, NEW)]
    for when, unit in [(MARCH, "activities_completed"), (NOV, "works_completed")]:
        counts = data[when, "buybacks", "settled"], data[when, "measures", unit]
        print(when, "settled and", unit, counts)
        for targets in (old, new):
            b, m = rates(counts, targets)
            print("  targets", targets, "separate", b, m,
                  "one per unit", share(counts, targets, 1), "mean of shares", (b + m) / 2)
    print("November measures as a share of each target")
    for unit in ("grants_approved", "works_completed"):
        x = data[NOV, "measures", unit]
        for target in (old[1], new[1]):
            print(" ", unit, x, "/", target, f"{x / target:.1%}",
                  "at least half" if 2 * x >= target else "below half")
    print("Approval chart estimates only, day unknown")
    buys = chart("683.1", "6.526", "531.5908", "196.52", 1200)
    measures = chart("143.332", "153.032", "142.8168", "180.34", 350)
    print(" ", f"{float(buys):.3f}", f"{float(measures):.3f}")


if __name__ == "__main__":
    report(read())
