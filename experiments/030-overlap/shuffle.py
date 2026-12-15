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


def imitate(p, q, chance):
    """Make the headcount from a yes/no answer without knowing the model.

    p and q count outcomes under separate shuffles and fixed orders.
    Under separate shuffles, 'chance' is the probability of yes. Under
    fixed orders yes is certain. Return lotteries for both answers.
    """
    if not isinstance(chance, (Fraction, int)):
        raise TypeError("Use an exact fraction for the chance of yes")
    if not 0 <= chance < 1:
        raise ValueError("Need a possible no under separate shuffles")
    total_p, total_q = sum(p.values()), sum(q.values())
    if min(total_p, total_q) <= 0 or min(p.values()) < 0 or min(q.values()) < 0:
        raise ValueError("Use nonnegative counts with positive totals")
    yes, no = {}, {}
    for k in p.keys() | q.keys():
        yes[k] = Fraction(q.get(k, 0), total_q)
        need = Fraction(p.get(k, 0), total_p) - chance * yes[k]
        if need < 0:
            raise ValueError(f"Too many yes answers to reproduce {k}")
        no[k] = need / (1 - chance)
    return yes, no


def compare(p, q, chance):
    """Return exact count separation and the largest possible chance of yes."""
    total_p, total_q = sum(p.values()), sum(q.values())
    yes, no = imitate(p, q, chance)
    if sum(yes.values()) != 1 or sum(no.values()) != 1:
        raise ArithmeticError("Invalid lottery")
    distance = Fraction(0)
    for k in p.keys() | q.keys():
        a, b = Fraction(p.get(k, 0), total_p), Fraction(q.get(k, 0), total_q)
        if yes[k] != b or yes[k] * chance + no[k] * (1 - chance) != a:
            raise ArithmeticError("Failed to reproduce both headcount distributions")
        distance += max(a - b, 0)
    limit = min(Fraction(p.get(k, 0) * total_q, n * total_p) for k, n in q.items() if n)
    return distance, limit


def columns():
    groups = read_counts()
    return tuple(zip(groups[POLE][2][:4], groups[FRONT][2][4:], strict=True))


def main():
    data = columns()
    p, q = shuffle(N, data), ranked(N, data)
    for label, counts in [("Separate shuffles", p), ("One ranking per region", q)]:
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
    distance, limit = compare(p, q, scores[best])
    print(f"Count distance: {float(distance):.9f}")
    print(f"Largest shuffle probability of yes permitting imitation: {float(limit):.9f}")


if __name__ == "__main__":
    main()
