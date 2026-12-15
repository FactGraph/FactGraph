"""Exact arithmetic for the two endpoint inequalities. Python 3.10+."""

from fractions import Fraction as F
from math import comb


def W(N):
    if N == 3:
        return 4
    p = N - N // 3
    return p + (N - p) * comb(p, 2)


def H(size):
    return F(1, size * (size - 1) * (size - 2))


def comparisons(N):
    T = W(N) + 1
    M = max((N - 1) // 2, N - 4)
    for r in range(3, N):
        win = F(1, comb(r, 2))
        single = 2 * H(r + M)
        for d in range(2, r):
            cost = N - r + F(2, d)
            missed = 2 * (r - 1 - d) * min(H(N + d - 2), single)
            yield "endpoint", (N, r, d), T * (win + missed) - cost
        for b in range(1, min(r, N - r + 2)):
            if W(N) > W(N - 1) + b * (N - r + 1):
                continue
            j = int(W(N) >= W(N - 1) + 3 + b * (N - r - 1))
            assert j <= b - 1
            cost = N - r + 1 + F(1, b)
            missed = (b - 1) * H(N - 1) + 2 * (r - b - 1) * single
            before = T * (win + missed) - cost
            yield "leaf", (N, r, b), before + T * j * (H(r) - H(N - 1))
            yield "control", (N, r, b), before


def main():
    total = {"endpoint": 0, "leaf": 0}
    smallest = {}
    failures = []
    for N in range(4, 64):
        assert W(N) - W(N - 1) >= 2
        for what, parameters, margin in comparisons(N):
            if what == "control":
                if margin <= 0:
                    failures.append(parameters)
                continue
            assert margin > 0, (what, parameters, margin)
            total[what] += 1
            if what not in smallest or margin < smallest[what][0]:
                smallest[what] = (margin, parameters)
    for what in total:
        margin, parameters = smallest[what]
        print(f"{total[what]} {what} checks. Smallest margin {margin} at {parameters}.")
    print("Nonpositive margins when all leaf swaps use the larger support bound", failures)
    assert failures == [(8, 5, 4), (9, 6, 4), (11, 7, 5)]


if __name__ == "__main__":
    main()
