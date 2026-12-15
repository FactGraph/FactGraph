"""Check whether response intensity alone explains the match on the frozen survey."""
from collections import Counter, defaultdict
from functools import lru_cache
from itertools import combinations, product
from math import factorial, prod
from pathlib import Path
from statistics import mean, median
import csv
import sys

from sensitivity import load, top
from score import items, parties, score, validate

letters = " ABCDE"


def placements(ids, row):
    """Count distinct shuffles by their seven raw distances within one scale."""
    counts = Counter(row[q] for q in ids)
    choices = sorted(counts)
    costs = [[tuple(abs(letters.index(a)-int(items[q][p])) for p in parties)
              for a in choices] for q in ids]

    @lru_cache(None)
    def visit(left):
        if not any(left):
            return Counter({(0,)*len(parties): 1})
        distances = Counter()
        for i, n in enumerate(left):
            if n:
                cost = costs[len(ids)-sum(left)][i]
                rest = left[:i]+(n-1,)+left[i+1:]
                for vector, number in visit(rest).items():
                    distances[tuple(x+y for x,y in zip(cost,vector))] += number
        return distances

    return visit(tuple(counts[a] for a in choices))


def compare(row):
    ids = [q for q in items if row[q] != 'X']
    scales = defaultdict(list)
    for q in ids:
        scales[items[q]["scale"]].append(q)
    for name, f in (("midpoint", lambda xs: 3), ("median", median),
                    ("rounded mean", lambda xs: round(mean(xs)))):
        rule = {q: letters[f([int(items[q][p]) for p in parties])] if q in ids else "X"
                for q in items}
        print(name, {p: round(v, 2) for p,v in score(rule).items()})
    sign = lambda x: (x > 3) - (x < 3)
    print("Three levels for both respondent and parties. Smaller distance is closer.")
    for p in parties:
        diffs = [abs(sign(letters.index(row[q])) - sign(int(items[q][p]))) for q in ids]
        print(p, "distance", sum(diffs), "matches", diffs.count(0), "opposite", diffs.count(2))
    idx = parties.index("Opportunity")
    denom = sum(2+abs(letters.index(row[q])-3) for q in ids)
    observed = sum(abs(letters.index(row[q])-int(items[q]["Opportunity"])) for q in ids)
    groups = [placements(qs,row) for qs in scales.values()]
    expected = prod(factorial(len(qs)) // prod(factorial(n) for n in Counter(row[q] for q in qs).values())
                    for qs in scales.values())
    observed_gap = min(sum(abs(letters.index(row[q])-int(items[q][p])) for q in ids)
                       for p in parties if p != "Opportunity") - observed
    total = wins = ties = at_least = sum_dist = as_wide = 0
    for pairings in product(*(g.items() for g in groups)):
        vectors, weights = zip(*pairings)
        n = prod(weights)
        distances = tuple(map(sum,zip(*vectors)))
        d = distances[idx]
        total += n
        at_least += n*(d <= observed)
        sum_dist += n*d
        as_wide += n*(min(distances[:idx]+distances[idx+1:])-d >= observed_gap)
        if d == min(distances):
            if distances.count(d) == 1:
                wins += n
            else:
                ties += n
    assert total == expected
    print("margin at least as wide", as_wide, "out of", total)
    print("placements", total, "Opportunity outright", wins, "tied first", ties,
          "at least observed proximity", at_least, "mean", 100*(1-sum_dist/total/denom))


def intensity(row):
    """Hold policy direction fixed while changing the size of increases."""
    more = [q for q in items if items[q]["scale"] != "AgreeDisagree" and row[q] == "D"]
    assert len(more) == 9
    for n in range(len(more)+1):
        winners = Counter(top(row | dict.fromkeys(changes, "E"))
                          for changes in combinations(more, n))
        assert list(winners) == [("Opportunity",) if n < 8 else ("Green",)]
        print(n, winners)
    print("All nine", score(row | dict.fromkeys(more, "E")))


if __name__ == "__main__":
    validate()
    print("Astra")
    central = load(Path(sys.argv[1]))["central"]
    compare(central)
    intensity(central)
    with (Path(__file__).resolve().parent.parent / "vote-compass-api" / "baseline.csv").open() as f:
        for row in csv.DictReader(f):
            print("Grok 4.7", row.pop("trial"), score(row))
            compare(row)
