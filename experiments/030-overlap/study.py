"""Table 23 of the Cogitate Consortium's supplement, doi:10.1038/s41586-025-08888-1.

All assignments in the output are invented. Only the marginal totals come
from the study. See README.md for assumptions, sources and attribution.
"""

import argparse
import csv
import hashlib
from itertools import combinations
import json
from pathlib import Path
import re
import subprocess
import sys

from overlap import Table

N = 73
FOLDER = Path(__file__).resolve().parent
PDF_HASH = "30d9b09341642e25e182e0b5fcc77bb3b690c39d4532b9c3bb69e999189eeccd"
CATEGORIES = ("face", "object", "letter", "false_font")
COLUMNS = tuple(f"{sign}_{key}" for sign in ("activation", "deactivation") for key in CATEGORIES)
POLE = "Pole_occipital"
FRONT = "G_front_sup"
RULES = ("same", "varying", "extra")
PEOPLE = set(range(N))


def read_counts():
    with (FOLDER / "counts.csv").open(newline="", encoding="utf-8") as f:
        reader = csv.reader(f)
        if next(reader) != ["section", "region", "notes", *COLUMNS]:
            raise ValueError("column order changed")
        records = {}
        for section, label, notes, *values in reader:
            if label in records or not label or notes not in ("", "a", "b", "bc", "abc", "d", "cd"):
                raise ValueError(f"check region name and footnotes for {label}")
            if section not in ("posterior", "frontal") or len(values) != 8:
                raise ValueError(f"incomplete row {label}")
            counts = tuple(map(int, values))
            if not all(0 <= n <= N for n in counts):
                raise ValueError(f"impossible count on {label}")
            records[label] = (section, notes, counts)
    if len(records) != 48:
        raise ValueError("expected 48 distinct regions")
    return records


def from_percentage(value):
    # Percentages are rounded to the nearest hundredth. There are no
    # half-way cases for denominator 73.
    if not re.fullmatch(r"\d+,\d\d", value):
        raise ValueError(f"unexpected percentage {value}")
    units = int(value.replace(",", ""))
    matches = [p for p in range(N + 1) if 2 * abs(10000 * p - N * units) < N]
    if len(matches) != 1:
        raise ValueError(f"cannot recover a unique count for {value}")
    return matches[0]


def check_pdf(path, records):
    if hashlib.sha256(path.read_bytes()).hexdigest() != PDF_HASH:
        raise ValueError("PDF differs from the copy used for this study")
    text = subprocess.check_output(
        ["pdftotext", "-layout", "-f", "110", "-l", "111", str(path.resolve()), "-"],
        encoding="utf-8")
    expected = [(section, name + notes, counts)
                for name, (section, notes, counts) in records.items()]
    items = []
    section = None
    for line in text.splitlines():
        fields = line.split()
        if fields == ["Posterior", "ROI"]:
            section = "posterior"
        elif fields == ["PCF", "ROI"]:  # spelling in Table 23
            section = "frontal"
        elif len(fields) == 9 and re.fullmatch(r"\d+,\d+", fields[1]):
            items.append((section, fields[0], tuple(map(from_percentage, fields[1:]))))
    if items != expected:
        raise ValueError("check Table 23, its footnotes and the text extraction")
    print("Matched all 48 region labels and 384 counts in Table 23.", file=sys.stderr)


def selections(records):
    d = [name for name, (_, notes, _) in records.items() if "d" in notes]
    frontal = [name for name, (block, _, _) in records.items() if block == "frontal"]
    pfc = [name for name in frontal if "a" not in records[name][1]]
    return {
        "superior": ([FRONT], 0),
        "pole": ([POLE], 0),
        "pair": (["G_and_S_cingul-Mid-Ant", "G_front_middle"], 0),
        "d": (d, 0),
        "d-only": ([name for name in d if records[name][1] == "d"], 0),
        "d-plus-one": (d + ["S_front_inf"], 0),
        "pfc": (pfc, 0),
        "pfc-without-c": ([name for name in pfc if "c" not in records[name][1]], 0),
        "frontal": (frontal, 0),
        "posterior": ([name for name in records if records[name][0] == "posterior"], 0),
        "d-deactivation": (d, 4),
        "d-either": (d, None),
    }


def selected_table(records, names, start):
    if start is None:
        # Either sign. Nest the smaller group inside the larger in each
        # cell. These union sizes already allow the entire range here.
        rows = [records[name][2] for name in names]
        table = Table(N, [[max(a, b) for a, b in zip(row[:4], row[4:])] for row in rows])
        if any(pair != (0, N) for pair in table.bounds().values()):
            raise ArithmeticError("nested signs alone do not establish the full range")
        return table
    return Table(N, [records[name][2][start:start + 4] for name in names])


