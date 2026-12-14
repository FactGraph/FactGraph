"""Seven-place common logarithms of 10000 to 200000, with every rounding proved.

Each logarithm is held between two whole-number bounds at 45 decimal places.
The program refuses to round a value whose bounds fall on both sides of a half.
It then tests Edward Sang's rule on every run of three consecutive entries:
when the outer two add to an even number, the middle one should be half of it.

Only the standard library is used. Run with no arguments for the full sweep.
"""

from hashlib import sha256
import sys

FIRST, LAST = 10_000, 200_000
SCALE = 10**45  # fixed-point unit for the natural logarithms
UNITS = 10**7  # the seventh decimal place


def atanh_bounds(m, scale=SCALE):
    """Whole-number bounds on scale * atanh(1/m) for a whole number m >= 2.

    atanh(1/m) = 1/m + 1/(3 m^3) + 1/(5 m^5) + ... Every term is positive.
    Rounding each term down gives a lower bound. Rounding each term up and
    adding a bound on the terms left out gives an upper bound.
    """
    if m < 2:
        raise ValueError("m must be at least 2")
    low = high = 0
    power, k = m, 0
    while power <= scale:
        divisor = power * (2 * k + 1)
        low += scale // divisor
        high += -(-scale // divisor)
        power *= m * m
        k += 1
    # The terms left out sum to less than 1 / (power * (1 - 1/m^2)), and
    # power > scale, so they sum to less than 2 units.
    return low, high + 2


def ln10_bounds():
    """ln 10 = 3 ln 2 + ln(5/4), with ln 2 = 2 atanh(1/3) and ln(5/4) = 2 atanh(1/9)."""
    third, ninth = atanh_bounds(3), atanh_bounds(9)
    return 6 * third[0] + 2 * ninth[0], 6 * third[1] + 2 * ninth[1]


def rounded(low, high, ten):
    """Round scale*ln(n) / scale*ln(10) to the seventh place, or refuse.

    The quotient is smallest with the low numerator over the high divisor
    and largest the other way round. Both ends must round alike.
    """
    a = (2 * UNITS * low + ten[1]) // (2 * ten[1])
    b = (2 * UNITS * high + ten[0]) // (2 * ten[0])
    if a != b:
        raise ArithmeticError("bounds fall on both sides of a half")
    return a


def table(first=FIRST, last=LAST):
    """The rounded logarithms of first..last as whole numbers of seventh places.

    Starts from ln(10000) = 4 ln 10 and adds ln(n+1) - ln(n) = 2 atanh(1/(2n+1))
    one step at a time, carrying a lower and an upper bound throughout.
    """
    if first < FIRST:
        raise ValueError("the walk starts at 10000")
    ten = ln10_bounds()
    low, high = 4 * ten[0], 4 * ten[1]
    values = []
    for n in range(FIRST, last + 1):
        if n >= first:
            try:
                values.append(rounded(low, high, ten))
            except ArithmeticError as error:
                raise ArithmeticError(f"{error}: {n}") from None
        step = atanh_bounds(2 * n + 1)
        low += 2 * step[0]
        high += 2 * step[1]
    return values, high - low


def digest(values):
    """SHA-256 of each value in decimal, each followed by one line feed."""
    return sha256("".join(f"{v}\n" for v in values).encode("ascii")).hexdigest()


def hits(values, first=FIRST):
    """Middle arguments where the outer entries add to an even number and the
    middle entry is not half of it."""
    found = []
    for i in range(1, len(values) - 1):
        total = values[i - 1] + values[i + 1]
        if total % 2 == 0 and 2 * values[i] != total:
            found.append(first + i)
    return found


def with_entry(values, number, ending, first=FIRST):
    """A copy with the last four figures of one entry replaced."""
    changed = list(values)
    i = number - first
    changed[i] = changed[i] // 10_000 * 10_000 + ending
    return changed


def triples(values, number, first=FIRST):
    """The three runs of three that contain one entry, as (middle, a, b, c, verdict)."""
    rows = []
    for middle in (number - 1, number, number + 1):
        a, b, c = values[middle - first - 1 : middle - first + 2]
        if (a + c) % 2:
            verdict = "odd sum, rule silent"
        elif 2 * b == a + c:
            verdict = "even sum, middle fits"
        else:
            verdict = "even sum, middle does not fit"
        rows.append((middle, a, b, c, verdict))
    return rows


def main():
    values, width = table()
    print(f"{len(values)} logarithms, {FIRST} to {LAST}")
    print(f"widest gap between bounds: {width} units of 1e-45")
    print(f"sha256: {digest(values)}")
    base = hits(values)
    print(f"correct table, rule fires at: {base}")
    for middle, a, b, c, verdict in triples(values, 12736):
        print(f"  {middle}: {a} {b} {c}  {verdict}")
    for number, ending in ((52943, 8086), (24626, 3940)):
        changed = with_entry(values, number, ending)
        now = hits(changed)
        print(
            f"with {ending} at {number}: rule fires at {now}; "
            f"added {sorted(set(now) - set(base))}, removed {sorted(set(base) - set(now))}"
        )
        for middle, a, b, c, verdict in triples(changed, number):
            print(f"  {middle}: {a} {b} {c}  {verdict}")


if __name__ == "__main__":
    sys.exit(main())
