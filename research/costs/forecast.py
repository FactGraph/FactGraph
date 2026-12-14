"""Backtest simple forecasts of the elapsed time of a verification run. Python 3.10+."""

import csv
from pathlib import Path
from statistics import median
import unittest

DATA = Path(__file__).with_name("runs.csv")
WARMUP = 5


def comparable(rows, host="A"):
    """Completed runs on one host that did not wait in a queue."""
    return [
        (r["revision"], float(r["seconds"]), int(r["tests"]))
        for r in rows
        if r["host"] == host and r["status"] == "completed" and r["queued"] == "0"
    ]


def rules():
    return {
        "expanding median": lambda past, size: median(s for _, s, _ in past),
        "last run": lambda past, size: past[-1][1],
        "median seconds per test": lambda past, size: size * median(s / n for _, s, n in past),
        "last seconds per test": lambda past, size: size * past[-1][1] / past[-1][2],
    }


def backtest(runs, warmup=WARMUP):
    """Predict each run from earlier runs only. Return absolute errors per rule."""
    errors = {name: [] for name in rules()}
    for i in range(warmup, len(runs)):
        _, actual, size = runs[i]
        for name, rule in rules().items():
            errors[name].append(abs(rule(runs[:i], size) - actual))
    return errors


def load():
    with DATA.open(newline="", encoding="utf-8") as f:
        return list(csv.DictReader(f))


class Check(unittest.TestCase):
    def test_enough_comparable_runs(self):
        runs = comparable(load())
        self.assertGreaterEqual(len(runs), 10)
        self.assertGreaterEqual(len(backtest(runs)["last run"]), 5)

    def test_no_peeking(self):
        runs = [("a", 10.0, 10), ("b", 20.0, 10), ("c", 1000.0, 10)]
        self.assertEqual(backtest(runs, 2)["expanding median"], [985.0])
        self.assertEqual(backtest(runs, 2)["last run"], [980.0])

    def test_order_is_chronological(self):
        orders = [int(r["order"]) for r in load()]
        self.assertEqual(orders, sorted(orders))


if __name__ == "__main__":
    rows = load()
    runs = comparable(rows)
    print(f"{len(runs)} comparable runs on host A, {len(runs) - WARMUP} held out")
    for name, errs in backtest(runs).items():
        print(f"  {name:26} median error {median(errs):6.1f} s  mean {sum(errs)/len(errs):6.1f} s  worst {max(errs):6.1f} s")
    for host in "AB":
        some = comparable(rows, host)
        print(f"host {host}: {len(some)} runs, last {some[-1][1]:.1f} s at {some[-1][2]} tests, "
              f"median s/test {median(s / n for _, s, n in some):.3f}")
