# /// script
# requires-python = ">=3.11"
# dependencies = ["pandas>=2.2,<4", "openpyxl>=3.1.5,<4"]
# ///
"""Check the two releases and replay the raw VITALITY I counts."""

import argparse
import csv
from dataclasses import fields
import hashlib
import io
import json
from pathlib import Path
import sys

from tallies import HEADINGS, NUMBERS, Row, bounds, classify, count, possible, single

HERE = Path(__file__).resolve().parent
DIGESTS = {
    "xlsx": "8476ee530354b7f071aacded86d4dbfd2b365811b6d765ab4e1f7486942e75a1",
    "dta": "3217c2745541ceb4b2be700992ddc7c61fcc022df4771c3e8a6592fcc9515df1",
}
COLUMNS = [field.name for field in fields(Row)]


def checked(path):
    buf = path.read_bytes()
    if hashlib.sha256(buf).hexdigest() != DIGESTS[path.suffix[1:]]:
        raise ValueError(f"{path} differs from the pinned release")
    return io.BytesIO(buf)


def index(rows):
    keyed = {}
    for row in rows:
        if row.key in keyed:
            raise ValueError(f"Duplicate (srfile, maid) {row.key}")
        keyed[row.key] = row
    return keyed


def read(workbook, stata):
    import pandas as pd

    sheet = pd.read_excel(checked(workbook), sheet_name="Remove dup", keep_default_na=False)
    data = pd.read_stata(checked(stata), convert_categoricals=False)
    for field in NUMBERS:
        if data[field].dtype != "float32":
            raise ValueError(f"Unexpected storage type for {field}")

    def rows(frame):
        if not frame.notes.eq("Replicated").all():
            raise ValueError("Expected the replicated rows only")
        # itertuples widens the binary32 fields before comparisons.
        return index(Row(*values) for values in frame[COLUMNS].itertuples(index=False, name=None))

    return rows(sheet), rows(data)


def flags(rows, saved=False):
    return {k: classify(row, saved_test=saved) for k, row in rows.items()}


def moved(before, after):
    return {
        "gained": sum(after[k].significance and not before[k].significance for k in before),
        "lost": sum(before[k].significance and not after[k].significance for k in before),
    }


def reachable(options):
    """All four totals move together. Add the possible changes row by row."""
    base = [0] * len(HEADINGS)
    changes = {(0,) * len(HEADINGS)}
    for choices in options:
        if len(choices) == 1:
            result, = choices
            for i, name in enumerate(HEADINGS):
                base[i] += getattr(result, name)
        else:
            changes = {
                tuple(x + getattr(r, name) for x, name in zip(subtotal, HEADINGS))
                for r in choices for subtotal in changes
            }
    return {tuple(x + b for x, b in zip(delta, base)) for delta in changes}


def audit(sheet, data):
    if sheet.keys() != data.keys():
        raise ValueError("The files identify different rows")
    for key, row in sheet.items():
        if row.as_single() != data[key]:
            raise ValueError(f"Files disagree after binary32 storage at {key}")
        if row.all_p != round(row.all_p, 2) or row.exclude_p != round(row.exclude_p, 2):
            raise ValueError(f"Unexpected precision at {key}")

    published = flags(data)
    saved = flags(data, True)
    exact = flags(sheet)
    exact_saved = flags(sheet, True)
    options = {k: possible(row) for k, row in sheet.items()}
    for key, choices in options.items():
        if published[key] not in choices:
            raise ValueError(f"The tie experiment misses the published classification at {key}")
        if not sheet[key].tie and published[key] != exact[key]:
            raise ValueError(f"Difference away from a P tie at {key}")

    def select(test):
        return [list(k) for k in sorted(sheet) if test(sheet[k], published[k])]

    special = [k for k, f in published.items() if f.special]
    if any(sheet[k].noofstudies != sheet[k].noofretraction for k in special):
        raise ValueError("Special code with studies remaining")
    variable = [sheet[k] for k, v in options.items() if len(v) > 1]
    joint = [r for r in variable if exact[r.key].direction]
    other = len(variable) - len(joint)
    d, s, b, e = count(exact.values()).values()
    attainable = reachable(options.values())
    predicted = {(d, s + x + y, b + y, e + x)
                 for x in range(other + 1) for y in range(len(joint) + 1)}
    if predicted != attainable:
        raise ValueError("The compact formula misses a possible combination of counts")
    return {
        "rows": len(sheet),
        "files": len({key[0] for key in sheet}),
        "binary32_sequential": count(published.values()),
        "binary32_saved": count(saved.values()),
        "workbook_sequential": count(exact.values()),
        "workbook_saved": count(exact_saved.values()),
        "edits_saved_to_sequential": moved(saved, published),
        "storage_workbook_to_binary32": moved(exact, published),
        "special": len(special),
        "special_one_study": sum(sheet[k].noofstudies == 1 for k in special),
        "special_p_before": {
            "below": sum(sheet[k].all_p < .05 for k in special),
            "equal": sum(sheet[k].all_p == .05 for k in special),
            "above": sum(sheet[k].all_p > .05 for k in special),
        },
        "files_with_both": len({k[0] for k, f in published.items() if f.both}),
        "files_with_numerical_both": len({k[0] for k, f in published.items()
                                          if f.both and not f.special}),
        "still_below_with_direction": select(
            lambda r, f: not f.special and f.direction and r.all_p < .05 and r.exclude_p < .05
        ),
        "numerical_both": select(lambda row, f: f.both and not f.special),
        "first_edit": select(lambda row, f: row.empty_code and row.noofretraction < row.noofstudies),
        "equal_counts_without_special": select(
            lambda row, f: row.noofretraction == row.noofstudies and not f.special
        ),
        "outside_unit_interval": select(
            lambda row, f: not (0 <= row.all_p <= 1 and 0 <= row.exclude_p <= 1)
        ),
        "unmatched_effect_labels": sum(row.null is None for row in sheet.values()),
        "p_ties": sum(row.tie for row in sheet.values()),
        "variable_rows": len(variable),
        "variable_fields": sum((r.all_p == .05) + (r.exclude_p == .05) for r in variable),
        "joint_deciders": [list(k) for k in sorted(options)
                           if len({f.both for f in options[k]}) > 1],
        "p_tie_bounds": bounds(options.values()),
        "joint_count_vectors": len(attainable),
    }


