"""Cross-check the Rust executable with SciPy and fresh covariance solves.
Run after cargo build --release. No web server required.
"""

import os
import json
from pathlib import Path
import subprocess
import numpy as np
from scipy.linalg import cholesky, solve_triangular
from scipy.special import logsumexp
from scipy.integrate import cumulative_simpson

DATA = Path(__file__).resolve().parents[1] / "data"
data = np.loadtxt(DATA / "pantheon/Pantheon+SH0ES.dat", skiprows=1, usecols=(2, 6, 8))
cov = np.loadtxt(DATA / "pantheon/Pantheon+SH0ES_STAT+SYS.cov", skiprows=1).reshape(
    1701, 1701
)
bao = np.loadtxt(DATA / "desi/mean.txt", usecols=(0, 1))
error = np.loadtxt(DATA / "desi/cov.txt")
kind = np.loadtxt(DATA / "desi/mean.txt", dtype=str, usecols=(2,))
z, hel, mag = data[data[:, 0] > 0.01].T
ids = np.where(data[:, 0] > 0.01)[0]
cov = ((cov + cov.T) / 2)[np.ix_(ids, ids)]
n = 501
omega = (np.arange(n) + 0.5) / n
grid = np.linspace(0, 2.34, 40001)
dist = []
for x in omega:
    r = cumulative_simpson((1 + x * ((1 + grid) ** 3 - 1)) ** -0.5, x=grid, initial=0)
    dist.append(np.interp(np.r_[z, bao[:, 0]], grid, r))
dm = np.array(dist).T
diff = 5 * np.log10(dm[: len(z)] / np.log1p(z)[:, None])
raw = mag - 23.8 - 5 * np.log10((1 + hel) * np.log1p(z))
b = bao[:, 0]
dm = np.c_[dm[len(z) :], np.log1p(b)]
dh = (1 + np.outer((1 + b) ** 3 - 1, omega)) ** -0.5
dh = np.c_[dh, 1 / (1 + b)]
model = np.where(
    (kind == "DM_over_rs")[:, None],
    dm,
    np.where((kind == "DH_over_rs")[:, None], dh, (b[:, None] * dm**2 * dh) ** (1 / 3)),
)


def ruler_scores(mask, split):
    unique, index = np.unique(b, return_inverse=True)
    on = ((mask >> index) & 1).astype(bool)
    if not np.any(on):
        return np.zeros(n + 1)
    corr = (b[:, None] == b[None, :]) if split else 1
    log = []
    for mu in model.T:
        # Integrate a Gaussian ruler scale by adding its covariance.
        sigma = (error + 25 * np.outer(mu, mu) * corr)[np.ix_(on, on)]
        delta = (bao[:, 1] - 30 * mu)[on]
        log.append(
            -(delta @ np.linalg.solve(sigma, delta) + np.linalg.slogdet(sigma)[1]) / 2
        )
    return np.asarray(log)


def ref(s, shift=0):
    keep = np.delete(np.arange(len(z)), s["omit"])
    v = z / (1 + z) * s["width"] / 100
    c = (cov + 25 + np.outer(v, v))[np.ix_(keep, keep)]
    lower = cholesky(c, lower=True)

    def chi(f):
        u = solve_triangular(
            lower, ((raw + shift)[:, None] - diff * f)[keep], lower=True
        )
        return -np.sum(u**2, axis=0) / 2

    l1, l2 = chi(1), chi(s["fraction"] / 100)
    log = ruler_scores(s["mask"], s["split"])
    l1 += log[:-1]
    l2 += log[-1]
    return (logsumexp(l1) - logsumexp(l2)) / np.log(10), np.exp(
        l1 - logsumexp(l1)
    ) @ omega


cases = [
    dict(fraction=a, width=w, mask=m, omit=o, split=split)
    for a, w, m, o, split in [
        (0, 0, 0, [], False),
        (100, 0, 0, [], False),
        (100, 0, 127, [], False),
        (100, 0, 72, [], False),
        (100, 0, 72, [], True),
        (100, 0, 8, [], False),
        (100, 0, 64, [], False),
        (100, 0, 127, [], True),
        (68, 23, 91, [0, 11, 12, 423, 887, 1567], False),
    ]
]


def check():
    update = np.loadtxt(
        DATA / "pantheon/Pantheon+SH0ES_HoytFixLowZbiasCorr.dat", skiprows=1, usecols=8
    )[ids]
    changes = update - mag
    inputs = [
        dict(edition=edition, scenario=case)
        for case in cases
        for edition in ("original", "hoyt")
    ]
    inputs.append(
        dict(
            edition="hoyt",
            scenario=dict(
                fraction=125,
                width=64,
                mask=127,
                split=False,
                omit=np.flatnonzero(changes).tolist(),
            ),
        )
    )
    binary = Path(os.environ.get("CARGO_TARGET_DIR", "target")) / "release/factgraph"
    rows = subprocess.check_output(
        [binary, "batch"],
        input="".join(json.dumps(x) + "\n" for x in inputs),
        text=True,
    ).splitlines()
    for item, line in zip(inputs, rows, strict=True):
        result = json.loads(line)
        out, edition = result["out"], item["edition"]
        assert result["edition"] == edition
        assert result["scenario"] == item["scenario"]
        bf, mean = ref(item["scenario"], changes if edition == "hoyt" else 0)
        errors = np.abs([bf - out["log_bf"], mean - out["joint"]["mean"]])
        print(
            f"{edition:>8s} log10 BF {bf:10.5f}  matter {mean:.6f}  absolute errors {errors}"
        )
        assert errors[0] < 1e-5 and errors[1] < 1e-7


if __name__ == "__main__":
    check()
