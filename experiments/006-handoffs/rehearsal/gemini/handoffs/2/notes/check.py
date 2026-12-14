from csv import DictReader
from fractions import Fraction as F
from pathlib import Path
source = Path(__file__).resolve().parents[3] / "inputs/2"


def read(name):
    with (source / name).open() as inp:
        return list(DictReader(inp))


rows = read("raw_logs.csv")
assert len({r["reading_id"] for r in rows}) == len(rows) == 10
summary = {r["greenhouse"]: r for r in read("summary.csv")}
for site, target in (("North", 10), ("South", 12)):
    log = [r for r in rows if r["greenhouse"] == site]
    assert sorted(r["time"] for r in log) == [f"0{i}:00" for i in range(2, 7)]
    intervals = []
    for r in log:
        val = F(r["temp_c"])
        err = F(0) if r["calibrated"] == "yes" else F(r["max_error_c"])
        intervals.append((val-err, val, val+err))
        print(r["reading_id"], r["sensor_id"], r["time"], *map(str,intervals[-1]))
    low, nominal, high = [sum(column)/len(log) for column in zip(*intervals)]
    saved = summary[site]
    assert (len(log), nominal, low) == (int(saved["reading_count"]),
        F(saved["mean_temp_c"]), F(saved["worst_case_mean_c"]))
    decision = "supported" if low >= target else "refuted" if high < target else "open"
    print(site, "mean interval", low, high, "nominal", nominal, decision)
