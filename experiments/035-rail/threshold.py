"""A half-detection interview. Prices are numbered from 1 through n."""

import sys


def tickets(n):
    """Draw a uniform ticket before the interview."""
    if type(n) is not int or n < 2:
        raise ValueError("Expected at least two prices")
    return range(2 * (n // 2) * (2 if n >= 12 else 1))


def interview(n, ticket, reply):
    """Return the last yes (zero for none) or None on hearing a contradiction."""
    if type(ticket) is not int or ticket not in tickets(n):
        raise ValueError("Unknown ticket")
    m = n // 2
    backwards, ticket = divmod(ticket, 2*m)
    parity, draw = divmod(ticket, m)
    selected = range(1 + parity, n + 1, 2)

    # The two sentinels cost nothing. Even on an invalid sheet this finds a
    # yes and a no with no other selected price between them.
    lo, hi = -1, len(selected)
    seen = set()
    while hi - lo > 1:
        mid = (lo + hi) // 2
        seen.add(selected[mid])
        if reply(selected[mid]):
            lo = mid
        else:
            hi = mid
    i = selected[lo] if lo >= 0 else 0
    j = selected[hi] if hi < len(selected) else n + 1

    if j - i == 2:
        last_yes = i + int(reply(i + 1))
    else:
        last_yes = i

    # Check just beyond the selected price next to the cutoff.
    if last_yes + 1 == j and j <= n:
        if j < n and draw >= j // 2 and reply(j + 1):
            return None
    elif last_yes == i and i > 1 and draw < (i - 1) // 2 and not reply(i - 1):
        return None

    # Every selected reply still has to fit. Sometimes we can stop early.
    for k in reversed(selected) if backwards else selected:
        if k not in seen and reply(k) != (k <= last_yes):
            return None
    return last_yes


def verify(n, procedure=interview):
    """Check the rule against every fixed sheet. Count tickets exactly."""
    draws = tickets(n)
    m = n // 2
    max_sum, min_flags = 0, len(draws)
    for sheet in range(1 << n):
        valid = (sheet & (sheet + 1)) == 0
        count = flags = 0
        for ticket in draws:
            heard = {}

            def answer(k):
                if not 1 <= k <= n or k in heard:
                    raise AssertionError("Price out of range or asked twice")
                heard[k] = bool(sheet & (1 << (k - 1)))
                return heard[k]

            result = procedure(n, ticket, answer)
            last = max((k for k, yes in heard.items() if yes), default=0)
            first = min((k for k, yes in heard.items() if not yes), default=n+1)
            if result is None:
                if valid or last <= first:
                    raise AssertionError("Unjustified flag")
                flags += 1
            elif result != last or last + 1 != first:
                raise AssertionError("No unique matching cutoff")
            count += len(heard)
        max_sum = max(max_sum, count)
        if not valid:
            min_flags = min(min_flags, flags)

    if 2 * min_flags < len(draws):
        raise AssertionError("Missed the detection target")
    if 2 * m * max_sum != (m * (n + 3) - 1) * len(draws):
        raise AssertionError("Wrong worst cost")
    return max_sum, min_flags, len(draws)


if __name__ == "__main__":
    for size in range(2, int(sys.argv[1]) + 1):
        cost, caught, total = verify(size)
        print(f"{size} prices, largest mean {cost}/{total}, least detected {caught}/{total}")
