"""Round 27. Which active arguments can we hide for b further withdrawals?

Use immutable sets of *names*. One name withdrawn from several arguments
affects all of them. These calculations don't change a source graph.
"""
import argparse
from collections import Counter
from hashlib import sha256
from itertools import combinations
import json
import os
from pathlib import Path
from statistics import median
import subprocess
import sys
from tempfile import TemporaryDirectory
from time import perf_counter

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
RUNNER = os.getenv("FACTGRAPH_REHEARSAL_GRAPH", ROOT / "target/release/examples/rehearsal_graph")
EMPTY = frozenset()


def through(items, b):
    for n in range(b + 1):
        yield from combinations(items, n)


def leaves(family):
    return EMPTY.union(*family)


def holds(family, lost):
    for reason in family:
        if reason.isdisjoint(lost):
            return True
    return False


def cuts(family, b):
    """Return the minimal ways to kill support, through order b = 1 or 2.

    None means there was no support to begin with. An empty pair of sets
    means support exists and no allowed withdrawal can remove it.
    """
    assert b in (1, 2)
    if not family:
        return None
    common = frozenset.intersection(*family)
    pairs = set()
    if b == 2:
        # A pair must meet the first reason. Its other member is common
        # to all reasons still standing. Neither alone may suffice.
        for x in family[0] - common:
            rest = [s for s in family if x not in s]
            for y in frozenset.intersection(*rest) - common:
                pairs.add(frozenset((x, y)))
    return common, pairs


def lookup(index, lost):
    return index is not None and index[0].isdisjoint(lost) and lost not in index[1]


def greedy(family, b):
    """Try to drop each reason in order. Equal minimal cuts suffice."""
    goal = cuts(family, b)
    kept = list(dict.fromkeys(family))
    for reason in tuple(kept):
        trial = [s for s in kept if s != reason]
        if cuts(trial, b) == goal:
            kept = trial
    return tuple(kept)


def tests(family, b):
    return tuple(frozenset(t) for t in through(sorted(leaves(family)), b))


def check(family, b):
    """Exhaustive oracle, independent of the cuts shortcut."""
    assert all(not x <= y for i, x in enumerate(family)
               for j, y in enumerate(family) if i != j)
    queries = tests(family, b)
    truth = [holds(family, t) for t in queries]
    index = cuts(family, b)
    assert [lookup(index, t) for t in queries] == truth

    def matches(f):
        return all(holds(f, t) == bit for t, bit in zip(queries, truth))

    shortest = next(f for f in through(family, len(family)) if matches(f))
    forward = greedy(family, b)
    reverse = greedy(family[::-1], b)
    for kept in (forward, reverse):
        assert matches(kept)
        assert all(not matches(tuple(s for s in kept if s != r)) for r in kept)
    return shortest, forward, reverse


def status(family, opposite, lost):
    return (("open", "refuted"), ("supported", "contested"))[
        holds(family, lost)][holds(opposite, lost)]


def run(path, *args):
    return json.loads(subprocess.check_output([RUNNER, path, *args], text=True))


def models(work):
    """Thirteen records and four separate interpretations of a template."""
    sys.path.insert(0, str(ROOT / "experiments/007-reports"))
    import replay
    for line in (HERE / "graphs.sha256").read_text().splitlines():
        digest, name = line.split(maxsplit=1)
        path = ROOT / name
        if sha256(path.read_bytes()).hexdigest() != digest:
            raise ValueError(f"{name} changed since 207eb4f. Use the round 27 checkout.")
        if path.name == "reports.graph":
            for key in replay.CHOICES:
                variant = work / (key + ".graph")
                variant.write_text(replay.materialize(key), encoding="utf8")
                yield key, variant, True
        else:
            yield path.stem, path, False


def active(doc):
    claims = [c for c in doc["snapshot"]["claims"] if c["kind"] == "claim"]
    full = {c["name"]: tuple(map(frozenset, c["support"])) for c in claims}
    opp = doc["opposites"]
    assert len(full) == len(claims) and opp.keys() <= full.keys()
    for c in claims:
        name = c["name"]
        assert status(full[name], full.get(opp.get(name), ()), EMPTY) == c["status"]
    return full


def flatten(doc, selected):
    """Keep the declared active leaves even if no remaining route uses one."""
    lines = [l["kind"] + " | " + l["name"] for l in doc["snapshot"]["leaves"] if l["in"]]
    lines.extend("claim | " + name for name in selected)
    for name, family in selected.items():
        for s in family:
            assert s  # No unconditional support lines in this corpus.
            lines.append("support | " + name + " | " + " ; ".join(sorted(s)))
    for i, (x, y) in enumerate(doc["opposites"].items()):
        if x < y:
            lines.append(f"oppose | Pair {i} | {x} | {y}")
    return "\n".join(lines) + "\n"


