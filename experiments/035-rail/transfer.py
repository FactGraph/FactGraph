"""Apply the round 018 rules. Output only exact aggregate scores."""
from collections import Counter
from fractions import Fraction
from itertools import combinations, permutations, product
from math import comb
import json
import sys

from dutch import read
from rivals import first, price
from subsets import Fits


ORDER = tuple(range(4))
ORDERS = tuple(permutations(ORDER))
PRICES = tuple(product((3, 6, 12, 24, 48, 96, 192), (1,), (75, 150, 300, 600, 1200),
                       (25, 50, 100, 200, 400, 800, 1600, 3200)))
PUBLISHED = (2870, 149, 94600, 32600)


def hits(person, option, order=False):
    def choose(row):
        value = first(row, option) if order else price(row, option) or first(row, ORDER)
        return value >= 0  # A if even the last attribute ties
    predicted = sum(1 << j for j, row in enumerate(person.rows) if choose(row))
    return ((1 << len(person.rows)) - 1) ^ predicted ^ person.choices


def rankings(panels, options, order=False):
    scores = [[hits(p, rule, order) for rule in options] for p in panels]
    totals = [sum(m.bit_count() for m in col) for col in zip(*scores)]
    for row in scores:
        # Stable sort. Subtract the focal person's entire contribution.
        rank = sorted(range(len(options)), key=lambda i: row[i].bit_count() - totals[i])
        # Equal masks give identical predictions on this menu under every split.
        yield tuple(dict.fromkeys(row[i] for i in rank))


def visible_sets(n, k):
    for visible in combinations(range(n), k):
        yield sum(1 << i for i in visible)


def answers(fit, visible):
    detail = fit.details(visible)
    if detail is None:
        return 0, 0, 0, 0, fit.full ^ visible
    calls, right, extra, robust = detail
    return calls, right, extra, robust, 0


def counts(fixed, flexible, orders, prices, published, k):
    data = Counter()
    for s in visible_sets(fixed.n, k):
        unseen = fixed.full ^ s
        call, correct, extra, robust, blocked = answers(fixed, s)
        free, win, _, _, infeasible = answers(flexible, s)
        if (correct ^ win) & call & free or (free & ~call & ~blocked):
            raise ArithmeticError("The larger family must include every old fit")
        # Break a tie on training score by the other people's ranking.
        personal = max(prices, key=lambda mask: (s & mask).bit_count())
        scores = (("order", orders[0]), ("prices", prices[0]),
                  ("personal", personal), ("published", published))
        data["no_fit"] += blocked.bit_count()
        data["split_no_fit"] += infeasible.bit_count()
        for cut, group in (("all", unseen), ("called", call), ("extra", extra),
                           ("robust", robust), ("split", free)):
            data[cut] += group.bit_count()
            if cut != "all":
                right = win if cut == "split" else correct
                data[cut + ".right"] += (right & group).bit_count()
            for name, score in scores:
                data[cut + "." + name] += (score & group).bit_count()
        for name, subset in (("kept", call & free), ("gained", free & ~call),
                             ("lost", call & ~free)):
            data[name] += subset.bit_count()
            data[name + ".right"] += (subset & (correct | win)).bit_count()
        for name, rival in scores:
            data["wins." + name] += (correct & ~rival).bit_count()
            data["losses." + name] += (call & ~correct & rival).bit_count()

    # Each question is hidden in C(n - 1, k) of these training sets.
    denom = comb(fixed.n - 1, k)
    if data["all"] != fixed.n * denom:
        raise ArithmeticError("Wrong question weights")
    diff = data["called.right"] - data["called.prices"]
    verdict = "ahead" if diff > 0 else "behind" if diff < 0 else "equal"
    data["people." + verdict] = denom
    data["people"] = denom
    data["training_sets"] = denom * comb(fixed.n, k)
    data["holdouts"] = denom * data["all"]
    return Counter({key: Fraction(value, denom) for key, value in data.items()})


def evaluate(panels):
    priority = rankings(panels, ORDERS, order=True)
    common = rankings(panels, PRICES)
    results = {key: Counter() for key in ("eight", "matched", "everyone")}
    for p, orders, prices in zip(panels, priority, common, strict=True):
        fixed = Fits(p.rows, p.choices)
        flexible = Fits(p.split, p.choices)
        args = fixed, flexible, orders, prices, hits(p, PUBLISHED)
        whole = counts(*args, fixed.n - 1)
        whole["identical"] = sum(not any(row) for row in p.rows)
        results["everyone"].update(whole)
        if fixed.n >= 9:
            partial = counts(*args, 8)
            partial["identical"] = whole["identical"]
            results["eight"].update(partial)
            results["matched"].update(whole)
    return results


if __name__ == "__main__":
    print(json.dumps(evaluate(read(sys.argv[1])), default=str, indent=2, sort_keys=True))
