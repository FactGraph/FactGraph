"""Compare each person's own predictions to the common rules in rival.md."""

from collections import Counter
from itertools import permutations, product
import json
import sys

from choices import Menu
from source import panels


ORDER = tuple(range(4))
ORDERS = tuple(permutations(ORDER))
WEIGHTS = tuple(product((4,), (1, 2, 4, 8, 16, 32, 64),
                        (1, 2, 4, 8, 16), (4, 8, 16, 32, 64, 128, 256, 512)))


def first(row, order):
    return next((row[i] for i in order if row[i]), 0)


def price(row, weights):
    return sum(a*b for a, b in zip(row, weights, strict=True))


def score(row, actual, rule):
    v = rule(row)
    if v == 0:
        return "open"
    return "right" if (v > 0) == actual else "wrong"


def common(dataset, by_price):
    """Count successes for each rule and subtract all nine for the held-out person."""
    options = WEIGHTS if by_price else ORDERS
    by_person = []
    for rows, pattern in dataset:
        marks = [bool(pattern & (1 << j)) for j in range(len(rows))]
        hits = Counter()
        if any(not any(row) for row in rows):
            raise ValueError("Identical routes need an explicit tie procedure")
        for option in options:
            if by_price:
                rule = lambda row: price(row, option) or first(row, ORDER)
            else:
                rule = lambda row: first(row, option)
            hits[option] = sum(score(row, mark, rule) == "right"
                               for row, mark in zip(rows, marks, strict=True))
        by_person.append(hits)
    totals = Counter()
    for hits in by_person:
        totals.update(hits)
    return [max(options, key=lambda o: totals[o] - hits[o]) for hits in by_person]


def compare(dataset):
    order, price_list = common(dataset, False), common(dataset, True)
    groups = ("all", "forced", "extra", "robust")
    results = {}
    for (rows, pattern), ranking, weights in zip(dataset, order, price_list, strict=True):
        menu = Menu(rows)
        ours = [menu.read(pattern, j) for j in range(menu.n)]
        rivals = {
            "changes then interval": lambda row: first(row, (3, 2)),
            "fixed weights": lambda row: price(row, (2, 6, 1, 30)),
            "other people, order": lambda row: first(row, ranking),
            "other people, weights": lambda row: price(row, weights) or first(row, ORDER),
        }
        for name, rule in rivals.items():
            out = results.setdefault(name, {g: Counter() for g in groups})
            mine = {g: Counter() for g in groups}
            for j, (answer, row) in enumerate(zip(ours, rows, strict=True)):
                status = score(row, bool(pattern & (1 << j)), rule)
                mine["all"][status] += 1
                if answer.needed is None:
                    continue
                pair = "ours " + answer.verdict + ", rival " + status
                mine["forced"][pair] += 1
                if answer.needed >= 2:
                    mine["extra"][pair] += 1
                if answer.robust:
                    mine["robust"][pair] += 1
            for g in groups:
                cells = mine[g]
                if not cells:
                    continue
                out[g].update(cells)
                if g != "all":
                    gap = cells["ours right, rival wrong"] - cells["ours wrong, rival right"]
                    side = "ahead" if gap > 0 else ("behind" if gap < 0 else "level")
                    out[g]["people " + side] += 1
    return results


if __name__ == "__main__":
    print(json.dumps(compare(list(panels(sys.argv[1]))), indent=2, sort_keys=True))
