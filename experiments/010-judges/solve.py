"""Finite witnesses for two questions about a forecast. Run with no arguments to replay.

All arithmetic uses counts per 400. See proof/Judges.lean for the continuous
bounds. The Rust verifier counts tables by a different method.
"""

import argparse
from hashlib import sha256
import json
from pathlib import Path
import platform

HERE = Path(__file__).resolve().parent
SOURCE = HERE / "solve.py"
INPUT = HERE / "forecast.json"
OUTPUT = HERE / "bounds.json"
RECEIPT = HERE / "run.json"


def table(against, draw, total, x, y, v, z):
    """Fix the four entries in the upper left. Totals force the other five."""
    return [
        [x, y, against - x - y],
        [v, z, draw - v - z],
        [against - x - v, draw - y - z,
         total - 2 * (against + draw) + x + y + v + z],
    ]


def candidates(a, d, n, scores, indicators):
    """Keep both extrema for each fixed pair x, z.

    x = both against, z = both draw, s = one draw and one against.
    Both off-diagonal entries have the same cap, so split s as evenly as
    possible. No symmetry of the judges' joint forecast is assumed.
    """
    for x in range(a + 1):
        if indicators and n * x != a * a:
            continue
        for z in range(d + 1):
            limit = 2 * min(a - x, d - z)
            # Cov(1-X, 1-Y) = Cov(X, Y). Each 1-score is 2, 1 or 0.
            if scores:
                s, rest = divmod((2 * a + d) ** 2 - n * (4 * x + z), 2 * n)
                if rest or not 0 <= s <= limit:
                    continue
                choices = [s]
            else:
                # Both objectives are linear in s, so the ends suffice.
                choices = (0, limit)
            for s in choices:
                yield x, x + s, table(a, d, n, x, s // 2, s - s // 2, z)


def endpoints(tables, column):
    def end(which):
        item = which(tables, key=lambda row: row[column])
        return {"count": item[column], "table": item[2]}
    return {"lower": end(min), "upper": end(max)}


def solve(forecast):
    # A JSON true compares equal to Python's 1. Match the types as well.
    if encode(forecast) != encode({"outcomes": ["against", "draw", "for"],
                                  "weights": [80, 40, 280], "scores": [-1, 0, 1]}):
        raise ValueError("these bounds are for the worked forecast only")
    weights = forecast["weights"]
    n = sum(weights)
    a, d, _ = weights
    rows = []
    for scope in [[], ["scores"], ["indicators"], ["scores", "indicators"],
                  ["independent"]]:
        if "independent" in scope:
            # Here all products divide by n exactly.
            if any(x * y % n for x in weights for y in weights):
                raise ValueError("the independent table does not fit the grid")
            t = [[x * y // n for y in weights] for x in weights]
            tables = [(t[0][0], t[0][0] + t[1][0] + t[0][1], t)]
        else:
            tables = list(candidates(a, d, n, "scores" in scope, "indicators" in scope))
        rows.append({"requires": scope, "both": endpoints(tables, 0),
                     "negative": endpoints(tables, 1)})
    score_sum = sum(n * score for n, score in zip(weights, forecast["scores"]))
    return {"per": n, "score_sum_per_judge": score_sum, "rows": rows}


def artifact(path, data):
    return {"name": path.name, "sha256": sha256(data).hexdigest()}


def encode(obj):
    return (json.dumps(obj, indent=2, sort_keys=True) + "\n").encode()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--write", action="store_true",
                        help="replace the example output and receipt after review")
    args = parser.parse_args()
    raw = INPUT.read_bytes()
    answer = solve(json.loads(raw))
    output = encode(answer)
    receipt = {
        "format": "factgraph.run.v1",
        "source": artifact(SOURCE, SOURCE.read_bytes()),
        "input": artifact(INPUT, raw),
        "output": artifact(OUTPUT, output),
        "runtime": f"{platform.python_implementation()} {platform.python_version()}",
    }
    if args.write:
        OUTPUT.write_bytes(output)
        RECEIPT.write_bytes(encode(receipt))
    else:
        original = json.loads(RECEIPT.read_bytes())
        # A replay on a different runtime does not rewrite the attribution.
        if not isinstance(original.get("runtime"), str) or not original["runtime"].strip():
            raise SystemExit("missing runtime in receipt")
        if original != dict(receipt, runtime=original["runtime"]) or OUTPUT.read_bytes() != output:
            raise SystemExit("receipt or output differs from replay")
        print(f"Matched {original['runtime']} output using {receipt['runtime']}")
    print(f"Expected mean score {answer['score_sum_per_judge']}/{answer['per']}")
    for row in answer["rows"]:
        ranges = [f"{r['lower']['count']}..{r['upper']['count']}"
                  for r in (row["both"], row["negative"])]
        print(f"{' + '.join(row['requires']) or 'marginals':22} "
              f"both {ranges[0]:8} negative {ranges[1]:8} per {answer['per']}")


if __name__ == "__main__":
    main()
