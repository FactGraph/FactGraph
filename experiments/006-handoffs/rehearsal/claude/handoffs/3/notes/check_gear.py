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

    # Standing manufacturer certificates by production week
    certs_by_week = {}
    for rid, r in records.items():
        if rid in retracted:
            continue
        if r["kind"].startswith("manufacturer certificate") and "Valid." in r["content"]:
            m = re.search(r"2026-W\d+", r["about"])
            if m:
                certs_by_week.setdefault(m.group(0), []).append(rid)

    # Standing in-house pull tests (Rule 3: >= 3 samples AND all >= required_strength_kn)
    pulls = {}
    for rid, r in records.items():
        if rid in retracted:
            continue
        if r["kind"] == "in-house pull test" and r["about"] in batches:
            vals = [float(x) for x in re.findall(r"(\d+(?:\.\d+)?)\s*kN", r["content"])]
            req = float(batches[r["about"]]["required_strength_kn"])
            qualifies = len(vals) >= 3 and all(v >= req for v in vals)
            pulls[r["about"]] = {
                "record": rid,
                "samples": vals,
                "required": req,
                "qualifies": qualifies,
            }

    results = {}
    for b, info in batches.items():
        approvals = []
        for cid in certs_by_week.get(info["production_week"], []):
            approvals.append(f"{cid} ({records[cid]['kind']})")
        p = pulls.get(b)
        if p and p["qualifies"]:
            approvals.append(f"{p['record']} (in-house pull test, n={len(p['samples'])})")
        results[b] = {
            "in_service": len(approvals) > 0,
            "approvals": approvals,
            "pull_info": p,
        }

    mats_ok = "R7" not in retracted and "No tears." in records["R7"]["content"]
    return results, mats_ok


def main():
    res, mats_ok = evaluate()
    for b, info in res.items():
        status = "IN SERVICE" if info["in_service"] else "OUT OF SERVICE"
        print(f"{b}: {status:14s} | approvals: {info['approvals']} | pull_info: {info['pull_info']}")
    print(f"Bouldering area mats (R7): {'REOPEN' if mats_ok else 'HOLD'}")

    # Baseline assertions
    assert res["K-17"]["in_service"] and len(res["K-17"]["approvals"]) == 2
    assert res["H-4"]["in_service"] and len(res["H-4"]["approvals"]) == 1  # R5/R6 do NOT add approval!
    assert res["C-2"]["in_service"] and len(res["C-2"]["approvals"]) == 1  # R4 has only 2 samples!
    assert res["Q-5"]["in_service"] and len(res["Q-5"]["approvals"]) == 1
    assert mats_ok is True

    # Sanity check: what survives if R1 (MC-88) is withdrawn?
    after_r1, mats_after_r1 = evaluate(retracted={"R1"})
    assert after_r1["K-17"]["in_service"] is True   # R3 survives!
    assert after_r1["H-4"]["in_service"] is False   # R5/R6 only quoted MC-88!
    assert after_r1["C-2"]["in_service"] is False   # R4 has only 2 samples (< 3)!
    assert after_r1["Q-5"]["in_service"] is True    # R2 unaffected!
    assert mats_after_r1 is True                    # R7 unaffected!
    print("All baseline + R1-withdrawal sensitivity assertions passed.")


if __name__ == "__main__":
    main()
