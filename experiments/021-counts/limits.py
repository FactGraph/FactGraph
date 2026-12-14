"""Exact (k, j) query-limit classification and witnesses for arbitrary draft sets."""

import argparse
from itertools import combinations, product
import json

from menu import DOMAINS, MENU as COHERENT_MENU, SLOTS

FULL_MENU = tuple(product(*DOMAINS.values()))

M2 = ("mandated", "omitted")
V2 = ("included", "omitted")
D2 = ("Day 30", "Day 60")


def is_guaranteed(k, j, coherent=True):
    """Return whether (k, j) guarantees deciding S1 & S2 & S3 & S4 != empty."""
    if not (0 <= k <= len(SLOTS) and 0 <= j <= len(SLOTS)):
        raise ValueError("k and j must lie in 0..5")
    if coherent:
        return k >= 4 or j == 5 or (k == 3 and j == 4)
    return k == 5 or j == 5


def count_replies(texts, k):
    """Exact count replies for every slot subset of size 0..k."""
    replies = {}
    for size in range(k + 1):
        for cols in combinations(range(len(SLOTS)), size):
            counts = {}
            for draft in texts:
                key = tuple(draft[c] for c in cols)
                counts[key] = counts.get(key, 0) + 1
            replies[cols] = counts
    return replies


def existence_replies(texts, j):
    """Exact existence replies for every slot subset of size 0..j."""
    replies = {}
    for size in range(j + 1):
        for cols in combinations(range(len(SLOTS)), size):
            replies[cols] = frozenset(
                tuple(draft[c] for c in cols) for draft in texts
            )
    return replies


def recover_at_4_0(texts):
    """Reconstruct any coherent set S from all four-slot counts."""
    counts = count_replies(texts, 4)
    c_mqvd = counts[(0, 1, 3, 4)]
    c_mrvd = counts[(0, 2, 3, 4)]
    recovered = set()
    for m, v, d in product(DOMAINS["M"], DOMAINS["V"], DOMAINS["D"]):
        has_00 = c_mqvd.get((m, "omitted", v, d), 0)
        has_11 = c_mrvd.get((m, "included", v, d), 0)
        has_10 = c_mqvd.get((m, "included", v, d), 0) - has_11
        if has_00:
            recovered.add((m, "omitted", "omitted", v, d))
        if has_10:
            recovered.add((m, "included", "omitted", v, d))
        if has_11:
            recovered.add((m, "included", "included", v, d))
    return recovered


def recover_at_3_4(texts):
    """Reconstruct any coherent set S from three-slot counts and four-slot yes/no replies."""
    c_mvd = count_replies(texts, 3)[(0, 3, 4)]
    exists = existence_replies(texts, 4)
    e_mqvd = exists[(0, 1, 3, 4)]
    e_mrvd = exists[(0, 2, 3, 4)]
    recovered = set()
    for m, v, d in product(DOMAINS["M"], DOMAINS["V"], DOMAINS["D"]):
        has_00 = 1 if (m, "omitted", v, d) in e_mqvd else 0
        has_11 = 1 if (m, "included", v, d) in e_mrvd else 0
        has_10 = c_mvd.get((m, v, d), 0) - has_00 - has_11
        if has_00:
            recovered.add((m, "omitted", "omitted", v, d))
        if has_10:
            recovered.add((m, "included", "omitted", v, d))
        if has_11:
            recovered.add((m, "included", "included", v, d))
    return recovered


def recover_at_0_5(texts):
    """Reconstruct any set S using j = 5 existence replies."""
    return set(existence_replies(texts, 5)[(0, 1, 2, 3, 4)])


def witness_3_3():
    """8-vs-8 parity subcube on the 54 coherent drafts matching all (3, 3) replies."""
    qr2 = (("omitted", "omitted"), ("included", "included"))
    even, odd = set(), set()
    for im, m in enumerate(M2):
        for ip, (q, r) in enumerate(qr2):
            for iv, v in enumerate(V2):
                for id_, d in enumerate(D2):
                    draft = (m, q, r, v, d)
                    (even if (im + ip + iv + id_) % 2 == 0 else odd).add(draft)
    target = ("mandated", "omitted", "omitted", "included", "Day 30")
    others = ({target}, {target}, {target})
    return even, odd, others, target


def witness_2_4():
    """20-vs-20 shadowed parity cube on the 54 coherent drafts matching (2, 4)."""
    base, even, odd = set(), set(), set()
    for im, m in enumerate(M2):
        for iv, v in enumerate(V2):
            for id_, d in enumerate(D2):
                base.add((m, "omitted", "omitted", v, d))
                base.add((m, "included", "included", v, d))
                t10 = (m, "included", "omitted", v, d)
                (even if (im + iv + id_) % 2 == 0 else odd).add(t10)
    target = ("mandated", "included", "omitted", "included", "Day 30")
    others = ({target}, {target}, {target})
    return base | even, base | odd, others, target


