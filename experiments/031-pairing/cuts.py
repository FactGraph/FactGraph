"""How many upper-right counts do we need, given both histograms?"""

from itertools import product


def difference(score, i, j):
    return score(i + 1, j + 1) - score(i + 1, j) - score(i, j + 1) + score(i, j)


def terms(score, sizes):
    """Coefficients of the counts above both cutoffs, on 1-based ordered scales."""
    m, n = sizes
    return {
        (i, j): d
        for i, j in product(range(1, m), range(1, n))
        if (d := difference(score, i, j))
    }


def constant(score, rows, columns):
    """Part of the sum already supplied by known row and column margins."""
    if not rows or not columns or sum(rows) != sum(columns):
        raise ValueError("Need two nonempty histograms for the same number of people")
    return sum(n * score(i, 1) for i, n in enumerate(rows, 1)) + sum(
        n * (score(1, j) - score(1, 1)) for j, n in enumerate(columns, 1)
    )


def evaluate(score, rows, columns, above):
    """Request only the counts needed to reconstruct a total."""
    value = constant(score, rows, columns)
    for (i, j), d in terms(score, (len(rows), len(columns))).items():
        value += d * above(i, j)
    return value


def direction(i, j):
    return (i > j) - (i < j)


def exact(i, j):
    return int(i == j)


def binary(i, j):
    return int((i == 6) == (j == 6))


if __name__ == "__main__":
    from pairing import AGES, BRACKETS, counts

    table = counts()
    x = table["under_5"]
    y = tuple(map(sum, zip(*(table[a] for a in AGES))))
    for f in (direction, exact, binary):
        d = terms(f, (len(x), len(y)))
        print(f"{f.__name__} starts at {constant(f, x, y)}. Counts needed = {len(d)}")
        for i in BRACKETS[:-1]:
            print(
                " ".join(
                    f"{d[i, j]:+2}" if (i, j) in d else " ." for j in BRACKETS[:-1]
                )
            )
