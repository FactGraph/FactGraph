"""Cross-check the results numerically using only the Rust stories and fixed rates.

The proof and the exact schedules use no optimiser. Here a variable is the
percentage assigned to one story. Ask SciPy to find the most extreme laws.
"""

from itertools import combinations
import json
import subprocess

import numpy as np
from scipy.optimize import linprog

from prove import EXAMPLE, distinct


def check():
    source = json.loads(subprocess.check_output([EXAMPLE.resolve(), "--json"]),
                        object_pairs_hook=distinct)
    stories = np.array(source["stories"], dtype=int)
    assert stories.shape == (75, 7)
    a, b, c, g, l, u, early = stories.T
    base = np.array(source["rates"]) * 100
    fixed = [(np.ones(75), 100), *zip(stories.T[:5], base)]
    mixed = (a+b+c > 0) * (a+b+c < 3)
    n = 0

    def solve(goal, expected, *facts, maximize=True, inequalities=()):
        nonlocal n
        n += 1
        rows, rhs = zip(*fixed, *facts)
        ub, bounds = zip(*inequalities) if inequalities else (None, None)
        result = linprog(-1.0 * goal if maximize else 1.0 * goal,
                         ub, bounds, rows, rhs, method="highs")
        if expected is None:
            if result.status != 2:
                raise AssertionError(result.message)
            return
        if not result.success:
            raise AssertionError(result.message)
        np.testing.assert_allclose(result.x @ goal, expected, rtol=0, atol=1e-7)

    # Project the 75 columns on three statistics separately.
    for t in [0, 1, 20, 29, 30, 40, 50, 70, 71, 75, 79, 79.9, 80]:
        solve(early, max(50, 70-t), (u, t), maximize=False)
        solve(early, min(100, 130-t), (u, t))
        solve(mixed, min(30, 3*(80-t)), (u, t))
    for z in [0, 0.25, 4, 8.5, 9, 10]:
        none = (a+b+c == 0)
        for t, p in [(0, 70), (40, 80), (70+z, 60-z)]:
            facts = [(none, z), (u, t), (early, p)]
            solve(mixed, 30-3*z, *facts)
            solve(mixed, (30-3*z)/2, *facts, maximize=False)
    solve(u, 80)
    solve(early, None, (u, 80.001))

    # At 80 there is a unique forecast. Check that no mass fits outside
    # the four rows, then check that their weights are uniquely determined.
    witness = {(1,1,1,1,1,0,1): 20, (1,1,1,1,0,1,1): 30,
               (1,1,1,0,1,1,0): 40, (0,0,0,1,1,1,0): 10}
    weights = np.array([witness.get(tuple(s), 0) for s in stories])
    solve(weights == 0, 0, (u, 80))
    matrix, rhs = zip(*fixed, (u, 80))
    assert np.linalg.matrix_rank(np.array(matrix)[:, weights > 0]) == 4
    np.testing.assert_allclose(np.array(matrix) @ weights, rhs)

    # Three different intersections given local time. Each minimum here
    # can be attained, possibly by a different forecast.
    for event, target in [(g, 20), (a*g*l, 20), (a*b*c*g*l, 18)]:
        solve(event*(1-u), target, (u, 79), maximize=False)

    def products(nflags, degree):
        for size in range(2, degree+1):
            for cols in combinations(range(nflags), size):
                yield (np.prod(stories[:, cols], axis=1),
                       100*np.prod(base[list(cols)]/100))

    for nflags, degree, maximum in [(3, 2, 71), (3, 3, 70.1), (5, 5, 58.042)]:
        constraints = list(products(nflags, degree))
        solve(u, maximum, *constraints)
        solve(mixed, 27, *constraints)
        solve(mixed, 27, *constraints, maximize=False)
    # Pairwise independence of UTC with just the Wire, guard and log.
    solve(u, 0, *((u*(100*flag-rate), 0) for flag, rate in [(a, 90), (g, 60), (l, 70)]))

    # Bound the distance from the original forecast in both directions
    # and for both settings. Multiplying by each slice's mass gives linear
    # inequalities and imposes no restriction on a zero-probability slice.
    for e, want in [(0, 0), (6.66, 0), (20/3, 50), (10, 60), (20, 500/7),
                    (30, 700/9), (740/21, 79), (40, 80), (100, 80)]:
        equations = [(clock*(direction*(100*flag-rate)-e), 0)
                     for flag, rate in zip(stories.T[:5], base)
                     for clock in [u, 1-u] for direction in [1, -1]]
        solve(u, want, inequalities=equations)
        if e >= 10:
            solve(mixed, 0, (u, want), inequalities=equations)
        if e == 20/3:
            solve(mixed, 5, (u, want), inequalities=equations)
    print(f"Checked {n} optimisation results on all 75 depot stories.")


if __name__ == "__main__":
    check()
