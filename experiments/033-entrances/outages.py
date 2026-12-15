"""Verify the counts used in the delay sensitivity check against the same hours."""

import argparse
import csv
import hashlib
import io
from pathlib import Path

import hours

EVENTS = ("total_outages", "scheduled_outages", "unscheduled_outages")
FIELDS = hours.FIELDS[:2] + EVENTS + hours.FIELDS[2:]
DIGEST = "962f5cac22db0ba2ef0c7edadd7848417e2ba1283b253840319425cd3b6ed7d2"
TABLE = hours.HERE / "outages.csv"
HEADER = ("month",) + hours.CODES


def extract(raw):
    reader = csv.reader(io.StringIO(raw.decode("utf-8-sig")))
    if tuple(next(reader, [])) != FIELDS:
        raise ValueError("Unexpected source columns")
    projected = io.StringIO()
    out = csv.writer(projected, quoting=csv.QUOTE_ALL, lineterminator="\n")
    out.writerow(hours.FIELDS)
    totals = {}
    for row in reader:
        if len(row) != len(FIELDS):
            raise ValueError("Incomplete record")
        out.writerow(row[:2] + row[5:])
        n, planned, unexpected = map(int, row[2:5])
        if min(planned, unexpected) < 0 or planned + unexpected != n:
            raise ValueError("Inconsistent counts")
        totals[int(row[0][5:7]), row[1]] = n
    # Require byte-for-byte agreement after dropping just the counts.
    hours.verify(projected.getvalue().encode())
    return [[m, *(totals[m, c] for c in hours.CODES)] for m in range(1, 13)]


def saved():
    with TABLE.open(newline="") as f:
        reader = csv.reader(f)
        if tuple(next(reader, [])) != HEADER:
            raise ValueError("Unexpected equipment")
        rows = [list(map(int, r)) for r in reader]
    if len(rows) != 12 or any(len(r) != len(HEADER) or r[0] != m or min(r) < 0
                              for m, r in enumerate(rows, 1)):
        raise ValueError("Expected 12 months of counts")
    return rows


def verify(raw):
    if hashlib.sha256(raw).hexdigest() != DIGEST:
        raise ValueError("Different source. Check for a revision.")
    if extract(raw) != saved():
        raise ValueError("Outage counts differ")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("csv", nargs="?", type=Path)
    args = parser.parse_args()
    if args.csv is None:
        print(hours.source_url(FIELDS))
    else:
        verify(args.csv.read_bytes())
        print("The 60 outage counts agree and the hours match the original file.")
