#!/usr/bin/env python3
"""Evaluate Harrow Ford's six wells from inputs/1/calibration.csv and readings.csv."""
import csv
from collections import defaultdict
from pathlib import Path

INPUTS = Path(__file__).resolve().parents[3] / "inputs/1"


def load_calibrations(path: Path):
    cals = {}
    for row in csv.DictReader(path.open()):
        cals[row["lab"]] = (row["valid_from"], row["valid_to"])
    return cals


def evaluate(inputs_dir: Path = INPUTS):
    cals = load_calibrations(inputs_dir / "calibration.csv")
    rows = list(csv.DictReader((inputs_dir / "readings.csv").open()))

    by_well = defaultdict(list)
    for idx, r in enumerate(rows, start=1):
        start, end = cals[r["lab"]]
        counts = start <= r["date"] <= end
        by_well[r["well"]].append(
            {
                "row": idx,
                "date": r["date"],
                "lab": r["lab"],
                "nitrate": float(r["nitrate_mg_per_l"]),
                "counts": counts,
            }
        )

    results = {}
    for well in sorted(by_well):
        counting = [r for r in by_well[well] if r["counts"]]
        high = [r for r in counting if r["nitrate"] >= 50.0]
        labs = sorted({r["lab"] for r in counting})
        if high:
            status = "unsafe"
            action = 'keep closed; post "unsafe" notice'
            resample = "none"
        elif len(counting) >= 2 and len(labs) >= 2 and all(r["nitrate"] < 50.0 for r in counting):
            status = "safe"
            action = "open well"
            resample = "none"
        else:
            status = "unknown"
            action = 'keep closed; post "awaiting test" notice'
            if len(labs) == 0:
                resample = "2 samples from 2 different calibrated labs"
            elif len(labs) == 1:
                other = [l for l in sorted(cals) if l != labs[0]]
                resample = f"1 sample from a lab other than {labs[0]} ({' or '.join(other)})"
            else:
                resample = "verify counting readings"
        results[well] = {
            "status": status,
            "action": action,
            "counting": counting,
            "labs": labs,
            "resample": resample,
        }
    return results


def main():
    res = evaluate()
    for well, info in res.items():
        desc = ", ".join(
            f"row {r['row']} ({r['date']} {r['lab']} {r['nitrate']:.0f} mg/L)"
            for r in info["counting"]
        )
        print(f"{well}: {info['status']:7s} | {info['action']:42s} | resample: {info['resample']} | on: {desc}")

    # Baseline assertions for initial inputs/1/
    assert res["W1"]["status"] == "safe"
    assert res["W2"]["status"] == "safe"
    assert res["W3"]["status"] == "safe"
    assert res["W4"]["status"] == "unknown"
    assert res["W5"]["status"] == "unsafe"
    assert res["W6"]["status"] == "unsafe"
    print("Bottle order: 24 bottles (4 x 6 wells) by 2026-03-25 — independent of well statuses.")
    print("All baseline assertions passed.")


if __name__ == "__main__":
    main()
