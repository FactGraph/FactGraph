#!/usr/bin/env python3
"""Trial of read-only Graph::missing on the 011 UDHR Article 13(2) readings.

Uses the exact same textual readings, rules, and invented cases as readings.py
(no new rules added; no legal conclusions). Runs FactGraph's compiled Rust
`examples/rehearsal_graph --missing --json` binary and cross-checks every field
against an independent brute-force Python evaluator built on `readings.eval_python`.

An addition states only what premises would give support if they stood in the
given view. It makes no claim that an uncollected observation can be obtained
or will turn out that way, or that any listed assumption ought to be accepted.
"""

from __future__ import annotations

import argparse
import json
import subprocess
import sys
import tempfile
from pathlib import Path
from typing import Iterable

DIR = Path(__file__).resolve().parent
if str(DIR) not in sys.path:
    sys.path.insert(0, str(DIR))

import readings as r  # noqa: E402

POTENTIAL_DIRECT_RECORDS: tuple[str, ...] = (
    r.OBS_NAT_UNDISPUTED,
    r.OBS_NAT_NONE,
    r.OBS_HOME_LIFELONG,
    r.OBS_HOME_BRIEF_VISIT,
    r.OBS_HOME_NEVER_VISITED,
    r.OBS_PRIOR_PRESENCE,
    r.OBS_NO_PRIOR_PRESENCE,
)

POTENTIAL_REGISTRY_RECORDS: tuple[str, ...] = (
    r.OBS_REG_A_NAT,
    r.OBS_REG_B_NO_NAT,
    r.OBS_HOME_LIFELONG,
    r.OBS_HOME_BRIEF_VISIT,
    r.OBS_HOME_NEVER_VISITED,
    r.OBS_PRIOR_PRESENCE,
    r.OBS_NO_PRIOR_PRESENCE,
)

S5_SUBWARRANTS: list[str] = [
    r.W_REVOCATION_IGNORED,
    r.W_REGISTRY_CONTROLS,
    r.W_FOUR_YR_ENOUGH,
    r.W_FOUR_YR_NOT_ENOUGH,
]


def build_s4_potential_direct() -> tuple[r.GraphSpec, list[str]]:
    """S4 Nadia with both positive and negative existing direct record types declared and retracted."""
    spec = r.build_scenario("S4_nadia", extra_facts=POTENTIAL_DIRECT_RECORDS)
    return spec, list(POTENTIAL_DIRECT_RECORDS)


def build_s4_potential_registries() -> tuple[r.GraphSpec, list[str]]:
    """S4 Nadia separating registry report content from reliability warrants (all retracted)."""
    spec = r.build_scenario("S4_nadia", extra_facts=POTENTIAL_REGISTRY_RECORDS)
    return spec, list(POTENTIAL_REGISTRY_RECORDS)


# ---------------------------------------------------------------------------
# Rust --missing bridge caller
# ---------------------------------------------------------------------------


def eval_missing_rust(
    spec: r.GraphSpec,
    view: list[str],
    target: str,
    allowed: list[str],
    retracted: Iterable[str] = (),
    runner: Path | None = None,
    graph_file: Path | None = None,
) -> dict[str, object]:
    """Call `rehearsal_graph FILE [--without ...] --missing TARGET [--allow ...] --json`."""
    exe = r.resolve_rust_runner(runner)
    if not exe.exists():
        raise FileNotFoundError(
            f"Compiled rehearsal_graph binary not found at {exe}. "
            f"Build it with `cargo build --locked --example rehearsal_graph`."
        )
    all_assumptions = spec.assumption_names()
    retracted_list = list(retracted)
    without = [a for a in all_assumptions if a not in view] + retracted_list

    def _run(path: Path) -> str:
        cmd = [str(exe), str(path)]
        for item in without:
            cmd.extend(["--without", item])
        cmd.extend(["--missing", target])
        for item in allowed:
            cmd.extend(["--allow", item])
        cmd.append("--json")
        proc = subprocess.run(cmd, capture_output=True, text=True)
        if proc.returncode != 0:
            raise ValueError(proc.stderr.strip() or f"rehearsal_graph exited {proc.returncode}")
        return proc.stdout

    if graph_file is not None:
        raw = _run(graph_file)
    else:
        with tempfile.TemporaryDirectory() as td:
            gf = Path(td) / "case.graph"
            gf.write_text(spec.to_graph_text(), encoding="utf-8")
            raw = _run(gf)
    return json.loads(raw)


