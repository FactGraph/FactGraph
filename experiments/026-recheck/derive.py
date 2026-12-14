"""Build the short handoff from a full fit. See verify.py for its checks."""

from hashlib import sha256
import json
from pathlib import Path
import sys

import numpy as np

from checklist import PAD, SCALE

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "025-calibration"))
from influence import DATA, Replay, checked_files, require, table  # noqa: E402

POINTS = [152, 153]
TARGETS = (124, 300, 584)


def sources():
    """Bind this calculation to both complete manifests."""
    result = {}
    for name in ("SHA256SUMS", "Hoyt.sha256"):
        manifest = (DATA / name).read_bytes()
        for line in manifest.decode().splitlines():
            digest, path = line.split()
            require(sha256((DATA / path).read_bytes()).hexdigest() == digest, path)
        result[name] = sha256(manifest).hexdigest()
    return result


def description(fit):
    original, _, _, mass = checked_files(DATA)
    old = table(original)
    name = {int(n): old[n]["CID"] for n in fit.lines}
    offset = {i: str(t) for t, rows in fit.thresholds.items() for i in rows}
    require(fit.possible().tolist() == POINTS, "different candidate points")
    require(fit.ref == POINTS[0], "different reference point")
    flags = fit.flags([])["lines"]
    return dict(
        manifests=sources(),
        rules=dict(
            lines="Count the header as line 1. Skip excluded lines. All other lines through 1702 outside always and targets are clear.",
            selection="Take each selected change once. For the offset sweep start at zero and select iff cross above < offset <= last_offset.",
            ticks_per_unit=SCALE,
            error_ticks=PAD,
            start_order=[
                "score 153 minus 152",
                "1997bq 152",
                "1997bq 153",
                "2009dc 152",
                "2009dc 153",
            ],
            sums="Add each score change to the score difference and each residual change to both starts for that target. Allow error_ticks either way on each final sum.",
            winner="Higher score wins. Positive difference selects 153, negative selects 152. Check both if the interval contains zero.",
            flag="Flag if every possible absolute residual exceeds 3 units. Clear if none do. Otherwise leave open. Flag SN2017ciy iff line 584 is selected.",
        ),
        last_offset=str(mass["delta_mass"]),
        excluded=sorted(set(old) - set(name)),
        always=[[n, name[n]] for n in flags if n not in TARGETS],
        targets=[[n, name[n]] for n in TARGETS],
        columns=[
            "line",
            "CID",
            "cross above",
            "score 153 minus 152",
            "1997bq",
            "2009dc",
        ],
        labels=[
            [int(fit.lines[i]), name[fit.lines[i]], offset[i]] for i in fit.changed
        ],
    )


def coefficients(fit):
    """One score contrast and two residuals. For 2017ciy a single bit suffices."""
    targets = [np.flatnonzero(fit.lines == n).item() for n in TARGETS[:2]]
    weights = fit.weights[targets]
    start = weights @ fit.x[:, POINTS]
    gap = fit.scores[POINTS[1]] - fit.scores[POINTS[0]]
    delta = fit.delta[fit.changed]
    shifts = np.c_[fit.contrast[fit.changed, POINTS[1]], weights[:, fit.changed].T]
    return np.r_[gap, start.ravel()], shifts * delta[:, None]


def build(fit):
    info = description(fit)
    labels = info.pop("labels")
    base, changes = coefficients(fit)

    def ticks(array):
        return np.rint(SCALE * array).astype(np.int64).tolist()

    info["start"] = ticks(base)
    records = [key + row for key, row in zip(labels, ticks(changes), strict=True)]
    # One line per increment so that a reader can compare two copies.
    head = json.dumps(info, indent=2).removesuffix("\n}")
    body = ",\n".join("    " + json.dumps(row) for row in records)
    return head + ',\n  "changes": [\n' + body + "\n  ]\n}\n"


if __name__ == "__main__":
    print(build(Replay()), end="")
