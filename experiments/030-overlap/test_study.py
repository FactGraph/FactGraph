"""Check emitted assignments directly against the CSV and the two definitions."""

import csv
import hashlib
import json
from pathlib import Path
import subprocess
import sys
import unittest

from gaps import gap
import study


HERE = Path(__file__).resolve().parent
EXPECTED = {
    "superior": ((0, 8), (0, 8), (0, 0)),
    "pair": ((0, 11), (0, 11), (0, 7)),
    "pole": ((55, 67), (55, 67), (0, 0)),
    "d": ((0, 50), (0, 65), (0, 65)),
    "d-only": ((0, 40), (0, 46), (0, 46)),
    "d-plus-one": ((0, 60), (0, 73), (0, 73)),
    "pfc": ((0, 64), (0, 73), (0, 73)),
    "pfc-without-c": ((0, 53), (0, 63), (0, 63)),
    "d-either": ((0, 73), (0, 73), (0, 73)),
    "frontal": ((0, 73), (0, 73), (0, 73)),
    "posterior": ((55, 73), (55, 73), (0, 18)),
    "d-deactivation": ((0, 73), (0, 73), (0, 73)),
    "pole_without_d": ((5, 67), (0, 67)),
}


def literal(assignment, selected, offset, person):
    def hits(row):
        if offset is None:
            return ["1" in (a[person], b[person]) for a, b in zip(row[:4], row[4:])]
        return [ch[person] == "1" for ch in row[offset:offset + 4]]

    matrix = [hits(assignment[name]) for name in selected]
    same = any(all(row) for row in matrix)
    varying = all(any(row[j] for row in matrix) for j in range(4))
    return {"same": same, "varying": varying, "extra": varying and not same}


