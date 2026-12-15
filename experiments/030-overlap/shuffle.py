"""Count fictional assignments with eight fixed column sizes.

Neither model estimates the missing headcount in the study. All arithmetic
is integral until the final display.
"""

from collections import Counter
from fractions import Fraction
from itertools import combinations
from math import comb

from study import FRONT, N, POLE, read_counts


def pairs(n, a, b):
    """For one given intersection of size t, fill the rest without overlap."""
    for t in range(max(0, a + b - n), min(a, b) + 1):
        yield t, comb(n - t, a - t) * comb(n - a, b - t)


def shuffle(n, columns):
    """Count all assignments by the number of people with at least two pairs."""
    # Track people with zero and one pair so far. A further pair moves them
    # to the next group. Those with two or more stay in the last group.
    states = Counter({(n, 0): 1})
    total = 1
    for a, b in columns:
        counts = Counter()
        total *= comb(n, a) * comb(n, b)
        for t, completions in pairs(n, a, b):
            for (zero, one), weight in states.items():
                many = n - zero - one
                for i in range(max(0, t - one - many), min(t, zero) + 1):
                    ways = weight * completions * comb(zero, i)
                    for j in range(max(0, t - i - many), min(t - i, one) + 1):
                        counts[zero - i, one + i - j] += (
                            ways * comb(one, j) * comb(many, t - i - j)
                        )
        if sum(counts.values()) != total:
            raise ArithmeticError("Assignments lost or counted twice")
        states = counts
    result = Counter()
    for (zero, one), count in states.items():
        result[n - zero - one] += count
    return result


def ranked(n, columns):
    """Count assignments when each region has a fixed order across categories.

    The second largest total in each region limits the qualifying ranks.
    Check that the two limiting ranks qualify together before using the
    size of their intersection. Other tables may need a different calculation.
    """
    columns = tuple(columns)
    if len(columns) < 2:
        return Counter({0: 1})
    a, b = (sorted(col, reverse=True)[1] for col in zip(*columns, strict=True))
    if sum(a <= x and b <= y for x, y in columns) < 2:
        raise ValueError("The qualifying rank pairs do not form a rectangle")
    # Fix the first order and choose the top b people in the other.
    return Counter({t: comb(a, t) * comb(n - a, b - t)
                    for t in range(max(0, a + b - n), min(a, b) + 1)})


def comparisons(n, data):
    """Among two-column intersection counts, which separates the rules most?

    Return one minus the total variation distance. Within a region the
    smaller set must be inside the larger under a common ordering. Across
    regions the two distributions agree if the orders are independent.
    """
    cells = {(region, c): size for c, pair in enumerate(data)
             for region, size in enumerate(pair)}
    scores = {}
    for x, y in combinations(sorted(cells), 2):
        a, b = sorted((cells[x], cells[y]))
        scores[x, y] = Fraction(comb(b, a), comb(n, a)) if x[0] == y[0] else Fraction(1)
    return scores


def columns():
    groups = read_counts()
    return tuple(zip(groups[POLE][2][:4], groups[FRONT][2][4:], strict=True))


def main():
    data = columns()
    for label, counts in [("Separate shuffles", shuffle(N, data)),
                          ("One ranking per region", ranked(N, data))]:
        total = sum(counts.values())
        mean = Fraction(sum(k * w for k, w in counts.items()), total)
        print(label)
        print(f"People: {min(counts)} to {max(counts)}. Mean: {mean} ({float(mean):.6f})")
        print(f"At most 22: {sum(w for k, w in counts.items() if k < 23) / total:.8%}")
        print(f"At least 28: {sum(w for k, w in counts.items() if k > 27) / total:.8%}")
        for k in [min(counts), max(counts)]:
            print(f"Exactly {k}: {counts[k] / total:.6g}")

    scores = comparisons(N, data)
    best = min(scores, key=scores.get)
    print("Best separation by total variation (region, category), zero based:", best)
    print("Fraction of separate shuffles giving the required overlap:", scores[best])


if __name__ == "__main__":
    main()
