"""Check two interview lotteries without relying on a numerical optimiser."""

from collections import Counter
from functools import cache
from itertools import permutations, product
from pathlib import Path
import sys


POSITIONS = "abcdefghi"
CUBE = frozenset(range(1 << 9))
RULES = ("ac", "af", "bg", "bh", "ce", "ei", "fi")
EXCLUDES = ("di", "eh", "gi")


def bits(name):
    return sum(1 << POSITIONS.index(j) for j in name)


def fits(x):
    return (all(not x & bits(i) or x & bits(j) for i, j in RULES)
            and all(x & bits(pair) != bits(pair) for pair in EXCLUDES))


MODEL = frozenset(x for x in CUBE if fits(x))


def canonical(words):
    """Ignore side and position labels. Only used on 19-sheet families."""
    if len(words) != 19:
        raise ValueError("Need an odd family of size 19")
    groups = {}
    for j in range(9):
        yes = sum((x >> j) & 1 for x in words)
        groups.setdefault(min(yes, 19 - yes), []).append((j, yes > 9))

    def recode(order):
        return tuple(sorted(sum((((x >> j) & 1) ^ flip) << i
                                for i, (j, flip) in enumerate(order))
                            for x in words))

    ties = (permutations(g) for _, g in sorted(groups.items()))
    return min(recode(sum(parts, ())) for parts in product(*ties))


def census(dataset):
    from choices import sheets
    from depths import depths

    sample = canonical(MODEL)
    counts = Counter()
    for rows, _ in dataset:
        family = sheets(rows)[0]
        d, h, _ = depths(len(rows), family)
        size = family.bit_count()
        if h > d:
            counts["gap"] += 1
            counts["more than 2^D"] += size > (1 << d)
            if size == 19:
                counts["nineteen"] += 1
                words = [x for x in CUBE if family & (1 << x)]
                counts["same rules"] += canonical(words) == sample
    return dict(counts)


def neighbours(subset, model, n):
    """Incompatible sheets one change away from at least one selected sheet."""
    return {x ^ (1 << j) for x in subset for j in range(n)} - model


def search_cost(weights):
    """Minimum weighted depth sum. A zero-weight sheet still needs an answer."""
    @cache
    def visit(s):
        if len(s) <= 1:
            return 0
        options = []
        for j in range(9):
            yes = frozenset(x for x in s if x & (1 << j))
            if yes and yes != s:
                options.append(visit(yes) + visit(s - yes))
        return min(options) + sum(weights[x] for x in s)

    total = visit(MODEL)
    visit.cache_clear()
    return total


def read(tree):
    """Simulate a preorder tree. Each line encodes one deterministic interview."""
    actions = iter(tree)
    costs, flags = {}, set()

    def branch(possible, asked):
        action = next(actions, "")
        if action == "!":
            if possible & MODEL:
                raise ValueError("Flag without a contradiction")
            flags.update(possible)
        elif action == ".":
            if len(possible & MODEL) != 1:
                raise ValueError("Must have exactly one compatible answer")
        else:
            if not action or action not in POSITIONS or action in asked:
                raise ValueError("Missing, unknown or repeated question")
            yes = frozenset(x for x in possible if x & bits(action))
            branch(possible - yes, asked + action)
            branch(yes, asked + action)
            return
        costs.update(dict.fromkeys(possible, len(asked)))

    branch(CUBE, "")
    if next(actions, None) is not None:
        raise ValueError("Trailing actions")
    return costs, flags


def upper(trees):
    cost, flags = Counter(), Counter()
    for tree in trees:
        lengths, rejected = read(tree)
        cost.update(lengths)
        flags.update(rejected)
    return (max(cost[x] for x in MODEL), max(cost.values()),
            min(flags[y] for y in CUBE - MODEL))


def check(trees):
    if len(MODEL) != 19 or len(trees) != 23:
        raise ValueError("Wrong model or number of tickets")
    weights = Counter(bits(s) for s in ("d", "dg"))
    for s in ("", "gh", "dgh", "ei", "fi", "cefi"):
        weights[bits(s)] = 2
    if not weights.keys() <= MODEL or sum(weights.values()) != 14 or search_cost(weights) != 62:
        raise ValueError("Identification lower bound changed")
    group = {bits(s) for s in ("", "gh", "ei", "hi")}
    if not group <= MODEL or len(neighbours(group, MODEL, 9)) != 19:
        raise ValueError("Audit lower bound changed")
    if upper(trees[:7]) != (31, 31, 0):
        raise ValueError("Identification price changed")
    if upper(trees[7:]) != (106, 106, 8):
        raise ValueError("Audit cost or detection changed")


TICKETS = Path(__file__).with_name("tickets.txt")


if __name__ == "__main__":
    check(TICKETS.read_text().splitlines())
    print("Identify 31/7. Check 106/16. Every incompatible sheet detected at least 8/16.")
    if len(sys.argv) > 1:
        from source import panels
        print(census(panels(sys.argv[1])))
