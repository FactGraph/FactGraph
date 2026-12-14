#!/usr/bin/env python3
"""Evaluate Harrow Ford's six wells directly from inputs/1/calibration.csv and readings.csv."""
import csv
from collections import defaultdict
from pathlib import Path

INPUTS = Path(__file__).resolve().parents[3] / "inputs/1"


def evaluate(inputs_dir: Path = INPUTS):
    cals = {r["lab"]: (r["valid_from"], r["valid_to"]) for r in csv.DictReader((inputs_dir / "calibration.csv").open())}
    by_well = defaultdict(list)
    for idx, r in enumerate(csv.DictReader((inputs_dir / "readings.csv").open()), start=1):
        start, end = cals[r["lab"]]
        by_well[r["well"]].append(
            {
                "row": idx,
                "date": r["date"],
                "lab": r["lab"],
                "nitrate": float(r["nitrate_mg_per_l"]),
                "counts": start <= r["date"] <= end,
            }
        )
    out = {}
    for well in sorted(by_well):
        counting = [r for r in by_well[well] if r["counts"]]
        labs = sorted({r["lab"] for r in counting})
        if any(r["nitrate"] >= 50.0 for r in counting):
            out[well] = ("unsafe", "none", counting)
        elif len(counting) >= 2 and len(labs) >= 2:
            out[well] = ("safe", "none", counting)
        else:
            need = "2 samples (2 labs)" if not labs else f"1 sample not from {labs[0]}"
            out[well] = ("unknown", need, counting)
    return out


def main():
    res = evaluate()
    for w, (st, need, counting) in res.items():
        print(f"{w}: {st:7s} | resample: {need:24s} | rows: {[r['row'] for r in counting]}")
    assert [res[f"W{i}"][0] for i in range(1, 7)] == ["safe", "safe", "safe", "unknown", "unsafe", "unsafe"]
    print("All assertions passed.")


if __name__ == "__main__":
    main()