# ---------------------------------------------------------------------------
# Independent brute-force Python evaluator using `readings.eval_python`
# ---------------------------------------------------------------------------


def _graph_structure(spec: r.GraphSpec) -> dict[str, object]:
    """Extract declaration order, kinds, rules, opposites, and raw labels."""
    obs_list = [n for n, _ in spec.observations]
    asm_list = [n for n, _ in spec.assumptions]
    obs_set = set(obs_list)
    asm_set = set(asm_list)
    leaf_order = obs_list + asm_list
    leaf_index = {n: i for i, n in enumerate(leaf_order)}

    kinds: dict[str, str] = {}
    why: dict[str, list[list[str]]] = {}
    opposite: dict[str, str] = {}
    conflicts: list[str] = []

    for n in obs_list:
        kinds[n] = "observation"
    for n in asm_list:
        kinds[n] = "assumption"
    for n in spec.claims:
        kinds[n] = "claim"
        why[n] = []
    for n in spec.tasks:
        kinds[n] = "task"
        why[n] = []
    for name, a, b in spec.opposes:
        kinds[name] = "conflict"
        why[name] = [[a, b]]
        opposite[a] = b
        opposite[b] = a
        conflicts.append(name)
    for name, members in spec.conflicts:
        kinds[name] = "conflict"
        why[name] = [list(members)]
        conflicts.append(name)
    for tgt, ants in spec.supports:
        why[tgt].append(list(ants))

    # Grounded minimal leaf sets per node (for `declared`, `routes`, and per-conflict labels).
    labels: dict[str, list[frozenset[str]]] = {
        n: ([frozenset([n])] if kinds[n] in ("observation", "assumption") else [])
        for n in kinds
    }
    changed = True
    while changed:
        changed = False
        for n, clauses in why.items():
            all_sets: list[frozenset[str]] = []
            for ants in clauses:
                prod: list[frozenset[str]] = [frozenset()]
                for a in ants:
                    if not labels[a]:
                        prod = []
                        break
                    prod = r._minimal(x | y for x in prod for y in labels[a])
                all_sets.extend(prod)
            nxt = r._minimal(all_sets)
            if nxt != labels[n]:
                labels[n] = nxt
                changed = True

    return {
        "obs_list": obs_list,
        "asm_list": asm_list,
        "obs_set": obs_set,
        "asm_set": asm_set,
        "leaf_order": leaf_order,
        "leaf_index": leaf_index,
        "kinds": kinds,
        "why": why,
        "opposite": opposite,
        "conflicts": conflicts,
        "labels": labels,
    }


def _chain_without(
    world: set[str],
    why: dict[str, list[list[str]]],
    off: set[str],
) -> set[str]:
    """Independent forward chaining over justifications with `off` blocked."""
    on = set(world)
    grew = True
    while grew:
        grew = False
        for node, clauses in why.items():
            if node in on or node in off:
                continue
            if any(all(a in on for a in ants) for ants in clauses):
                on.add(node)
                grew = True
    return on


def _bruteforce_minimal_additions(
    spec: r.GraphSpec,
    view: list[str],
    retracted_set: set[str],
    side_claim: str,
    missing_pool: list[str],
    asm_set: set[str],
) -> list[frozenset[str]]:
    """Find all inclusion-minimal subsets of `missing_pool` making `side_claim` hold.

    Uses `readings.eval_python` directly as a black-box oracle (no label-difference
    algebra). Uses monotonicity first to short-circuit unreachable claims, then
    enumerates subsets in increasing cardinality while pruning supersets of
    already-found minimal sets.
    """
    if not missing_pool:
        return []

    def _holds_with(added: Iterable[str]) -> bool:
        added_set = set(added)
        new_view = list(view) + [x for x in missing_pool if x in added_set and x in asm_set]
        new_ret = retracted_set - (added_set - asm_set)
        res = r.eval_python(spec, new_view, new_ret)
        return bool(res["supports"][side_claim])

    # Monotonicity check: if adding every allowed missing leaf does not support side_claim,
    # no subset can.
    if not _holds_with(missing_pool):
        return []

    minimal_found: list[frozenset[str]] = []

    def _gen_subsets(k: int, start: int, current: list[str], cur_set: frozenset[str]) -> Iterable[frozenset[str]]:
        # Prune any branch that already contains a strictly smaller minimal set.
        if any(m.issubset(cur_set) for m in minimal_found):
            return
        if len(current) == k:
            yield cur_set
            return
        remaining_needed = k - len(current)
        limit = len(missing_pool) - remaining_needed + 1
        for i in range(start, limit):
            item = missing_pool[i]
            current.append(item)
            yield from _gen_subsets(k, i + 1, current, cur_set | {item})
            current.pop()

    for k in range(1, len(missing_pool) + 1):
        # Also short-circuit if the remaining elements cannot avoid all found minimal sets.
        any_candidate = False
        for cand in _gen_subsets(k, 0, [], frozenset()):
            any_candidate = True
            if _holds_with(cand):
                minimal_found.append(cand)
        if not any_candidate:
            break

    return minimal_found


