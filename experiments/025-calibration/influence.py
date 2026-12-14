"""Which subsets of the published increments clear SN 1997bq?

Run make proof-influence from the repository root. Use --json on this
file for the line numbers of each witness. See which.md for assumptions.
"""

import argparse
from collections import defaultdict
from fractions import Fraction
import json
import sys

import numpy as np
from scipy.linalg import cho_solve, cholesky, solve_triangular

from calibration import DATA, checked_files, compare, require, table

sys.path.insert(0, str(DATA.parent / "tests"))
import independent as sky  # noqa: E402

SCALE = 1 << 32
LIMIT = 3
TARGET = 124  # one-based file line, including header


def upper(x):
    """Round binary64 coefficients upwards in units of 2^-32.

    The power of two rescales exactly. Keep room for at least 2,000
    terms per sum. All larger products use Python integers.
    """
    ticks = np.ceil(np.ldexp(x, 32))
    require(np.all(np.abs(ticks) < 2**50), "coefficient out of range")
    return ticks.astype(np.int64)


def radius(weights, axis):
    """Outward bound when each input can move by 1/20,000 mag."""
    require(weights.shape[axis] <= 2000, "too many terms")
    return (upper(np.abs(weights)).sum(axis=axis) + 19999) // 20000


def priced(effects, k):
    """Upper bound for every subset of size at most k, in integer ticks."""
    values = sorted(map(int, effects), reverse=True)
    price = max(0, values[k]) if k < len(values) else 0
    return k * price + sum(max(0, x - price) for x in values)


class Replay:
    def __init__(self):
        original, revised, _, _ = checked_files(DATA)
        old = table(original)
        changes, _ = compare(old, table(revised))
        self.lines = sky.ids + 2
        self.target = np.flatnonzero(self.lines == TARGET).item()
        require(old[TARGET]["CID"] == "1997bq", "wrong target")
        self.delta = np.array([float(changes.get(i, 0)) for i in self.lines])
        self.changed = np.flatnonzero(self.delta)
        self.groups = defaultdict(list)
        self.thresholds = defaultdict(list)
        for i in self.changed:
            row = old[self.lines[i]]
            self.groups[row["CID"]].append(i)
            self.thresholds[10 - Fraction(row["HOST_LOGMASS"])].append(i)
        require(len(self.changed) == 113 and len(self.groups) == 101, "sample changed")

        # Common intercept has prior variance 25. No redshift drift.
        self.x = sky.raw[:, None] - sky.diff
        self.lower = cholesky(sky.cov + 25, lower=True)
        self.precision = cho_solve((self.lower, True), np.eye(len(sky.z)))
        self.weights = self.precision / np.sqrt(np.diag(self.precision))[:, None]
        self.ruler = sky.ruler_scores(127, False)[:-1]
        self.qx = self.precision @ self.x
        self.scores = self.ruler - (self.x * self.qx).sum(axis=0) / 2
        self.ref = int(self.scores.argmax())
        self.original = self.weights[self.target] @ self.x
        self.effect = self.delta * self.weights[self.target]
        # Coefficients of a brightness change in each score minus the reference score.
        self.contrast = self.qx[:, [self.ref]] - self.qx

    def evaluate(self, rows, shift=None):
        change = np.zeros_like(self.delta)
        change[rows] = self.delta[rows]
        if shift is not None:
            change += shift
        j = int(np.argmax(self.scores + change @ self.contrast))
        return j, float(self.original[j] + self.weights[self.target] @ change)

    def refit(self, x):
        """Recompute all grid scores directly without the linear reduction."""
        y = solve_triangular(self.lower, x, lower=True)
        j = int(np.argmax(self.ruler - (y * y).sum(axis=0) / 2))
        result = solve_triangular(self.lower.T, y[:, j], lower=False)
        return j, result / np.sqrt(np.diag(self.precision))

    def possible(self):
        """Rule out points for every subset, even allowing the brightness box."""
        gain = self.delta[self.changed, None] * self.contrast[self.changed]
        ceiling = (
            upper(self.scores - self.scores[self.ref])
            + np.maximum(0, upper(gain)).sum(axis=0)
            + radius(self.contrast, axis=0)
        )
        return np.flatnonzero(ceiling >= 0)

    def stays(self, rows):
        """Verify the winning index is unique throughout the box."""
        score = self.scores + self.delta[rows] @ self.contrast[rows]
        j = int(score.argmax())
        margin = upper(score - score[j]) + radius(self.qx[:, [j]] - self.qx, axis=0)
        require(np.all(np.delete(margin, j) < 0), "index may change")
        return j

    def flags(self, rows):
        """Check every flag at one endpoint, for every allowed change."""
        change = np.zeros_like(self.delta)
        change[rows] = self.delta[rows]
        j, residuals = self.refit(self.x + change[:, None])
        require(self.stays(rows) == j, "endpoint index mismatch")
        margin = np.abs(np.abs(residuals) - LIMIT)
        left = -upper(-margin) - radius(self.weights, axis=1)
        require(np.all(left > 0), "a flag could change")
        return dict(
            index=j,
            lines=self.lines[np.abs(residuals) > LIMIT].tolist(),
            slack=float(left.min() / SCALE),
        )

    def minimum(self, groups, shift):
        """Find a witness and prove that fewer corrections won't do.

        Sorting need not work when a different grid point wins. Only
        report a minimum if the bound and a direct refit meet.
        """
        ordered = sorted(groups, key=lambda g: -self.effect[g].sum())
        points = self.possible()
        baseline = int(
            upper(self.original[points].max() + self.weights[self.target] @ shift)
        )
        effects = [sum(map(int, upper(self.effect[g]))) for g in ordered]
        rows = []
        for k, group in enumerate(ordered, 1):
            bound = baseline + priced(effects, k - 1)
            require(bound < -LIMIT * SCALE, "lower bound inconclusive")
            rows.extend(group)
            j, value = self.evaluate(rows, shift)
            if abs(value) <= LIMIT:
                change = shift.copy()
                change[rows] += self.delta[rows]
                mode, check = self.refit(self.x + change[:, None])
                require(
                    j == mode and abs(value - check[self.target]) < 1e-7,
                    "direct refit disagrees",
                )
                require(abs(check[self.target]) <= LIMIT, "failed witness")
                return dict(
                    count=k,
                    lines=self.lines[rows].tolist(),
                    index=j,
                    bound=bound / SCALE,
                    residual=value,
                )
        raise ValueError("found no witness")

    def stress(self):
        """Reach each minimum between the two extremes, then bound the box."""
        w = self.weights[self.target]
        direction = np.sign(w) * (self.delta == 0)
        singles = [[i] for i in self.changed]
        examples = {
            d: self.minimum(singles, d / 1_000_000 * direction)
            for d in (49, 30, 0, -10, -30, -49)
        }
        require(
            [e["count"] for e in examples.values()] == list(range(42, 48)),
            "unexpected minimum",
        )
        # No choice of 41 increments can reach -3. One fixed set of 47
        # clears throughout the box, including at its worst corner.
        move = int(radius(w, axis=0))
        start = int(upper(self.original[self.possible()].max()))
        best41 = start + move + priced(upper(self.effect[self.changed]), 41)
        require(best41 < -LIMIT * SCALE, "41 no longer ruled out")
        top = self.changed[np.argsort(-self.effect[self.changed])[:47]]
        j = self.stays(top)
        pieces = np.r_[self.original[j], self.effect[top]]
        low = -sum(map(int, upper(-pieces))) - move
        high = sum(map(int, upper(pieces))) + move
        require(max(-low, high) < LIMIT * SCALE, "47 no longer guaranteed")
        return dict(
            examples=examples,
            radius=move / SCALE,
            best41=best41 / SCALE,
            worst47=low / SCALE,
        )

    def reversions(self, by_name):
        return {
            key: value
            for key, rows in by_name.items()
            if abs(value := self.evaluate(np.setdiff1d(self.changed, rows))[1]) > LIMIT
        }

    def sweep(self):
        """Apply rows just above each threshold. Equal masses move together."""
        rows = []
        last = self.evaluate(rows)[1]
        events = []
        for threshold, group in sorted(self.thresholds.items()):
            before = len(rows)
            rows.extend(group)
            value = self.evaluate(rows)[1]
            if (abs(last) > LIMIT) != (abs(value) > LIMIT):
                events.append(
                    dict(
                        above=str(threshold),
                        earlier=before,
                        lines=self.lines[group].tolist(),
                        before=last,
                        after=value,
                    )
                )
            last = value
        return events


