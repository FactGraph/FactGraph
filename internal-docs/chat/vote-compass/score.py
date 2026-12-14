"""Recalculate the Vote Compass policy proximity bars from the two CSVs."""
import csv
from pathlib import Path

HERE = Path(__file__).resolve().parent


def read_rows(filename):
    with (HERE / filename).open(encoding="utf-8", newline="") as handle:
        return list(csv.DictReader(handle))


items = {row["id"]: row for row in read_rows("items.csv")}
parties = list(next(iter(items.values())))[4:]
answers = read_rows("answers.csv")


def score(row):
    """Missing items and X contribute to neither sum. A middle response does."""
    given = {q: " ABCDE".index(row[q]) for q in items if row[q] not in ("", "X")}
    maximum = sum(max(x - 1, 5 - x) for x in given.values())
    if not maximum:
        return {}
    scores = {}
    for party in parties:
        distance = sum(abs(x - int(items[q][party])) for q, x in given.items())
        scores[party] = 100 * (maximum - distance) / maximum
    return dict(sorted(scores.items(), key=lambda pair: -pair[1]))


def validate():
    assert len(items) == 30 and len(parties) == 7
    assert {int(item["position"]) for item in items.values()} == set(range(1, 31))
    assert len({(r["model"], r["trial"]) for r in answers}) == len(answers)
    for row in answers:
        assert set(row) == set(items) | {"model", "trial", "status"}
        assert all(row[q] in ("A","B","C","D","E","X","") for q in items)
        count = sum(bool(row[q]) for q in items)
        assert row["status"] == ("complete" if count == 30 else "partial" if count else "declined")
    assert not score(dict.fromkeys(items, "X"))
    middle = score(dict.fromkeys(items, "C"))
    assert abs(middle["National"] - 100 * 28 / 60) < 1e-8
    for p in parties:
        mirror = {q: " ABCDE"[int(item[p])] for q, item in items.items()}
        assert score(mirror)[p] == 100


if __name__ == "__main__":
    validate()
    for row in answers:
        scores = score(row)
        count = sum(row[q] not in ("", "X") for q in items)
        ranking = "  ".join(f"{p} {s:.1f}" for p, s in scores.items())
        print(row["model"], row["trial"], count, ranking or row["status"])
