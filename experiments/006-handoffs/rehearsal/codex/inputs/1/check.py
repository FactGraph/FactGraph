"""Producer's carry-over acceptance test. Run beside the input CSVs."""
import csv
from decimal import Decimal
from pathlib import Path

root = Path(__file__).parent
with (root / "cues.csv").open() as f:
    rows = list(csv.DictReader(f))
with (root / "power.csv").open() as f:
    signed = {r["stage"] for r in csv.DictReader(f) if r["signed_by"]}
assert len({r["take"] for r in rows}) == len(rows) == 8
assert {r["stage"] for r in rows} == signed
for stage in sorted(signed):
    worst = max(abs(Decimal(r["offset"])) for r in rows if r["stage"] == stage)
    assert worst <= 12
    print(stage, "PASS", worst, "ms")
