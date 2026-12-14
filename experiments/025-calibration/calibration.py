"""Replay the published offset on the pinned Pantheon+ rows using rational arithmetic.

The input to the offset estimate is a different data set. We check the arithmetic
on the two reported medians, then condition on the published offset throughout.
Run from any directory after make fetch and make fetch-hoyt.
"""

import json
from fractions import Fraction as F
from hashlib import sha256
from pathlib import Path

DATA = Path(__file__).resolve().parents[2] / "data"
BASE = "pantheon/Pantheon+SH0ES.dat"
LIMIT = F("1e-12")


def require(test, message):
    if not test:
        raise ValueError(message)


def checked_files(folder):
    def locked(name, key=None):
        files = {}
        for line in (folder / name).read_text().splitlines():
            digest, path = line.split()
            if key is None or key == path:
                blob = (folder / path).read_bytes()
                require(sha256(blob).hexdigest() == digest, f"hash mismatch for {path}")
                files[path] = blob.decode("utf-8")
        return files

    base = locked("SHA256SUMS", BASE)[BASE]
    revised = locked("Hoyt.sha256")
    return (
        base,
        revised["pantheon/Pantheon+SH0ES_HoytFixLowZbiasCorr.dat"],
        revised["pantheon/Pantheon+SH0ES_HoytLowZbiasCorr_corrections.dat"],
        json.loads(revised["pantheon/mass_offset.json"], parse_float=F),
    )


def table(text):
    head, *lines = text.splitlines()
    fields = head.split()
    require(len(set(fields)) == len(fields), "repeated column")
    return {
        i: dict(zip(fields, line.split(), strict=True))
        for i, line in enumerate(lines, 2)
    }


def cubic(rows):
    """Solve the four normal equations over the printed decimal inputs."""
    xy = [(F(row["c"]), F(row["biasCor_m_b"])) for row in rows]
    moments = [sum(x**k for x, _ in xy) for k in range(7)]
    system = [moments[j : j + 4] + [sum(y * x**j for x, y in xy)] for j in range(4)]
    for i in range(4):
        pivot = system[i][i]
        require(pivot > 0, "need four distinct colours in each group")
        row = system[i] = [x / pivot for x in system[i]]
        for j in range(4):
            if j != i:
                a = system[j][i]
                system[j] = [x - a * y for x, y in zip(system[j], row)]
    return tuple(r[-1] for r in system)


def shifts(sample, offset):
    """Each change is the low curve minus the high curve at the same colour."""
    low, high = (
        cubic(r for r in sample.values() if (F(r["HOST_LOGMASS"]) > 10) == big)
        for big in (False, True)
    )
    return {
        i: sum((a - b) * F(r["c"]) ** j for j, (a, b) in enumerate(zip(low, high)))
        for i, r in sample.items()
        if 10 - offset < F(r["HOST_LOGMASS"]) < 10
    }


def fit_sample(rows):
    return {i: r for i, r in rows.items() if F("0.01") < F(r["zCMB"]) < F("0.15")}


def selected(rows):
    return {i: r for i, r in rows.items() if F(r["zHD"]) > F("0.01")}


def compare(old, new):
    """Compare aligned records including every field, even those outside the fit."""
    require(old.keys() == new.keys(), "row count changed")
    require(
        len({(r["CID"], r["IDSURVEY"]) for r in old.values()}) == len(old),
        "repeated light curve",
    )
    aliases, delta = {}, {}
    for i, row in old.items():
        other = new[i]
        require(row.keys() == other.keys(), "column names changed")
        for key, value in row.items():
            if key == "CID":
                if value != other[key]:
                    aliases[i] = (value, other[key])
            elif F(value) != F(other[key]):
                require(key == "m_b_corr", f"line {i} changed {key}")
                delta[i] = F(other[key]) - F(value)
    require(
        aliases
        == {
            6: ("1994DRichmond", "1994D"),
            18: ("2005df_ANU", "2005df"),
            125: ("2008fv_comb", "2008fv"),
        },
        "unexpected renaming",
    )
    return delta, aliases


def audit(folder=DATA):
    original, revised, details, estimates = checked_files(folder)
    old, new = table(original), table(revised)
    diff, aliases = compare(old, new)
    offset = estimates["delta_mass"]
    require(
        abs(estimates["highz"]["median"] - estimates["lowz"]["median"] - offset)
        < LIMIT,
        "reported medians do not give the reported shift",
    )
    sample = fit_sample(old)
    used = selected(old)
    estimate = shifts(sample, offset)
    require(diff.keys() == estimate.keys(), "wrong rows changed")
    require(all(x > 0 for x in diff.values()), "unexpected sign")
    error = max(abs(diff[i] - estimate[i]) for i in diff)
    require(error < LIMIT, "magnitude disagreement")
    # A CID can occur repeatedly. Check the ordered change list against both files.
    for i, d in zip(diff, table(details).values(), strict=True):
        row = old[i]
        require(row["CID"] == d["CID"], f"different ID at line {i}")
        mass = F(row["HOST_LOGMASS"])
        bias = F(row["biasCor_m_b"])
        for key, value in [
            ("old_mass", mass),
            ("new_mass", mass + offset),
            ("old_biasCorr", bias),
            ("new_biasCorr", bias - estimate[i]),
            ("old_mbCorr", F(row["m_b_corr"])),
            ("new_mbCorr", F(new[i]["m_b_corr"])),
        ]:
            require(abs(F(d[key]) - value) < LIMIT, f"line {i} disagrees on {key}")

    live = diff.keys() & used.keys()
    ignored = diff.keys() - used.keys()
    require(ignored == {100} and old[100]["CID"] == "2013cs", "unexpected omission")
    refit = shifts({i: r for i, r in sample.items() if i != 100}, offset)
    require(refit.keys() == live, "refit changed the set used downstream")
    changed = {i: abs(estimate[i] - refit[i]) for i in live}
    require(min(changed.values()) > 0, "an estimate stayed the same")

    def report(keys):
        return {"rows": len(keys), "identifiers": len({old[i]["CID"] for i in keys})}

    return {
        "text_rows_changed": sum(
            a != b
            for a, b in zip(
                original.splitlines()[1:], revised.splitlines()[1:], strict=True
            )
        ),
        "fit": report(sample),
        "sky": report(used),
        "renamed": aliases,
        "updated": report(diff),
        "included_updates": report(live),
        "mean_shift": float(sum(diff.values()) / len(diff)),
        "max_replay_error": float(error),
        "unused_in_sky": [i for i in sample if i not in used],
        "without_2013cs": {
            "changed": len(changed),
            "min_abs": float(min(changed.values())),
            "max_abs": float(max(changed.values())),
        },
    }


if __name__ == "__main__":
    print(json.dumps(audit(), indent=2))
