import unittest
from itertools import product

from vectors import build, check, hits


class Directions(unittest.TestCase):
    def test_examples(self):
        for n, p, k, count in [(4, 3, 2, 9), (9, 8, 3, 92), (9, 9, 4, 261),
                                (9, 9, 5, 513), (13, 10, 3, 235)]:
            rows, tests = build(n, p, k)
            self.assertEqual(len(rows), count)
            check(n, p, k, rows, tests)

    def test_first_block(self):
        rows, tests = build(9, 8, 3)
        self.assertEqual(rows[10], (-1, -1, -5, -5, -5, -5, -5, -5, 3))
        w = (1, 1, 0, 0, 0, 0, 0, 0, 2)
        self.assertEqual(tests[w], (0, 1, 10))
        self.assertEqual(hits(rows, w), (0, 1, 10))
        self.assertEqual(hits(rows, tuple(7*a for a in w)), hits(rows, w))
        self.assertEqual(hits(rows[:10] + rows[11:], w), (0, 1))

    def test_small_grid_and_scaling(self):
        for n, p, k in [(3, 3, 2), (4, 3, 2), (4, 4, 3), (5, 4, 3)]:
            rows, tests = build(n, p, k)
            scaled = tuple(tuple((i+1)*x for x in v) for i, v in enumerate(rows))
            check(n, p, k, scaled, tests)
            for z in product((-1, 0, 1), repeat=n):
                if any(z):
                    self.assertGreaterEqual(len(hits(rows, z)), k)
                else:
                    self.assertEqual(hits(rows, z), ())

    def test_bad_sign_count_and_parameters(self):
        rows, tests = build(9, 8, 3)
        broken = rows[:8] + (tuple(-a for a in rows[8]),) + rows[9:]
        with self.assertRaises(ArithmeticError):
            check(9, 8, 3, broken, tests)
        with self.assertRaises(ArithmeticError):
            check(9, 8, 3, rows[:-1] + rows[:1], tests)
        for args in ((4, 2, 2), (4, 5, 3), (3, 3, 1)):
            with self.assertRaises(ValueError):
                build(*args)
