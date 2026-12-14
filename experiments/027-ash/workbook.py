"""Rebuild the age extract from Fowler (2017), S2 Table, CC BY.

Run with xlrd 2.0.2. This reads cached numbers without executing the workbook.
Use --write to regenerate the CSV. Otherwise check it after normalising newlines.
"""

from argparse import ArgumentParser
import csv
from hashlib import sha256
from io import StringIO
from pathlib import Path
import re

import xlrd

from ages import SNAKEBITE

DIGEST = "fc3dfd4693804c8a18ceb495bf43c9790854edc15311858848c62ca73b9a32db"
EXTRACT = Path(__file__).with_name("ages.csv")
SHEETS = ("Kuiper et al 2008", "Renne et al 2011")
# Ages in Ma. Rates in units of 10^-14 per year.
SCALES = ((28.201, 54630), (28.294, 55305))


def rate(x):
    units = round(x * 10**14)
    if abs(x * 10**14 - units) > 1e-9:
        raise ValueError("unexpected decay rate precision")
    return units


def rows(sheet, target):
    """Record each distinct row before joining. Preserve workbook positions."""
    ref = ""
    if (sheet.cell_value(5, 1), sheet.cell_value(5, 6), sheet.cell_value(5, 14)) != (
        "Snakebite 1 (U-Pb)",
        SNAKEBITE,
        "N/A",
    ):
        raise ValueError("check the fixed uranium-lead comparison")
    result = {}
    for i in range(sheet.nrows):
        values = sheet.row_values(i)
        if values[0]:
            ref = re.sub(r"et al\., (\d{4})$", r"et al. \1", values[0])
        # xlrd supplies numeric error codes for some non-numeric cells,
        # including O4. A truth test or an isinstance test would admit them.
        if sheet.cell_type(i, 14) != xlrd.XL_CELL_NUMBER:
            continue
        if any(
            sheet.cell_type(i, col) != xlrd.XL_CELL_NUMBER for col in (6, 8, 9, 10, 12)
        ):
            raise ValueError(f"incomplete inputs in {sheet.name} row {i + 1}")
        if (values[10], rate(values[12])) != target:
            raise ValueError(f"different target in {sheet.name} row {i + 1}")
        xf = sheet.book.xf_list[sheet.cell_xf_index(i, 14)]
        if sheet.book.format_map[xf.format_key].format_str != "0.000":
            raise ValueError("changed display precision")
        # Match A through J, ignoring uncertainties. These identify entries
        # in this workbook only. They do not identify physical samples.
        key = (ref, *values[1:9], rate(values[9]))
        if not ref or key in result:
            raise ValueError(
                f"missing or ambiguous identity in {sheet.name} row {i + 1}"
            )
        result[key] = (i + 1, values[14], values[16])
    return result


def extract(blob):
    if sha256(blob).hexdigest() != DIGEST:
        raise ValueError("the workbook differs from the checked copy")
    book = xlrd.open_workbook(file_contents=blob, formatting_info=True)
    if tuple(book.sheet_names()) != SHEETS:
        raise ValueError("unexpected worksheets")
    k, r = [
        rows(sheet, scale) for sheet, scale in zip(book.sheets(), SCALES, strict=True)
    ]
    stream = StringIO()
    out = csv.writer(stream, lineterminator="\n")
    out.writerow(
        [
            "k_row",
            "r_row",
            "reference",
            "sample",
            "info",
            "unit",
            "region",
            "mineral",
            "legacy_ma",
            "monitor",
            "equivalent_ma",
            "rate_1e-14",
            "k_ma",
            "r_ma",
            "k_q",
            "r_q",
        ]
    )
    for key in dict.fromkeys([*k, *r]):
        i, t, q = k.get(key, ("", "", ""))
        j, u, z = r.get(key, ("", "", ""))
        out.writerow([i, j, *key, t, u, q, z])
    return stream.getvalue().encode("utf-8")


def main():
    parser = ArgumentParser(description=__doc__)
    parser.add_argument("workbook", type=Path)
    parser.add_argument("--write", action="store_true")
    args = parser.parse_args()
    data = extract(args.workbook.read_bytes())
    if args.write:
        EXTRACT.write_bytes(data)
    elif EXTRACT.read_bytes().replace(b"\r\n", b"\n") != data:
        raise SystemExit("the age extract differs from the workbook")
    print(f"Checked {len(data.splitlines()) - 1} records from {DIGEST}.")


if __name__ == "__main__":
    main()
