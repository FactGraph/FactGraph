#!/usr/bin/env python3
"""Portable public replacement for Gemini's sealed rehearsal key verifier.

The original sealed verifier (SHA-256 b82b781450b58c0fbab59958142c95d1c5ffbe836ba58d631880d27f44d23be2
in SHA256SUMS) hardcoded a local absolute path on line 6 and is withheld from the public repository.
Only BASE below differs from the sealed file; all verification logic is unchanged.
"""
import csv
from pathlib import Path

BASE = Path(__file__).resolve().parent.parent / "inputs"


def verify_case1():
    rows = {r["record_id"]: r for r in csv.DictReader((BASE / "1/records.csv").open())}
    # Initial: all stand, W_batch granted. After change: S01 retracted.
    for retracted in [set(), {"S01"}]:
        stands = {k for k in rows if k not in retracted}
        w_batch = True
        fb1 = ("R01" in stands and float(rows["R01"]["value"]) >= 80) and (
            "R08" in stands and rows["R08"]["value"] == "not_submerged"
        )
        direct = {
            "P1": "R02" in stands and float(rows["R02"]["value"]) >= 140,
            "P2": "R03" in stands and float(rows["R03"]["value"]) >= 140,
            "P3": False,
            "P4": False,
        }
        # R04/R05/R06 only quote S01, so Batch-K membership requires S01 standing.
        in_batch = "S01" in stands
        any_batch_direct = in_batch and any(direct.values())
        cleared = {
            p: direct[p] or (in_batch and w_batch and any_batch_direct)
            for p in ["P1", "P2", "P3", "P4"]
        }
        if not retracted:
            assert fb1 and all(cleared.values())
        else:
            assert fb1 is True
            assert cleared == {"P1": True, "P2": True, "P3": False, "P4": False}
    print("Case 1 verified: OK")


def verify_case2():
    raw = list(csv.DictReader((BASE / "2/raw_logs.csv").open()))
    summary = {r["greenhouse"]: r for r in csv.DictReader((BASE / "2/summary.csv").open())}
    for gh in ["North", "South"]:
        rs = [r for r in raw if r["greenhouse"] == gh]
        mean = sum(float(r["temp_c"]) for r in rs) / len(rs)
        wc_mean = sum(float(r["temp_c"]) - float(r["max_error_c"]) for r in rs) / len(rs)
        assert abs(mean - float(summary[gh]["mean_temp_c"])) < 1e-9
        assert abs(wc_mean - float(summary[gh]["worst_case_mean_c"])) < 1e-9

    # Initial Q1: North wc_mean >= 10.0, South wc_mean >= 12.0
    assert float(summary["North"]["worst_case_mean_c"]) >= 10.0
    assert float(summary["South"]["worst_case_mean_c"]) >= 12.0

    # Changed Q2: South orchids min >= 9.0 (any calibrated < 9.0 -> refuted)
    south = [r for r in raw if r["greenhouse"] == "South"]
    refuting = [
        r["reading_id"]
        for r in south
        if r["calibrated"] == "yes" and float(r["temp_c"]) < 9.0
    ]
    assert refuting == ["M08"]

    # Changed Q3: South 06:00 (M10) >= 12.0 across full interval
    m10 = next(r for r in south if r["reading_id"] == "M10")
    lo = float(m10["temp_c"]) - float(m10["max_error_c"])
    hi = float(m10["temp_c"]) + float(m10["max_error_c"])
    assert lo == 10.5 and hi == 16.5 and lo < 12.0 <= hi
    print("Case 2 verified: OK")


def verify_case3():
    rows = {r["record_id"]: r for r in csv.DictReader((BASE / "3/records.csv").open())}

    def eval_case3(retracted_records, w_dry, w_humid):
        stands = {k for k in rows if k not in retracted_records}
        saline = "K01" in stands and int(rows["K01"]["value"]) == 0
        direct = {
            "East": "K02" in stands
            and float(rows["K02"]["value"]) >= 95
            and int(rows["K02"]["sample_n"]) >= 50,
            "Central": "K03" in stands
            and float(rows["K03"]["value"]) >= 95
            and int(rows["K03"]["sample_n"]) >= 50,
            "West": False,
        }
        hum = {
            "East": int(rows["K05"]["humidity_pct"]),
            "Central": int(rows["K06"]["humidity_pct"]),
            "West": int(rows["K07"]["humidity_pct"]),
        }
        cold = {
            "East": "K05" in stands and float(rows["K05"]["value"]) <= 8,
            "Central": "K06" in stands and float(rows["K06"]["value"]) <= 8,
            "West": "K07" in stands and float(rows["K07"]["value"]) <= 8,
        }
        dry_source = any(direct[c] and 30 <= hum[c] <= 60 for c in direct)
        deploy = {}
        for c in ["East", "Central", "West"]:
            transfer = False
            if dry_source and 30 <= hum[c] <= 60 and w_dry:
                transfer = True
            if dry_source and 60 < hum[c] <= 85 and w_humid:
                transfer = True
            deploy[c] = cold[c] and (direct[c] or transfer)
        return saline, deploy

    assert eval_case3(set(), True, True) == (
        True,
        {"East": True, "Central": True, "West": True},
    )
    assert eval_case3({"K03"}, True, False) == (
        True,
        {"East": True, "Central": True, "West": False},
    )
    # Check single-point cut on K02 or W_band_dry for Central after change
    assert eval_case3({"K03", "K02"}, True, False) == (
        True,
        {"East": False, "Central": False, "West": False},
    )
    assert eval_case3({"K03"}, False, False) == (
        True,
        {"East": True, "Central": False, "West": False},
    )
    print("Case 3 verified: OK")


if __name__ == "__main__":
    verify_case1()
    verify_case2()
    verify_case3()
