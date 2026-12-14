#!/usr/bin/env python3
"""Evaluate Granite Hall climbing gear approvals from inputs/3/batches.csv and records.csv."""
import csv
import re
from pathlib import Path

INPUTS = Path(__file__).resolve().parents[3] / "inputs/3"


def evaluate(inputs_dir: Path = INPUTS, retracted=None):
    retracted = set(retracted or [])
    batches = {r["batch"]: r for r in csv.DictReader((inputs_dir / "batches.csv").open())}
    records = {r["record"]: r for r in csv.DictReader((inputs_dir / "records.csv").open())}

    certs = {}
    for rid, r in records.items():
        if rid in retracted:
            continue
        if r["kind"].startswith("manufacturer certificate") and "Valid." in r["content"]:
            m = re.search(r"2026-W\d+", r["about"])
            if m:
                certs.setdefault(m.group(0), []).append(rid)

    pulls = {}
    for rid, r in records.items():
        if rid in retracted:
            continue
        if r["kind"] == "in-house pull test" and r["about"] in batches:
            vals = [float(x) for x in re.findall(r"(\d+(?:\.\d+)?)\s*kN", r["content"])]
            req = float(batches[r["about"]]["required_strength_kn"])
            pulls[r["about"]] = (rid, vals, len(vals) >= 3 and all(v >= req for v in vals))

    out = {}
    for b, info in batches.items():
        apps = list(certs.get(info["production_week"], []))
        if b in pulls and pulls[b][2]:
            apps.append(pulls[b][0])
        out[b] = apps
    mats = "R7" not in retracted and "No tears." in records["R7"]["content"]
    return out, mats


def main():
    apps, mats = evaluate()
    for b, a in apps.items():
        print(f"{b}: {'IN SERVICE' if a else 'OUT'} | approvals={a}")
    print("Bouldering mats:", "REOPEN" if mats else "HOLD")
    assert apps == {"K-17": ["R1", "R3"], "H-4": ["R1"], "C-2": ["R1"], "Q-5": ["R2"]}
    assert mats is True
    after_r1, mats2 = evaluate(retracted={"R1"})
    assert after_r1 == {"K-17": ["R3"], "H-4": [], "C-2": [], "Q-5": ["R2"]}
    assert mats2 is True
    print("All assertions passed.")


if __name__ == "__main__":
    main()
