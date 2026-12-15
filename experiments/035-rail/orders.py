"""Check possible interview endings against the FactGraph conflict reader."""

from collections import Counter
from functools import cache
from itertools import combinations
import json
from pathlib import Path
import subprocess
import sys
from tempfile import TemporaryDirectory

from choices import answering_left, sheets
from source import panels


def positions(n, bits):
    return [i for i in range(n) if bits & (1 << i)]


def endings(n, family, actual):
    """Branch on every possible next question. Collect sets of wrong guesses."""
    if not 1 <= n <= 9 or not 0 < family < (1 << (1 << n)) or not 0 <= actual < 1 << n:
        raise ValueError("Expected 1 to 9 positions, a nonempty family and a full sheet")
    left = answering_left(n)

    @cache
    def visit(remaining):
        if remaining.bit_count() == 1:
            return {actual ^ (remaining.bit_length() - 1)}
        possible = set()
        for i, column in enumerate(left):
            yes, no = remaining & column, remaining & ~column
            if yes and no:
                possible.update(visit(yes if actual & (1 << i) else no))
        return possible

    return visit(family)


def conflicts(n, family, actual):
    """Every minimal group of replies that cannot fit together."""
    # Test for an extension by listing all possible differences explicitly.
    differences = [p ^ actual for p in range(1 << n) if family & (1 << p)]
    found = []
    for k in range(1, n + 1):
        for indices in combinations(range(n), k):
            known = sum(1 << i for i in indices)
            if any(old & known == old for old in found):
                continue
            if all(known & d for d in differences):
                found.append(known)
    return found


def repairs(n, groups, executable):
    """Give the reader only lists of incompatible positions. Never write replies."""
    labels = [f"Q{i+1}" for i in range(n)]
    lines = ["observation | " + s for s in labels]
    for j, mask in enumerate(groups):
        members = " ; ".join(labels[i] for i in positions(n, mask))
        lines.append(f"conflict | Set {j+1} | {members}")
    with TemporaryDirectory() as tmp:
        path = Path(tmp) / "choices.graph"
        path.write_text("\n".join(lines) + "\n")
        out = subprocess.check_output([executable, path, "--reading-json"])
    result = json.loads(out)["snapshot"]

    def decode(sets):
        return {sum(1 << labels.index(q) for q in qs) for qs in sets}

    if decode(result["nogoods"]) != set(groups):
        raise ValueError("Reader did not recover the conflicts")
    return decode(result["repairs"])


def verify(n, family, actual, executable):
    possible = endings(n, family, actual)
    if not possible or 0 in possible:
        raise ValueError("Expected an incompatible sheet")
    groups = conflicts(n, family, actual)
    if repairs(n, groups, executable) != possible:
        raise ValueError("The graph and the interviews give different endings")

    for diff in possible:
        remaining = family
        for i, column in enumerate(answering_left(n)):
            if diff & (1 << i):
                continue
            if remaining & column and remaining & ~column:
                remaining &= column if actual & (1 << i) else ~column
        if remaining != 1 << (actual ^ diff):
            raise ValueError("Asking about agreements first failed")

    return possible


def report(dataset, executable):
    totals, extremes, unique = Counter(), Counter(), Counter()
    for rows, actual in dataset:
        family, _ = sheets(rows)
        if family & (1 << actual):
            continue
        n = len(rows)
        possible = verify(n, family, actual, executable)
        counts = [p.bit_count() for p in possible]
        lo, hi = min(counts), max(counts)
        extremes[f"{lo}, {hi}"] += 1
        if counts.count(1) == 1:
            unique[str(hi)] += 1
        totals["different error counts"] += lo != hi
        totals["different endings"] += len(possible) > 1
        totals["fewest"] += lo
        totals["most"] += hi
        totals["people"] += 1
        totals["endings"] += len(possible)
        totals["single changes"] += counts.count(1)
        totals["replies wrong under every order"] += sum(
            all(d & (1 << i) for d in possible) for i in range(n))
    return {"totals": dict(totals), "fewest, most": dict(extremes),
            "most if just one single change works": dict(unique)}


if __name__ == "__main__":
    print(json.dumps(report(panels(sys.argv[1]), sys.argv[2]), indent=2, sort_keys=True))
