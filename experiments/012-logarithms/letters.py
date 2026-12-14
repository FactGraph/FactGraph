"""What can a reader check without looking up a logarithm? See letters.md."""

import csv
from pathlib import Path

from check import ROWS, text, units


def endings(last_five, position):
    """Try changing just the barred digit. Count places from the point.

    The right column gives places 6 through 10. Dropping three of those
    digits after rounding leaves places 6 and 7, including a possible carry.
    Return the last two digits for each proposed replacement.
    """
    if len(last_five) != 5 or not last_five.isascii() or not last_five.isdigit():
        raise ValueError("expected five printed digits")
    if type(position) is not int or position not in range(6, 11):
        raise ValueError("the bar must be over one of the last five digits")
    i = position - 6
    answers = {}
    for digit in "0123456789":
        if digit == last_five[i]:
            continue
        changed = int(last_five[:i] + digit + last_five[i + 1:])
        if changed % 1000 == 500:
            raise ValueError("a halfway case needs a rounding convention")
        answers[digit] = f"{(changed + 500) // 1000 % 100:02d}"
    return answers


def letters():
    with Path(__file__).with_name("letters.csv").open(newline="") as source:
        return list(csv.DictReader(source))


# Each run starts with the previous row. The final row is a check.
# The difference between 67950 and 67951 is on the preceding page.
# For the 57628 pair reuse the transcription in check.py.
RUNS = (
    (24625, "4.3913762392", (176359, 176353), "4.3914115104"),
    (38961, "4.5906300953", (111467, 111465), "4.5906523885"),
    (ROWS[1][0], ROWS[1][1], tuple(row[2] for row in ROWS[1:4]), ROWS[4][1]),
    (63746, "4.8044529384", (68128, 68128), "4.8044665640"),
    (67950, "4.8321894611", (63913, 63912, 63912), "4.8322086348"),
)


def rebuild(start, first, steps, last):
    """Assume the two outside readings and printed steps. Return interior rows."""
    if len(steps) < 2:
        raise ValueError("need an entry between the two outside readings")
    result = {}
    value = units(first)
    for n, step in enumerate(steps, start + 1):
        value += step
        if n < start + len(steps):
            result[n] = text(value)
    if value != units(last):
        raise ValueError(f"the run from {start} misses its final entry")
    return result


def main():
    rebuilt = {}
    for run in RUNS:
        rebuilt.update(rebuild(*run))

    print("Which replacements for the marked digit fit April's last two places?")
    print("Row    April  Possible digits  From differences  In the May letter")
    for row in letters():
        n = int(row["number"])
        target = row["april_middle"][-2:]
        options = endings(row["april_last_five"], int(row["bar_decimal"]))
        fits = "".join(digit for digit, end in options.items() if end == target)
        print(f"{n}  {target:>5}  {fits or 'none':>15}  {rebuilt[n]:>16}"
              f"  4.{row['may_correction']}")
    print(f"The final run also gives {rebuilt[67952]} at 67952.")


if __name__ == "__main__":
    main()
