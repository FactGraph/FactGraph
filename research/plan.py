"""Choose the next experiment in a small, explicitly priced research round."""

import argparse
from dataclasses import dataclass
from fractions import Fraction
from functools import lru_cache
from itertools import combinations, product
import json
from math import prod
from pathlib import Path


def require(ok, message):
    if not ok:
        raise ValueError(message)


def amounts(row, keys):
    return row.keys() == keys and all(type(v) is int and v >= 0 for v in row.values())


def validate(spec):
    """Require all alternatives to use the same labels, units and possible worlds."""
    limits = spec["limits"]
    resources = limits.keys()
    require("minutes" in limits and amounts(limits, resources), "invalid limits")
    require(amounts(spec["prices"], resources), "price every resource, even if zero")
    goals = spec["missions"].keys()
    require(
        spec["values"] and all(amounts(v, goals) for v in spec["values"].values()),
        "give a nonnegative bid for each mission",
    )
    jobs = {j["id"]: j for j in spec["jobs"]}
    require(0 < len(jobs) == len(spec["jobs"]) <= 10, "use 1 to 10 distinct jobs")
    for name, job in jobs.items():
        require(type(name) is str and name and "=" not in name, "invalid job name")
        require(amounts(job["cap"], resources), f"missing or invalid cap for {name}")
        require(
            type(job["median_minutes"]) is int
            and 0 <= job["median_minutes"] <= job["cap"]["minutes"],
            "invalid median",
        )
        require(set(job["after"]) <= jobs.keys(), f"unknown dependency for {name}")
        require(job["test"].strip() and job["outcomes"], f"missing test for {name}")
        for outcome, earns in job["outcomes"].items():
            require(
                outcome and isinstance(earns, list) and set(earns) <= goals,
                f"invalid outcome for {name}",
            )
    ready = set()
    while len(ready) < len(jobs):
        added = {j for j in jobs if set(jobs[j]["after"]) <= ready} - ready
        require(added, "cyclic dependencies")
        ready.update(added)

    factors = spec["factors"]
    require(
        sorted(j for f in factors for j in f["jobs"]) == sorted(jobs),
        "include each job in exactly one factor",
    )
    beliefs = None
    for factor in factors:
        names, rows = factor["jobs"], factor["rows"]
        require(names and rows, "empty factor")
        if beliefs is None:
            beliefs = rows[0]["weight"].keys()
        for row in rows:
            w = row["weight"]
            require(
                w and amounts(w, beliefs) and min(w.values()) > 0,
                "all scenarios need positive integer weights",
            )
            require(len(row["answers"]) == len(names), "wrong number of answers")
        for j, labels in zip(names, zip(*(r["answers"] for r in rows))):
            require(set(labels) == jobs[j]["outcomes"].keys(), f"check labels for {j}")
    # A world has at most one partial observation per subset of jobs.
    require(
        prod(len(f["rows"]) for f in factors) * 2 ** len(jobs) <= 250_000,
        "too many scenario and subset pairs for this small solver",
    )
    return jobs, list(beliefs)


@dataclass(frozen=True)
class Decision:
    net: Fraction
    job: str | None = None


