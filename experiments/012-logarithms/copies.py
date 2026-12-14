"""Check the transcriptions in entries.csv without fetching or interpreting scans.

Zurich supplies the printed column. Lausanne supplies the marginal digits.
Only the last four figures are transcribed from Babbage's seven-place entries.
The meeting report prints seven digits, omitting the characteristic (4).
The letters and numbers identifying scans are explained in copies.md.
"""

import csv
from fractions import Fraction
from pathlib import Path

import check


def seven_places(n):
    """Round the exact bounds to seven places, bypassing the ten-place rounding."""
    lo, hi = check.log10_bounds(n)
    a, b = (int(x * 10**7 + Fraction(1, 2)) for x in (lo, hi))
    if a != b:
        raise ArithmeticError(f"cannot settle seven places for {n}")
    return a


def match(value, expected):
    """An unrecorded reading leaves the comparison unanswered."""
    if not value:
        return None
    if not value.isascii() or not value.isdecimal() or len(value) != len(expected):
        raise ValueError(f"expected {len(expected)} printed digits, got {value!r}")
    return value == expected


def compare(row):
    n = int(row["number"])
    printed = row["zurich_print"]
    correct = check.text(check.certified(n)[0])
    if check.text(check.units(printed)) != printed:
        raise ValueError(f"misformatted transcription of {n}")
    differences = [i for i, (a, b) in enumerate(zip(printed, correct)) if a != b]
    if len(differences) != 1:
        raise ValueError(f"{n} is not a one-digit change")
    digit = differences[0]
    margin = row["lausanne_digit"]
    rounded_print = (check.units(printed) + 500) // 1000
    rounded_true = seven_places(n)
    tail, errata = row["babbage_tail"], row["babbage_errata"]
    notice = row["notice"]
    if errata and not tail:
        raise ValueError(f"missing base entry for {n}")
    true_digits = f"{rounded_true % 10**7:07d}"
    return dict(
        number=n,
        group=row["group"],
        printed=printed,
        correct=correct,
        position=digit - 1,  # whole digit and point before first decimal place
        from_digit=printed[digit],
        to_digit=correct[digit],
        margin=margin,
        agrees=match(margin, correct[digit]),
        rounded_print=rounded_print,
        rounded_true=rounded_true,
        babbage_tail=tail,
        tail_matches=match(tail, true_digits[-4:]),
        errata=errata,
        applied_matches=match(errata or tail, true_digits[-4:]),
        notice=notice,
        notice_matches=match(notice, true_digits),
    )


def read(name="entries.csv"):
    with Path(__file__).with_name(name).open(newline="", encoding="utf-8") as f:
        return list(csv.DictReader(f))


def two_rows(copy, entries):
    """Count matches to Vlacq's errors among two selected printed endings."""
    matches = []
    for n in (24626, 52943):
        row = entries[n]
        tail = copy[f"tail_{n}"]
        if not tail:
            raise ValueError(f"missing reading for {copy['volume']} at {n}")
        if match(tail, f"{row['rounded_print'] % 10000:04d}") and not match(
            tail, f"{row['rounded_true'] % 10000:04d}"
        ):
            matches.append(n)
    return matches


if __name__ == "__main__":
    entries = {int(row["number"]): compare(row) for row in read()}
    print("number   Zurich print  checked       change    margin   rounded print  true       tail  errata  notice")
    for r in entries.values():
        print(
            f"{r['number']}    {r['printed']}  {r['correct']}  "
            f"{r['from_digit']}->{r['to_digit']} @{r['position']}   {r['margin'] or '-'}        "
            f"{r['rounded_print'] / 10**7:.7f}      {r['rounded_true'] / 10**7:.7f}  "
            f"{r['babbage_tail'] or '-':4}  {r['errata'] or '-':4}    {r['notice'] or '-'}"
        )
    print("\nRows matching the rounded errors in type (only 24626 and 52943 checked here)")
    for copy in read("impressions.csv"):
        print(copy["year"], copy["holding"], *two_rows(copy, entries))
