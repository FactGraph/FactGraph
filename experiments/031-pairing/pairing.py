"""Read aggregate counts and score fictional pairings. Python 3.10+, standard library."""

import csv
from collections import Counter
from fractions import Fraction
from pathlib import Path
from typing import NamedTuple

HERE = Path(__file__).resolve().parent
AGES = ("16", "30", "60")
BRACKETS = range(1, 7)
HEADINGS = [
    "always_cash",
    "1_to_10",
    "10_to_100",
    "100_to_1000",
    "1000_to_10000",
    "above_10000",
]


def read(path, keys):
    with path.open(encoding="utf-8", newline="") as f:
        rows = csv.reader(f)
        if next(rows) != keys + HEADINGS:
            raise ValueError(f"Unexpected columns in {path.name}")
        seen = set()
        for row in rows:
            key = tuple(row[: len(keys)])
            values = tuple(map(int, row[len(keys) :]))
            if key in seen or len(values) != 6 or min(values) < 0:
                raise ValueError(f"Bad or repeated row in {path.name}: {row}")
            seen.add(key)
            yield key, values


def counts():
    return {age: v for (age,), v in read(HERE / "counts.csv", ["age"])}


def examples():
    """Each entry represents one fictional pair. The younger age comes first."""
    tables = {}
    for (name, age, i), values in read(
        HERE / "synthetic.csv", ["example", "other_age", "under_5_bracket"]
    ):
        if age not in AGES or i not in {"1", "2", "3", "4", "5", "6"}:
            raise ValueError("Unknown age or bracket")
        for j, n in enumerate(values, 1):
            tables.setdefault(name, []).extend([(age, int(i), j)] * n)

    reverse = tables["cycle"].copy()
    for i, j in ((1, 2), (2, 3), (3, 1)):
        reverse.remove(("16", i, j))
        reverse.append(("16", j, i))
    tables["reversed"] = reverse
    return tables


def histogram(values):
    totals = Counter(values)
    if not set(totals) <= set(BRACKETS):
        raise ValueError("Unknown bracket")
    return tuple(totals[i] for i in BRACKETS)


def check(rows, source):
    if {a for a, _, _ in rows} != set(AGES):
        raise ValueError("Missing or unexpected comparison age")
    if histogram(i for _, i, _ in rows) != source["under_5"]:
        raise ValueError("Under-five totals changed")
    for age in AGES:
        if histogram(j for a, _, j in rows if a == age) != source[age]:
            raise ValueError(f"Totals at age {age} changed")


class Scores(NamedTuple):
    binary: int
    exact: int
    younger_higher: int
    other_higher: int
    both_last: int


def score(rows):
    return Scores(
        sum((i == 6) == (j == 6) for _, i, j in rows),
        sum(i == j for _, i, j in rows),
        sum(i > j for _, i, j in rows),
        sum(i < j for _, i, j in rows),
        sum(i == j == 6 for _, i, j in rows),
    )


def popular(source, label):
    """Best fixed guess within each comparison age, using the target counts."""
    correct = 0
    for age in AGES:
        grouped = Counter()
        for j, n in enumerate(source[age], 1):
            grouped[label(j)] += n
        correct += max(grouped.values())
    return correct


def shuffled(rows, label):
    """Mean matches over independent uniform permutations within each other age."""
    same = Counter((age, label(j)) for age, _, j in rows)
    n = Counter(age for age, _, _ in rows)
    return sum(Fraction(same[age, label(i)], n[age]) for age, i, _ in rows)


def positive(rows):
    """Positive quadrant dependence at all 25 pairs of cutoffs within each age."""
    for age in AGES:
        pairs = [(i, j) for a, i, j in rows if a == age]
        for x in range(1, 6):
            for y in range(1, 6):
                both = sum(i > x and j > y for i, j in pairs)
                left = sum(i > x for i, _ in pairs)
                right = sum(j > y for _, j in pairs)
                if len(pairs) * both < left * right:
                    return False
    return True


def show():
    source = counts()
    tables = examples()
    print("Fictional pairs checked against the four charts")
    for name, rows in tables.items():
        check(rows, source)
        print(f"{name:9} {score(rows)}")
    print("Scores for the invented breakdown by age shared by these examples")
    for name, label in (
        ("Binary", lambda i: i == 6),
        ("Exact", lambda i: i),
        ("Three", lambda i: i if i in (1, 6) else 2),
    ):
        mean = shuffled(tables["cycle"], label)
        results = [
            sum(label(i) == label(j) for _, i, j in rows) for rows in tables.values()
        ]
        print(
            f"{name:6}  popular {popular(source, label):3}  shuffle mean {float(mean):.3f}  copy {results}"
        )


if __name__ == "__main__":
    show()
