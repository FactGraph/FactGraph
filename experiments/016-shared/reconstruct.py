"""Reconstruct input groups from reported overlaps.

Each check needs three distinct inputs. No number of inputs is assumed.
A group is the set of checks using one input. Different inputs may have
the same group. Names for inputs are immaterial.
"""

from collections import Counter
from itertools import combinations, combinations_with_replacement
import json
from pathlib import Path

# Row i lists just the later checks sharing an input with check i, starting at 1.
NEIGHBOURS = (
    (2, 3, 4, 5, 7, 9), (3, 4, 6, 7, 11), (5, 6, 10, 12), (5, 6, 7, 8),
    (6, 9, 10), (11, 12), (8, 9, 11), (9, 10, 11, 12), (10, 12),
    (11, 12), (12,), (),
)
PAIRS = {(i, j) for i, later in enumerate(NEIGHBOURS, 1) for j in later}


def candidates(n, pairs, exact):
    """List every possible set of three input groups at each check.

    All pairs in one group have to be neighbours. When counts are exact,
    each neighbour must occur once among the three groups. Under a yes/no
    reading a neighbour may occur more than once.
    """
    checks = range(1, n + 1)
    groups = [
        g for k in checks for g in combinations(checks, k)
        if all(edge in pairs for edge in combinations(g, 2))
    ]
    for i in checks:
        others = {v for e in pairs if i in e for v in e if v != i}
        yield i, [
            choice for choice in combinations_with_replacement([g for g in groups if i in g], 3)
            if set().union(*choice) == others | {i}
            and (not exact or sum(map(len, choice)) == len(others) + 3)
        ]


def reconstruct(n, pairs, exact):
    """Join compatible rows. Every check in a group must see its full multiplicity."""
    choices = sorted(candidates(n, pairs, exact), key=lambda entry: len(entry[1]))

    def visit(assigned, seen):
        if len(seen) == n:
            yield tuple(sorted(assigned.elements()))
            return
        i, options = choices[len(seen)]
        for local in options:
            row = Counter(local)
            if any(row[g] != count for g, count in assigned.items() if i in g):
                continue
            if any(assigned[g] != count for g, count in row.items() if seen.intersection(g)):
                continue
            yield from visit(assigned | row, seen | {i})

    yield from visit(Counter(), set())


def groups(paths):
    """Forget the input names, retaining all check numbers and repeated groups."""
    return tuple(sorted(
        tuple(i for i, path in enumerate(paths, 1) if letter in path)
        for letter in set("".join(paths))
    ))


def counts(layout):
    return Counter(pair for group in layout for pair in combinations(group, 2))


def catalogue():
    return json.loads(Path(__file__).with_name("layouts.json").read_text(encoding="utf-8"))


def census(exact):
    found = list(reconstruct(12, PAIRS, exact))
    names = {}
    for name, paths in catalogue().items():
        layout = groups(paths)
        seen = counts(layout)
        if set(seen) == PAIRS and (not exact or max(seen.values()) == 1):
            if layout in names:
                raise ValueError("the catalogue repeats a layout under a different name")
            names[layout] = name
    if len(found) != len(set(found)):
        raise ValueError("a reconstruction was counted twice")
    if set(found) != names.keys():
        raise ValueError("reconstruction and the supplied layouts disagree")
    return {names[layout]: layout for layout in found}


def audit(layout):
    """Count every subset of failed inputs. A union covering all checks disables all."""
    by_size = [0] * (len(layout) + 1)
    for k in range(1, len(layout) + 1):
        for broken in combinations(layout, k):
            if len(set().union(*broken)) == 12:
                by_size[k] += 1
    return by_size


def separating_triples(options):
    """Classify each triple by its yes/no answer across the possible layouts."""
    outcomes = {key: bool(audit(value)[4]) for key, value in options.items()}
    if len(set(outcomes.values())) != 2:
        raise ValueError("the answer was already known")
    for triple in combinations(range(1, 13), 3):
        replies = {key: any(set(triple) <= set(g) for g in layout)
                   for key, layout in options.items()}
        if len({reply == outcomes[key] for key, reply in replies.items()}) == 1:
            yield triple


if __name__ == "__main__":
    for exact, label in [(True, "Exact counts"), (False, "Yes or no")]:
        options = census(exact)
        print(label)
        for name, layout in sorted(options.items()):
            print(f"  {name}, losses by size: {audit(layout)}")
        print("  Decisive triples:", list(separating_triples(options)))
