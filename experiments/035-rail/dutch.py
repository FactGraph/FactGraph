"""Read the Dutch rail exercise. Keep the two differences and the choice, no IDs."""
from dataclasses import dataclass
from hashlib import sha256
from io import BytesIO
from pathlib import Path


SOURCE = ("https://raw.githubusercontent.com/cran/mlogit/"
          "9299242ef2590eb7955a43d784636c371936459d/data/Train.rda")
SHA256 = "2644f943862a4858c5e892d52b4d822ef121a16fb05ac2260e5ad09ec92d40a1"
ATTRIBUTES = ("time", "price", "comfort", "change")


@dataclass(frozen=True)
class Panel:
    rows: tuple
    split: tuple
    choices: int


def costs(option):
    time, price, discomfort, changes = option
    if discomfort not in (0, 1, 2) or min(option) < 0:
        raise ValueError("Check comfort order and costs")
    return time, price, int(discomfort >= 1), int(discomfort >= 2), changes


def difference(a, b):
    return tuple(y - x for x, y in zip(a, b, strict=True))


def panel(items):
    rows, split = [], []
    choices = 0
    for j, (mark, *values) in enumerate(items):
        if mark not in ("A", "B") or any(x != int(x) for x in values):
            raise ValueError("Check labels and units")
        left = tuple(map(int, values[:4]))
        right = tuple(map(int, values[4:]))
        rows.append(difference(left, right))
        split.append(difference(costs(left), costs(right)))
        choices |= int(mark == "A") << j
    return Panel(tuple(rows), tuple(split), choices)


def read(path):
    raw = Path(path).read_bytes()
    if sha256(raw).hexdigest() != SHA256:
        raise ValueError(f"Wrong release. See {SOURCE}")
    import rdata

    table = rdata.read_rda(BytesIO(raw))["Train"]
    fields = ["choice"] + [f"{term}_{side}" for side in "AB" for term in ATTRIBUTES]
    check = table[fields + ["id", "choiceid"]]
    if (check.shape != (2929, 11) or check.isna().any().any() or
            check.id.nunique() != 235 or check.choiceid.nunique() != len(check)):
        raise ValueError("Check sample and question keys")
    return [panel(group[fields].itertuples(index=False, name=None))
            for _, group in check.groupby("id", observed=True)]
