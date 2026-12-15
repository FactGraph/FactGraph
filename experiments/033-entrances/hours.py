"""Reconstruct the minute totals for two Sixth Avenue entrances and one on Seventh."""

import argparse
import csv
import hashlib
import io
from calendar import monthrange
from dataclasses import dataclass
from decimal import Decimal, InvalidOperation
from pathlib import Path
from urllib.parse import quote

HERE = Path(__file__).resolve().parent
CODES = ("EL609", "EL610", "EL611", "EL612", "EL615")
PERIODS = ("AM", "PM", "other")
FIELDS = ("month", "equipment_code", "station_mrn", "station_complex_mrn") + tuple(
    f"{period}_{field}"
    for period in ("am_peak", "pm_peak", "_24_hour")
    for field in ("hours_available", "total_hours")
)
HEAD = ("month", "period", "minutes") + CODES
DIGEST = "09d1aa2fd0bec52d8fc83dcd2a20a3c4a22980597ee95f5550b979bf5fde655e"
BASE = "https://data.ny.gov/resource/rc78-7x78.csv"


def source_url(fields=FIELDS):
    units = ",".join(f"'{code}'" for code in CODES)
    where = (
        f"equipment_code in ({units}) AND month >= '2025-01-01T00:00:00' "
        "AND month < '2026-01-01T00:00:00'"
    )
    return (
        BASE + "?%24select=" + ",".join(fields)
        + "&%24where=" + quote(where, safe="()") + "&%24order=month,equipment_code"
    )


@dataclass(frozen=True)
class Block:
    minutes: int
    down: tuple

    def __post_init__(self):
        if self.minutes <= 0 or len(self.down) != len(CODES) or any(
            type(n) is not int or not 0 <= n <= self.minutes for n in self.down
        ):
            raise ValueError("Expected one downtime per lift within the block")


def minute(text):
    try:
        value = 60 * Decimal(text)
        n = round(value)
        if abs(value - n) <= Decimal("1e-8"):
            return n
    except (InvalidOperation, OverflowError):
        pass
    raise ValueError(f"Expected whole minutes, got {text!r} hours")


def partition(raw):
    """Decode agency hours. Require a full reporting clock in every input field."""
    records = csv.reader(io.StringIO(raw.decode("utf-8-sig")))
    if tuple(next(records, [])) != FIELDS:
        raise ValueError("Unexpected source columns")
    months = {f"2025-{m:02}-01T00:00:00.000": m for m in range(1, 13)}
    seen = {}
    for row in records:
        if len(row) != len(FIELDS):
            raise ValueError("Incomplete source record")
        date, code, station, complex_id = row[:4]
        if (
            date not in months or code not in CODES or complex_id != "601"
            or station != ("322" if code == "EL615" else "116")
        ):
            raise ValueError(f"Unexpected month, equipment or station in {row[:4]}")
        month = months[date]
        key = (month, code)
        if key in seen:
            raise ValueError(f"Duplicate {key}")
        days = monthrange(2025, month)[1]
        values = tuple(map(minute, row[4:]))
        if values[1::2] != (240 * days, 240 * days, 1440 * days):
            raise ValueError(f"Clock differs for {key}")
        am, pm, day = (total - up for up, total in zip(values[::2], values[1::2]))
        seen[key] = (am, pm, day - am - pm)

    rows = {}
    for month in months.values():
        days = monthrange(2025, month)[1]
        for i, period in enumerate(PERIODS):
            try:
                down = tuple(seen[month, code][i] for code in CODES)
            except KeyError as ex:
                raise ValueError(f"Missing {ex}") from ex
            rows[month, period] = Block((240, 240, 960)[i] * days, down)
    return rows


def encode(rows):
    table = io.StringIO()
    out = csv.writer(table, lineterminator="\n")
    out.writerow(HEAD)
    for (month, period), block in rows.items():
        out.writerow((month, period, block.minutes, *block.down))
    return table.getvalue()


def saved():
    with (HERE / "minutes.csv").open(newline="") as f:
        data = csv.reader(f)
        if tuple(next(data, [])) != HEAD:
            raise ValueError("Unexpected minute columns")
        rows = {}
        for month in range(1, 13):
            days = monthrange(2025, month)[1]
            for period in PERIODS:
                row = next(data, [])
                expected = days * (960 if period == "other" else 240)
                if row[:3] != [str(month), period, str(expected)]:
                    raise ValueError(f"Expected {month} {period} on a full clock")
                rows[month, period] = Block(expected, tuple(map(int, row[3:])))
        if next(data, None) is not None:
            raise ValueError("Extra rows")
        return rows


def verify(raw):
    digest = hashlib.sha256(raw).hexdigest()
    if digest != DIGEST:
        raise ValueError(f"Source SHA-256 differs ({digest}). Check for a revision.")
    if partition(raw) != saved():
        raise ValueError("Published minute totals do not match the source")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("csv", nargs="?", type=Path, help="Check the original agency CSV")
    args = parser.parse_args()
    if args.csv is None:
        print(source_url())
    else:
        verify(args.csv.read_bytes())
        print("All 60 equipment-months and 36 blocks agree.")
