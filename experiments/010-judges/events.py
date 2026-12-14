"""Which exact event probabilities settle the 8% question for these judges?

Run directly. The argument uses real probabilities in units of 1/400.
An event is any nonempty proper subset of the nine joint verdicts.
"""

from fractions import Fraction

CELLS = ("aa", "ad", "af", "da", "dd", "df", "fa", "fd", "ff")
LOSS = (0, 1, 3)
BASE = (16, 8, 56, 8, 4, 28, 56, 28, 196)
CASES = ((), ("scores",), ("indicators",), ("scores", "indicators"))


def directions(conditions):
    """A basis for all differences of tables under the given conditions."""
    if conditions not in CASES:
        raise ValueError("unknown condition set")
    # The top left square determines the rest by row and column sums.
    # Indicators fixes aa. Scores fixes dd given aa, ad and da.
    for index in range(int("indicators" in conditions), 4 - int("scores" in conditions)):
        u, v, w, z = (int(index == k) for k in range(4))
        if "scores" in conditions:
            z = -4 * u - 2 * v - 2 * w
        yield (u, v, -u - v, w, z, -w - z, -u - w, -v - z, u + v + w + z)


def mass(event, cells):
    return sum(cells[i] for i in event)


def events():
    for mask in range(1, 2**9 - 1):
        yield tuple(i for i in range(9) if mask & (1 << i))


def certificate(event, conditions):
    """Return (multiplier, None) or (None, counterexample).

    In the first case, event(t) - event(BASE) = multiplier * (loss(t) - 32)
    identically. In the second, compare BASE with the returned table.
    """
    pivot, *others = directions(conditions)
    # In all four bases the first direction increases loss by exactly 1.
    k = mass(event, pivot)
    if k == 0:
        delta = pivot
    else:
        for d in others:
            h = mass(event, d)
            change = k * mass(LOSS, d) - h
            if change:
                # Cancel the event change and make the loss increase.
                sign = 1 if change > 0 else -1
                delta = tuple(sign * (k * x - h * y) for x, y in zip(d, pivot))
                break
        else:
            return k, None
    # BASE is strictly positive. Stay within one unit of every cell.
    divisor = 1 + max(map(abs, delta))
    return None, tuple(x + Fraction(d, divisor) for x, d in zip(BASE, delta))


def main():
    for case in CASES:
        good = [event for event in events() if certificate(event, case)[0] is not None]
        singles = [CELLS[e[0]] for e in good if len(e) == 1]
        print(f"{' + '.join(case) or 'margins':22} {len(good):3} of 510. "
              f"Single cells: {', '.join(singles) or 'none'}.")


if __name__ == "__main__":
    main()
