"""Worst absolute cue offset per stage, in milliseconds, with the unit column honoured.

    python3 timing.py [LIMIT_MS] [PATH_TO_INPUTS]

LIMIT_MS defaults to 12 and is inclusive. Arithmetic is exact decimal.
"""
import csv, sys
from decimal import Decimal
from pathlib import Path

limit = Decimal(sys.argv[1]) if len(sys.argv) > 1 else Decimal(12)
root = Path(sys.argv[2]) if len(sys.argv) > 2 else Path(__file__).parents[3] / "inputs" / "1"
TO_MS = {"ms": Decimal(1), "s": Decimal(1000)}
rows = list(csv.DictReader((root / "cues.csv").open()))
signed = {r["stage"] for r in csv.DictReader((root / "power.csv").open()) if r["signed_by"].strip()}
for stage in sorted({r["stage"] for r in rows}):
    takes = [(abs(Decimal(r["offset"]) * TO_MS[r["unit"]]), r["take"]) for r in rows if r["stage"] == stage]
    worst, take = max(takes)
    over = [f"{t} {o.normalize():f}" for o, t in takes if o > limit]
    timing = "within" if not over else "over at " + ", ".join(sorted(over))
    power = "signed" if stage in signed else "no signed record"
    print(f"{stage}: worst {worst.normalize():f} ms at {take}, limit {limit} ms: {timing}; power {power}")
