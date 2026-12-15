"""Integer headcounts for nested thresholds with a separate set at every leaf.

Run without arguments for the four Table 23 ranges. Pass --at-least 2
--people 6 for a fictional population matching the entire table.
"""

from argparse import ArgumentParser
from dataclasses import dataclass
import json

from study import CATEGORIES, COLUMNS, FRONT, N, POLE, read_counts


@dataclass(frozen=True)
class Count:
    """One named set. Any subset of any allowed size is possible."""

    name: str
    low: int
    high: int


@dataclass(frozen=True)
class AtLeast:
    k: int
    children: tuple


def upper(n, k, capacities):
    """Try omitting the largest i counts for each i from zero through k - 1."""
    ordered = sorted(capacities, reverse=True)
    total = sum(ordered)
    best = n
    for i in range(k):
        best = min(best, total // (k - i))
        total -= ordered[i]
    return best


def intervals(n, root):
    """Return a map from the nodes to their exact ranges."""
    if type(n) is not int or n < 0:
        raise ValueError("Use a nonnegative integer population")
    names, results = set(), {}

    def visit(node):
        if isinstance(node, Count):
            if not isinstance(node.name, str) or not node.name or node.name in names:
                raise ValueError("Every set must have a distinct name")
            names.add(node.name)
            lo, hi = node.low, node.high
            if type(lo) is not int or type(hi) is not int or not 0 <= lo <= hi <= n:
                raise ValueError(f"Impossible range for {node.name}")
        elif isinstance(node, AtLeast):
            if (type(node.k) is not int or not isinstance(node.children, tuple)
                    or not 1 <= node.k <= len(node.children)):
                raise ValueError("Use a threshold from 1 to the number of children")
            parts = [visit(c) for c in node.children]
            hi = upper(n, node.k, [b for _, b in parts])
            lo = n - upper(n, len(parts) + 1 - node.k, [n - a for a, _ in parts])
        else:
            raise ValueError("Expected a Count or AtLeast node")
        results[node] = lo, hi
        return lo, hi

    visit(root)
    return results


def distribute(people, sizes):
    """Deal a consecutive block to each child, continuing round the circle."""
    start = 0
    for size in sizes:
        if not 0 <= size <= len(people):
            raise ValueError("A person cannot be chosen twice for one set")
        yield [people[i % len(people)] for i in range(start, start + size)]
        start += size


def witness(n, root, target):
    """Assign the first target people to the result, returning all leaf sets."""
    ranges = intervals(n, root)
    lo, hi = ranges[root]
    if type(target) is not int or not lo <= target <= hi:
        raise ValueError(f"Choose a number from {lo} through {hi}")
    people = set(range(n))
    assigned = {}

    def visit(node, winners):
        if isinstance(node, Count):
            assigned[node.name] = set(winners)
            return
        m = len(winners)
        outside = sorted(people.difference(winners))
        inside_sizes = [min(m, ranges[c][1]) for c in node.children]
        outside_sizes = [max(0, ranges[c][0] - m) for c in node.children]
        for child, a, b in zip(node.children, distribute(winners, inside_sizes),
                               distribute(outside, outside_sizes), strict=True):
            visit(child, a + b)

    visit(root, list(range(target)))
    return assigned


def question(records, k):
    def cell(name, index):
        value = records[name][2][index]
        return Count(name + "/" + COLUMNS[index], value, value)

    return AtLeast(k, tuple(AtLeast(2, (cell(POLE, j), cell(FRONT, j + 4)))
                            for j in range(len(CATEGORIES))))


def synthetic(records, k, target):
    sets = witness(N, question(records, k), target)
    # The other 376 cells impose no further constraints in this model.
    regions = {}
    for name, (_, _, counts) in records.items():
        regions[name] = []
        for col, size in zip(COLUMNS, counts, strict=True):
            group = sets.get(name + "/" + col, range(size))
            regions[name].append("".join("1" if i in group else "0" for i in range(N)))
    return {"synthetic": True, "n": N, "at_least": k, "people": target,
            "columns": COLUMNS, "regions": regions}


def main():
    parser = ArgumentParser(description=__doc__)
    parser.add_argument("--at-least", type=int, choices=range(1, 5))
    parser.add_argument("--people", type=int)
    args = parser.parse_args()
    records = read_counts()
    if (args.at_least is None) != (args.people is None):
        parser.error("Supply --at-least and --people together")
    if args.at_least is not None:
        try:
            print(json.dumps(synthetic(records, args.at_least, args.people), indent=2))
        except ValueError as exc:
            parser.error(str(exc))
        return
    for k in range(1, 5):
        rule = question(records, k)
        lo, hi = intervals(N, rule)[rule]
        unit = "category" if k == 1 else "categories"
        print(f"At least {k} {unit}: {lo} to {hi} people")


if __name__ == "__main__":
    main()