def eval_missing_bruteforce(
    spec: r.GraphSpec,
    view: list[str],
    target: str,
    allowed: list[str],
    retracted: Iterable[str] = (),
) -> dict[str, object]:
    """Independent brute-force Python implementation of `Graph::missing`."""
    st = _graph_structure(spec)
    kinds: dict[str, str] = st["kinds"]  # type: ignore[assignment]
    obs_set: set[str] = st["obs_set"]  # type: ignore[assignment]
    asm_set: set[str] = st["asm_set"]  # type: ignore[assignment]
    leaf_index: dict[str, int] = st["leaf_index"]  # type: ignore[assignment]
    why: dict[str, list[list[str]]] = st["why"]  # type: ignore[assignment]
    opposite: dict[str, str] = st["opposite"]  # type: ignore[assignment]
    conflict_nodes: list[str] = st["conflicts"]  # type: ignore[assignment]
    labels: dict[str, list[frozenset[str]]] = st["labels"]  # type: ignore[assignment]

    if target not in kinds:
        raise ValueError(f"unknown node: {target}")
    if kinds[target] != "claim":
        raise ValueError(f"only a claim can be asked about: {target}")

    for a in view:
        if a not in kinds:
            raise ValueError(f"unknown node: {a}")
        if kinds[a] != "assumption":
            raise ValueError(f"a view lists assumptions only: {a}")

    retracted_set = set(retracted)
    for obs in retracted_set:
        if obs not in kinds:
            raise ValueError(f"unknown node: {obs}")
        if kinds[obs] != "observation":
            raise ValueError(f"only observations can be retracted: {obs}")

    for leaf in allowed:
        if leaf not in kinds:
            raise ValueError(f"unknown node: {leaf}")
        if kinds[leaf] not in ("observation", "assumption"):
            raise ValueError(f"only a leaf can be added: {leaf}")

    # Check if base view contradicts itself (assumption-only conflict stands when all obs retracted).
    asm_only_check = r.eval_python(spec, view, obs_set)
    if asm_only_check["nogoods"]:
        raise ValueError(f"view contradicts itself: {asm_only_check['nogoods'][0]}")

    base_standing = (obs_set - retracted_set) | set(view)
    base_eval = r.eval_python(spec, view, retracted_set)

    # Unique missing leaves from `allowed`, ordered in graph leaf declaration order.
    missing_pool = sorted(
        {x for x in allowed if x not in base_standing},
        key=lambda x: leaf_index[x],
    )

    # All conflict label sets (each conflict keeps its own minimal sets; not reduced across conflicts).
    all_clashes: list[frozenset[str]] = []
    for cname in conflict_nodes:
        all_clashes.extend(labels[cname])

    def _sort_leaves(s: Iterable[str]) -> list[str]:
        return sorted(s, key=lambda x: leaf_index[x])

    def _eval_side(side_claim: str) -> dict[str, object]:
        side_routes = labels[side_claim]
        holds = bool(base_eval["supports"][side_claim])
        if holds:
            return {
                "name": side_claim,
                "holds": True,
                "declared": len(side_routes),
                "additions": [],
                "contradictory": 0,
            }

        wanted = _bruteforce_minimal_additions(
            spec, view, retracted_set, side_claim, missing_pool, asm_set
        )
        wanted.sort(key=lambda s: (len(s), [leaf_index[x] for x in _sort_leaves(s)]))

        additions: list[dict[str, object]] = []
        contradictory = 0
        for added in wanted:
            added_asm = [x for x in _sort_leaves(added) if x in asm_set]
            added_obs = [x for x in _sort_leaves(added) if x in obs_set]
            new_view = list(dict.fromkeys(list(view) + added_asm))
            new_ret = retracted_set - set(added_obs)

            # Contradictory check via oracle: retract ALL observations so only pure-assumption
            # conflicts can stand.
            if r.eval_python(spec, new_view, obs_set)["nogoods"]:
                contradictory += 1
                continue

            world = base_standing | added
            after_eval = r.eval_python(spec, new_view, new_ret)
            target_status = str(after_eval["statuses"][target]).lower()

            completed = [route for route in side_routes if (route - base_standing) == added]
            routes_out = [_sort_leaves(route) for route in completed]

            # Active conflicts touching at least one completed route (deduped, not reduced across conflicts).
            touching = {
                frozenset(c)
                for c in all_clashes
                if c.issubset(world) and any(c & route for route in completed)
            }
            conflicts_out = sorted(
                [_sort_leaves(c) for c in touching],
                key=lambda lst: [leaf_index[x] for x in lst],
            )

            # Contested intermediate claims via forward chaining + backward walk over firing rules.
            lit = _chain_without(world, why, set())
            torn = [
                c
                for c in spec.claims
                if c != side_claim and c in lit and opposite.get(c) in lit
            ]
            seen: set[str] = {side_claim}
            queue = [side_claim]
            while queue:
                cur = queue.pop(0)
                for ants in why.get(cur, []):
                    if all(a in lit for a in ants):
                        for a in ants:
                            if a not in seen:
                                seen.add(a)
                                queue.append(a)
            disputed = [c for c in torn if c in seen]
            lit_clean = _chain_without(world, why, set(torn))
            avoids_contested_steps = side_claim in lit_clean

            additions.append(
                {
                    "observations": added_obs,
                    "assumptions": added_asm,
                    "routes": routes_out,
                    "status": target_status,
                    "conflicts": conflicts_out,
                    "disputed": disputed,
                    "avoids_contested_steps": avoids_contested_steps,
                }
            )

        return {
            "name": side_claim,
            "holds": False,
            "declared": len(side_routes),
            "additions": additions,
            "contradictory": contradictory,
        }

    opp_name = opposite.get(target)
    return {
        "view": list(view),
        "target": target,
        "allowed": list(allowed),
        "status": str(base_eval["statuses"][target]).lower(),
        "support": _eval_side(target),
        "opposite": _eval_side(opp_name) if opp_name is not None else None,
    }


