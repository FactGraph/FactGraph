"""Load the pinned experiment. Return only pair differences and choice bits."""

from hashlib import sha256
from io import BytesIO
from pathlib import Path


SOURCE = ("https://raw.githubusercontent.com/cran/apollo/"
          "82ef716d8b0467efb2a87e24df119456ab8518a5/"
          "data/apollo_swissRouteChoiceData.RData")
SHA256 = "b9603416d97adc71d2e6f75e85b593e80acf764eba9eabd0a947a66df1fdd393"
ATTRIBUTES = ("tt", "tc", "hw", "ch")


def panels(path):
    data = Path(path).read_bytes()
    if sha256(data).hexdigest() != SHA256:
        raise ValueError(f"Wrong input. See {SOURCE}")
    import rdata

    release = rdata.read_rda(BytesIO(data))
    table = release["apollo_swissRouteChoiceData"]
    columns = ["choice"] + [field + side for side in "12" for field in ATTRIBUTES]
    if table.shape != (3492, 16) or table["ID"].isna().any() or table[columns].isna().any().any():
        raise ValueError("Unexpected shape or missing values")
    groups = table.groupby("ID")
    if len(groups) != 388 or (groups.size() != 9).any():
        raise ValueError("Expected 388 sets of nine")
    for _, group in groups:
        rows = []
        pattern = 0
        for j, item in enumerate(group[columns].itertuples(index=False, name=None)):
            if item[0] not in (1, 2) or any(x < 0 or x != int(x) for x in item):
                raise ValueError("Expected two options and whole units")
            # A positive dot product favours option 1, the cheaper one in weighted units.
            rows.append(tuple(int(y) - int(x) for x, y in zip(item[1:5], item[5:], strict=True)))
            pattern |= int(item[0] == 1) << j
        yield tuple(rows), pattern
