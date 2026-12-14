#!/usr/bin/env python3
"""Unit tests for the UDHR Article 13(2) clause-reading experiment.

Run from the repository root after building `rehearsal_graph`:
    cargo build --example rehearsal_graph
    python3 -B -m unittest discover -s experiments/011-readings -v

To point at a binary in a custom location, set `CARGO_TARGET_DIR` or
`FACTGRAPH_REHEARSAL_GRAPH=/path/to/rehearsal_graph`.
"""

from __future__ import annotations

import hashlib
import json
import os
import tempfile
import unittest
from pathlib import Path
from unittest import mock

import readings as r


class SourceAndScopeTests(unittest.TestCase):
    def test_source_quote_digest_and_references(self) -> None:
        src = r.load_verified_source()
        primary = src["primary_passage"]
        self.assertEqual(primary["citation"], "Article 13(2)")
        self.assertIn(primary["text"], r.OBS_UDHR_13_2)
        self.assertEqual(
            hashlib.sha256(primary["text"].encode("utf-8")).hexdigest(),
            primary["sha256"],
        )
        self.assertIn("local", primary["sha256_verifies"].lower())
        self.assertIn("not legal advice", src["scope_disclaimer"].lower())
        self.assertIn("context_references", src)
        self.assertNotIn("context_passages", src)

    def test_a_valid_digest_of_a_different_sentence_cannot_reuse_the_rules(self) -> None:
        source = r.load_verified_source()
        text = "A replacement sentence."
        with tempfile.TemporaryDirectory() as td:
            path = Path(td) / "source.json"
            source["primary_passage"]["text"] = text
            path.write_text(json.dumps(source), encoding="utf-8")
            with self.assertRaisesRegex(ValueError, "mismatch"):
                r.load_verified_source(path)
            source["primary_passage"]["sha256"] = hashlib.sha256(text.encode()).hexdigest()
            path.write_text(json.dumps(source), encoding="utf-8")
            with self.assertRaisesRegex(ValueError, "original sentence"):
                r.load_verified_source(path)

    def test_runner_resolution_respects_env_and_cargo_target_dir(self) -> None:
        with tempfile.TemporaryDirectory() as td:
            custom_dir = Path(td) / "custom-target"
            exe = ".exe" if os.name == "nt" else ""
            fake_bin = custom_dir / "debug" / "examples" / f"rehearsal_graph{exe}"
            fake_bin.parent.mkdir(parents=True, exist_ok=True)
            fake_bin.write_text("", encoding="utf-8")

            with mock.patch.dict(os.environ, {"CARGO_TARGET_DIR": str(custom_dir)}, clear=False):
                os.environ.pop(r.ENV_RUNNER, None)
                self.assertEqual(r.resolve_rust_runner(), fake_bin)

            explicit_bin = Path(td) / "explicit-runner"
            with mock.patch.dict(os.environ, {r.ENV_RUNNER: str(explicit_bin)}, clear=False):
                self.assertEqual(r.resolve_rust_runner(), explicit_bin)

    def test_claims_remain_clause_scoped(self) -> None:
        for sid in r.SCENARIOS:
            spec = r.build_scenario(sid)
            for claim in spec.claims:
                low = claim.lower()
                self.assertNotIn("has a right", low, claim)
                self.assertNotIn("whole udhr", low, claim)
                self.assertNotIn("must admit", low, claim)


