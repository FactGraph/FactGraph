"""Compare the controls with direct column assignments and a one-person calculation."""

from collections import Counter
from fractions import Fraction
from itertools import combinations, permutations, product
from math import comb, prod
import unittest

from shuffle import columns, comparisons, ranked, shuffle


def repeats(n, groups):
    return sum(sum(p in a and p in b for a, b in groups) >= 2 for p in range(n))


def expected(n, data):
    """Look at just one person. The four pair indicators are independent."""
    probs = [Fraction(a * b, n**2) for a, b in data]
    none = prod(1 - p for p in probs)
    one = sum(p * prod(1 - q for j, q in enumerate(probs) if j != i)
              for i, p in enumerate(probs))
    return n * (1 - none - one)


class Controls(unittest.TestCase):
    def test_small_tables(self):
        for n, d in [(2, 3), (3, 2)]:
            for data in product(list(product(range(n + 1), repeat=2)), repeat=d):
                groups = [list(product(combinations(range(n), a), combinations(range(n), b)))
                          for a, b in data]
                direct = Counter(repeats(n, g) for g in product(*groups))
                self.assertEqual(shuffle(n, data), direct, data)

                by_order = Counter(repeats(n, [(range(a), order[:b]) for a, b in data])
                                   for order in permutations(range(n)))
                try:
                    summary = ranked(n, data)
                except ValueError:
                    x, y = (sorted(c, reverse=True)[1] for c in zip(*data))
                    self.assertLess(sum(x <= a and y <= b for a, b in data), 2)
                    continue
                weight = sum(by_order.values()) // sum(summary.values())
                self.assertEqual(by_order, Counter({k: w * weight for k, w in summary.items()}))

    def test_one_question(self):
        options = comparisons(73, columns())
        self.assertEqual(len(options), 28)
        self.assertEqual(sum(p == 1 for p in options.values()), 16)
        pair = ((1, 0), (1, 3))
        self.assertEqual(options[pair], Fraction(1, comb(73, 27)))
        self.assertEqual(comb(73, 27), 74604711829408425056)
        self.assertTrue(all(options[pair] < p for k, p in options.items() if k != pair))

    def test_overlap_of_two_distributions(self):
        for n in range(1, 6):
            for a, b in product(range(n + 1), repeat=2):
                scores = comparisons(n, [(a, 0), (b, 0)])
                subsets = list(combinations(range(n), b))
                full = sum(len(set(range(a)).intersection(s)) == min(a, b) for s in subsets)
                self.assertEqual(scores[(0, 0), (0, 1)], Fraction(full, len(subsets)))

    def test_rank_limit(self):
        self.assertEqual(ranked(2, ()), {0: 1})
        with self.assertRaises(ValueError):
            ranked(3, [(3, 1), (1, 3), (2, 2)])

    def test_table(self):
        data = columns()
        self.assertEqual(data, ((69, 27), (69, 30), (67, 23), (69, 27)))
        counts = shuffle(73, data)
        self.assertEqual(set(counts), set(range(6, 54)))
        self.assertEqual(sum(counts.values()), prod(comb(73, k) for pair in data for k in pair))
        self.assertEqual(Fraction(sum(m * v for m, v in counts.items()), sum(counts.values())),
                         expected(73, data))
        self.assertEqual(round(float(expected(73, data)), 6), 31.156618)
        self.assertEqual(round(sum(w for m, w in counts.items() if m >= 28) / sum(counts.values()), 6),
                         0.939430)
        for x, y in product(range(1, 74), repeat=2):
            self.assertEqual(sum(x <= a and y <= b for a, b in data) >= 2,
                             x <= 69 and y <= 27)
        order = ranked(73, data)
        self.assertEqual(set(order), set(range(23, 28)))
        self.assertEqual(sum(order.values()), comb(73, 27))
        self.assertEqual(Fraction(sum(m * v for m, v in order.items()), sum(order.values())),
                         Fraction(69 * 27, 73))


if __name__ == "__main__":
    unittest.main()
