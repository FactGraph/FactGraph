"""Replay the two guesses about integer fits. Only the standard library is needed."""

from itertools import combinations, combinations_with_replacement, product


def first_miss(n, k, limit, stop):
    # All basket totals in a fixed order. Zero pads the shorter baskets.
    baskets = list(combinations_with_replacement(range(n + 1), k))
    seen = set()
    for largest in range(n, stop + 1):
        for sub in combinations(range(1, largest), n - 1):
            values = (0, *sub, largest)
            totals = [sum(values[i] for i in b) for b in baskets]
            ranks = {x: i for i, x in enumerate(sorted(set(totals)))}
            signature = tuple(ranks[x] for x in totals)
            if largest > limit and signature not in seen:
                return values[1:]
            seen.add(signature)
    return None


def strict_cycle(n, k):
    """Indices of items on the winning and losing sides, counting from zero."""
    t = k - 1
    yield [n - 2] + [1] * t, [0] * t
    for i in range(1, n - 1):
        yield [i - 1] + [i + 1] * t, [i] * k
    yield [0] * (t - 1) + [n - 2], [n - 1] * k


def margins(record, values):
    def total(basket):
        return sum(values[i] for i in basket)
    return [total(a) - total(b) for a, b in record]


def example(n, k):
    # Start with z_n and work back to z_1. Then recover the x values.
    z = [n]
    for _ in range(n - 1):
        z.append(1 + (k - 1) * z[-1])
    x = [z[-1] - z[0]]
    for gap in z[:-1]:
        x.append(x[-1] + gap)
    return x[::-1]


def replay():
    # The original scan ended at eight for (3, 2). Continuing one step matters.
    for n, k, stop, expected in [
        (3, 2, 8, None),
        (3, 2, 9, (2, 5, 9)),
        (3, 3, 15, (2, 5, 14)),
        (4, 2, 20, (2, 5, 9, 16)),
    ]:
        limit = sum(k**i for i in range(n))
        result = first_miss(n, k, limit, stop)
        if result != expected:
            raise ValueError((n, k, stop, result))
        print(f"{n} types, width {k}, limit {limit}, checked to {stop}. First miss {result}")

    for n, k in product(range(2, 26), repeat=2):
        record = list(strict_cycle(n, k))
        values = example(n, k)
        if any(len(side) > k for pair in record for side in pair):
            raise ValueError("basket too wide")
        if min(values) <= 0 or margins(record, values) != [1] * n:
            raise ValueError((n, k, values))
        if not n * (k - 1)**(n - 1) <= max(values) == values[0] <= n * k**(n - 1):
            raise ValueError("outside the bounds")
        if margins(record[::-1], values) != [1] * n:
            raise ValueError("the order of replies changed the fit")
        broken = [values[0] - 1, *values[1:]]
        if min(margins(record, broken)) > 0:
            raise ValueError("a smaller maximum still worked")
    print("576 examples give winning margins of one.")


if __name__ == "__main__":
    replay()