class Round:
    """A state records exactly the observed (job, answer) pairs. Order is immaterial."""

    def __init__(self, spec, values="working", belief="base"):
        self.jobs, self.beliefs = validate(spec)
        require(values in spec["values"] and belief in self.beliefs, "unknown scenario")
        self.bids = spec["values"][values]
        self.limits = spec["limits"]
        self.charge = {
            j: sum(v * spec["prices"][k] for k, v in job["cap"].items())
            for j, job in self.jobs.items()
        }
        self.worlds = []
        factors = spec["factors"]
        for rows in product(*(f["rows"] for f in factors)):
            answers = {j: a for f, r in zip(factors, rows) for j, a in zip(f["jobs"], r["answers"])}
            self.worlds.append((answers, prod(r["weight"][belief] for r in rows)))
        # Keep caches local to this budget and prior.
        self.mass = lru_cache(None)(self._mass)
        self.credit = lru_cache(None)(self._credit)
        self.best = lru_cache(None)(self._best)

    def _mass(self, state):
        return sum(w for answers, w in self.worlds if state <= answers.items())

    def _credit(self, state):
        won = {m for j, label in state for m in self.jobs[j]["outcomes"][label]}
        return sum(self.bids[m] for m in won)

    def remaining(self, done):
        return {
            k: cap - sum(self.jobs[j]["cap"][k] for j in done) for k, cap in self.limits.items()
        }

    def available(self, state):
        done = dict(state).keys()
        return [
            j
            for j, job in self.jobs.items()
            if j not in done
            and set(job["after"]) <= done
            and min(self.remaining(done | {j}).values()) >= 0
        ]

    def observe(self, state, job, label):
        require(job in self.available(state), f"{job} unavailable, repeated or over budget")
        result = state | {(job, label)}
        require(self.mass(result) > 0, f"unmodelled observation {job}={label}, review")
        return result

    def branches(self, state, job):
        for label in self.jobs[job]["outcomes"]:
            child = state | {(job, label)}
            if self.mass(child):
                yield label, Fraction(self.mass(child), self.mass(state)), child

    def evaluate(self, state, job, exclude=None, policy="best"):
        """Net of reserving job now, before and after credit for future decisions."""
        immediate = Fraction(-self.charge[job])
        future = Fraction(0)
        for _, prob, child in self.branches(state, job):
            immediate += prob * (self.credit(child) - self.credit(state))
            future += prob * self.best(child, exclude, policy).net
        return immediate, immediate + future

    def _best(self, state=frozenset(), exclude=None, policy="best"):
        result, key = Decision(Fraction(0)), (0, 0)
        for job in self.available(state):
            if job == exclude:
                continue
            now, net = self.evaluate(state, job, exclude, policy)
            rank = (now, 0) if policy == "greedy" else (net, now)
            if rank > key:
                key, result = rank, Decision(net, job)
        return result

    def benchmarks(self, state):
        """Compare committing in advance with a bound that knows every future result."""
        done = dict(state).keys()
        pending = [j for j in self.jobs if j not in done]
        worlds = [(answers, w) for answers, w in self.worlds if state <= answers.items()]
        hindsight = [0] * len(worlds)
        best, bundle = 0, ()
        for size in range(1, len(pending) + 1):
            for subset in combinations(pending, size):
                selected = done | set(subset)
                if min(self.remaining(selected).values()) < 0:
                    continue
                if any(not set(self.jobs[j]["after"]) <= selected for j in subset):
                    continue
                debit = self.credit(state) + sum(self.charge[j] for j in subset)
                total = 0
                for i, (answers, w) in enumerate(worlds):
                    net = self.credit(state | {(j, answers[j]) for j in subset}) - debit
                    total += net * w
                    hindsight[i] = max(hindsight[i], net)
                if total > best:
                    best, bundle = total, subset
        oracle = sum(x * w for x, (_, w) in zip(hindsight, worlds))
        return bundle, Fraction(best, self.mass(state)), Fraction(oracle, self.mass(state))

    def tree(self, state):
        pick = self.best(state)
        if pick.job is None:
            return None
        return {
            "job": pick.job,
            "net": pick.net,
            "answers": {
                label: {"p": prob, "then": self.tree(child)}
                for label, prob, child in self.branches(state, pick.job)
            },
        }

    def report(self, state=frozenset()):
        choice = self.best(state)
        bundle, fixed, bound = self.benchmarks(state)
        greedy = self.best(state, None, "greedy")
        assert max(greedy.net, fixed) <= choice.net <= bound
        options = {}
        for job in self.available(state):
            now, net = self.evaluate(state, job)
            options[job] = {
                "immediate": now,
                "then_best": net,
                "loss_first": choice.net - net,
                "loss_if_removed": choice.net - self.best(state, job).net,
            }
        return {
            "remaining": self.remaining(dict(state)),
            "next": choice.job,
            "expected_net": choice.net,
            "options": options,
            "fixed": bundle,
            "fixed_net": fixed,
            "greedy_net": greedy.net,
            "perfect_information": bound,
            "policy": self.tree(state),
        }


def result(spec, observations, values, belief):
    model = Round(spec, values, belief)
    state = frozenset()
    for item in observations:
        job, sep, label = item.partition("=")
        require(sep, "use job=outcome for each observation")
        state = model.observe(state, job, label)
    return model.report(state)


def show(values, belief, report):
    print(values, belief, "| next", report["next"] or "stop", "| remaining", report["remaining"])
    print("   job           now    then best   loss first   loss if removed")
    for job, row in report["options"].items():
        print(f"   {job:<11}", " ".join(f"{float(v):10.3f}" for v in row.values()))
    print("   fixed", "+".join(report["fixed"]) or "stop")
    for key in ("expected_net", "fixed_net", "greedy_net", "perfect_information"):
        print(f"   {key:<22}{float(report[key]):.3f}")


def main():
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("spec", type=Path)
    cli.add_argument("observations", nargs="*")
    cli.add_argument("--minutes", type=int, help="vary the time limit for a sensitivity check")
    cli.add_argument("--values", default="working")
    cli.add_argument("--belief", default="base")
    cli.add_argument("--all", action="store_true", help="run all values and forecasts")
    cli.add_argument(
        "--json", action="store_true", help="include contingent policy and exact ratios"
    )
    args = cli.parse_args()
    try:
        spec = json.loads(args.spec.read_text(encoding="utf-8"))
        if args.minutes is not None:
            spec["limits"]["minutes"] = args.minutes
        pairs = (
            product(spec["values"], validate(spec)[1]) if args.all else [(args.values, args.belief)]
        )
        rows = [
            dict(values=v, belief=b, result=result(spec, args.observations, v, b)) for v, b in pairs
        ]
        if args.json:
            print(json.dumps(rows, default=str, indent=2))
        else:
            for row in rows:
                show(row["values"], row["belief"], row["result"])
    except (OSError, KeyError, AttributeError, TypeError, ValueError) as err:
        cli.error(str(err))


if __name__ == "__main__":
    main()
