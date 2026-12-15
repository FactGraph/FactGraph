"""Compare the controls with direct column assignments and a one-person calculation."""

from collections import Counter
from fractions import Fraction
from itertools import combinations, permutations, product
from math import comb, prod
import unittest

from shuffle import columns, compare, comparisons, imitate, ranked, shuffle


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

    def test_too_many_yes_answers(self):
        yes, no = imitate({0: 3, 1: 1}, {1: 1}, Fraction(1, 4))
        self.assertEqual(yes, {0: 0, 1: 1})
        self.assertEqual(no, {0: 1, 1: 0})
        with self.assertRaises(ValueError):
            imitate({0: 3, 1: 1}, {1: 1}, Fraction(1, 3))
        with self.assertRaises(ValueError):
            imitate({0: 1}, {1: 1}, Fraction(1, 5))

    def test_rank_limit(self):
        self.assertEqual(ranked(2, ()), {0: 1})
        with self.assertRaises(ValueError):
            ranked(3, [(3, 1), (1, 3), (2, 2)])

    def test_equal_deactivation_groups(self):
        # The same 27 have deactivations for faces and false fonts.
        # 19 through 27 can have both pairs. Outside this group we can add
        # 0 through 23 repeating people using objects and letters alone.
        people = set(range(73))
        common = set(range(27))
        for target in range(19, 51):
            base = min(27, target)
            extra = target - base
            # Place 27 - base missed activations among the first 27.
            face_miss = set(range(min(4, 27 - base)))
            font_miss = set(range(len(face_miss), 27 - base))
            face_miss |= set(range(27, 31 - len(face_miss)))
            font_miss |= set(range(27, 31 - len(font_miss)))
            # Choose 26 object pairs and 17 to 23 letter pairs outside.
            objects = set(range(27, 53))
            size = max(17, extra)
            letters = set(range(27, 27 + extra)) | set(range(53, 53 + size - extra))
            groups = [(people - face_miss, common),
                      (people - set(range(4)), objects | set(range(4))),
                      (people - set(range(6)), letters | set(range(23 - size))),
                      (people - font_miss, common)]
            self.assertEqual([(len(a), len(b)) for a, b in groups], list(columns()))
            self.assertEqual(groups[0][1], groups[3][1])
            self.assertEqual(repeats(73, groups), target)

    def test_one_swap(self):
        # Moving a membership in one column from one person to another
        # changes the repeat count by at most one. At most one of the
        # initially identical groups of 27 can lose one of its members.
        chance = Fraction(1 + 27 * 46, comb(73, 27))
        counts = shuffle(73, columns())
        for k in range(22, 29):
            # Check point masses. Any mixture of them also works.
            compare(counts, {k: 1}, chance)

        # Swap a deactivation for faces between a person meeting all
        # four conditions and a person meeting none. Both still sit
        # on their original sides of the two-category threshold.
        groups = [(set(range(a)), set(range(b))) for a, b in columns()]
        self.assertEqual(repeats(73, groups), 27)
        groups[0][1].remove(0)
        groups[0][1].add(50)
        self.assertEqual(len(groups[0][1] & groups[3][1]), 26)
        self.assertEqual(repeats(73, groups), 27)
        self.assertGreater(counts[29], 0)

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
        chance = min(comparisons(73, data).values())
        distance, limit = compare(counts, order, chance)
        self.assertEqual(round(float(distance), 6), 0.939538)
        self.assertLess(distance, 1 - chance)
        self.assertEqual(limit, Fraction(counts[24] * order.total(), counts.total() * order[24]))
        self.assertLess(chance, limit)
        with self.assertRaises(ValueError):
            imitate(counts, order, limit + Fraction(1, 10**30))


if __name__ == "__main__":
    unittest.main()
