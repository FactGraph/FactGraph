"""Conditional arithmetic for VITALITY I 43_5, analysis 5. See results.md for sources."""

from math import erfc, exp, log, sqrt
from statistics import NormalDist

Z = NormalDist().inv_cdf(0.975)
OTHER = (3, 24, 2, 20)  # a/n, c/m in Hamulyák et al., Analysis 4.6
BIRTHS = (67, 59)
ENROLLED = (90, 90)
SINGLE = (0.42, 0.22, 0.79)  # Partap et al., supplementary figure 18
BEFORE = (0.55, 0.30, 1.00, 0.05)
AFTER = (1.25, 0.23, 6.76, 0.80)


def summary(*studies):
    """Mantel-Haenszel risk ratio, 95% limits and two-sided normal P."""
    r = s = v = 0.0
    for a, n, c, m in studies:
        if not (0 < a < n and 0 < c < m):
            raise ValueError("This calculation requires four positive cells")
        t = n + m
        r += a * m / t
        s += c * n / t
        v += (n * m * (a + c) - a * c * t) / t**2
    ratio = r / s
    se = sqrt(v / (r * s))
    factor = exp(Z * se)
    return ratio, ratio / factor, ratio * factor, erfc(abs(log(ratio)) / (se * sqrt(2)))


def matches(values, printed):
    # A two-decimal match requires every discrepancy to be below half a unit.
    # Stop on a near tie instead of depending on a rounding convention.
    error = max(abs(x - y) for x, y in zip(values, printed))
    if abs(error - 0.005) < 1e-8:
        raise ArithmeticError("A rounding boundary needs checking")
    return error < 0.005


def recover(totals, printed, *extra):
    n, m = totals
    return [(a, c) for a in range(1, n) for c in range(1, m)
            if matches(summary((a, n, c, m), *extra), printed)]


def compatible_totals(a, c):
    """Hold the two event counts fixed. Try denominators up to enrollment."""
    for n in range(a + 1, ENROLLED[0] + 1):
        for m in range(c + 1, ENROLLED[1] + 1):
            fit = summary((a, n, c, m), OTHER)
            if matches(fit, BEFORE):
                yield (n, m), fit


def main():
    print("Assume the comparison in Analysis 4.6 supplies the remaining trial.")
    print("After exclusion", summary(OTHER))
    for totals in (BIRTHS, ENROLLED):
        print(totals, "one trial", recover(totals, SINGLE),
              "two trials", recover(totals, BEFORE, OTHER))
    print("Holding 11 and 23 events fixed, each line rounds to the same four entries.")
    print("n   m      RR      lower     upper         P")
    for (n, m), fit in compatible_totals(11, 23):
        print(n, m, *(f"{x:.7f}" for x in fit))
    print("These are possible inputs. The review's original denominators remain open.")


if __name__ == "__main__":
    main()
