"""Replay the CMS marker check. Usage: python3 cms_audit.py [4lepton.ig]

Python 3.10+ standard library. Data from https://opendata.cern.ch/record/300.
Counts track-to-hit associations. Unlinked positions in Hits_V1 are excluded.
"""
import hashlib
import itertools
import json
import math
from pathlib import Path
import re
import sys
from zipfile import ZipFile

ARCHIVE = "bfba7aefd9784a486f9c06381acb3993d771a081330235647695a72258b25a3c"
EPS = 1e-5
EXPECTED = {
    "178424/666626491": (1169, 2103, 0, 326),
    "193575/400912970": (0, 5996, 0, 998),
    "195099/137440354": (0, 5984, 0, 1046),
}


def check(ok, message):
    if not ok:
        raise ValueError(message)


def coords(p):
    check(len(p) == 3 and all(math.isfinite(x) for x in p), "bad position")
    return tuple(p)


def cell(p):
    # A centre within EPS lies in the same or an adjacent grid cell.
    return tuple(math.floor(x / (2 * EPS)) for x in p)


def measure(event):
    rows = event["Collections"]
    names = list(rows)

    def linked(relation, target):
        for (c, i), (d, j) in event["Associations"][relation]:
            check(0 <= c < len(names) and names[c] == "Tracks_V2" and
                  0 <= d < len(names) and names[d] == target, "wrong association")
            check(0 <= i < len(rows[names[c]]) and 0 <= j < len(rows[target]),
                  "index out of range")
            yield rows[target][j]

    dets = rows["TrackDets_V1"]
    by_id, grid = {}, {}
    for det, *corners in dets:
        check(len(corners) == 8, "expected eight detector corners")
        corners = tuple(map(coords, corners))
        if det in by_id:
            check(corners == by_id[det][0], "same detector has two shapes")
            continue
        centre = tuple(math.fsum(x) / 8 for x in zip(*corners))
        by_id[det] = (corners, centre)
        grid.setdefault(cell(centre), []).append(centre)

    def near(p):
        neighbourhood = [range(c - 1, c + 2) for c in cell(p)]
        return any(math.dist(p, q) <= EPS for key in itertools.product(*neighbourhood)
                   for q in grid.get(key, ()))

    hits = [coords(p) for p, in linked("TrackHits_V1", "Hits_V1")]
    ends = [coords(p) for a, _, b, _ in linked("TrackExtras_V1", "Extras_V1")
            for p in (a, b)]
    marks = [near(p) for p in hits]
    counts = (sum(marks), len(hits), sum(map(near, ends)), len(ends))

    # Extra diagnostics only. The counts above have no row-alignment assumption.
    other = [coords(p) for p, in rows["TrackingRecHits_V1"]]
    check(len(hits) == len(dets) == len(other), "row alignment unavailable")
    per_group = {}
    disagree = 0
    for p, (det, *_), m in zip(hits, dets, marks):
        paired = math.dist(p, by_id[det][1]) <= EPS
        disagree += paired != m
        group = (det >> 25) & 7
        tally = per_group.setdefault(group, [0, 0])
        tally[0] += paired
        tally[1] += 1
    distances = list(map(math.dist, hits, other))
    return {
        "near_and_total": {"markers": counts[:2], "endpoints": counts[2:]},
        "unique_detectors": len(by_id),
        "hits_rows_outside_associations": len(rows["Hits_V1"]) - len(hits),
        "diagnostic_if_rows_aligned": {
            "near_and_total_by_subdetector": per_group,
            "paired_vs_nearest_disagreements": disagree,
            "nonidentical_TrackingRecHits_V1_positions": sum(x > 0 for x in distances),
            "largest_difference_in_file_units": float(f"{max(distances):.9g}"),
        },
    }, counts


def main(path):
    check(hashlib.sha256(path.read_bytes()).hexdigest() == ARCHIVE,
          "Expected 4lepton.ig from CMS record 300. SHA-256 differs.")
    results = {}
    with ZipFile(path) as z:
        for name in z.namelist():
            match = re.fullmatch(r"Events/Run_(\d+)/Event_(\d+)", name)
            check(match is not None, "unexpected member")
            key = "/".join(match.groups())
            check(key in EXPECTED and key not in results, "unexpected event")
            # Some unrelated columns contain non-JSON numbers.
            text = re.sub(r"(?<!\w)-?(?:inf|nan)\b", "null", z.read(name).decode())
            results[key], counts = measure(json.loads(text))
            check(counts == EXPECTED[key], f"{key}: got {counts} instead of {EXPECTED[key]}")
    check(results.keys() == EXPECTED.keys(), "event missing")
    print(json.dumps({"archive_sha256": ARCHIVE, "radius": EPS, "events": results},
                     indent=2, sort_keys=True))


if __name__ == "__main__":
    main(Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).with_name("4lepton.ig"))