def _normalize_side(side: dict[str, object] | None) -> dict[str, object] | None:
    if side is None:
        return None
    norm_adds = []
    for a in side["additions"]:  # type: ignore[index]
        norm_adds.append(
            {
                "observations": sorted(a["observations"]),
                "assumptions": sorted(a["assumptions"]),
                "routes": sorted(sorted(rt) for rt in a["routes"]),
                "status": a["status"],
                "conflicts": sorted(sorted(cf) for cf in a["conflicts"]),
                "disputed": sorted(a["disputed"]),
                "avoids_contested_steps": a["avoids_contested_steps"],
            }
        )
    norm_adds.sort(key=lambda a: (len(a["observations"]) + len(a["assumptions"]), a["observations"], a["assumptions"]))
    return {
        "name": side["name"],
        "holds": side["holds"],
        "declared": side["declared"],
        "additions": norm_adds,
        "contradictory": side["contradictory"],
    }


def assert_missing_parity(
    rust_res: dict[str, object],
    py_res: dict[str, object],
    context: str,
) -> None:
    """Assert exact agreement between Rust `Graph::missing` and brute-force Python."""
    assert set(rust_res["view"]) == set(py_res["view"]), f"view mismatch on {context}"  # type: ignore[arg-type]
    assert rust_res["target"] == py_res["target"], f"target mismatch on {context}"
    assert rust_res["allowed"] == py_res["allowed"], f"allowed mismatch on {context}"
    assert rust_res["status"] == py_res["status"], f"status mismatch on {context}"
    r_sup, p_sup = _normalize_side(rust_res["support"]), _normalize_side(py_res["support"])  # type: ignore[arg-type]
    r_opp, p_opp = _normalize_side(rust_res["opposite"]), _normalize_side(py_res["opposite"])  # type: ignore[arg-type]
    if r_sup != p_sup:
        raise AssertionError(f"support mismatch on {context}:\nRUST: {r_sup}\nPY:   {p_sup}")
    if r_opp != p_opp:
        raise AssertionError(f"opposite mismatch on {context}:\nRUST: {r_opp}\nPY:   {p_opp}")


