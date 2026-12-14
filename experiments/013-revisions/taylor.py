"""Which five? Compare two lists and three ways to read one copy of Taylor.

The CSV records the two lists and our readings. Python calculates the correct endings
and writes the support rules. The Rust runner decides which ones still fire.
See taylor.md for scans and assumptions.
"""

import csv
from pathlib import Path
import sys

import revisions as r

# Reuse the exact bounds and rounding in the neighbouring experiment.
sys.path.insert(0, str(r.ROOT / "experiments/012-logarithms"))
try:
    import copies
finally:
    sys.path.pop(0)

LISTS = ("babbage", "glaisher")
PRINT = "Read the type alone"
ERRATA = "Apply the listed erratum at 38962"
MARKS = "Use the two margin readings and the listed erratum"
POLICIES = (PRINT, ERRATA, MARKS)
LINK = "The marginal figure replaces only the last digit of 52943"
INK = "The 52943 margin reads 5"


def rows(path=Path(__file__).with_name("taylor.csv")):
    with path.open(newline="", encoding="utf-8") as f:
        reader = csv.DictReader(f)
        if reader.fieldnames != ["number", "printed", "errata", "margin", *LISTS]:
            raise ValueError("unexpected Taylor columns")
        data = list(reader)
    if any(None in row or None in row.values() for row in data):
        raise ValueError("expected six Taylor columns")
    result = {int(row["number"]): row for row in data}
    if len(data) != len(result):
        raise ValueError("duplicate Taylor row")
    if set(result) != {24626, 38962, 52943, 57628, 57629, 63747, 67951}:
        raise ValueError("expected the seven Taylor rows")
    # These rules are for the named readings in this copy. A blank in a
    # required cell is a damaged input, not permission to change policy.
    for n, row in result.items():
        if str(n) != row["number"] or row["glaisher"] not in ("yes", ""):
            raise ValueError(f"unknown list entry at {n}")
        widths = {
            "printed": 4,
            "errata": 4 if n == 38962 else 0,
            "margin": {38962: 4, 52943: 1}.get(n, 0),
            "babbage": 2 if n != 52943 else 0,
        }
        for name, width in widths.items():
            digits = row[name]
            if len(digits) != width or (width and not (digits.isascii() and digits.isdecimal())):
                raise ValueError(f"expected {width} digits for {name} at {n}")
    for name in LISTS:
        if sum(bool(row[name]) for row in result.values()) != 6:
            raise ValueError(f"expected six rows for {name}")
    return result


def claim(n):
    return f"At {n} the last four digits disagree with correct seven-place rounding"


def audit(data, policy):
    """Judge the union of the two lists. Select the six rows only at tally time."""
    if policy not in POLICIES:
        raise ValueError(policy)
    graph = r.Packet()
    graph.add("assumption", policy)
    if policy == MARKS:
        graph.add("assumption", LINK)
    for n, row in data.items():
        wrong, right = graph.pair(claim(n))
        printed = f"Type at {n} ends in {row['printed']}"
        correct = f"{copies.seven_places(n) % 10000:04d}"
        reference = f"Bounds at {n} give {correct} to the last four places"
        graph.add("observation", printed)
        graph.add("observation", reference)

        def compare(value, *premises):
            graph.rule(right if value == correct else wrong, policy, reference, *premises)

        erratum = f"The errata replace {row['printed']} at {n} with {row['errata']}"
        margin = f"The {n} margin reads {row['margin']}"
        if row["errata"]:
            graph.add("observation", erratum)
        if row["margin"]:
            graph.add("observation", margin)
        if n == 38962 and policy != PRINT:
            compare(row["errata"], printed, erratum)
            if policy == MARKS:
                # The margin gives a full replacement. Either reading suffices.
                compare(row["margin"], margin)
        elif n == 52943 and policy == MARKS:
            # The single marginal digit requires three digits from the type.
            compare(row["printed"][:-1] + row["margin"], printed, margin, LINK)
        else:
            compare(row["printed"], printed)
    return graph


def tally(roster, policy, without=(), *, data=None):
    if roster not in LISTS:
        raise ValueError(roster)
    if data is None:
        data = rows()
    cases = [n for n, row in data.items() if row[roster]]
    statuses = audit(data, policy).run(without)
    wrong = [n for n in cases if statuses[claim(n)] == "Supported"]
    unresolved = [n for n in cases if statuses[claim(n)] not in ("Supported", "Refuted")]
    return wrong, unresolved


def main():
    for source in LISTS:
        for policy in POLICIES:
            wrong, unresolved = tally(source, policy)
            print(f"{source.title()} / {policy}")
            print(f"  {len(wrong)} definite mismatches {wrong}, unresolved {unresolved}")
    print("Withdraw the margin reading at 52943 without changing the policy.")
    for source in LISTS:
        wrong, unresolved = tally(source, MARKS, without=[INK])
        print(f"  {source.title()} has {len(wrong)} definite mismatches, unresolved {unresolved}")


if __name__ == "__main__":
    main()
