"""Check which complete review lists the short handoff permits.

No matrix, candidate fit, third-party packages or original files needed.
"""

from collections import defaultdict
from fractions import Fraction
from itertools import combinations

from checklist import FILE, PAD, SCALE, read, review


def check(ok, why):
    if not ok:
        raise ValueError(why)


def outcomes(card, selected):
    answer = review(card, use=selected)
    check(not answer["open"], "inconclusive witness")
    return tuple(n for n, _ in card["targets"] if n in answer["flagged"])


def grouped(card, loose):
    """An upper bound for 2009dc and a candidate that may attain it."""
    effects = defaultdict(list)
    for n, cid, _, _, _, b in card["changes"]:
        effects[n if cid in loose else cid].append((n, b))
    bound = max(card["start"][3:]) + PAD
    chosen = set()
    for group in effects.values():
        effect = sum(b for _, b in group)
        if effect > 0:
            bound += effect
            chosen.update(n for n, _ in group)
    return bound, chosen


def split(card):
    """Which identifiers must we be allowed to split to clear 2009dc?

    Only mixed signs can improve a maximum when split. Check all their
    subsets in increasing size. Every success needs an actual witness.
    """
    signs = defaultdict(set)
    for _, cid, _, _, _, b in card["changes"]:
        if b:
            signs[cid].add(b > 0)
    mixed = sorted(cid for cid in signs if len(signs[cid]) == 2)
    found = {}
    for k in range(len(mixed) + 1):
        for loose in combinations(mixed, k):
            if any(set(ok) <= set(loose) for ok in found):
                continue
            bound, chosen = grouped(card, loose)
            if bound >= -3 * SCALE:
                check(300 not in outcomes(card, chosen), "inconclusive split")
                found[loose] = chosen
    return found


def path(card):
    """Evaluate each prefix immediately after a strict mass crossing."""
    groups = defaultdict(set)
    for n, _, threshold, *_ in card["changes"]:
        groups[Fraction(threshold)].add(n)
    selected = set()
    states = [(None, 0, outcomes(card, selected))]
    for threshold, group in sorted(groups.items()):
        check(0 <= threshold < Fraction(card["last_offset"]), "out of scope")
        selected |= group
        flags = outcomes(card, selected)
        if flags != states[-1][2]:
            states.append((threshold, len(selected), flags))
    return states


def certify(card):
    rows = card["changes"]
    _, a0, a1, b0, b1 = card["start"]
    # The same change must appear in both sums. Add first, then maximise.
    joint = max(a0 + b0, a1 + b1) + sum(max(0, a + b) for *_, a, b in rows) + 2 * PAD
    check(joint < -6 * SCALE, "cannot exclude both clearing together")

    # When curves of one object move together, add within each object first.
    tied, _ = grouped(card, ())
    check(tied < -3 * SCALE, "cannot keep 2009dc on the CID list")
    all_rows = {r[0] for r in rows}
    check({n for n, cid, *_ in rows if cid == "SN2017ciy"} == {584}, "not a singleton")
    by_name = {(), (584,), tuple(sorted(all_rows)), tuple(sorted(all_rows - {584}))}
    four = {outcomes(card, choice) for choice in by_name}
    check(len(four) == 4, "missing a CID outcome")

    # Even the most helpful 22 increments fall short at both grid points.
    order = sorted(rows, key=lambda r: -r[5])
    limit = max(b0, b1) + sum(max(0, r[5]) for r in order[:22]) + PAD
    check(limit < -3 * SCALE, "cannot exclude 22")
    sample = [r[0] for r in order[:23]]
    check(300 not in outcomes(card, sample), "23-row witness failed")
    positive = {n for n, *_, b in rows if b > 0}
    samples = [positive, positive | {584}]
    six = four | {outcomes(card, choice) for choice in samples}
    check(len(six) == 6, "missing a row outcome")
    return dict(
        joint=joint / SCALE,
        tied=tied / SCALE,
        limit=limit / SCALE,
        sample=sample,
        by_name=sorted(four),
        by_row=sorted(six),
        sweep=path(card),
        split=split(card),
        witnesses=[*sorted(by_name), *samples],
    )


if __name__ == "__main__":
    card = read(FILE.read_bytes())
    result = certify(card)
    print("Also flag these nine in every case")
    print(*(name for _, name in card["always"]))
    names = dict(card["targets"])
    for label, key in (("Whole identifiers", "by_name"), ("Individual rows", "by_row")):
        print(f"\n{label}")
        for flags in result[key]:
            print("  ", *(names[n] for n in flags))
    print("\nAs the offset rises")
    for t, count, flags in result["sweep"]:
        when = "At zero" if t is None else f"Above {float(t):.5f}"
        print(f"{when} ({count} changes)", *(names[n] for n in flags))
    print("\nSmallest sets of identifiers to allow splitting, by inclusion")
    for ids in result["split"]:
        print("  ", *ids)
    print("\n23 changes that take 2009dc off the list")
    print(*result["sample"])
