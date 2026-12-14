"""Sender checks. Run make check-recheck at the repository root."""

from fractions import Fraction
from itertools import chain
import json
import unittest

import numpy as np

from checklist import FILE, PAD, SCALE, read, review
import derive
from families import certify
from test_checklist import NEAR_FLAG, NEAR_TIE
from questions import branches, next_step

from calibration import checked_files, fit_sample, shifts, table
from influence import DATA, Replay, SCALE as TICKS, radius, sky, upper
from verify_influence import rust_refits


def interval(start, effects, move):
    """All row subsets at every possible grid point, including magnitude rounding."""

    def maximum(sign):
        base = upper(np.max(sign * start, axis=1))
        gain = np.maximum(0, upper(sign * effects)).sum(axis=1)
        return (base + gain + move) / TICKS

    return -maximum(-1), maximum(1)


def worst_error(start, change, x, dx):
    """Bound absolute total error in ticks for every subset and either point.

    Compare the stored integers with the local binary64 coefficients
    exactly. This cannot bound errors in producing the coefficients.
    """

    def diff(v, tick):
        return abs(Fraction.from_float(float(v)) * SCALE - tick)

    return max(diff(v, t) for v, t in zip(start, x, strict=True)) + sum(
        diff(v, t) for v, t in zip(change, dx, strict=True)
    )