class Study(unittest.TestCase):
    def test_rounded_percentages(self):
        for i in range(74):
            self.assertEqual(study.from_percentage(f"{100 * i / 73:.2f}".replace(".", ",")), i)
        for x in ("3,50", "94,51", "15.07", "-1,00", "1,4", "100,01"):
            with self.assertRaises(ValueError):
                study.from_percentage(x)

    def test_source(self):
        # Checked separately against the pinned PDF. Keep that check offline here.
        data = (HERE / "counts.csv").read_bytes().replace(b"\r\n", b"\n")
        self.assertEqual(hashlib.sha256(data).hexdigest(),
                         "866f44c470a889a75beead5b0439ab4b27340c81f7623088b924390f5e8d4bfb")
        counts = study.read_counts()
        self.assertEqual(counts["G_front_sup"][2][:4], (11, 8, 12, 9))
        self.assertEqual(counts["Pole_occipital"][2][:4], (69, 69, 67, 69))
        d = [row[:4] for _, notes, row in counts.values() if "d" in notes]
        self.assertEqual(len(d), 17)
        self.assertEqual(tuple(map(sum, zip(*d))), (148, 65, 77, 65))
        self.assertEqual(sum(map(min, d)), 50)

    def test_object_contrast(self):
        records = study.read_counts()
        # Objects, two signs in different regions. Keep every other cell
        # unchanged in one of the full synthetic records.
        for front, answer in [(set(range(43, 73)), 26), (set(range(30)), 30)]:
            data = study.synthetic(records, "pole", "same", True)["regions"]
            data["Pole_occipital"][1] = "1" * 69 + "0" * 4
            data["G_front_sup"][5] = "".join("1" if i in front else "0" for i in range(73))
            for name, (_, _, counts) in records.items():
                self.assertEqual(tuple(bits.count("1") for bits in data[name]), counts)
            both = sum(a == b == "1" for a, b in
                       zip(data["Pole_occipital"][1], data["G_front_sup"][5]))
            self.assertEqual(both, answer)

    def test_when_the_five_can_disappear(self):
        records = study.read_counts()
        pole = study.synthetic(records, "pole", "same", False)
        self.assertEqual(pole["total"], 55)
        for group in ("d-plus-one", "pfc", "d-either"):
            full = study.synthetic(records, group, "same", True)
            # Renumbering the two disjoint selections independently lets
            # the pole group fit inside the other. Both start at index 0.
            self.assertLessEqual(set(pole["qualifying_indices"]), set(full["qualifying_indices"]))

    def test_no_missing_interior_count(self):
        records = study.read_counts()
        self.assertEqual(sum(min(row[4:]) for _, marks, row in records.values()
                             if "d" in marks), 167)
        for names, start in study.selections(records).values():
            self.assertIsNone(gap(study.selected_table(records, names, start)))

    def test_exact_inputs_to_the_lean_theorems(self):
        with (HERE / "counts.csv").open() as f:
            _, *rows = list(csv.reader(f))
        data = [list(map(int, row[3:7])) for row in rows if "d" in row[2]]
        pole, = [list(map(int, row[3:7])) for row in rows if row[1] == "Pole_occipital"]
        proof = (HERE.parents[1] / "proof" / "Overlap.lean").read_text(encoding="utf-8")
        start = proof.index("def marked ")
        end = proof.index("private theorem fits ", start)
        expected = (
            f"def marked (i : Fin {len(data)}) (j : Fin 4) : ℕ :=\n"
            "  let data := [\n    " + ",\n    ".join(map(str, data)) + "]\n"
            "  (data.getD i.val []).getD j.val 0\n\n"
            "def poleCount (j : Fin 4) : ℕ :=\n"
            f"  {pole}.getD j.val 0\n\n"
        )
        self.assertEqual(proof[start:end], expected)

    def test_all_published_endpoints(self):
        with (HERE / "counts.csv").open() as f:
            header, *raw = list(csv.reader(f))
        selected_d = [r[1] for r in raw if r[2] in ("d", "cd")]
        names = {
            "superior": ["G_front_sup"], "pole": ["Pole_occipital"],
            "pair": ["G_and_S_cingul-Mid-Ant", "G_front_middle"],
            "frontal": [r[1] for r in raw[24:]], "posterior": [r[1] for r in raw[:24]],
            "d-plus-one": selected_d + ["S_front_inf"],
            "d-either": selected_d,
            "pfc": [r[1] for r in raw[24:] if r[2] not in ("a", "abc")],
            "pfc-without-c": [r[1] for r in raw[24:] if r[2] in ("", "b", "d")],
            "d-only": [r[1] for r in raw if r[2] == "d"],
            "d": selected_d, "d-deactivation": selected_d, "pole_without_d": selected_d,
        }
        self.assertEqual((len(names["pfc"]), len(names["pfc-without-c"])), (21, 12))
        self.assertEqual(set(names["pfc"]) - set(selected_d), {
            "S_front_inf", "G_orbital", "Lat_Fis-ant-Horizont", "Lat_Fis-ant-Vertical",
        })
        records = study.read_counts()
        results = study.summary(records)
        self.assertEqual({k: tuple(v.values()) for k, v in results.items()}, EXPECTED)
        for group, bounds in EXPECTED.items():
            for key, pair in zip(("same", "varying", "extra"), bounds):
                for high in (False, True):
                    data = study.synthetic(records, group, key, high)
                    self.assertTrue(data["synthetic"])
                    self.assertEqual(list(data["columns"]), header[3:])
                    matrix = data["regions"]
                    self.assertEqual(len(matrix), 48)
                    for _, name, _, *values in raw:
                        self.assertEqual(len(matrix[name]), 8)
                        for count, bits in zip(values, matrix[name]):
                            self.assertEqual(len(bits), 73)
                            self.assertFalse(set(bits) - {"0", "1"})
                            self.assertEqual(bits.count("1"), int(count))
                    accepted = []
                    for p in range(73):
                        sign = {"d-deactivation": 4, "d-either": None}.get(group, 0)
                        ok = literal(matrix, names[group], sign, p)[key]
                        if group == "pole_without_d":
                            ok = not ok and all(s[p] == "1" for s in matrix["Pole_occipital"][:4])
                        if ok:
                            accepted.append(p)
                    self.assertEqual(data["qualifying_indices"], accepted)
                    self.assertEqual(len(accepted), pair[high])

    def test_each_pair(self):
        records = study.read_counts()
        checks = list(study.pair_checks(records))
        self.assertEqual(len(checks), 136)
        self.assertEqual(sum(joint < loose for _, loose, joint in checks), 10)
        for names, loose, joint in checks:
            self.assertLessEqual(joint, loose)
            t = study.selected_table(records, names, 0)
            for rule in ("same", "varying", "extra"):
                for high in (False, True):
                    t.witness(rule, high)

    def test_witness_cli(self):
        cmd = [sys.executable, "-B", str(HERE / "study.py"), "--witness", "d", "extra", "max"]
        result = json.loads(subprocess.check_output(cmd))
        self.assertEqual(result["total"], 65)
        self.assertEqual(len(result["regions"]), 48)
        bad = subprocess.run(cmd[:-1] + ["average"], capture_output=True)
        self.assertNotEqual(bad.returncode, 0)


if __name__ == "__main__":
    unittest.main()
