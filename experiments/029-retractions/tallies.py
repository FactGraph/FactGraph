"""Recount the four indicators in the VITALITY I supplement, p. 394."""

from dataclasses import dataclass, replace
from itertools import product
from math import isfinite
from struct import pack, unpack

# Preserve the spellings in the two branches of the published code.
RATIOS = {"OR", "RR", "HR", "Ratio of mean", "IRR"}
DIFFERENCES = {"RD", "MD", "WMD", "SMD", "SMD-Cochen", "SMD-Hedge", "hedges", "NA"}
HEADINGS = ("direction", "significance", "both", "either")


def single(value):
    """Store as IEEE binary32, then widen to a Python float for comparison."""
    return unpack(">f", pack(">f", value))[0]


@dataclass(frozen=True)
class Row:
    srfile: str
    maid: int
    noofstudies: int
    noofretraction: int
    effectsize: str
    all_es: float
    all_p: float
    exclude_es: float
    exclude_lci: float
    exclude_uci: float
    exclude_p: float

    def __post_init__(self):
        if not self.srfile or self.noofstudies < 1 or not 0 <= self.noofretraction <= self.noofstudies:
            raise ValueError("Invalid study identifiers or counts")
        if not all(isfinite(getattr(self, name)) for name in NUMBERS):
            raise ValueError(f"Non-finite field in {self.key}")

    @property
    def key(self):
        return self.srfile, self.maid

    @property
    def empty_code(self):
        return self.exclude_es == self.exclude_lci == self.exclude_uci == self.exclude_p == 0

    @property
    def null(self):
        if self.effectsize in RATIOS:
            return 1
        if self.effectsize in DIFFERENCES:
            return 0
        return None

    @property
    def tie(self):
        return self.all_p == 0.05 or self.exclude_p == 0.05

    def as_single(self):
        return replace(self, **{name: single(getattr(self, name)) for name in NUMBERS})


NUMBERS = ("all_es", "all_p", "exclude_es", "exclude_lci", "exclude_uci", "exclude_p")


@dataclass(frozen=True)
class Result:
    direction: bool
    significance: bool
    special: bool

    @property
    def both(self):
        return self.direction and self.significance

    @property
    def either(self):
        return self.direction or self.significance


def crosses(before, after, threshold):
    return before < threshold < after or after < threshold < before


def classify(row, *, saved_test=False):
    """Run the two edits in order. Optionally use the original test twice."""
    if row.empty_code and row.noofretraction < row.noofstudies:
        row = replace(row, exclude_es=1)
        if saved_test or row.empty_code:
            row = replace(row, exclude_p=1)

    if row.empty_code:
        return Result(True, True, True)
    direction = row.null is not None and crosses(row.all_es, row.exclude_es, row.null)
    significance = crosses(row.all_p, row.exclude_p, 0.05)
    return Result(direction, significance, False)


def count(results):
    totals = dict.fromkeys(HEADINGS, 0)
    for result in results:
        for name in HEADINGS:
            totals[name] += getattr(result, name)
    return totals


def sides(p):
    # Any two representatives on opposite sides of .05 give the same test.
    return (0.049, 0.051) if p == 0.05 else (p,)


def possible(row):
    """Vary just the spreadsheet P entries at .05, one entry at a time."""
    return {
        classify(replace(row, all_p=a, exclude_p=b))
        for a, b in product(sides(row.all_p), sides(row.exclude_p))
    }


def bounds(options):
    # Rows can vary independently in this exercise. Count forced and possible
    # contributions to each total. Each endpoint is attainable.
    groups = list(options)
    return {
        name: [sum(test(getattr(r, name) for r in group) for group in groups)
               for test in (all, any)]
        for name in HEADINGS
    }