def report():
    fit = Replay()
    old, new = fit.flags([]), fit.flags(fit.changed)
    require(
        set(old["lines"]) - set(new["lines"]) == {124}
        and set(new["lines"]) - set(old["lines"]) == {584},
        "flagged rows changed",
    )
    require(fit.possible().tolist() == [152, 153], "grid bound changed")
    alone = fit.evaluate([int(fit.changed[fit.effect[fit.changed].argmax()])])[1]
    by_line = fit.reversions({int(fit.lines[i]): [i] for i in fit.changed})
    by_name = fit.reversions(fit.groups)
    require(
        set(by_line) == {302} and set(by_name) == {"ASASSN-15uv", "2007ca"},
        "single reversions changed",
    )
    sweep = fit.sweep()
    require(
        len(sweep) == 1
        and Fraction(sweep[0]["above"]) == Fraction("0.55549")
        and sweep[0]["lines"] == [166, 167, 168],
        "mass crossing changed",
    )
    grouped = fit.minimum(fit.groups.values(), np.zeros_like(fit.delta))
    require(
        grouped["count"] == 44 and len(grouped["lines"]) == 50,
        "identifier count changed",
    )
    return dict(
        original=old,
        revised=new,
        stress=fit.stress(),
        identifiers=grouped,
        revert_line=by_line,
        revert_object=by_name,
        largest_alone=alone,
        sweep=sweep,
    )


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--json", action="store_true")
    args = parser.parse_args()
    result = report()
    if args.json:
        print(json.dumps(result, indent=2))
    else:
        print("SN 1997bq, all seven DESI bins, one ruler")
        print("Minimum by row", result["stress"]["examples"][0]["count"])
        print("Minimum by identifier", result["identifiers"]["count"])
        print("One-row reversions", result["revert_line"])
        print("One-object reversions", result["revert_object"])
        print("Offset crossings", result["sweep"])
        print("Brightness perturbations on unchanged rows")
        for d, e in result["stress"]["examples"].items():
            print(
                f"{d:3} micro-mag   {e['count']} rows   "
                f"fewer at most {e['bound']:.7f}   witness {e['residual']:.7f}"
            )
