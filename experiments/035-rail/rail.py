"""Reproduce the aggregate checks in round 013. No row or identifier is printed."""

from collections import Counter
from fractions import Fraction
from itertools import combinations
from math import comb
from pathlib import Path
import json
import sys

from choices import Menu, verdict
from source import panels


def tallies(menu, pattern):
    result = Counter()
    for j in range(menu.n):
        answer = menu.read(pattern, j)
        label = answer.verdict
        result[label] += 1
        if answer.needed is not None:
            result[f"{answer.needed} needed, {label}"] += 1
            if answer.needed >= 2:
                result[f"extra, {label}"] += 1
            if answer.robust:
                result[f"robust, {label}"] += 1
    return result


def with_position_count(n, count):
    for selection in combinations(range(n), count):
        yield sum(1 << j for j in selection)


def aggregate(dataset):
    observed, people, strict, placed = (Counter() for _ in range(4))
    for rows, pattern in dataset:
        menu = Menu(rows)
        counts = tallies(menu, pattern)
        observed.update(counts)
        people.update(counts.keys())
        if any(counts[f"extra, {label}"] for label in ("right", "wrong")):
            people["extra"] += 1
        if menu.weak & (1 << pattern):
            people["all nine fit"] += 1
        else:
            people[f"one-answer repairs: {counts['wrong']}"] += 1
        strict.update(verdict(fit, pattern, j) for j, fit in enumerate(menu.strict))
        count = pattern.bit_count()
        controls = Counter()
        for alt in with_position_count(menu.n, count):
            controls.update(tallies(menu, alt))
        for key, amount in controls.items():
            placed[key] += Fraction(amount, comb(menu.n, count))
    return {"answers": dict(observed), "people": dict(people), "strict": dict(strict),
            "placement": {k: str(v) for k, v in placed.items()}}


if __name__ == "__main__":
    print(json.dumps(aggregate(panels(Path(sys.argv[1]))), indent=2, sort_keys=True))