def compare(path, flat, doc, original, selected, b):
    """Use the existing Rust engine on the original file and the reduced one.

    Check the shortest distinguishing withdrawal on either side against
    direct enumeration. The engine computes differences at *all* orders.
    """
    flat.write_text(flatten(doc, selected), encoding="utf8")
    flags = [a for x in doc["snapshot"]["view"] for a in ("--grant", x)]
    flags.extend(a for x in doc["snapshot"]["leaves"] if x["in"]
                 for a in ("--vary", x["name"]))
    hist = Counter()
    for name in original:
        opp = doc["opposites"].get(name)
        before = original[name], original.get(opp, ())
        after = selected[name], selected.get(opp, ())
        diff = run(path, "--compare", flat, name, *flags, "--json")
        assert diff["before"] == diff["after"] == status(*before, EMPTY)
        first = min((len(c["without"]) for c in diff["differences"]), default=None)
        for c in diff["differences"]:
            lost = frozenset(c["without"])
            assert c["before"] == status(*before, lost)
            assert c["after"] == status(*after, lost)
            assert c["before"] != c["after"] and c["survives"] == "before"
        if before == after:
            assert first is None
        else:
            # A discarded minimal reason will matter if all other leaves go.
            names = sorted(leaves(before[0] + before[1]))
            expected = next(len(t) for t in through(names, len(names))
                            if status(*before, t) != status(*after, t))
            assert expected == first and first > b, (name, first)
            hist[first] += 1
    return hist


def necessary(family, lost):
    alive = [s for s in family if s.isdisjoint(lost)]
    if not alive:
        return None
    return frozenset.intersection(*alive)


def challenge(family, selected, b):
    """Follow-up after the main test. One side at a time, counting empty lists."""
    total = Counter()
    for lost in tests(family, b):
        total["questions", b] += 1
        full = necessary(family, lost)
        shown = necessary(selected, lost)
        assert (full is None) == (shown is None)
        if full is None:
            continue
        total["alive", b] += 1
        assert full <= shown
        total["false", b] += int(full != shown)
        total["extra", b] += len(shown - full)
        # Only one witness supplies the candidates. Test each against the
        # complete list under the original withdrawals, never a trimmed copy.
        witness = next(s for s in family if s.isdisjoint(lost))
        assert {x for x in witness if not holds(family, lost | {x})} == full
    return total


def controls():
    def reasons(*args):
        return tuple(map(frozenset, args))

    # Discard BC and removing A is suddenly decisive.
    triangle = reasons("AB", "AC", "BC")
    assert len(check(triangle, 1)[0]) == 3
    assert greedy(triangle + triangle, 1) == triangle
    assert holds(triangle, {"A"}) and not holds(triangle[:-1], {"A"})
    # An inclusion-minimal family need not have minimum size.
    trap = reasons("DE") + triangle
    assert tuple(map(len, check(trap, 1))) == (2, 3, 2)

    four = reasons("A", "B", "C", "D")
    keep, _, _ = check(four, 2)
    assert keep == four[:-1]
    assert holds(four, {"A", "B", "C"}) and not holds(keep, {"A", "B", "C"})
    assert not holds((), EMPTY) and holds((EMPTY,), {"A"})
    for family in ((), (EMPTY,), four, triangle, trap):
        for b in (1, 2):
            check(family, b)

    # Sharp examples for four premises per argument. The two maxima need
    # different lists. For each reason the two missing core names isolate it.
    all_four = tuple(map(frozenset, combinations(range(6), 4)))
    core = frozenset(range(4))
    teams = tuple((core - frozenset(pair)) | {2*i+4, 2*i+5}
                  for i, pair in enumerate(combinations(core, 2)))
    for family, n, d in ((all_four, 15, 6), (teams, 6, 16)):
        assert len(family) == n and len(leaves(family)) == d
        assert all(len(s) == 4 for s in family)
        assert greedy(family, 2) == family
        for i, s in enumerate(family):
            assert any(holds(family, t) and not holds(family[:i]+family[i+1:], t)
                       for t in tests(family, 2))

    # The six minimal contradictions in experiments/035-rail/tolerance.md.
    train = reasons("2345", "1367", "1289", "1235", "1237", "1239")
    for b in (1, 2):
        assert all(set(f) == set(train[:3]) for f in check(train, b))

    def repairs(f):
        minimal = []
        for lost in tests(f, 9):
            if not holds(f, lost) and not any(t <= lost for t in minimal):
                minimal.append(lost)
        return set(minimal)

    true, apparent = repairs(train), repairs(train[:3])
    assert len(true) == 10 and true < apparent and len(apparent) == 17
    assert [t for t in true if len(t) != 2] == [frozenset("579")]
    assert frozenset("468") in apparent - true
    assert all(len(t) == 3 for t in apparent - true)


