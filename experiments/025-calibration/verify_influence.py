"""Cross-check the finite bounds and the derived witnesses. Run make proof-influence."""

from fractions import Fraction
from itertools import combinations, product
import json
import os
import subprocess
import unittest

import numpy as np

from influence import DATA, LIMIT, SCALE, Replay, priced, radius, report, sky, upper


class Bounds(unittest.TestCase):
    def test_cardinality_bound(self):
        for weights in product((-3, 0, 1, 5), repeat=4):
            best = 0
            for k in range(5):
                best = max(best, max(map(sum, combinations(weights, k))))
                self.assertEqual(best, priced(weights, k))

    def test_directions(self):
        values = np.array([0.1, -0.75, -2.1, 0.0, 1e-13, -4e-12])
        for x, u in zip(values, upper(values), strict=True):
            self.assertLessEqual(Fraction.from_float(x), Fraction(int(u), SCALE))
            self.assertLess(Fraction(int(u) - 1, SCALE), Fraction.from_float(x))
        self.assertLessEqual(
            sum(map(Fraction.from_float, abs(values))) / 20000,
            Fraction(int(radius(values, 0)), SCALE),
        )
        for x in (np.inf, np.nan, 2**21):
            with self.assertRaises(ValueError):
                upper(x)


def rust_refits(inputs):
    """Give Rust the entire input for each run, without fitted quantities."""
    target = os.environ.get("CARGO_TARGET_DIR") or DATA.parent / "target"
    binary = os.path.join(target, "release/examples/refit")
    numbers = (sky.ids + 2).tolist()

    def request(m, z, h):
        rows = zip(numbers, m.tolist(), z.tolist(), h.tolist(), strict=True)
        return json.dumps(list(rows)) + "\n"

    rows = subprocess.check_output(
        [binary],
        text=True,
        cwd=DATA.parent,
        input="".join(request(*case) for case in inputs),
    )
    return [json.loads(row) for row in rows.splitlines()]


class Influence(unittest.TestCase):
    def test_choose_grid_without_target(self):
        fit = Replay()
        for shift in (0, fit.delta[:, None]):
            x = fit.x + shift
            residuals = fit.weights @ x
            for ruler in (0, fit.ruler):
                scores = ruler - (x * (fit.precision @ x)).sum(axis=0) / 2
                # Divide by each conditional Gaussian density. Its variance
                # is independent of the grid point, so only the square matters.
                left_out = np.argmax(scores[None, :] + residuals**2 / 2, axis=1)
                prediction = residuals[np.arange(len(left_out)), left_out]
                np.testing.assert_array_equal(
                    abs(prediction) > LIMIT, abs(residuals[:, scores.argmax()]) > LIMIT
                )

    def test_redshift_counterexample(self):
        fit = Replay()
        z = sky.z.copy()
        self.assertEqual(z[fit.target], 0.01079)
        z[fit.target] = 0.010794
        self.assertEqual(f"{z[fit.target]:.5f}", "0.01079")
        ((mode, residuals),) = rust_refits([(sky.mag + fit.delta, z, sky.hel)])
        self.assertEqual(mode, 153)
        self.assertAlmostEqual(residuals[fit.target], -3.005726, places=5)

    def test_witnesses(self):
        result = report()
        fit = Replay()
        self.assertEqual((np.sum(fit.effect > 0), np.sum(fit.effect < 0)), (86, 27))
        self.assertEqual(fit.lines[fit.effect.argmax()], 302)
        self.assertAlmostEqual(fit.effect.max(), 0.0282, places=4)
        by_size = np.sort(fit.effect)[::-1].cumsum()
        self.assertLess(fit.original[153] + by_size[44], -LIMIT)
        self.assertGreater(fit.original[153] + by_size[45], -LIMIT)
        self.assertAlmostEqual(result["largest_alone"], -3.286265, places=5)
        self.assertGreater(result["stress"]["radius"], 0.0056)
        self.assertLess(result["stress"]["radius"], 0.0057)
        self.assertAlmostEqual(
            result["stress"]["examples"][0]["residual"], -2.9999078, places=6
        )
        self.assertAlmostEqual(result["identifiers"]["bound"], -3.001225, places=5)
        self.assertEqual(result["sweep"][0]["earlier"], 105)

        # Each trial pairs the shift with the expected flag on 1997bq.
        trials = [(np.zeros_like(sky.mag), True), (fit.delta, False)]
        for lines in ([302], [166], [167], [168], [166, 167, 168]):
            change = fit.delta.copy()
            change[np.isin(fit.lines, lines)] = 0
            trials.append((change, lines == [302] or len(lines) == 3))

        direction = np.sign(fit.weights[fit.target]) * (fit.delta == 0)
        for key, example in result["stress"]["examples"].items():
            for flag in (True, False):
                n = example["count"] - int(flag)
                step = np.isin(fit.lines, example["lines"][:n]) * fit.delta
                trials.append((step + direction * (key / 1e6), flag))
        by_name = np.isin(fit.lines, result["identifiers"]["lines"]) * fit.delta
        trials.append((by_name, False))
        # A different set of changes may omit even the largest positive effect.
        trials.append(((fit.effect > 0) * (fit.lines != 302) * fit.delta, False))

        for offset in (Fraction("0.55549"), Fraction("0.55550")):
            change = np.zeros_like(sky.mag)
            for threshold, group in fit.thresholds.items():
                if threshold < offset:
                    change[group] = fit.delta[group]
            trials.append((change, offset == Fraction("0.55549")))

        outcomes = rust_refits((sky.mag + d, sky.z, sky.hel) for d, _ in trials)
        worst = 0
        for run, ((change, flag), (j, residuals)) in enumerate(
            zip(trials, outcomes, strict=True)
        ):
            with self.subTest(run=run):
                mode, target = fit.evaluate([], change)
                self.assertEqual(mode, j)
                predicted = fit.weights @ (fit.x[:, mode] + change)
                worst = max(worst, abs(predicted - residuals).max())
                np.testing.assert_allclose(predicted, residuals, atol=2e-6, rtol=0)
                self.assertAlmostEqual(target, residuals[fit.target], places=5)
                self.assertEqual(abs(residuals[fit.target]) > LIMIT, flag)

        print(
            f"Compared {len(outcomes)} whole fits. Largest residual difference {worst:.3g}"
        )


if __name__ == "__main__":
    unittest.main()
