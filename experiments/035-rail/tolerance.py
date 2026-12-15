"""A fit can correct one answer. Which menus can still separate the two models?"""

from collections import Counter
from dataclasses import dataclass
import json
import sys

from choices import answering_left, projections
from design import collapse, menus, possible
import source


def within_one(n, family):
    """A bit per sheet. Flip each column of the original family separately."""
    nearby = family
    for i, left in enumerate(answering_left(n)):
        shift = 1 << i
        nearby |= ((family & left) >> shift) | ((family & ~left) << shift)
    return nearby


@dataclass(frozen=True)
class Result:
    distance: int
    needed: int | None
    disjoint: bool


def compare(n, old, new):
    """For each newly feasible sheet, how hard is it to rule out the old model?"""
    if not 1 <= n <= 9 or not 0 < old <= new or old & ~new or new.bit_length() > 1 << n:
        raise ValueError("Expected nested, nonempty sets of sheets on 1 to 9 questions")
    if old == new:
        return {}
    nearby = within_one(n, old)
    far = new & ~nearby
    plain = projections(n, old)
    robust = projections(n, nearby)
    # A disjoint pair extends to a partition. Inspect one side of each split.
    full = (1 << n) - 1
    twins = 0
    for mask in range(1, 1 << (n - 1)):
        twins |= new & ~(plain[mask] | plain[full ^ mask])
    if twins & ~far:
        raise ArithmeticError("One correction reached two disjoint contradictions")
    # Dilation reaches each sheet for the first time at its Hamming distance.
    out = {p: Result(1, None, False) for p in range(1 << n) if ((new & ~old & nearby) >> p) & 1}
    for d in range(2, n + 1):
        if not far:
            break
        nearby = within_one(n, nearby)
        reached = far & nearby
        while reached:
            bit = reached & -reached
            size = min(m.bit_count() for m, allowed in enumerate(robust) if not bit & allowed)
            out[bit.bit_length() - 1] = Result(d, size, bool(bit & twins))
            reached ^= bit
        far &= ~nearby
    if far or len(out) != (new & ~old).bit_count():
        raise ArithmeticError("Missing sheet")
    return out


def nine():
    """Invented instance with a single nine-answer witness. See tolerance.md."""
    for i in range(3):
        yield (*(int(i == j) for j in range(3)), 0, -3)
    for i in range(3):
        yield (*(1 if i == j else -1 for j in range(3)), 1, 3)
        yield (*(-1 if i == j else -2 for j in range(3)), 1, 12)


def summarize(records):
    """One record per menu. Suppress identifiers, individual replies and prices."""
    counts, shortest, witnesses = Counter(), Counter(), Counter()
    for old, new, answers, data in records:
        counts["menus"] += 1
        counts["menus gaining sheets"] += bool(data)
        counts["additional sheets"] += len(data)
        counts["recorded gains"] += answers in data
        counts["recorded gains after one correction"] += (
            answers in data and data[answers].distance > 1)
        if old & ~new or (new & ~old).bit_count() != len(data):
            raise ArithmeticError("Bad set difference")
        hard = [r for r in data.values() if r.distance >= 2]
        shortest[min((r.needed for r in hard), default=0)] += 1
        counts["menus with two disjoint contradictions"] += any(r.disjoint for r in hard)
        counts["menus needing overlap on some sheets"] += any(not r.disjoint for r in hard)
        counts["menus needing overlap on all resistant sheets"] += (
            bool(hard) and all(not r.disjoint for r in hard))
        counts["sheets at distance at least three"] += sum(r.distance >= 3 for r in hard)
        for r in hard:
            witnesses[f"{r.needed} / " + ("disjoint" if r.disjoint else "overlap")] += 1
    return {"counts": dict(counts), "menus by shortest witness (0 if none)": dict(shortest),
            "sheets by shortest witness / disjoint arguments possible": dict(witnesses)}


def records(path):
    for rows, (flat, answers) in zip(menus(path, True), source.panels(path), strict=True):
        if collapse(rows) != flat:
            raise ValueError("The menus and the response file disagree")
        old, new = possible(flat), possible(rows)
        yield old, new, answers, compare(len(rows), old, new)


if __name__ == "__main__":
    print(json.dumps(summarize(records(sys.argv[1])), indent=2, sort_keys=True))