def van(path, doc, full, reduced):
    early = "The van arrived before the bell"
    late = doc["opposites"][early]
    guard = "The guard identified the right van"
    reports = leaves(reduced[early]) - {guard}
    assert len(reports) == 2
    # Replay actual withdrawals, including the clock and the shared guard.
    for lost, want, shorter in [
            ({guard}, "refuted", "refuted"),
            ({"The log uses UTC"}, "supported", "supported"),
            (reports, "contested", "refuted")]:
        flags = [a for x in sorted(lost) for a in ("--without", x)]
        replay = run(path, *flags, "--reading-json")
        assert next(c for c in replay["snapshot"]["claims"] if c["name"] == early)["status"] == want
        assert status(full[early], full[late], lost) == want
        assert status(reduced[early], reduced[late], lost) == shorter


def timed(fn):
    """Median milliseconds for one pass. Repeat very short jobs in batches."""
    fn()
    times = []
    for _ in range(9):
        start = perf_counter()
        for _ in range(50):
            fn()
        times.append((perf_counter() - start) * 1000 / 50)
    return median(times)


def timings(rows, b):
    # Each claim gets the same questions for both sides, even after pruning.
    fs = [f for f, _, _ in rows]
    def shrink():
        return [greedy(f, b) for f in fs]

    def prepare():
        return [cuts(f, b) for f in fs]

    def verify():
        return [check(f, b) for f in fs]

    def evaluate(fn, lists):
        return [(fn(lists[i], t), j is not None and fn(lists[j], t))
                for i, (_, j, local) in enumerate(rows) for t in local]

    reduced, summary = shrink(), prepare()
    probes = [lambda: evaluate(holds, fs), lambda: evaluate(holds, reduced),
              lambda: evaluate(lookup, summary)]
    assert probes[0]() == probes[1]() == probes[2]()
    print(f"b={b}, {len(probes[0]())} status queries. Milliseconds per pass")
    for label, fn in zip(("shrink", "prepare cuts", "exhaustive check", "full", "short", "lookup"),
                         [shrink, prepare, verify] + probes):
        print(f"  {label:16} {timed(fn):.4f}")


def study(work, detail, bench):
    controls()
    buckets = {1: [], 2: []}
    distances = {1: Counter(), 2: Counter()}
    count = Counter()
    compare_time = 0
    print("record        claims empty reasons  b1  b2  leaves  b1  b2")
    for label, path, template in models(work):
        doc = run(path, "--reading-json")
        full = active(doc)
        by_name = {k: i for i, k in enumerate(full)}
        row = Counter(claims=len(full), empty=sum(not f for f in full.values()),
                      reasons=sum(map(len, full.values())),
                      leaves=sum(len(leaves(f)) for f in full.values()))
        for b, rows in buckets.items():
            short = {}
            offset = len(rows)
            for name, family in full.items():
                best, keep, reverse = check(family, b)
                short[name] = keep
                assert len(keep) == len(best) == len(reverse), name
                row[b] += len(keep)
                row["L", b] += len(leaves(keep))
                row["edited", b] += len(keep) != len(family)
                row["order", b] += set(keep) != set(reverse)
                if detail and len(keep) < len(family):
                    print(f"  b={b} {name}")
                    for s in family:
                        print("   ", "+" if s in keep else "-", " / ".join(sorted(s)))
                if not template:
                    row.update(challenge(family, keep, b))
                    other = doc["opposites"].get(name)
                    opposite = offset + by_name[other] if other else None
                    rows.append((family, opposite, tests(family + full.get(other, ()), b)))
            if label == "depot" and b == 1:
                van(path, doc, full, short)
            start = perf_counter()
            changes = compare(path, work / "flat.graph", doc, full, short, b)
            compare_time += perf_counter() - start
            if template:
                assert not changes
            else:
                distances[b].update(changes)
        if not template:
            count.update(row)
        display(("  " if template else "") + label, row)
    display("13 records", count)
    for b in (1, 2):
        print(f"b={b}: changed {count['edited', b]} lists. Reversing the order changed "
              f"{count['order', b]} selections. First differences by size: {dict(distances[b])}")
        scores = tuple(count[x,b] for x in ("questions", "alive", "false", "extra"))
        print("  single-side questions, live, misleading answers, extra names:", scores)
        assert scores == {1: (556, 188, 18, 18), 2: (1594, 253, 3, 3)}[b]
    assert [count[x] for x in ("claims", "empty", "reasons", 1, 2)] == [129, 26, 138, 128, 137]
    assert distances == {1: {2: 9}, 2: {3: 1}}
    if bench:
        print(f"All Rust comparisons, including startup and template variants: {compare_time:.3f} s")
        for b, rows in buckets.items():
            timings(rows, b)


def display(label, row):
    print(f"{label:13} {row['claims']:5} {row['empty']:5} {row['reasons']:7}"
          f" {row[1]:3} {row[2]:3} {row['leaves']:7} {row['L',1]:3} {row['L',2]:3}")


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Run with assertions on.")
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--detail", action="store_true", help="print each changed list")
    parser.add_argument("--time", action="store_true", help="also run the timing comparison")
    args = parser.parse_args()
    with TemporaryDirectory() as directory:
        study(Path(directory), args.detail, args.time)