def show_rows(sheet, data):
    columns = ("srfile", "maid", "special", *HEADINGS, "workbook_significance",
               "saved_significance", "variable_significance", "variable_both")
    writer = csv.writer(sys.stdout)
    writer.writerow(columns)
    for key in sorted(sheet):
        flag = classify(data[key])
        choices = possible(sheet[key])
        writer.writerow([*key, flag.special, *(getattr(flag, name) for name in HEADINGS),
                         classify(sheet[key]).significance,
                         classify(data[key], saved_test=True).significance,
                         len({v.significance for v in choices}) > 1,
                         len({v.both for v in choices}) > 1])


def verify_worksheet(path, sheet, data, result):
    """Compare recalculated spreadsheet flags to the independent Python ones."""
    import openpyxl

    book = openpyxl.load_workbook(path, read_only=True, data_only=True)
    try:
        readout = book["Readout"]
        for n, expected in [
            (11, result["binary32_sequential"].values()),
            (12, result["workbook_sequential"].values()),
            (22, [result["p_tie_bounds"][name][0] for name in HEADINGS]),
            (23, [result["p_tie_bounds"][name][1] for name in HEADINGS]),
        ]:
            if list(readout.values)[n - 1][1:5] != tuple(expected):
                raise ValueError(f"Readout row {n} disagrees or needs recalculation")
        seen = set()
        for values in book["Entries"].iter_rows(min_row=2, max_col=35, values_only=True):
            key = values[1], values[5]
            if key not in sheet or key in seen:
                raise ValueError(f"Unknown or repeated worksheet key {key}")
            seen.add(key)
            flag, choices = classify(data[key]), possible(sheet[key])
            expected = (flag.special, flag.direction, flag.significance, flag.both, flag.either,
                        len(choices) > 1, len({v.both for v in choices}) > 1,
                        classify(sheet[key]).significance)
            if tuple(values[i] for i in (22, 24, 25, 26, 27, 29, 30, 34)) != expected:
                raise ValueError(f"Entries flags disagree at {key}")
        if seen != sheet.keys():
            raise ValueError("Missing rows in worksheet")
    finally:
        book.close()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("workbook", type=Path)
    parser.add_argument("stata", type=Path)
    parser.add_argument("--rows", action="store_true", help="write per-row flags to stdout as CSV")
    parser.add_argument("--worksheet", type=Path, help="check a recalculated copy of worksheet.xlsx")
    args = parser.parse_args()
    sheet, data = read(args.workbook, args.stata)
    result = audit(sheet, data)
    if result != json.loads((HERE / "checks.json").read_text()):
        print(json.dumps(result, indent=2), file=sys.stderr)
        raise SystemExit("Tallies or row identifiers differ from checks.json")
    if args.worksheet:
        verify_worksheet(args.worksheet, sheet, data, result)
        print("Worksheet totals and eight indicators per row agree.", file=sys.stderr)
    if args.rows:
        show_rows(sheet, data)
    else:
        print(f"{result['rows']} rows. The two releases and all saved checks agree.")
        print("Binary32 representation of 0.05:", single(.05))
        for name in HEADINGS:
            value = result["binary32_sequential"][name]
            low, high = result["p_tie_bounds"][name]
            print(f"{name:>12}  {value:4}   allowing P ties on either side: {low} to {high}")
        print("Both:", result["special"], "special +", len(result["numerical_both"]), "numerical")
        print("P ties that can change the joint count:", result["joint_deciders"])
        print("Possible count vectors:", result["joint_count_vectors"])


if __name__ == "__main__":
    main()
