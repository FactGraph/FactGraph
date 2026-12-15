"""Recount two predictions from our SHED table or the public source ZIP."""

import argparse
import csv
import hashlib
import io
import sys
from collections import Counter
from fractions import Fraction
from pathlib import Path
from zipfile import ZipFile

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parents[2] / "experiments" / "031-pairing"))
from cuts import evaluate, exact  # noqa: E402

# The questionnaire prints the codes in descending order. The CSV uses words.
ORDER = ("Excellent", "Good", "Only fair", "Poor")
DIGEST = "cced4f65ee4396b2c45bd9654d94dabaef0e74c38ba167aa15b9277a9089a54c"


def aggregate(path):
    with (HERE / "ratings.csv").open(newline="") as f:
        header, *rows = csv.reader(f)
    if header != ["community", *ORDER] or tuple(row[0] for row in rows) != ORDER:
        raise ValueError("Unexpected rating order")
    table = [list(map(int, row[1:])) for row in rows]
    if any(len(row) != len(ORDER) or min(row) < 0 for row in table):
        raise ValueError("Invalid cross-tabulation")
    if path is None:
        return table

    if hashlib.sha256(path.read_bytes()).hexdigest() != DIGEST:
        raise ValueError(
            "Different release. Check the version before comparing counts."
        )
    ids, omitted = set(), Counter()
    actual = [[0] * len(ORDER) for _ in ORDER]
    with ZipFile(path) as z, z.open("public2025.csv") as data:
        for r in csv.DictReader(
            io.TextIOWrapper(data, encoding="utf-8-sig", newline="")
        ):
            if not r["shedid"] or r["shedid"] in ids:
                raise ValueError("Missing or repeated respondent key")
            ids.add(r["shedid"])
            flags = (r["B7_a_iflag"], r["B7_b_iflag"])
            if flags != ("0", "0"):
                omitted[flags] += 1
                continue
            actual[ORDER.index(r["B7_a"])][ORDER.index(r["B7_b"])] += 1
    if len(ids) != 12934 or omitted != {("0", "1"): 22, ("1", "0"): 6, ("1", "1"): 30}:
        raise ValueError("Unexpected coverage")
    if actual != table:
        raise ValueError("The release disagrees with ratings.csv")
    print("All 16 cells match the source. Excluded 58 of 12,934 records.")
    return actual


def last(i, j):
    return int((i == len(ORDER)) == (j == len(ORDER)))


def check(table, score):
    rows = list(map(sum, table))
    cols = list(map(sum, zip(*table)))
    n = sum(rows)
    matches = sum(
        k for i, row in enumerate(table, 1) for j, k in enumerate(row, 1) if score(i, j)
    )
    queries = {}

    def above(i, j):
        queries[i, j] = sum(sum(row[j:]) for row in table[i:])
        return queries[i, j]

    if matches != evaluate(score, rows, cols, above):
        raise ValueError("Direct and threshold scores disagree")
    if score is last:
        rows, cols = ([n - v[-1], v[-1]] for v in (rows, cols))
    shuffled = Fraction(sum(x * y for x, y in zip(rows, cols)), n)
    mode = max(cols)
    print(
        f"{score.__name__}: copy {matches}, shuffle {float(shuffled):.2f}, mode {mode}"
    )
    print(
        f"Copy gains {float(matches - shuffled):.2f} and {matches - mode} on {n} pairs"
    )
    print("Thresholds", queries)
    return matches, shuffled, mode, len(queries)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("release", type=Path, nargs="?", help="Optional 2025 CSV ZIP")
    table = aggregate(parser.parse_args().release)
    if check(table, exact) != (7262, Fraction(53907243, 12876), 5715, 7):
        raise ValueError("Exact score changed")
    if check(table, last) != (10287, Fraction(108004572, 12876), 9120, 1):
        raise ValueError("Binary score changed")
