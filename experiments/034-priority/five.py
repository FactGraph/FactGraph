"""Check the six invented replies in five.md with small integer sums only."""

from itertools import combinations, product

TYPES = "HXYL"
REPLIES = {
    "A": ("XX", "HL"),
    "B": ("XY", "H"),
    "C": ("YL", "X"),
    "D": ("XL", "YY"),
    "E": ("LL", "Y"),
    "F": ("H", "LL"),
}
# Each occurrence of a letter copies one reply in an addition.
PROOFS = {
    "Two L beat Y": ("LL", "Y", ["E", "CD"]),
    "Three L beat X": ("LLL", "X", ["CE", "CCD"]),
    "Five L beat H": ("LLLLL", "H", ["ACCCCDD", "ACCEE", "BCCCDD", "BCEE"]),
    "H beats two L": ("H", "LL", ["F"]),
    "Four L beat H": ("LLLL", "H", []),
    "H beats four L": ("H", "LLLL", []),
}
MODEL = "Each type keeps one positive value and values add across people"
HIGH = (43, 27, 18, 10)
LOW = (35, 27, 18, 10)
LIMIT = (5, 3, 2, 1)


def row(left, right):
    if set(left + right).difference(TYPES):
        raise ValueError("unknown benefit")
    return tuple(left.count(c) - right.count(c) for c in TYPES)


def dot(a, x):
    return sum(i * j for i, j in zip(a, x, strict=True))


def check_sum(left, right, terms):
    rows = [row(*REPLIES[key]) for key in terms]
    if tuple(map(sum, zip(*rows))) != row(left, right):
        raise ValueError(f"{terms} fails to prove {left} beats {right}")


def subsets():
    for n in range(len(REPLIES) + 1):
        yield from map(frozenset, combinations(REPLIES, n))


def check(kept):
    """Prove or exhibit a counterexample for every claim under addition."""
    rows = [row(*REPLIES[key]) for key in kept]
    # Positive fits give opposite answers at four. The weak fit hits five.
    fits = [x for x in (HIGH, LOW, (15, 27, 18, 10))
            if min(x) > 0 and all(dot(r, x) > 0 for r in rows)]
    if HIGH not in fits or LOW not in fits or min(LIMIT) < 0 or LIMIT[0] != 5 * LIMIT[3]:
        raise ValueError("a proposed list fails")
    if LIMIT[3] <= 0 or not all(dot(r, LIMIT) >= 0 for r in rows):
        raise ValueError("a proposed fit fails")
    # Adding any nonnegative multiple of such a vector to HIGH preserves all replies.
    rays = [v for v in product(range(3), repeat=4)
            if v[3] == 0 and all(dot(r, v) >= 0 for r in rows)]
    support = {}
    for name, (left, right, proofs) in PROOFS.items():
        target = row(left, right)
        ways = [p for p in proofs if set(p) <= kept]
        for terms in ways:
            check_sum(left, right, terms)
        escape = any(dot(target, v) < 0 for v in rays)
        counterexample = escape or any(dot(target, x) <= 0 for x in fits)
        if bool(ways) == counterexample:
            raise ValueError(f"unresolved claim {name} with {sorted(kept)}")
        if name == "Five L beat H" and not ways and not escape:
            raise ValueError("missing direction for an unbounded ratio")
        support[name] = ways
    return support


if __name__ == "__main__":
    for terms in check(REPLIES.keys())["Five L beat H"]:
        print(" + ".join(terms), "gives 5L > H")
    finite = [s for s in subsets() if check(s)["Five L beat H"]]
    print(f"Of {2 ** len(REPLIES)} subsets, {len(finite)} force H below 5L.")
    print("The rest allow arbitrarily large ratios.")
