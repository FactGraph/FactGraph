"""Audit the selection steps in Convie et al., Tables 3 and 5–10. Aggregate counts only."""
import csv
from itertools import product
from pathlib import Path


HERE = Path(__file__).resolve().parent
GROUPS = "PCRL"  # patients, clinicians, consent researchers/bioethicists, lawyers
COMPLETERS = (53, 53, 13, 6)


def read():
    with (HERE / "outcomes.csv").open() as source:
        return list(csv.DictReader(source))


def qualifies(high, low, n, strict=False):
    if strict:  # Table 5 legend
        return 10*high > 7*n and 20*low < 3*n
    return 10*high >= 7*n and 20*low <= 3*n  # Methods


def screening(item):
    if len(item["groups"]) == 4 and item["pool"] == "1":
        return "direct"
    if item["pool"] == "1" or len(item["groups"]) >= 3:
        return "vote"
    return "stop"


def votes(item):
    return int(item["meeting_1"]), int(item["meeting_2"])


def chosen(item):
    step = screening(item)
    return step == "direct" or (step == "vote" and sum(votes(item)) > 8)


def matches(count, shown, n):
    """Nearest displayed percent, allowing either convention exactly at a half."""
    places = len(shown.partition(".")[2])
    printed = int(shown.replace(".", ""))
    return 2 * abs(100 * count * 10**places - printed*n) <= n


def denominators(item):
    # 125 completers plus at most three partial survey returns.
    return {n for n in range(125, 129)
            if all(matches(int(item[name]), item[name+"_pct"], n)
                   for name in ("high", "low"))}


def sizes(total):
    """All allocations of up to three additional responses to the four groups."""
    for extra in product(range(total - sum(COMPLETERS) + 1), repeat=4):
        counts = tuple(x+y for x, y in zip(COMPLETERS, extra))
        if sum(counts) == total:
            yield counts


def group_counts(n, passed, max_low, strict):
    return {(h, l) for l in range(min(n, max_low)+1) for h in range(n-l+1)
            if qualifies(h, l, n, strict) == passed}


def possible_patients(item, strict=False):
    """Triples of number rating high, number rating low and number rating at all."""
    high, low = int(item["high"]), int(item["low"])
    allowed = set()
    for n in denominators(item):
        if qualifies(high, low, n, strict) != (item["pool"] == "1"):
            continue
        for counts in sizes(n):
            others = {(0, 0)}
            for code, size in zip(GROUPS[1:], counts[1:]):
                each = group_counts(size, code in item["groups"], low, strict)
                others = {(a+h, b+l) for a, b in others for h, l in each
                          if a+h <= high and b+l <= low}
            for h, l in group_counts(counts[0], "P" in item["groups"], low, strict):
                if (high-h, low-l) in others:
                    allowed.add((h, l, counts[0]))
    return allowed


def clinician_votes(first, second):
    """Possible yes votes and votes cast by clinicians across the two webinars."""
    # Conditional on one ballot per voter, eight ballots per meeting.
    # Six of the eight attendees were clinicians in meeting 1. Six of nine in 2.
    def counts(yes, clinicians):
        return range(max(0, yes - (8-clinicians)), min(yes, clinicians)+1)

    return {(a+b, 6+c) for c in (5, 6)
            for a in counts(first, 6) for b in counts(second, c)}


def replay(items):
    if len(items) != 40 or len({row["measure"] for row in items}) != 40:
        raise ValueError("Check the forty measures")
    for row in items:
        name = row["measure"]
        if (row["pool"] not in ("0", "1") or row["final"] not in ("0", "1") or
                row["groups"] != "".join(k for k in GROUPS if k in row["groups"])):
            raise ValueError("Invalid classification for " + name)
        step = screening(row)
        for key in ("high", "low", "high_pct", "low_pct"):
            if bool(row[key]) != (step != "stop"):
                raise ValueError("Check Table 6 for " + name)
        for key in ("meeting_1", "meeting_2"):
            if bool(row[key]) != (step == "vote") or row[key] and not 0 <= int(row[key]) <= 8:
                raise ValueError("Check Table 9 for " + name)
        if chosen(row) != bool(int(row["final"])):
            raise ValueError("Check the final list for " + name)
        if step != "stop":
            if not all(possible_patients(row, strict) for strict in (False, True)):
                raise ValueError("Incompatible ratings for " + name)


if __name__ == "__main__":
    rows = read()
    replay(rows)
    for key in (*GROUPS, "pool", "direct", "vote", "shortlist", "final"):
        if len(key) == 1:
            count = sum(key in row["groups"] for row in rows)
        elif key in {"pool", "final"}:
            count = sum(int(row[key]) for row in rows)
        else:
            count = sum(screening(row) != "stop" if key == "shortlist" else screening(row) == key
                        for row in rows)
        print(key, count)
    print("A patient right to add items would add")
    for row in rows:
        if screening(row) == "stop" and "P" in row["groups"]:
            print(" ", row["measure"])
    print("Possible patient counts of high ratings (denominator in parentheses)")
    for row in rows:
        if screening(row) == "stop":
            continue
        choices = possible_patients(row)
        print(row["measure"], end=":")
        for n in sorted({n for _, _, n in choices}):
            highs = sorted({h for h, _, size in choices if size == n})
            print(f" {highs[0]}..{highs[-1]} ({n})", end="")
        print()
    print("Clinician yes counts by number of clinician ballots")
    for row in rows:
        if screening(row) == "vote":
            possible = clinician_votes(*votes(row))
            print(row["measure"], end=":")
            for n in (11, 12):
                high = [h for h, size in possible if size == n]
                print(f" {min(high)}..{max(high)} ({n})", end="")
            print()