class Sender(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.card = read(FILE.read_bytes())
        cls.report = certify(cls.card)
        cls.fit = Replay()
        cls.ids = [np.flatnonzero(cls.fit.lines == n).item() for n in derive.TARGETS]

    def test_source_and_precision(self):
        card = self.card
        serial = dict(card)
        serial.pop("start")
        changes = serial.pop("changes")
        serial["labels"] = [r[:3] for r in changes]
        local = json.loads(derive.build(self.fit))
        true_changes = local.pop("changes")
        local.pop("start")
        local["labels"] = [r[:3] for r in true_changes]
        self.assertEqual(serial, local)
        self.assertEqual(len(changes), 113)
        self.assertEqual(len({r[1] for r in changes}), 101)
        self.assertEqual(len({(r[1], r[2]) for r in changes}), 101)
        self.assertEqual(len(self.fit.lines), 1590)
        base, effects = derive.coefficients(self.fit)
        for i, section in enumerate([slice(0, 1), slice(1, 3), slice(3, 5)]):
            error = worst_error(
                base[section],
                effects[:, i],
                card["start"][section],
                [row[i + 3] for row in changes],
            )
            self.assertLessEqual(error, PAD)

    def test_all_rows(self):
        f = self.fit
        start = f.weights @ f.x[:, f.possible()]
        effects = f.weights[:, f.changed] * f.delta[f.changed]
        move = radius(f.weights, axis=1)
        low, high = interval(start, effects, move)
        on = (high < -3) | (low > 3)
        off = (low >= -3) & (high <= 3)
        self.assertEqual(f.lines[on].tolist(), [n for n, _ in self.card["always"]])
        self.assertEqual(off.sum(), 1578)
        self.assertEqual(tuple(f.lines[~(on | off)]), derive.TARGETS)

        a, b, c = self.ids
        # Without 2017ciy's own correction it stays inside. With it,
        # even the least positive residual is greater than three.
        other = effects[c : c + 1, f.changed != c]
        c0 = start[c : c + 1]
        c1 = c0 + effects[c, f.changed == c].item()
        for base, flag in ((c0, False), (c1, True)):
            lo, hi = interval(base, other, move[c])
            self.assertGreater(lo.item(), -3)
            self.assertTrue(lo.item() > 3 if flag else hi.item() < 3)

        # Use the same integer bounds as the reader and also allow movement
        # of every original magnitude as in experiment 025. Doubling the
        # second residual gives extra room for this stronger check.
        _, a0, a1, b0, b1 = self.card["start"]
        joint = max(a0 + 2 * b0, a1 + 2 * b1) + 3 * PAD
        joint += sum(max(0, x + 2 * y) for *_, x, y in self.card["changes"])
        self.assertLess(joint / SCALE + (move[a] + 2 * move[b]) / TICKS, -9)
        self.assertLess(self.report["tied"] + move[b] / TICKS, -3)

    def test_offsets_beyond_handoff(self):
        # Repeat the calibration from 025. Seven of the curves at the upper
        # endpoint have no increment in the handoff. Use the full fit here.
        f = self.fit
        raw, _, _, medians = checked_files(DATA)
        rows = fit_sample(table(raw))
        high, low = medians["highz"], medians["lowz"]
        left = high["median_ci68_lo"] - low["median_ci68_hi"]
        right = high["median_ci68_hi"] - low["median_ci68_lo"]
        changes = shifts(rows, right)
        threshold = {n: 10 - Fraction(rows[n]["HOST_LOGMASS"]) for n in changes}
        # At equality the crossing has not happened. Each internal threshold
        # represents the interval ending there. Include the last interval.
        offsets = sorted({t for t in threshold.values() if left < t < right} | {right})
        sizes, inputs = [], []
        for t in offsets:
            selected = {n: float(d) for n, d in changes.items() if threshold[n] < t}
            sizes.append(len(selected))
            step = np.array([selected.get(n, 0) for n in f.lines])
            inputs.append((sky.mag + step, sky.z, sky.hel))
        self.assertEqual(sizes, [110, 111, 112, 113, 114, 115, 116, 117, 120, 121])
        flags = review(self.card, undo=[])["flagged"]
        results = rust_refits(inputs)
        self.assertEqual(len(results), len(offsets))
        for j, residuals in results:
            self.assertEqual(j, 153)
            self.assertEqual(f.lines[np.abs(residuals) > 3].tolist(), flags)
            self.assertLess(abs(residuals[f.target]), 2.989)

    def test_tree(self):
        # Adversarial completions for each of the 19 leaves. Give the chosen row
        # every remaining increment that pushes it towards the threshold.
        f = self.fit
        inputs, rows = [], []
        for decisions, choice in branches():
            edits = [
                n
                for n, _, _, _, a, b in self.card["changes"]
                if decisions.get(n, (a if choice == 124 else b) > 0)
            ]
            change = f.delta * np.isin(f.lines, edits)
            inputs.append((sky.mag + change, sky.z, sky.hel))
            rows.append(np.flatnonzero(f.lines == choice).item())
        for row, (_, r) in zip(rows, rust_refits(inputs), strict=True):
            self.assertLess(r[row], -3)

    def test_what_breaks(self):
        f = self.fit
        a, b, _ = self.ids
        # Can break this particular strategy within the magnitude box.
        self.assertEqual(next_step("nnnnyy"), ("flag", 300))
        fixed = {616: False, 711: False, 670: False, 166: False, 721: True, 618: True}
        ids = [n for n, *_, db in self.card["changes"] if fixed.get(n, db > 0)]
        mag = sky.mag + f.delta * np.isin(f.lines, ids)
        perturbed = mag + 0.000049 * np.sign(f.weights[b])
        # Can lose the joint guarantee if redshift inputs change too.
        ids = [n for n, *_, da, db in self.card["changes"] if 2 * da + 5 * db > 0]
        self.assertEqual(len(ids), 77)
        second = sky.mag + f.delta * np.isin(f.lines, ids)
        zs = sky.z.copy()
        zs[np.isin(f.lines, [124, 125])] = 0.010786
        zs[f.lines == 120] = 0.010444
        self.assertEqual([f"{z:.5f}" for z in sky.z], [f"{z:.5f}" for z in zs])
        (_, before), (_, after), (_, first), (_, both) = rust_refits(
            [
                (mag, sky.z, sky.hel),
                (perturbed, sky.z, sky.hel),
                (second, sky.z, sky.hel),
                (second, zs, sky.hel),
            ]
        )
        np.testing.assert_allclose(
            [before[b], after[b]], [-3.0003955, -2.9989883], atol=2e-6, rtol=0
        )
        np.testing.assert_allclose(
            [first[a], first[b], both[a], both[b]],
            [-3.0322803, -2.9987501, -2.9977726, -2.9989728],
            atol=2e-6,
            rtol=0,
        )
        self.assertEqual(np.sum(np.abs(both) > 3), 9)

    def test_refit(self):
        f, proof = self.fit, self.report
        # Give Rust complete catalogues. Supply neither the point nor the
        # conditional residuals. Test near ties as well as definite outcomes.
        trials = list(
            chain(
                proof["witnesses"],
                proof["split"].values(),
                (proof["sample"][:-1], proof["sample"], NEAR_FLAG, NEAR_TIE),
            )
        )
        trials.append([n for n, cid, *_ in self.card["changes"] if cid != "2007ca"])
        for t in ("0.2934", "0.55549"):
            pos = Fraction(t)
            for offset in (pos, pos + Fraction(1, 10**7)):
                trials.append(
                    [n for n, _, x, *_ in self.card["changes"] if Fraction(x) < offset]
                )
        shifts = [np.isin(f.lines, list(trial)) * f.delta for trial in trials]
        results = rust_refits((sky.mag + shift, sky.z, sky.hel) for shift in shifts)
        for i, (selection, shift, (j, actual)) in enumerate(
            zip(trials, shifts, results, strict=True)
        ):
            with self.subTest(run=i):
                short = review(self.card, use=selection)
                self.assertIn(j, short["points"])
                flags = set(f.lines[np.abs(actual) > 3])
                self.assertEqual(flags - set(short["open"]), set(short["flagged"]))
                self.assertEqual(short["open"], [300] if selection == NEAR_FLAG else [])
                predicted = f.weights @ (f.x[:, j] + shift)
                np.testing.assert_allclose(predicted, actual, atol=2e-6, rtol=0)
        print(
            f"Checked all {len(f.lines)} rows against Rust on {len(trials)} mixtures."
        )


if __name__ == "__main__":
    unittest.main()