def witness_4_4_unconstrained():
    """16-vs-16 5-slot parity hypercube on all 72 drafts matching (4, 4)."""
    q2 = ("included", "omitted")
    r2 = ("included", "omitted")
    even, odd = set(), set()
    for im, m in enumerate(M2):
        for iq, q in enumerate(q2):
            for ir, r in enumerate(r2):
                for iv, v in enumerate(V2):
                    for id_, d in enumerate(D2):
                        draft = (m, q, r, v, d)
                        parity = (im + iq + ir + iv + id_) % 2
                        (even if parity == 0 else odd).add(draft)
    target = ("mandated", "included", "included", "included", "Day 30")
    others = ({target}, {target}, {target})
    return even, odd, others, target


def verify_witness(s1_yes, s1_no, others, target, k, j, separators):
    """Check equal (k, j) replies, opposite 4-party intersections, and separators."""
    same_counts = count_replies(s1_yes, k) == count_replies(s1_no, k)
    same_exists = existence_replies(s1_yes, j) == existence_replies(s1_no, j)
    common_yes = set.intersection(s1_yes, *others)
    common_no = set.intersection(s1_no, *others)
    sep_results = {}
    for sk, sj in separators:
        diff = (
            count_replies(s1_yes, sk) != count_replies(s1_no, sk)
            or existence_replies(s1_yes, sj) != existence_replies(s1_no, sj)
        )
        sep_results[f"({sk},{sj})"] = diff
    return {
        "sizes": [len(s1_yes), len(s1_no)],
        "indistinguishable_at": [k, j],
        "same_counts": same_counts,
        "same_existence": same_exists,
        "common_yes_count": len(common_yes),
        "common_no_count": len(common_no),
        "target_in_yes_only": common_yes == {target} and not common_no,
        "separated_at": sep_results,
    }


def verify_local_recoveries():
    """All eight membership patterns in every block of three drafts.

    Both formulas operate separately inside one (M, V, D) block at a time.
    """
    for m, v, d in product(DOMAINS["M"], DOMAINS["V"], DOMAINS["D"]):
        block = [row for row in COHERENT_MENU if (row[0], row[3], row[4]) == (m, v, d)]
        if len(block) != 3:
            return False
        for flags in product((False, True), repeat=3):
            subset = {t for t, flag in zip(block, flags) if flag}
            if any(f(subset) != subset for f in (recover_at_4_0, recover_at_3_4, recover_at_0_5)):
                return False
    return True


def summary():
    """Build the full classification, recovery, and witness report."""
    w33 = witness_3_3()
    w24 = witness_2_4()
    w44 = witness_4_4_unconstrained()
    coherent_grid = {
        f"({k},{j})": is_guaranteed(k, j, coherent=True)
        for k in range(6)
        for j in range(6)
    }
    full_grid = {
        f"({k},{j})": is_guaranteed(k, j, coherent=False)
        for k in range(6)
        for j in range(6)
    }
    return {
        "coherent_menu_size": len(COHERENT_MENU),
        "full_menu_size": len(FULL_MENU),
        "coherent_yes_count": sum(coherent_grid.values()),
        "full_yes_count": sum(full_grid.values()),
        "coherent_guaranteed": coherent_grid,
        "full_guaranteed": full_grid,
        "local_recoveries_ok": verify_local_recoveries(),
        "witnesses": {
            "coherent_3_3": verify_witness(*w33, 3, 3, [(3, 4), (4, 0)]),
            "coherent_2_4": verify_witness(*w24, 2, 4, [(3, 4), (2, 5)]),
            "unconstrained_4_4": verify_witness(*w44, 4, 4, [(5, 0), (0, 5)]),
        },
    }


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--json", action="store_true")
    args = parser.parse_args()
    report = summary()
    if args.json:
        print(json.dumps(report, indent=2))
        return
    print("Can every set of replies decide whether a common draft exists?")
    print("Rows give the number of slots fixed in counts. Columns give the number in yes/no questions.")
    print("k / j   0   1   2   3   4   5")
    for k in range(6):
        cells = " ".join("yes" if is_guaranteed(k, j) else " no" for j in range(6))
        print(f"  {k}    {cells}")
    for name, info in report["witnesses"].items():
        if not (info["same_counts"] and info["same_existence"]
                and info["target_in_yes_only"] and all(info["separated_at"].values())):
            raise ValueError(f"failed witness {name}")
        print(f"{name}    Same replies, one common draft in the first case and none in the second")
    if not report["local_recoveries_ok"]:
        raise ValueError("failed reconstruction")
    print("Reconstructed all 8 patterns for each of the 18 blocks of drafts.")


if __name__ == "__main__":
    main()
