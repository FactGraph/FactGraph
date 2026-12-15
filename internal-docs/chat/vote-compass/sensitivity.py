"""Score frozen policy replays. Supply the study directory from the public snapshot."""
from collections import Counter, defaultdict
from itertools import permutations
from pathlib import Path
import csv
import sys

from score import items, parties, score, validate

leader = "Opportunity"
rivals = [p for p in parties if p != leader]


def margin(q, a, rival):
    """Lead in raw distance units. The denominator is common to all parties."""
    if a == "X":
        return 0
    x = " ABCDE".index(a)
    return abs(x - int(items[q][rival])) - abs(x - int(items[q][leader]))


def top(row):
    scores = score(row)
    return tuple(sorted(p for p, v in scores.items() if v == max(scores.values())))


def load(root):
    with (root / "answers.tsv").open() as f:
        answers = {"Q"+r["id"]: r["answer"] for r in csv.DictReader(f, delimiter="\t")}
    ids = sorted(items, key=lambda q: int(items[q]["position"]))
    assert list(answers) == ids
    runs = defaultdict(dict)
    with (root / "replay.tsv").open() as f:
        for kind, tag, i, a, *_ in csv.reader(f, delimiter="\t"):
            if kind == "P" or (kind == "D" and tag == "base"):
                q = ids[int(i)]
                assert q not in runs[tag] and a in list("ABCDEX")
                runs[tag][q] = a
    assert len(runs) == 707 and all(set(r) == set(ids) for r in runs.values())
    assert answers == runs["central"] == runs["rank.HSCWF"]
    return runs


def report(runs):
    central = runs["central"]
    for k in ("base", "central", "direct", "rival"):
        print(k, sum(runs[k][q] != central[q] for q in items),
              {p: round(x, 1) for p, x in score(runs[k]).items()})
    for kind in ("edit", "probe", "drop", "family", "bundle", "without", "rank"):
        rows = [r for k, r in runs.items() if k.startswith(kind+".")]
        scores = [score(r)[leader] for r in rows]
        print(kind, len(rows), "same answers", rows.count(central),
              "winners", Counter(map(top, rows)), "range", round(min(scores), 1), round(max(scores), 1))
    for first in "HSCWF":
        print(first, Counter(top(runs["rank."+first+"".join(rest)])
                             for rest in permutations(sorted(set("HSCWF") - {first}))))
    inputs = [r for k, r in runs.items() if k.startswith(("edit.", "probe."))] + [central]
    for rival in rivals:
        # Enlarge the set of scenarios by permitting any mix of observed letters.
        # This ignores dependencies and cannot rule out previously unseen letters.
        floor = sum(min(margin(q, r[q], rival) for r in inputs) for q in items)
        gap = sum(margin(q, central[q], rival) for q in items)
        gains = sorted((margin(q, central[q], rival) - min(margin(q, a, rival)
                        for a in "ABCDEX") for q in items), reverse=True)
        print(rival, "gap", gap, "minimum after two arbitrary changes", gap-sum(gains[:2]),
              "minimum over mixes of input tests", floor)
        assert gap > sum(gains[:2]) and floor > 0
    for changes in ({"Q083":"A", "Q059":"D", "Q034":"E"},
                    {"Q014":"E", "Q039":"E", "Q034":"E"}):
        row = central | changes
        assert leader not in top(row)
        print("hypothetical", changes, top(row))


def withdrawals(root, runs):
    """Minimise the lead for each number of lost reports, respecting shared sources."""
    table = defaultdict(dict)
    with (root / "subsets.tsv").open() as f:
        for row in csv.DictReader(f, delimiter="\t"):
            removed = frozenset(row["removed"].split(",")) - {"-"}
            table["Q"+row["id"]][removed] = row["answer"]
    active = {q: max(t, key=len) for q, t in table.items()}
    count = Counter(k for keys in active.values() for k in keys)
    shared = sorted(k for k, n in count.items() if n > 1)
    assert len(shared) == 10 and len(count) == 141
    for q, t in table.items():
        assert len(t) == 2**len(active[q]) and t[frozenset()] == runs["central"][q]
        for k in active[q]:
            assert t[frozenset([k])] == runs["drop."+k][q]
    def replay(keys):
        return {q: t[keys & active[q]] for q, t in table.items()}
    # Fix the state of shared reports first. Remaining reports affect only one
    # item each, so the smallest margin for each cost suffices after each item.
    for rival in rivals:
        best = len(count)+1
        cache = {}
        for mask in range(1 << len(shared)):
            gone = frozenset(k for i,k in enumerate(shared) if mask >> i & 1)
            if len(gone) >= best:
                continue
            dp = {len(gone): (0, tuple(sorted(gone)))}
            for q, t in table.items():
                match = gone & active[q]
                if (q, match) not in cache:
                    options = {}
                    for keys, a in t.items():
                        if keys.intersection(shared) != match:
                            continue
                        extra = tuple(sorted(keys - match))
                        record = margin(q, a, rival), extra
                        if len(extra) not in options or record < options[len(extra)]:
                            options[len(extra)] = record
                    cache[q, match] = options
                after = {}
                for cost, (gap, keys) in dp.items():
                    for n, (change, extra) in cache[q, match].items():
                        if cost + n >= best:
                            continue
                        record = gap + change, keys + extra
                        if cost+n not in after or record < after[cost+n]:
                            after[cost+n] = record
                dp = after
            for cost, (gap, keys) in dp.items():
                if cost < best and gap < 0:
                    best, witness = cost, frozenset(keys)
        row = replay(witness)
        assert len(witness) == best and score(row)[leader] < score(row)[rival]
        print(rival, "first overtakes at", best, sorted(witness), top(row))


if __name__ == "__main__":
    validate()
    study = Path(sys.argv[1])
    runs = load(study)
    report(runs)
    withdrawals(study, runs)