# ---------------------------------------------------------------------------
# Pre-registered 011 trial suite (S4 V1 & V2, S5, S8, and S7 conflicts)
# ---------------------------------------------------------------------------


def run_open_trial(runner: Path | None = None) -> dict[str, object]:
    """Run all pre-registered Graph::missing probes with full brute-force parity."""
    exe = r.resolve_rust_runner(runner)
    r.load_verified_source()

    base_views = ("reading_n", "reading_t", "reading_h_strict")

    s4_v1 = r.build_scenario("S4_nadia")
    s4_v2a, s4_v2a_ret = build_s4_potential_direct()
    s4_v2b, s4_v2b_ret = build_s4_potential_registries()
    s5 = r.build_scenario("S5_tomas")
    s7 = r.build_scenario("S7_elena")
    s8 = r.build_scenario("S8_petra")

    results: list[dict[str, object]] = []
    checks = 0

    def _run_case(
        case_id: str,
        group: str,
        description: str,
        spec: r.GraphSpec,
        view_name: str,
        view: list[str],
        allowed_label: str,
        allowed: list[str],
        retracted: list[str],
        gf: Path,
    ) -> None:
        nonlocal checks
        rust_res = eval_missing_rust(spec, view, r.C_COVERS, allowed, retracted, runner=exe, graph_file=gf)
        py_res = eval_missing_bruteforce(spec, view, r.C_COVERS, allowed, retracted)
        assert_missing_parity(rust_res, py_res, case_id)
        checks += 1
        results.append(
            {
                "case_id": case_id,
                "group": group,
                "description": description,
                "view_name": view_name,
                "allowed_label": allowed_label,
                "retracted_count": len(retracted),
                "missing": rust_res,
            }
        )

    with tempfile.TemporaryDirectory() as td:
        td_path = Path(td)
        gfiles = {}
        for key, spec in (
            ("s4_v1", s4_v1),
            ("s4_v2a", s4_v2a),
            ("s4_v2b", s4_v2b),
            ("s5", s5),
            ("s7", s7),
            ("s8", s8),
        ):
            p = td_path / f"{key}.graph"
            p.write_text(spec.to_graph_text(), encoding="utf-8")
            gfiles[key] = p

        # 1A. S4 original graph as written
        for vk in base_views:
            _run_case(
                f"s4_v1_{vk}",
                "S4_original",
                "S4 Nadia as originally written (no potential record observations declared)",
                s4_v1,
                vk,
                r.VIEWS[vk],
                "ALL_WARRANTS",
                r.ALL_WARRANTS,
                [],
                gfiles["s4_v1"],
            )

        # 1B-i. S4 with direct potential record pool (all 7 retracted)
        for vk in base_views:
            _run_case(
                f"s4_v2a_warrants_{vk}",
                "S4_potential_direct_warrants_only",
                "S4 Nadia (direct potential records retracted) with assumptions-only allowed list",
                s4_v2a,
                vk,
                r.VIEWS[vk],
                "ALL_WARRANTS",
                r.ALL_WARRANTS,
                s4_v2a_ret,
                gfiles["s4_v2a"],
            )
            _run_case(
                f"s4_v2a_obs_{vk}",
                "S4_potential_direct_obs",
                "S4 Nadia (direct potential records retracted) with 7 potential observations allowed",
                s4_v2a,
                vk,
                r.VIEWS[vk],
                "POTENTIAL_DIRECT_RECORDS",
                list(POTENTIAL_DIRECT_RECORDS),
                s4_v2a_ret,
                gfiles["s4_v2a"],
            )

        # 1B-ii. S4 with registry-report potential pool (separating possession, content, reliability)
        for vk in ("reading_n", "reading_t"):
            _run_case(
                f"s4_v2b_obs_only_{vk}",
                "S4_potential_registries_obs_only",
                "S4 Nadia (registry reports retracted) with observations only (no reliability warrants)",
                s4_v2b,
                vk,
                r.VIEWS[vk],
                "POTENTIAL_REGISTRY_RECORDS",
                list(POTENTIAL_REGISTRY_RECORDS),
                s4_v2b_ret,
                gfiles["s4_v2b"],
            )
            _run_case(
                f"s4_v2b_obs_plus_rel_{vk}",
                "S4_potential_registries_with_reliability",
                "S4 Nadia (registry reports retracted) with observations + registry reliability warrants",
                s4_v2b,
                vk,
                r.VIEWS[vk],
                "POTENTIAL_REGISTRY_RECORDS + [W_REG_A_RELIABLE, W_REG_B_RELIABLE]",
                list(POTENTIAL_REGISTRY_RECORDS) + [r.W_REG_A_RELIABLE, r.W_REG_B_RELIABLE],
                s4_v2b_ret,
                gfiles["s4_v2b"],
            )

        # 2. S5 Tomas (sub-warrants only, and ALL_WARRANTS)
        for vk in base_views:
            _run_case(
                f"s5_subwarrants_{vk}",
                "S5_subwarrants",
                "S5 Tomas with the 4 case sub-warrants allowed",
                s5,
                vk,
                r.VIEWS[vk],
                "S5_SUBWARRANTS",
                S5_SUBWARRANTS,
                [],
                gfiles["s5"],
            )
            _run_case(
                f"s5_all_warrants_{vk}",
                "S5_all_warrants",
                "S5 Tomas with all 16 warrants allowed (tests pure-assumption contradiction filtering)",
                s5,
                vk,
                r.VIEWS[vk],
                "ALL_WARRANTS",
                r.ALL_WARRANTS,
                [],
                gfiles["s5"],
            )

        # 3. S8 Petra (border change; all leaves in S8 allowed)
        s8_all_leaves = [n for n, _ in s8.observations] + r.ALL_WARRANTS
        for vk in ("empty",) + base_views:
            _run_case(
                f"s8_{vk}",
                "S8_border_change",
                "S8 Petra (border change) with every leaf in S8's graph allowed",
                s8,
                vk,
                r.VIEWS[vk],
                "ALL_S8_LEAVES",
                s8_all_leaves,
                [],
                gfiles["s8"],
            )

        # 4. S7 Elena conflict probes
        _run_case(
            "s7_1_n_reg_b_add_reg_a_or_home",
            "S7_conflicts",
            "S7 Elena under N + W_REG_B_RELIABLE (Refuted), allowing W_REG_A_RELIABLE and W_HOME_SUFFICES",
            s7,
            "reading_n + W_REG_B_RELIABLE",
            r.VIEWS["reading_n"] + [r.W_REG_B_RELIABLE],
            "[W_REG_A_RELIABLE, W_HOME_SUFFICES]",
            [r.W_REG_A_RELIABLE, r.W_HOME_SUFFICES],
            [],
            gfiles["s7"],
        )
        _run_case(
            "s7_2_t_both_regs_no_presence",
            "S7_conflicts",
            "S7 Elena under T + both registries with OBS_PRIOR_PRESENCE retracted (clean bypass exists)",
            s7,
            "reading_t_both_registries",
            r.VIEWS["reading_t_both_registries"],
            "[OBS_PRIOR_PRESENCE, W_HOME_ENTAILS_PRESENCE]",
            [r.OBS_PRIOR_PRESENCE, r.W_HOME_ENTAILS_PRESENCE],
            [r.OBS_PRIOR_PRESENCE],
            gfiles["s7"],
        )
        _run_case(
            "s7_3_n_both_regs_no_presence",
            "S7_conflicts",
            "S7 Elena under N + both registries with OBS_PRIOR_PRESENCE retracted (no clean bypass)",
            s7,
            "reading_n_both_registries",
            r.VIEWS["reading_n_both_registries"],
            "[OBS_PRIOR_PRESENCE, W_HOME_ENTAILS_PRESENCE]",
            [r.OBS_PRIOR_PRESENCE, r.W_HOME_ENTAILS_PRESENCE],
            [r.OBS_PRIOR_PRESENCE],
            gfiles["s7"],
        )
        _run_case(
            "s7_4_n_both_regs_already_contested",
            "S7_conflicts",
            "S7 Elena under N + both registries with OBS_PRIOR_PRESENCE standing (already contested)",
            s7,
            "reading_n_both_registries",
            r.VIEWS["reading_n_both_registries"],
            "ALL_WARRANTS",
            r.ALL_WARRANTS,
            [],
            gfiles["s7"],
        )

    return {
        "note": (
            "Textual clause-reading trial only (no legal conclusions). Every addition lists premises "
            "that would give support if they stood in the given view; it predicts no untaken reading "
            "and implies no duty to accept any assumption."
        ),
        "brute_force_parity_checks": checks,
        "cases": results,
    }


