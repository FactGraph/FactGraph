#!/usr/bin/env python3
"""Unit tests for the 011-readings Graph::missing trial and rehearsal_graph bridge.

Run from repository root:
    cargo build --locked --example rehearsal_graph
    python3 -B -m unittest discover -s experiments/011-readings -v
"""

from __future__ import annotations

import json
import subprocess
import tempfile
import unittest
from pathlib import Path

import open_trial as ot
import readings as r


def _addition_keys(side: dict[str, object]) -> list[tuple[tuple[str, ...], tuple[str, ...]]]:
    return [
        (tuple(sorted(a["observations"])), tuple(sorted(a["assumptions"])))
        for a in side["additions"]  # type: ignore[index]
    ]


class OpenTrialTests(unittest.TestCase):
    def setUp(self) -> None:
        self.runner = r.resolve_rust_runner()
        if not self.runner.exists():
            self.fail(
                f"rehearsal_graph binary not found at {self.runner}; "
                f"run `cargo build --locked --example rehearsal_graph`"
            )

    def test_full_trial_matches_bruteforce_and_expectations(self) -> None:
        report = ot.run_open_trial(runner=self.runner)
        self.assertEqual(report["brute_force_parity_checks"], 27)
        by_id = {c["case_id"]: c["missing"] for c in report["cases"]}  # type: ignore[index]

        # 1A. S4 original graph as written: declared == 0 on both sides (indistinguishable from S8).
        for vk in ("reading_n", "reading_t", "reading_h_strict"):
            m = by_id[f"s4_v1_{vk}"]
            self.assertEqual(m["status"], "open")
            self.assertEqual((m["support"]["declared"], m["support"]["additions"]), (0, []))
            self.assertEqual((m["opposite"]["declared"], m["opposite"]["additions"]), (0, []))

        # 1B-i. S4 direct potential records (retracted):
        # Assumptions alone cannot settle Nadia (declared > 0, additions == []).
        for vk in ("reading_n", "reading_t", "reading_h_strict"):
            m = by_id[f"s4_v2a_warrants_{vk}"]
            self.assertGreater(m["support"]["declared"], 0)
            self.assertGreater(m["opposite"]["declared"], 0)
            self.assertEqual(m["support"]["additions"], [])
            self.assertEqual(m["opposite"]["additions"], [])

        # Allowing the 7 potential direct observations gives minimal sets on both sides.
        m_n = by_id["s4_v2a_obs_reading_n"]
        self.assertEqual(
            set(_addition_keys(m_n["support"])),
            {
                (tuple(sorted([r.OBS_NAT_UNDISPUTED, r.OBS_PRIOR_PRESENCE])), ()),
                (tuple(sorted([r.OBS_NAT_UNDISPUTED, r.OBS_HOME_BRIEF_VISIT])), ()),
            },
        )
        self.assertEqual(_addition_keys(m_n["opposite"]), [((r.OBS_NAT_NONE,), ())])

        # Under T, {OBS_HOME_LIFELONG, OBS_HOME_BRIEF_VISIT} is returned as a 2-obs pair,
        # flagged by conflicts + disputed=[C_HAS_HOME] + avoids_contested_steps=False.
        m_t = by_id["s4_v2a_obs_reading_t"]
        self.assertEqual(len(m_t["support"]["additions"]), 4)
        bad_t = [
            a
            for a in m_t["support"]["additions"]
            if set(a["observations"]) == {r.OBS_HOME_LIFELONG, r.OBS_HOME_BRIEF_VISIT}
        ]
        self.assertEqual(len(bad_t), 1)
        self.assertEqual(bad_t[0]["status"], "supported")
        self.assertEqual(bad_t[0]["disputed"], [r.C_HAS_HOME])
        self.assertFalse(bad_t[0]["avoids_contested_steps"])
        self.assertEqual(len(bad_t[0]["conflicts"]), 1)
        self.assertEqual(
            set(_addition_keys(m_t["opposite"])),
            {
                (tuple(sorted([r.OBS_NAT_NONE, r.OBS_HOME_BRIEF_VISIT])), ()),
                (tuple(sorted([r.OBS_NAT_NONE, r.OBS_HOME_NEVER_VISITED])), ()),
            },
        )

        # Under H, the same incompatible pair flips the target to contested (3 conflicts, 2 disputed).
        m_h = by_id["s4_v2a_obs_reading_h_strict"]
        bad_h = [
            a
            for a in m_h["support"]["additions"]
            if set(a["observations"]) == {r.OBS_HOME_LIFELONG, r.OBS_HOME_BRIEF_VISIT}
        ]
        self.assertEqual(len(bad_h), 1)
        self.assertEqual(bad_h[0]["status"], "contested")
        self.assertEqual(set(bad_h[0]["disputed"]), {r.C_HAS_HOME, r.C_IS_COUNTRY})
        self.assertFalse(bad_h[0]["avoids_contested_steps"])
        self.assertEqual(len(bad_h[0]["conflicts"]), 3)
        self.assertEqual(
            set(_addition_keys(m_h["opposite"])),
            {((r.OBS_HOME_BRIEF_VISIT,), ()), ((r.OBS_HOME_NEVER_VISITED,), ())},
        )

        # 1B-ii. S4 registry-report pool separates document content from reliability warrant.
        m_reg_n_only = by_id["s4_v2b_obs_only_reading_n"]
        self.assertGreater(m_reg_n_only["support"]["declared"], 0)
        self.assertEqual(m_reg_n_only["support"]["additions"], [])
        self.assertEqual(m_reg_n_only["opposite"]["additions"], [])

        m_reg_n_rel = by_id["s4_v2b_obs_plus_rel_reading_n"]
        self.assertEqual(
            set(_addition_keys(m_reg_n_rel["support"])),
            {
                (tuple(sorted([r.OBS_REG_A_NAT, r.OBS_PRIOR_PRESENCE])), (r.W_REG_A_RELIABLE,)),
                (tuple(sorted([r.OBS_REG_A_NAT, r.OBS_HOME_BRIEF_VISIT])), (r.W_REG_A_RELIABLE,)),
            },
        )
        self.assertEqual(
            _addition_keys(m_reg_n_rel["opposite"]),
            [((r.OBS_REG_B_NO_NAT,), (r.W_REG_B_RELIABLE,))],
        )

        m_reg_t_only = by_id["s4_v2b_obs_only_reading_t"]
        self.assertEqual(len(m_reg_t_only["support"]["additions"]), 2)
        self.assertEqual(m_reg_t_only["opposite"]["additions"], [])

        m_reg_t_rel = by_id["s4_v2b_obs_plus_rel_reading_t"]
        self.assertEqual(len(m_reg_t_rel["support"]["additions"]), 4)
        self.assertEqual(
            set(_addition_keys(m_reg_t_rel["opposite"])),
            {
                (tuple(sorted([r.OBS_REG_B_NO_NAT, r.OBS_HOME_BRIEF_VISIT])), (r.W_REG_B_RELIABLE,)),
                (tuple(sorted([r.OBS_REG_B_NO_NAT, r.OBS_HOME_NEVER_VISITED])), (r.W_REG_B_RELIABLE,)),
            },
        )

        # 2. S5 Tomas: sub-warrant symmetry under N & H vs 1-to-support / 2-to-refute under T.
        self.assertEqual(_addition_keys(by_id["s5_subwarrants_reading_n"]["support"]), [((), (r.W_REVOCATION_IGNORED,))])
        self.assertEqual(_addition_keys(by_id["s5_subwarrants_reading_n"]["opposite"]), [((), (r.W_REGISTRY_CONTROLS,))])
        self.assertEqual(
            set(_addition_keys(by_id["s5_subwarrants_reading_t"]["support"])),
            {((), (r.W_REVOCATION_IGNORED,)), ((), (r.W_FOUR_YR_ENOUGH,))},
        )
        self.assertEqual(
            _addition_keys(by_id["s5_subwarrants_reading_t"]["opposite"]),
            [((), tuple(sorted([r.W_REGISTRY_CONTROLS, r.W_FOUR_YR_NOT_ENOUGH])))],
        )
        self.assertEqual(_addition_keys(by_id["s5_subwarrants_reading_h_strict"]["support"]), [((), (r.W_FOUR_YR_ENOUGH,))])
        self.assertEqual(
            _addition_keys(by_id["s5_subwarrants_reading_h_strict"]["opposite"]),
            [((), (r.W_FOUR_YR_NOT_ENOUGH,))],
        )

        # Allowing ALL_WARRANTS rejects cross-reading pure-assumption additions as contradictory.
        self.assertEqual(by_id["s5_all_warrants_reading_n"]["support"]["contradictory"], 1)
        self.assertEqual(by_id["s5_all_warrants_reading_n"]["opposite"]["contradictory"], 1)
        self.assertEqual(by_id["s5_all_warrants_reading_t"]["support"]["contradictory"], 0)
        self.assertEqual(by_id["s5_all_warrants_reading_t"]["opposite"]["contradictory"], 2)
        self.assertEqual(by_id["s5_all_warrants_reading_h_strict"]["support"]["contradictory"], 1)
        self.assertEqual(by_id["s5_all_warrants_reading_h_strict"]["opposite"]["contradictory"], 1)

        # 3. S8 Petra: declared == 0 across every view even with every leaf allowed.
        for vk in ("empty", "reading_n", "reading_t", "reading_h_strict"):
            m = by_id[f"s8_{vk}"]
            self.assertEqual(m["status"], "open")
            self.assertEqual((m["support"]["declared"], m["support"]["additions"]), (0, []))
            self.assertEqual((m["opposite"]["declared"], m["opposite"]["additions"]), (0, []))

        # 4. S7 Elena conflicts.
        s7_1 = by_id["s7_1_n_reg_b_add_reg_a_or_home"]
        self.assertEqual(s7_1["status"], "refuted")
        self.assertTrue(s7_1["opposite"]["holds"])
        self.assertEqual(s7_1["support"]["contradictory"], 1)
        self.assertEqual(len(s7_1["support"]["additions"]), 1)
        a71 = s7_1["support"]["additions"][0]
        self.assertEqual(a71["assumptions"], [r.W_REG_A_RELIABLE])
        self.assertEqual(a71["status"], "contested")
        self.assertEqual(len(a71["conflicts"]), 3)
        self.assertEqual(set(a71["disputed"]), {r.C_HAS_NAT, r.C_IS_COUNTRY})
        self.assertFalse(a71["avoids_contested_steps"])

        s7_2 = by_id["s7_2_t_both_regs_no_presence"]
        self.assertEqual(s7_2["status"], "open")
        self.assertEqual(s7_2["opposite"]["declared"], 1)
        self.assertEqual(s7_2["opposite"]["additions"], [])
        self.assertEqual(len(s7_2["support"]["additions"]), 2)
        for a in s7_2["support"]["additions"]:
            self.assertEqual(a["status"], "supported")
            self.assertEqual(len(a["routes"]), 2)
            self.assertEqual(len(a["conflicts"]), 1)
            self.assertEqual(a["disputed"], [r.C_HAS_NAT])
            self.assertTrue(a["avoids_contested_steps"])

        s7_3 = by_id["s7_3_n_both_regs_no_presence"]
        self.assertEqual(s7_3["status"], "refuted")
        self.assertTrue(s7_3["opposite"]["holds"])
        self.assertEqual(len(s7_3["support"]["additions"]), 2)
        for a in s7_3["support"]["additions"]:
            self.assertEqual(a["status"], "contested")
            self.assertEqual(len(a["conflicts"]), 3)
            self.assertEqual(set(a["disputed"]), {r.C_HAS_NAT, r.C_IS_COUNTRY})
            self.assertFalse(a["avoids_contested_steps"])

        s7_4 = by_id["s7_4_n_both_regs_already_contested"]
        self.assertEqual(s7_4["status"], "contested")
        self.assertTrue(s7_4["support"]["holds"] and s7_4["opposite"]["holds"])
        self.assertEqual(s7_4["support"]["additions"], [])
        self.assertEqual(s7_4["opposite"]["additions"], [])

    def test_potential_records_use_existing_types_once(self) -> None:
        extra = [r.OBS_NAT_NONE, r.OBS_NAT_NONE, r.OBS_SEEKING_ENTRY]
        spec = r.build_scenario("S4_nadia", extra)
        more = [name for name, role in spec.observations if role == "potential_case"]
        self.assertEqual(more, [r.OBS_NAT_NONE])
        with self.assertRaisesRegex(ValueError, "unknown potential reading"):
            r.build_scenario("S4_nadia", [r.W_REG_A_RELIABLE])

    def test_s4_potential_graphs_preserve_statuses_and_supports(self) -> None:
        s4_orig = r.build_scenario("S4_nadia")
        s4_v2a, ret_a = ot.build_s4_potential_direct()
        s4_v2b, ret_b = ot.build_s4_potential_registries()

        with tempfile.TemporaryDirectory() as td:
            p0 = Path(td) / "s4_orig.graph"
            pa = Path(td) / "s4_v2a.graph"
            pb = Path(td) / "s4_v2b.graph"
            p0.write_text(s4_orig.to_graph_text(), encoding="utf-8")
            pa.write_text(s4_v2a.to_graph_text(), encoding="utf-8")
            pb.write_text(s4_v2b.to_graph_text(), encoding="utf-8")

            for vk in ("empty", "reading_n", "reading_t", "reading_h_strict"):
                base = r.eval_rust(s4_orig, r.VIEWS[vk], runner=self.runner, graph_file=p0)
                va = r.eval_rust(s4_v2a, r.VIEWS[vk], ret_a, runner=self.runner, graph_file=pa)
                vb = r.eval_rust(s4_v2b, r.VIEWS[vk], ret_b, runner=self.runner, graph_file=pb)
                self.assertEqual(va["statuses"], base["statuses"], (vk, "v2a"))
                self.assertEqual(va["supports"], base["supports"], (vk, "v2a"))
                self.assertEqual(vb["statuses"], base["statuses"], (vk, "v2b"))
                self.assertEqual(vb["supports"], base["supports"], (vk, "v2b"))

    def test_claim_without_declared_opposite_and_allowed_echo(self) -> None:
        spec = r.build_scenario("S7_elena")
        # C_REG_A_REPORTED has no declared opposite -> opposite is None (JSON null).
        allowed = [r.OBS_REG_A_NAT, r.OBS_REG_A_NAT, r.W_REG_A_RELIABLE]
        rust_res = ot.eval_missing_rust(
            spec, r.VIEWS["reading_n"], r.C_REG_A_REPORTED, allowed, [r.OBS_REG_A_NAT], runner=self.runner
        )
        py_res = ot.eval_missing_bruteforce(
            spec, r.VIEWS["reading_n"], r.C_REG_A_REPORTED, allowed, [r.OBS_REG_A_NAT]
        )
        ot.assert_missing_parity(rust_res, py_res, "no_opposite")
        self.assertIsNone(rust_res["opposite"])
        # allowed echoes duplicates and order verbatim.
        self.assertEqual(rust_res["allowed"], allowed)
        self.assertEqual(rust_res["support"]["additions"][0]["observations"], [r.OBS_REG_A_NAT])

    def test_error_paths_match_between_rust_and_python_and_cli_flags(self) -> None:
        spec = r.build_scenario("S5_tomas")
        bad_cases = [
            # target is task, not claim
            (r.VIEWS["reading_n"], r.TASK_VERIFY_NAT, []),
            # target is leaf, not claim
            (r.VIEWS["reading_n"], r.OBS_SEEKING_ENTRY, []),
            # target is unknown
            (r.VIEWS["reading_n"], "no such claim", []),
            # allowed contains a claim (non-leaf)
            (r.VIEWS["reading_n"], r.C_COVERS, [r.C_HAS_NAT]),
            # allowed contains unknown node
            (r.VIEWS["reading_n"], r.C_COVERS, ["no such leaf"]),
            # self-contradictory base view (N + T)
            (list(dict.fromkeys(r.VIEWS["reading_n"] + r.VIEWS["reading_t"])), r.C_COVERS, []),
        ]
        with tempfile.TemporaryDirectory() as td:
            gf = Path(td) / "s5.graph"
            gf.write_text(spec.to_graph_text(), encoding="utf-8")
            for view, target, allowed in bad_cases:
                with self.assertRaises(ValueError):
                    ot.eval_missing_rust(spec, view, target, allowed, runner=self.runner, graph_file=gf)
                with self.assertRaises(ValueError):
                    ot.eval_missing_bruteforce(spec, view, target, allowed)

            # CLI flag guards: --allow and --json require --missing; duplicate --missing rejected.
            for bad_args in (
                ["--allow", r.W_REVOCATION_IGNORED],
                ["--json"],
                ["--missing", r.C_COVERS, "--missing", r.C_HAS_NAT],
            ):
                proc = subprocess.run([str(self.runner), str(gf), *bad_args], capture_output=True, text=True)
                self.assertNotEqual(proc.returncode, 0, bad_args)

            # Plain-text --missing output and deterministic JSON output.
            without = [a for a in spec.assumption_names() if a not in r.VIEWS["reading_n"]]
            base_cmd = [str(self.runner), str(gf)]
            for w in without:
                base_cmd.extend(["--without", w])
            base_cmd.extend(["--missing", r.C_COVERS, "--allow", r.W_REVOCATION_IGNORED])

            txt = subprocess.check_output(base_cmd, text=True)
            self.assertIn("Target: [Open]", txt)
            self.assertIn("predicts no untaken reading", txt)
            self.assertIn("avoids_contested_steps=true", txt)

            j1 = subprocess.check_output(base_cmd + ["--json"], text=True)
            j2 = subprocess.check_output(base_cmd + ["--json"], text=True)
            self.assertEqual(j1, j2)
            self.assertEqual(json.loads(j1)["status"], "open")


if __name__ == "__main__":
    unittest.main()