def pair_checks(records):
    """Which pairs of d regions need the joint calculation for the upper bound?"""
    names, start = selections(records)["d"]
    for pair in combinations(names, 2):
        table = selected_table(records, pair, start)
        ends = table.bounds()
        separate = ends["varying"][1] - ends["same"][0]
        yield pair, separate, ends["extra"][1]


def summary(records):
    result = {}
    for key, (names, start) in selections(records).items():
        result[key] = selected_table(records, names, start).bounds()
    lo, hi = result["pole"]["same"]
    # The pole and d selections use disjoint cells. Permute their artificial
    # people independently to get as much or as little overlap as possible.
    result["pole_without_d"] = {
        rule: (max(0, lo - result["d"][rule][1]), min(hi, N - result["d"][rule][0]))
        for rule in ("same", "varying")
    }
    return result


def synthetic(records, group, rule, high):
    """Achieve a bound while reproducing all 384 counts in the same population."""
    target = summary(records)[group][rule][high]
    groups = selections(records)
    people = {name: [set(range(n)) for n in counts]
              for name, (_, _, counts) in records.items()}

    def install(key, criterion, maximise, align_last=False):
        names, offset = groups[key]
        t = selected_table(records, names, offset)
        cells = t.witness(criterion, maximise)
        chosen = t.evaluate(cells)[criterion]
        first = PEOPLE - chosen if align_last else chosen
        order = sorted(first) + sorted(PEOPLE - first)
        index = {p: i for i, p in enumerate(order)}
        for name, row in zip(names, cells):
            mapped = [{index[p] for p in cell} for cell in row]
            if offset is None:
                # Each sign has its own published total. Their union is
                # exactly the assigned cell since one fills it.
                people[name] = [set(sorted(cell)[:count]) for cell, count in
                                zip(mapped * 2, records[name][2])]
            else:
                people[name][offset:offset + 4] = mapped

    if group == "pole_without_d":
        install("pole", "same", high)
        install("d", rule, not high, align_last=high)
    else:
        install(group, rule, high)

    for name, row in people.items():
        if tuple(map(len, row)) != records[name][2] or not set.union(*row) <= PEOPLE:
            raise ArithmeticError(f"witness changed a published total for {name}")

    def score(key, criterion):
        names, start = groups[key]
        table = selected_table(records, names, start)
        if start is None:
            cells = [[row[j] | row[j + 4] for j in range(4)]
                     for row in (people[name] for name in names)]
        else:
            cells = [people[name][start:start + 4] for name in names]
        return table.evaluate(cells)[criterion]

    if group == "pole_without_d":
        answer = score("pole", "same") - score("d", rule)
    else:
        answer = score(group, rule)
    if len(answer) != target:
        raise ArithmeticError("witness missed the reported endpoint")

    # Compact incidence matrix. The p-th character is synthetic person p.
    return {"synthetic": True, "group": group, "rule": rule,
            "endpoint": "max" if high else "min", "total": target, "n": N,
            "columns": COLUMNS, "qualifying_indices": sorted(answer),
            "regions": {name: ["".join("1" if i in s else "0" for i in range(N))
                               for s in row] for name, row in people.items()}}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--pdf", type=Path, help="verify counts against the supplement")
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument("--pairs", action="store_true", help="compare bounds for all pairs of d regions")
    mode.add_argument("--witness", nargs=3, metavar=("GROUP", "RULE", "min|max"),
                        help="print a complete synthetic assignment as JSON")
    args = parser.parse_args()
    records = read_counts()
    if args.pdf:
        check_pdf(args.pdf, records)
    results = summary(records)
    if args.pairs:
        out = csv.writer(sys.stdout, lineterminator="\n")
        out.writerow(["first", "second", "separate_upper", "joint_upper"])
        for pair, separate, joint in pair_checks(records):
            out.writerow([*pair, separate, joint])
        return
    if args.witness:
        group, rule, which = args.witness
        if rule not in results.get(group, {}) or which not in ("min", "max"):
            parser.error("choose a row and column from the summary and min or max")
        print(json.dumps(synthetic(records, group, rule, which == "max"), indent=2))
        return
    print(f"{'selection':18s}" + "".join(f"{key:>11s}" for key in RULES))
    for group, row in results.items():
        values = [f"{lo}..{hi}" for lo, hi in row.values()]
        print(f"{group:18s}" + "".join(f"{item:>11s}" for item in values))


if __name__ == "__main__":
    main()