def _short_leaf(name: str) -> str:
    """Shorten long leaf names only for human-readable summary tables."""
    mapping = {
        r.OBS_NAT_UNDISPUTED: "obs:nat_undisputed",
        r.OBS_NAT_NONE: "obs:nat_none",
        r.OBS_REG_A_NAT: "obs:reg_a_nat",
        r.OBS_REG_B_NO_NAT: "obs:reg_b_no_nat",
        r.OBS_HOME_LIFELONG: "obs:home_lifelong",
        r.OBS_HOME_BRIEF_VISIT: "obs:home_brief_visit",
        r.OBS_HOME_NEVER_VISITED: "obs:home_never_visited",
        r.OBS_PRIOR_PRESENCE: "obs:prior_presence",
        r.OBS_NO_PRIOR_PRESENCE: "obs:no_prior_presence",
        r.W_REVOCATION_IGNORED: "w:revocation_ignored",
        r.W_REGISTRY_CONTROLS: "w:registry_controls",
        r.W_FOUR_YR_ENOUGH: "w:4yr_enough",
        r.W_FOUR_YR_NOT_ENOUGH: "w:4yr_not_enough",
        r.W_REG_A_RELIABLE: "w:reg_a_reliable",
        r.W_REG_B_RELIABLE: "w:reg_b_reliable",
        r.W_HOME_ENTAILS_PRESENCE: "w:home_entails_presence",
        r.W_HOME_SUFFICES: "w:home_suffices",
    }
    return mapping.get(name, name)


