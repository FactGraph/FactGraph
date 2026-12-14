"""Compare the printed coordinates. Optionally check both PDF tables with pdftotext."""

import argparse
from hashlib import sha256
from math import asin, cos, radians, sin, sqrt
from pathlib import Path
import re
import subprocess

from ages import check, read

# Ramezani et al. (2022), Table 1 and Supplementary Table S1, CC BY 4.0.
# Each line has a label, degrees/minutes/seconds north and west, height,
# age in Ma and internal uncertainty (two sigma). The numbers below
# double as search keys for the corresponding printed rows.
LEGACY = {
    "Onefour tuff upper": "49 09 13.43 110 24 35.30 150 74.9 0.2",
    "DPP tuff upper": "50 49 43.25 111 19 24.03 102 75.2 0.6",
    "Plateau Tuff": "50 44 46.85 111 29 18.65 64 76.11 0.44",
}
ZIRCON = {
    "LCZ2": "50 49 26.3 111 19 27.4 61.50 75.017 0.020",
    "CD082717-1": "50 44 46.9 111 29 18.7 36.00 75.639 0.025",
    "KBC-109": "37 37 46.8 111 51 18.7 420 75.609 0.015",
    "KBC-144": "37 37 59.9 111 50 51.3 498 75.427 0.012",
}
PAPER = "f7c011e21ac4e806d58ccfbae6f5b3dcd594d20c9078f55df0dadf0c76cec1b1"
SUPPLEMENT = "da2a6022d387063fe82ce052dbaf3f71457a9b6b8a43a1b0cbac13e2723a6166"


def verify_pdf(path, digest, page, table):
    check(sha256(path.read_bytes()).hexdigest() == digest, f"different file for {path}")
    result = subprocess.run(
        ["pdftotext", "-layout", "-f", str(page), "-l", str(page), str(path), "-"],
        check=True,
        capture_output=True,
        encoding="utf-8",
    )
    lines = [" ".join(line.split()) for line in result.stdout.splitlines()]
    for name, values in table.items():
        matches = [s[len(name) :] for s in lines if s.startswith(name + " ")]
        check(len(matches) == 1, f"expected one row for {name}")
        tokens = re.findall(r"\d+(?:\.\d+)?", matches[0])
        check(tokens[:9] == values.split(), f"mismatch in {name}")


def position(row):
    def dms(d, m, s):
        return radians(d + m / 60 + s / 3600)

    a, b, c, d, e, f, *_ = map(float, row.split())
    return dms(a, b, c), -dms(d, e, f)


def km(old, new):
    lat, lon = position(LEGACY[old])
    other, west = position(ZIRCON[new])
    h = sin((lat - other) / 2) ** 2 + cos(lat) * cos(other) * sin((lon - west) / 2) ** 2
    return 2 * 6371 * asin(sqrt(h))


def age(row):
    return float(row.split()[7])


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--check", type=Path, nargs=2, metavar=("PAPER", "TABLE_S1"))
    args = p.parse_args()
    if args.check:
        verify_pdf(args.check[0], PAPER, 8, ZIRCON)
        verify_pdf(args.check[1], SUPPLEMENT, 1, LEGACY)
    for name in LEGACY:
        other = "CD082717-1" if name == "Plateau Tuff" else "LCZ2"
        print(f"{name} to {other}  {km(name, other):.4f} km")
    rows = {r.k: r for r in read()}
    ref = age(ZIRCON["CD082717-1"])
    print("Plateau Tuff minus the uranium-lead age, in Ma")
    print(
        f"  original {float(rows[232].age) - ref:.6f}, Kuiper {rows[232].kuiper - ref:.6f}"
    )
    print(
        "Differences of the printed estimates only. Proximity does not prove identity."
    )


if __name__ == "__main__":
    main()
