"""Select one prediction per forecaster and day, then score by mean squared error.

    python3 score.py [--order written|public] [--cutoff HH:MM] [--cutoff-on written|public] [--exclusive]

--order      which timestamp decides "most recent". Default: written.
--cutoff     keep only rows whose timestamp is at or before HH:MM UTC on the
             day before the ferry day. Default: no cutoff.
--cutoff-on  which timestamp the cutoff applies to. Default: the --order one.
--exclusive  the cutoff time itself is too late.

Arithmetic is exact (fractions). All times in the files are UTC.
"""
import argparse, csv
from datetime import datetime, timedelta
from fractions import Fraction
from pathlib import Path

ap = argparse.ArgumentParser()
ap.add_argument("--order", choices=["written", "public"], default="written")
ap.add_argument("--cutoff")
ap.add_argument("--cutoff-on", choices=["written", "public"])
ap.add_argument("--exclusive", action="store_true")
a = ap.parse_args()
root = Path(__file__).parents[3] / "inputs" / "3"
when = lambda s: datetime.strptime(s, "%Y-%m-%dT%H:%MZ")
rows = list(csv.DictReader((root / "forecasts.csv").open()))
late = {r["day"]: int(r["late"]) for r in csv.DictReader((root / "outcomes.csv").open())}

def eligible(r):
    if not a.cutoff:
        return True
    h, m = map(int, a.cutoff.split(":"))
    limit = (datetime.strptime(r["day"], "%Y-%m-%d") - timedelta(days=1)).replace(hour=h, minute=m)
    t = when(r[a.cutoff_on or a.order])
    return t < limit if a.exclusive else t <= limit

scores = {}
for by in sorted({r["by"] for r in rows}):
    total, missing, picked = Fraction(0), [], []
    for day in sorted(late):
        mine = [r for r in rows if r["by"] == by and r["day"] == day and eligible(r)]
        if not mine:
            missing.append(day)
            continue
        r = max(mine, key=lambda r: when(r[a.order]))
        err = (Fraction(r["p"]) - late[day]) ** 2
        total += err
        picked.append(f"row {r['row']} (p {r['p']}, squared error {float(err):.4f})")
    print(f"{by}: " + "; ".join(picked))
    if missing:
        print(f"{by}: no eligible prediction for {', '.join(missing)}. Cannot score: all three days must count.")
    else:
        scores[by] = total / len(late)
        print(f"{by}: mean squared error {scores[by]} = {float(scores[by]):.6f}")
if len(scores) == 2:
    (w, x), (l, y) = sorted(scores.items(), key=lambda kv: kv[1])
    print("Tie." if x == y else f"{w} wins.")
