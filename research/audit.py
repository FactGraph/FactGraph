"""Replay the recommendations available before each attempt and score its forecast."""

import argparse
from datetime import datetime
from fractions import Fraction
from hashlib import sha256
import json
from pathlib import Path

from plan import Round, require


def brier(probabilities, result):
    return sum((p - int(label == result)) ** 2 for label, p in probabilities.items())


def replay(spec_bytes, journal):
    require(journal["forecast_sha256"] == sha256(spec_bytes).hexdigest(), "forecast changed")
    spec = json.loads(spec_bytes)
    model = Round(spec, journal["values"], journal["belief"])
    require(model.limits.keys() == {"minutes", "output_k", "builds"}, "unknown meter")
    disposition = journal.get("disposition", "active")
    require(disposition in ("active", "suspended", "closed"), "unknown disposition")
    reason = journal.get("reason", "")
    if disposition != "active":
        require(isinstance(reason, str) and reason.strip(), "record why the round stopped")
    alternatives = {b: Round(spec, journal["values"], b) for b in model.beliefs}
    state = frozenset()
    previous = None
    lines = []
    for row in journal["attempts"]:
        job, answered = row["job"], row["outcome"]
        pick = model.best(state).job
        child = model.observe(state, job, answered)
        if job != pick:
            require(row.get("reason", "").strip(), "record the reason for overriding the plan")
        require(row["evidence"].strip(), "record evidence for each attempt")
        start, end = [
            datetime.fromisoformat(row[k].replace("Z", "+00:00")) for k in ("started", "finished")
        ]
        require(
            start.tzinfo
            and end.tzinfo
            and end >= start
            and (previous is None or previous <= start),
            "invalid or overlapping attempts",
        )
        previous = end
        microseconds = (end - start) // datetime.resolution
        elapsed = Fraction(microseconds, 1_000_000)
        tokens, builds = row["output_tokens"], row["builds"]
        require(all(type(x) is int and x >= 0 for x in (tokens, builds)), "invalid usage")
        data = model.jobs[job]
        cap = data["cap"]
        # Report overruns even if the researcher classified the attempt as a miss.
        over = (
            elapsed > 60 * cap["minutes"]
            or tokens > 1000 * cap["output_k"]
            or builds > cap["builds"]
        )
        forecasts = {
            b: {label: prob for label, prob, _ in m.branches(state, job)}
            for b, m in alternatives.items()
        }
        # A marginal forecast is a control for whether conditioning helped.
        raw = {label: prob for label, prob, _ in model.branches(frozenset(), job)}
        scores = {b: brier(p, answered) for b, p in forecasts.items()}
        labels = data["outcomes"]
        flat = brier({label: Fraction(1, len(labels)) for label in labels}, answered)
        lines.append(
            {
                "job": job,
                "advice": pick,
                "outcome": answered,
                "over_cap": over,
                "seconds": elapsed,
                "output_tokens": tokens,
                "builds": builds,
                "median_error_seconds": abs(elapsed - 60 * data["median_minutes"]),
                "forecasts": forecasts,
                "brier": scores,
                "unconditional_brier": brier(raw, answered),
                "uniform_brier": flat,
                "net_bid": model.credit(child) - model.credit(state) - model.charge[job],
            }
        )
        state = child
    over = any(line["over_cap"] for line in lines)
    # Replay the frozen bids even if a change of objective stopped the round.
    # Keep measured use in the original units. Refunding slack is a separate choice.
    policy_next = model.best(state).job
    unused = {
        "seconds": 60 * model.limits["minutes"],
        "output_tokens": 1000 * model.limits["output_k"],
        "builds": model.limits["builds"],
    }
    for attempt in lines:
        for key in unused:
            unused[key] -= attempt[key]
    return {
        "attempts": lines,
        "disposition": disposition,
        "reason": reason,
        "review": over or disposition == "suspended",
        "policy_next": policy_next,
        "next": policy_next if disposition == "active" and not over else None,
        "unused_actual": unused,
        "remaining": model.remaining(dict(state)),
        "total_net_bid": sum(r["net_bid"] for r in lines),
    }


def main():
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("directory", type=Path)
    args = cli.parse_args()
    run = args.directory
    data = replay(
        (run / "forecast.json").read_bytes(), json.loads((run / "journal.json").read_bytes())
    )
    print(json.dumps(data, default=str, indent=2))


if __name__ == "__main__":
    main()
