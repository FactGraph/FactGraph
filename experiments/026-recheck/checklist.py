"""Which rows would we flag? Needs only handoff.json and Python 3.10+."""

import argparse
from fractions import Fraction
from hashlib import sha256
import json
from pathlib import Path

FILE = Path(__file__).with_name("handoff.json")
DIGEST = "8c7939b5ec68e5351ee978796c11a0f6af799c25301f0be9d965e32a6ebced7f"
SCALE = 1 << 30
PAD = 4096  # allowance on each final sum. See verify.py.


def read(blob):
    if sha256(blob).hexdigest() != DIGEST:
        raise ValueError("unexpected handoff, check which version you have")
    return json.loads(blob)


def select(card, *, use=None, undo=None, cids=None, offset=None):
    """Choose one complete mixture. Reject requests outside this release."""
    if sum(x is not None for x in (use, undo, cids, offset)) != 1:
        raise ValueError("choose one way to specify the changes")
    changes = card["changes"]
    if offset is not None:
        if isinstance(offset, float):
            raise ValueError("give the offset as a decimal string")
        value = Fraction(offset)
        if not 0 <= value <= Fraction(card["last_offset"]):
            raise ValueError("offset outside the path to the published update")
        return {n for n, _, threshold, *_ in changes if Fraction(threshold) < value}
    if cids is not None:
        missing = set(cids) - {cid for _, cid, *_ in changes}
        if missing:
            raise ValueError(f"no change for {sorted(missing)}")
        return {n for n, cid, *_ in changes if cid in cids}
    rows = {r[0] for r in changes}
    chosen = set(use if use is not None else undo)
    if any(type(n) is not int for n in chosen) or not chosen <= rows:
        raise ValueError("use only line numbers from the 113 changes in the fit")
    return chosen if use is not None else rows - chosen


def verdict(start, shift, points):
    """Say only what holds throughout the intervals at every possible winner."""
    sizes = [abs(start[i] + shift) for i in points]
    if min(sizes) - PAD > 3 * SCALE:
        return "flag"
    if max(sizes) + PAD <= 3 * SCALE:
        return "clear"
    return "open"


def review(card, **choices):
    selected = select(card, **choices)
    gap, a0, a1, b0, b1 = card["start"]
    da = db = 0
    for n, _, _, g, a, b in card["changes"]:
        if n in selected:
            gap += g
            da += a
            db += b
    # If the score intervals touch, check both grid points.
    points = [1] if gap > PAD else [0] if gap < -PAD else [0, 1]
    a, b, c = [n for n, _ in card["targets"]]
    result = {
        a: verdict([a0, a1], da, points),
        b: verdict([b0, b1], db, points),
        c: "flag" if c in selected else "clear",
    }
    flags = [n for n, _ in card["always"]]
    flags.extend(n for n, status in result.items() if status == "flag")
    uncertain = [n for n, status in result.items() if status == "open"]
    return dict(
        applied=len(selected),
        points=[152 + i for i in points],
        flagged=sorted(flags),
        open=uncertain,
        clear=1701 - len(card["excluded"]) - len(flags) - len(uncertain),
    )


def main():
    p = argparse.ArgumentParser(description=__doc__)
    group = p.add_mutually_exclusive_group(required=True)
    group.add_argument("--use", nargs="*", type=int, help="apply just these lines")
    group.add_argument(
        "--undo", nargs="*", type=int, help="apply all except these lines"
    )
    group.add_argument("--cids", nargs="+", help="apply all lines of these identifiers")
    group.add_argument("--offset", help="apply changes up to this mass offset")
    p.add_argument("--json", action="store_true")
    args = p.parse_args()
    as_json = vars(args).pop("json")
    try:
        card = read(FILE.read_bytes())
        out = review(card, **vars(args))
    except (OSError, ValueError, ZeroDivisionError) as e:
        p.error(str(e))
    if as_json:
        print(json.dumps(out))
        return
    names = dict(card["always"] + card["targets"])
    print("Changes applied", out["applied"], "of 113")
    print("Possible grid points", *out["points"])
    print(
        "Flagged",
        len(out["flagged"]),
        "  Clear",
        out["clear"],
        "  Open",
        len(out["open"]),
    )
    for key in ("flagged", "open"):
        for n in out[key]:
            print(f"{key:7} {n:4}  {names[n]}")
    if out["open"]:
        print("Use the full fit for the open rows.")


if __name__ == "__main__":
    main()