class RustEngineReadingsTests(unittest.TestCase):
    def setUp(self) -> None:
        self.runner = r.resolve_rust_runner()
        if not self.runner.exists():
            self.fail(
                f"rehearsal_graph binary not found at {self.runner}; "
                f"run `cargo build --example rehearsal_graph` or set {r.ENV_RUNNER} / CARGO_TARGET_DIR"
            )

    def test_rust_python_parity_across_all_scenarios_and_views(self) -> None:
        stats = r.run_parity_check(self.runner)
        self.assertEqual(stats["pairs_checked"], len(r.SCENARIOS) * len(r.VIEWS) + 8)
        self.assertGreater(stats["node_statuses_checked"], 3000)

    def test_core_verdict_matrix(self) -> None:
        expected = {
            "S1_amina": ("Open", "Supported", "Supported", "Supported"),
            "S2_bruno": ("Open", "Refuted", "Refuted", "Refuted"),
            "S3_sora": ("Open", "Refuted", "Supported", "Supported"),
            "S4_nadia": ("Open", "Open", "Open", "Open"),
            "S5_tomas": ("Open", "Open", "Open", "Open"),
            "S5a_lina": ("Open", "Refuted", "Open", "Open"),
            "S6_marek": ("Open", "Open", "Open", "Refuted"),
            "S7_elena": ("Open", "Open", "Supported", "Supported"),
            "S8_petra": ("Open", "Open", "Open", "Open"),
        }
        view_keys = ("empty", "reading_n", "reading_t", "reading_h_strict")
        for sid, want in expected.items():
            spec = r.build_scenario(sid)
            got = tuple(
                r.eval_rust(spec, r.VIEWS[vk], runner=self.runner)["statuses"][r.C_COVERS]
                for vk in view_keys
            )
            self.assertEqual(got, want, sid)

    def test_presence_retraction_on_s1_s2_and_s6(self) -> None:
        # S1: withdrawing dedicated presence splits on whether continuous home entails physical residence.
        g1 = r.build_scenario("S1_amina")
        phys_n = r.eval_rust(g1, r.VIEWS["reading_n_physical_home"], [r.OBS_PRIOR_PRESENCE], runner=self.runner)
        phys_t = r.eval_rust(g1, r.VIEWS["reading_t_physical_home"], [r.OBS_PRIOR_PRESENCE], runner=self.runner)
        admin_n = r.eval_rust(g1, r.VIEWS["reading_n_admin_home"], [r.OBS_PRIOR_PRESENCE], runner=self.runner)
        admin_t = r.eval_rust(g1, r.VIEWS["reading_t_admin_home"], [r.OBS_PRIOR_PRESENCE], runner=self.runner)

        for res in (phys_n, phys_t):
            self.assertEqual(res["statuses"][r.C_PRIOR_PRESENCE], "Supported")
            self.assertEqual(res["statuses"][r.C_COVERS], "Supported")
            self.assertEqual(res["statuses"][r.TASK_VERIFY_PRESENCE], "Closed")
            self.assertEqual(res["reopened"], [])
        for res in (admin_n, admin_t):
            self.assertEqual(res["statuses"][r.C_PRIOR_PRESENCE], "Open")
            self.assertEqual(res["statuses"][r.C_COVERS], "Open")
            self.assertEqual(res["statuses"][r.TASK_VERIFY_PRESENCE], "Open")
            self.assertEqual(res["reopened"], [r.TASK_VERIFY_PRESENCE])

        # S2: withdrawing dedicated presence leaves presence supported by the 10-day physical visit.
        g2 = r.build_scenario("S2_bruno")
        s2_after = r.eval_rust(g2, r.VIEWS["reading_t"], [r.OBS_PRIOR_PRESENCE], runner=self.runner)
        self.assertEqual(s2_after["statuses"][r.C_PRIOR_PRESENCE], "Supported")
        self.assertEqual(s2_after["statuses"][r.C_IS_RETURN], "Supported")
        self.assertEqual(s2_after["statuses"][r.TASK_VERIFY_PRESENCE], "Closed")
        self.assertEqual(s2_after["statuses"][r.C_COVERS], "Refuted")

        # S6: withdrawing dedicated non-presence leaves non-presence supported by the never-visited record.
        g6 = r.build_scenario("S6_marek")
        s6_first = r.eval_rust(
            g6, r.VIEWS["reading_n_first_entry"], [r.OBS_NO_PRIOR_PRESENCE], runner=self.runner
        )
        s6_lit = r.eval_rust(
            g6, r.VIEWS["reading_n_literal_reentry"], [r.OBS_NO_PRIOR_PRESENCE], runner=self.runner
        )
        self.assertEqual(s6_first["statuses"][r.C_NO_PRIOR_PRESENCE], "Supported")
        self.assertEqual(s6_first["statuses"][r.TASK_VERIFY_PRESENCE], "Closed")
        self.assertEqual(s6_first["statuses"][r.C_COVERS], "Supported")
        self.assertEqual(s6_lit["statuses"][r.C_COVERS], "Refuted")

    def test_s7_disagreeing_registries_contested_intermediate_vs_answer(self) -> None:
        g7 = r.build_scenario("S7_elena")

        # Registry reports themselves stay Supported while citizenship is Contested when both are trusted.
        res_n = r.eval_rust(g7, r.VIEWS["reading_n_both_registries"], runner=self.runner)
        res_t = r.eval_rust(g7, r.VIEWS["reading_t_both_registries"], runner=self.runner)
        py_n = r.eval_python(g7, r.VIEWS["reading_n_both_registries"])

        for res in (res_n, res_t):
            self.assertEqual(res["statuses"][r.C_REG_A_REPORTED], "Supported")
            self.assertEqual(res["statuses"][r.C_REG_B_REPORTED], "Supported")
            self.assertEqual(res["statuses"][r.C_HAS_NAT], "Contested")

        # Under N, both intermediate nationality and final coverage are Contested.
        self.assertEqual(res_n["statuses"][r.C_IS_COUNTRY], "Contested")
        self.assertEqual(res_n["statuses"][r.C_COVERS], "Contested")
        # Repairs drop either reliability warrant (leaving the registry-report observations intact).
        self.assertEqual(
            sorted(py_n["repairs"]),
            sorted([[r.W_REG_A_RELIABLE], [r.W_REG_B_RELIABLE], [r.OBS_REG_A_NAT], [r.OBS_REG_B_NO_NAT]]),
        )
        # Dropping W_REG_A_RELIABLE resolves the conflict while keeping both registry reports Supported.
        only_b_n = r.eval_rust(
            g7, [w for w in r.VIEWS["reading_n_both_registries"] if w != r.W_REG_A_RELIABLE], runner=self.runner
        )
        self.assertEqual(only_b_n["statuses"][r.C_REG_A_REPORTED], "Supported")
        self.assertEqual(only_b_n["statuses"][r.C_REG_B_REPORTED], "Supported")
        self.assertEqual(only_b_n["statuses"][r.C_HAS_NAT], "Refuted")
        self.assertEqual(only_b_n["statuses"][r.C_COVERS], "Refuted")

        # Under T, intermediate nationality is Contested while clause coverage stays Supported.
        self.assertEqual(res_t["statuses"][r.C_IS_COUNTRY], "Supported")
        self.assertEqual(res_t["statuses"][r.C_COVERS], "Supported")

        # Under T, coverage survives withdrawing both registry records; under N it becomes Open.
        no_regs_n = r.eval_rust(
            g7, r.VIEWS["reading_n_both_registries"], [r.OBS_REG_A_NAT, r.OBS_REG_B_NO_NAT], runner=self.runner
        )
        no_regs_t = r.eval_rust(
            g7, r.VIEWS["reading_t_both_registries"], [r.OBS_REG_A_NAT, r.OBS_REG_B_NO_NAT], runner=self.runner
        )
        self.assertEqual(no_regs_n["statuses"][r.C_COVERS], "Open")
        self.assertEqual(no_regs_t["statuses"][r.C_COVERS], "Supported")
        self.assertEqual(no_regs_t["reopened"], [r.TASK_VERIFY_NAT])
        # Surviving support under T relies solely on lifelong home, not either nationality registry.
        for sup in no_regs_t["supports"][r.C_COVERS]:
            self.assertIn(r.OBS_HOME_LIFELONG, sup)
            self.assertNotIn(r.OBS_REG_A_NAT, sup)
            self.assertNotIn(r.OBS_REG_B_NO_NAT, sup)

        # Withdrawing UDHR Art. 13(2) opens clause coverage while leaving the factual registry dispute intact.
        for vk in ("reading_n_both_registries", "reading_t_both_registries"):
            no_text = r.eval_rust(g7, r.VIEWS[vk], [r.OBS_UDHR_13_2], runner=self.runner)
            self.assertEqual(no_text["statuses"][r.C_REG_A_REPORTED], "Supported")
            self.assertEqual(no_text["statuses"][r.C_REG_B_REPORTED], "Supported")
            self.assertEqual(no_text["statuses"][r.C_HAS_NAT], "Contested")
            self.assertEqual(no_text["statuses"][r.C_IS_COUNTRY], "Open")
            self.assertEqual(no_text["statuses"][r.C_COVERS], "Open")

    def test_s8_border_change_open_with_closed_tasks_across_every_view(self) -> None:
        g8 = r.build_scenario("S8_petra")
        tasks = (r.TASK_VERIFY_NAT, r.TASK_VERIFY_HOME, r.TASK_VERIFY_PRESENCE)
        for vk, view in r.VIEWS.items():
            st = r.eval_rust(g8, view, runner=self.runner)["statuses"]
            self.assertEqual(st[r.C_COVERS], "Open", vk)
            self.assertEqual(st[r.C_IS_COUNTRY], "Open", vk)
            self.assertEqual(st[r.C_IS_RETURN], "Open", vk)
            for t in tasks:
                self.assertEqual(st[t], "Closed", (vk, t))

    def test_s4_missing_records_vs_s5_subwarrants_and_s6_return_split(self) -> None:
        tasks = (r.TASK_VERIFY_NAT, r.TASK_VERIFY_HOME, r.TASK_VERIFY_PRESENCE)
        g4 = r.build_scenario("S4_nadia")
        g5 = r.build_scenario("S5_tomas")
        for vk in ("reading_n", "reading_t"):
            st4 = r.eval_rust(g4, r.VIEWS[vk], runner=self.runner)["statuses"]
            st5 = r.eval_rust(g5, r.VIEWS[vk], runner=self.runner)["statuses"]
            self.assertEqual(st4[r.C_COVERS], "Open")
            self.assertEqual(st5[r.C_COVERS], "Open")
            for t in tasks:
                self.assertEqual(st4[t], "Open")
                self.assertEqual(st5[t], "Closed")

        self.assertEqual(
            r.eval_rust(g5, r.VIEWS["reading_n_revocation_ignored"], runner=self.runner)["statuses"][r.C_COVERS],
            "Supported",
        )
        self.assertEqual(
            r.eval_rust(g5, r.VIEWS["reading_n_registry_controls"], runner=self.runner)["statuses"][r.C_COVERS],
            "Refuted",
        )
        self.assertEqual(
            r.eval_rust(g5, r.VIEWS["reading_t_registry_controls"], runner=self.runner)["statuses"][r.C_COVERS],
            "Open",
        )
        self.assertEqual(
            r.eval_rust(g5, r.VIEWS["reading_t_registry_plus_4yr_short"], runner=self.runner)["statuses"][
                r.C_COVERS
            ],
            "Refuted",
        )

        # Two-way split between (N + first-entry) and H-strict on S3 and S6:
        g3 = r.build_scenario("S3_sora")
        g6 = r.build_scenario("S6_marek")
        self.assertEqual(
            r.eval_rust(g3, r.VIEWS["reading_n_first_entry"], runner=self.runner)["statuses"][r.C_COVERS],
            "Refuted",
        )
        self.assertEqual(
            r.eval_rust(g3, r.VIEWS["reading_h_strict"], runner=self.runner)["statuses"][r.C_COVERS],
            "Supported",
        )
        self.assertEqual(
            r.eval_rust(g6, r.VIEWS["reading_n_first_entry"], runner=self.runner)["statuses"][r.C_COVERS],
            "Supported",
        )
        self.assertEqual(
            r.eval_rust(g6, r.VIEWS["reading_h_strict"], runner=self.runner)["statuses"][r.C_COVERS],
            "Refuted",
        )

    def test_conflicting_warrant_unions_and_primary_text_retraction(self) -> None:
        g3 = r.build_scenario("S3_sora")
        nt = list(dict.fromkeys(r.VIEWS["reading_n"] + r.VIEWS["reading_t"]))
        py_nt = r.eval_python(g3, nt)
        self.assertTrue(py_nt["self_contradicts"])
        self.assertEqual(py_nt["statuses"][r.C_COVERS], "Contested")
        self.assertEqual(sorted(py_nt["repairs"]), sorted([[r.W_NAT_NECESSARY], [r.W_HOME_SUFFICES]]))

        # Conflicting presence-home warrants are flagged too.
        both_home_w = list(dict.fromkeys(r.VIEWS["reading_n_physical_home"] + r.VIEWS["reading_n_admin_home"]))
        self.assertTrue(r.eval_python(r.build_scenario("S1_amina"), both_home_w)["self_contradicts"])

        # Retracting UDHR Art. 13(2) opens clause coverage across every scenario.
        for sid in r.SCENARIOS:
            spec = r.build_scenario(sid)
            for vk in ("reading_n", "reading_t", "reading_h_strict"):
                st = r.eval_rust(spec, r.VIEWS[vk], [r.OBS_UDHR_13_2], runner=self.runner)["statuses"]
                self.assertEqual(st[r.C_COVERS], "Open", (sid, vk))
                self.assertEqual(st[r.C_FAILS_TO_COVER], "Open", (sid, vk))


if __name__ == "__main__":
    unittest.main()
