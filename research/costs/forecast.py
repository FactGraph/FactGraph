"""Backtest simple forecasts of the elapsed time of a verification run. Python 3.10+."""

import csv
from pathlib import Path
from statistics import median
import unittest

DATA = Path(__file__).with_name("runs.csv")
WARMUP = 5

# A forecast sees earlier runs only. Each run is (revision, seconds, tests).
FORECASTS = {
    "median of earlier runs": lambda past: median(s for _, s, _ in past),
    "same as the last run": lambda past: past[-1][1],
}
# These also use the test count of the run being predicted. We only learn
# that count from the finished log, so they are illustrations.
WITH_SIZE = {
    "median seconds per test": lambda past, size: size * median(s / n for _, s, n in past),
    "last seconds per test": lambda past, size: size * past[-1][1] / past[-1][2],
}


def comparable(rows, host="A"):
    """Completed runs on one host that did not wait in a queue."""
    return [
        (r["revision"], float(r["seconds"]), int(r["tests"]))
        for r in rows
        if r["host"] == host and r["status"] == "completed" and r["queued"] == "0"
    ]


def backtest(runs, warmup=WARMUP):
    """Return the absolute errors of each rule, and the genuine forecasts."""
    errors = {name: [] for name in FORECASTS | WITH_SIZE}
    made = {name: [] for name in FORECASTS}
    for i in range(warmup, len(runs)):
        _, actual, size = runs[i]
        for name, rule in FORECASTS.items():
            made[name].append(rule(runs[:i]))
            errors[name].append(abs(made[name][-1] - actual))
        for name, rule in WITH_SIZE.items():
            errors[name].append(abs(rule(runs[:i], size) - actual))
    return errors, made


def load():
    with DATA.open(newline="", encoding="utf-8") as f:
        return list(csv.DictReader(f))


class Check(unittest.TestCase):
    def test_enough_comparable_runs(self):
        runs = comparable(load())
        self.assertGreaterEqual(len(runs), 10)
        self.assertGreaterEqual(len(backtest(runs)[0]["same as the last run"]), 5)

    def test_forecast_ignores_the_run_it_predicts(self):
        runs = comparable(load())
        for i in range(WARMUP, len(runs)):
            changed = list(runs)
            changed[i] = ("x", 9e9, 10**9)
            for name in FORECASTS:
                self.assertEqual(
                    backtest(runs[: i + 1])[1][name][-1], backtest(changed[: i + 1])[1][name][-1]
                )

    def test_size_rules_do_look_ahead(self):
        runs = [("a", 10.0, 10), ("b", 20.0, 10), ("c", 35.0, 10)]
        bigger = runs[:2] + [("c", 35.0, 20)]
        self.assertNotEqual(
            backtest(runs, 2)[0]["last seconds per test"],
            backtest(bigger, 2)[0]["last seconds per test"],
        )

    def test_known_errors(self):
        runs = [("a", 10.0, 10), ("b", 20.0, 10), ("c", 1000.0, 10)]
        errors, _ = backtest(runs, 2)
        self.assertEqual(errors["median of earlier runs"], [985.0])
        self.assertEqual(errors["same as the last run"], [980.0])

    def test_order_is_chronological(self):
        orders = [int(r["order"]) for r in load()]
        self.assertEqual(orders, sorted(orders))


if __name__ == "__main__":
    rows = load()
    runs = comparable(rows)
    errors, _ = backtest(runs)
    print(f"{len(runs)} comparable runs on host A, {len(runs) - WARMUP} held out")
    for group, title in ((FORECASTS, "Forecasts"), (WITH_SIZE, "Illustrations using the new test count")):
        print(title)
        for name in group:
            e = errors[name]
            print(f"  {name:26} median error {median(e):5.1f} s  mean {sum(e) / len(e):5.1f} s  worst {max(e):5.1f} s")
    for host in "AB":
        some = comparable(rows, host)
        print(f"host {host}: {len(some)} runs, last {some[-1][1]:.1f} s at {some[-1][2]} tests")
