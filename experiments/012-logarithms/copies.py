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


def round_and_mark(value):
    """Seven decimals and whether the last figure was increased."""
    scaled = value * 10**7
    nearest = int(scaled + Fraction(1, 2))
    return nearest, nearest > int(scaled)


def seven_and_mark(n):
    """Require agreement on both the rounding and the underdot.

    Two bounds can round to the same integer but approach it from
    opposite sides. In that case the mark is still uncertain.
    """
    lo, hi = check.log10_bounds(n)
    a, b = map(round_and_mark, (lo, hi))
    if a != b:
        raise ArithmeticError(f"cannot settle seven places and direction for {n}")
    return a


def seven_places(n):
    return seven_and_mark(n)[0]


def adjacent():
    """Reconstruct row 52943 from each side of the Zurich scan.

    See copies.md for the printed differences. They are in units of
    the tenth decimal place. This step needs no logarithm.
    """
    left = check.units("4.7238003437") + 82031
    right = check.units("4.7238167498") - 82030
    if left != right:
        raise ArithmeticError("the two reconstructions disagree")
    return check.text(left)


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
    rounded_print, dot_from_print = round_and_mark(Fraction(check.units(printed), check.UNIT))
    rounded_true, dot_from_truth = seven_and_mark(n)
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
        dot_from_print=dot_from_print,
        dot_from_truth=dot_from_truth,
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
    print("\nRow 52943 by addition and subtraction:", adjacent())
    print("Predictions for the dot (1 = present, 0 = absent)")
    for n in (24626, 52943):
        row = entries[n]
        print(n, "from Zurich:", int(row["dot_from_print"]), "from log10:", int(row["dot_from_truth"]))
    print("\nRows matching the rounded errors in type (only 24626 and 52943 checked here)")
    for copy in read("impressions.csv"):
        matches = two_rows(copy, entries)
        print(copy["year"], copy["holding"], matches,
              "observed dots:", copy["dot_24626"] or "?", copy["dot_52943"] or "?")
