"""Three recorded votes. A blank means the roll has no entry for that delegation."""

import argparse
from collections import Counter
import csv
import json
from pathlib import Path


HERE = Path(__file__).resolve().parent
COLUMNS = ("country", "amendment", "paragraph", "restore")
VALUES = ("Y", "N", "A", "")


def read_votes(path=HERE / "votes.csv"):
    with path.open(encoding="utf-8", newline="") as file:
        rows = csv.reader(file)
        if tuple(next(rows, ())) != COLUMNS:
            raise ValueError("Expected " + ", ".join(COLUMNS))
        by_country = {}
        for index, row in enumerate(rows, 2):
            if len(row) != 4 or not row[0].strip() or row[0] != row[0].strip():
                raise ValueError(f"Bad row at line {index}")
            name, *votes = row
            if name in by_country or not any(votes) or not set(votes) <= set(VALUES):
                raise ValueError(f"Duplicate name or invalid votes at line {index}")
            by_country[name] = tuple(votes)
    return by_country


def table(pairs):
    counts = Counter(pairs)
    return [[counts[x, y] for y in VALUES] for x in VALUES]


def summarize(rows):
    may = [(a, p) for a, p, _ in rows.values() if a or p]
    both = [(a, p) for a, p in may if a in ("Y", "N") and p in ("Y", "N")]
    same = [name for name, (a, p, _) in rows.items() if a == p and p in ("Y", "N")]
    following = {
        v or "unlisted": sorted(name for name, votes in rows.items() if votes == ("N", "Y", v))
        for v in VALUES
    }
    return {
        "delegations": len(rows),
        "order": [v or "unlisted" for v in VALUES],
        "recorded": [sum(bool(v) for v in roll) for roll in zip(*rows.values())],
        "listed_in_may": len(may),
        "amendment_by_paragraph_in_may": table(may),
        "yes_or_no_twice": len(both),
        "opposite_votes": sum(a != p for a, p in both),
        "exceptions": same,
        "paragraph_by_july_on_full_list": table((p, j) for _, p, j in rows.values()),
        "july_after_no_then_yes": following,
    }


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--json", action="store_true")
    args = parser.parse_args()
    summary = summarize(read_votes())
    if args.json:
        print(json.dumps(summary, ensure_ascii=False, indent=2))
        return
    for title, key in [
        ("May amendment by paragraph 8. Listed on either roll", "amendment_by_paragraph_in_may"),
        ("Paragraph 8 by July amendment. Listed on any roll", "paragraph_by_july_on_full_list"),
    ]:
        print(title)
        print(f"{'':12}" + "".join(f"{v:>10}" for v in summary["order"]))
        for label, counts in zip(summary["order"], summary[key]):
            print(f"{label:12}" + "".join(f"{n:10}" for n in counts))
        print()
    print(f"{summary['opposite_votes']} of {summary['yes_or_no_twice']} cast opposite votes in May.")
    print("Exceptions   " + ", ".join(summary["exceptions"]))
    print("In July, after no and yes in May")
    for label, names in summary["july_after_no_then_yes"].items():
        print(f"{label:12} {len(names):3}")


if __name__ == "__main__":
    main()