def _fmt_additions(side: dict[str, object]) -> str:
    adds = side["additions"]  # type: ignore[index]
    if not adds:
        return f"none (holds={side['holds']}, decl={side['declared']}, contra={side['contradictory']})"
    parts = []
    for a in adds:
        leaves = [_short_leaf(x) for x in a["observations"]] + [_short_leaf(x) for x in a["assumptions"]]
        flags = [f"->{a['status']}"]
        if a["conflicts"]:
            flags.append(f"conf={len(a['conflicts'])}")
        if a["disputed"]:
            flags.append(f"disp={len(a['disputed'])}")
        if not a["avoids_contested_steps"]:
            flags.append("clean=false")
        else:
            flags.append("clean=true")
        parts.append("{" + ", ".join(leaves) + "}[" + ",".join(flags) + "]")
    tail = f" (decl={side['declared']}, contra={side['contradictory']})"
    return "; ".join(parts) + tail


def print_summary(report: dict[str, object]) -> None:
    print("011-readings Graph::missing Trial (Rust engine vs independent Python brute-force)")
    print(report["note"])
    print(f"Brute-force parity verified: {report['brute_force_parity_checks']} queries matched exactly.\n")
    for c in report["cases"]:  # type: ignore[index]
        m = c["missing"]
        print(f"=== {c['case_id']} ({c['view_name']} | allowed: {c['allowed_label']}) ===")
        print(f"  now: {m['status']}")
        print(f"  + support:  {_fmt_additions(m['support'])}")
        print(f"  - opposite: {_fmt_additions(m['opposite'])}")


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description="Graph::missing trial for 011-readings.")
    parser.add_argument("--json", action="store_true", help="Emit full JSON report.")
    parser.add_argument("--rust-runner", type=Path, default=None, help="Path to rehearsal_graph binary.")
    args = parser.parse_args(argv)
    report = run_open_trial(runner=args.rust_runner)
    if args.json:
        print(json.dumps(report, indent=2))
    else:
        print_summary(report)
    return 0


if __name__ == "__main__":
    sys.exit(main())
