# /// script
# requires-python = ">=3.11"
# dependencies = ["openpyxl>=3.1.5,<4"]
# ///
"""Check the values copied from VITALITY I without using the Python recount."""

from argparse import ArgumentParser
from contextlib import closing
from hashlib import sha256
from io import BytesIO
from pathlib import Path

from openpyxl import load_workbook
from openpyxl.utils import get_column_letter


SOURCE = "8476ee530354b7f071aacded86d4dbfd2b365811b6d765ab4e1f7486942e75a1"


def rows(sheet):
    return sheet.iter_rows(min_row=2, max_row=3903, max_col=19, values_only=True)


def check(original, filled):
    raw = original.read_bytes()
    if sha256(raw).hexdigest() != SOURCE:
        raise ValueError("Unexpected source workbook")
    with closing(load_workbook(BytesIO(raw), read_only=True, data_only=True)) as source, \
            closing(load_workbook(filled, read_only=True, data_only=False)) as copy:
        # The target must contain literal values. A formula with an old
        # cached result must not pass as a match.
        pairs = zip(rows(source["Remove dup"]), rows(copy["Entries"]), strict=True)
        count = 0
        for i, (a, b) in enumerate(pairs, 2):
            for j, (expected, got) in enumerate(zip(a, b, strict=True), 1):
                if type(expected) is not type(got) or expected != got:
                    raise ValueError(f"Different entry at {get_column_letter(j)}{i}")
                count += 1
        if count != 3902 * 19:
            raise ValueError("Incomplete range")
        return count


if __name__ == "__main__":
    parser = ArgumentParser(description=__doc__)
    parser.add_argument("original", type=Path)
    parser.add_argument("filled", type=Path)
    args = parser.parse_args()
    print(check(args.original, args.filled), "cells match the original A2:S3903")
