from hashlib import sha256
import json
import os
from pathlib import Path
import subprocess
from tempfile import TemporaryDirectory
import unittest

from sources import annex, attachment, compare, ten
from votes import COLUMNS, HERE, read_votes, summarize


class Votes(unittest.TestCase):
    def test_named_votes(self):
        rows = read_votes()
        # Pin the jointly checked records. The tables alone miss swapped names.
        self.assertEqual(sha256((HERE / "votes.csv").read_text(encoding="utf-8").encode("utf-8")).hexdigest(),
                         "c4240506c200c741aa1ad4d396035c9b311c697d9813b8d4b93e7ed460ff0815")
        result = summarize(rows)
        self.assertEqual((len(rows), result["listed_in_may"]), (149, 143))
        self.assertEqual(result["recorded"], [138, 139, 128])
        self.assertEqual(result["amendment_by_paragraph_in_may"], [
            [0, 10, 4, 1], [75, 1, 0, 0], [14, 0, 30, 3], [2, 1, 2, 0],
        ])
        self.assertEqual(result["paragraph_by_july_on_full_list"], [
            [63, 2, 17, 9], [0, 4, 5, 3], [3, 2, 25, 6], [2, 0, 5, 3],
        ])
        self.assertEqual(result["yes_or_no_twice"], 86)
        self.assertEqual(result["opposite_votes"], 85)
        self.assertEqual(result["exceptions"], ["United States of America"])
        self.assertEqual(rows["United States of America"], ("N", "N", "N"))
        for country in ("Argentina", "Belarus", "Iran (Islamic Republic of)", "Russian Federation"):
            self.assertEqual(rows[country][1], "N")
        self.assertEqual(rows["Argentina"], ("", "N", ""))
        self.assertEqual(rows["Russian Federation"], ("Y", "N", "A"))
        july = result["july_after_no_then_yes"]
        self.assertEqual([len(v) for v in july.values()], [62, 2, 4, 7])
        self.assertEqual(july["N"], ["Armenia", "Cyprus"])

    def test_invalid_record(self):
        with TemporaryDirectory() as folder:
            path = Path(folder) / "votes.csv"
            for bad in ["X,Y,N,A", "Y,,,", "Z,Y,N,-", "Z,Y,N", ",Y,Y,N", " X,Y,N,N"]:
                path.write_text(",".join(COLUMNS) + "\nX,Y,N,\n" + bad + "\n", encoding="utf-8")
                with self.assertRaises(ValueError):
                    read_votes(path)


class Names(unittest.TestCase):
    def test_identifications(self):
        names = ten()
        self.assertEqual([int(r["number"]) for r in names], [9, 57, 80, 109, 141, 149, 160, 171, 218, 220])
        changed = [int(r["number"]) for r in names if r["name"] != r["as_recorded"]]
        self.assertEqual(changed, [141, 149, 160, 171, 218])
        self.assertEqual(names[8]["name"], "Youth Parli of Pakistan (YPP)")
        self.assertEqual(names[8]["as_recorded"], "Youth Parley of Pakistan (YPP)")

    def test_first_and_last(self):
        pages = ["#   Organization Name     Country\n1 Alpha       Example\n",
                 "2 Beta\n   Country on a separate line\n3 Gamma      Example"]
        self.assertEqual(attachment(pages, True), ["Alpha", "Beta", "Gamma"])
        sample = "Annex\nACTION 4 CHANGE\nZiinesaif’s Foundations Uganda\n8/8    25-11553"
        self.assertEqual(annex(sample), ["ACTION 4 CHANGE", "Ziinesaif’s Foundations Uganda"])
        with self.assertRaises(ValueError):
            annex(sample + "\nAnother annex")

    def test_no_automatic_name_repair(self):
        # Synthetic lists with the same two edits on other rows. A misplaced
        # name or the spelling from the speech must fail the exact test.
        first = [f"Entry {i}" for i in range(1, 224)]
        first[0] = "Initiative Congolaise pour l’Autonimisation de Femmes"
        first[1] = "L’ORGANISATION D’ANCRAGE POUR LE PROGRAMME DEVELOPPEMENT NATIONS UNIES"
        for row in ten():
            first[int(row["number"]) - 1] = row["name"]
        excluded = {r["name"] for r in ten()}
        second = [name for name in first if name not in excluded]
        final = first.copy()
        final[0] = final[0].replace("Autonimisation", "Autonomisation")
        final[1] = final[1].replace("DEVELOPPEMENT NATIONS UNIES", "DEVELOPPEMNT NATIONS UNIS")
        compare(first, second, second, final, ten())
        final[217], final[218] = final[218], final[217]
        with self.assertRaisesRegex(ValueError, "row 218"):
            compare(first, second, second, final, ten())
        final[217], final[218] = "Youth Parley of Pakistan (YPP)", final[217]
        with self.assertRaisesRegex(ValueError, "row 218"):
            compare(first, second, second, final, ten())


ROLL = "Paragraph 8 roll on page 7"
POSITION = "All ten are missing from the draft and back in their original positions in the decision"
PASSED = "The Assembly adopted the oral amendment to L.105"
IDENTIFIED = "The oral amendment that passed proposed those ten entries"
BACKED = "At least one no on the roll came from a delegation that backed the whole in its statement"
RESERVED = "At least one speaker backed the whole and dissociated from paragraph 8"


def missing(target, *leaves):
    runner = os.getenv("FACTGRAPH_REHEARSAL_GRAPH") or HERE.parents[1] / "target/release/examples/rehearsal_graph"
    args = [runner, HERE / "record.graph", "--missing", target, "--json"]
    for leaf in leaves:
        args += ["--without", leaf, "--allow", leaf]
    return json.loads(subprocess.check_output(args))


class Evidence(unittest.TestCase):
    def test_whole_and_part(self):
        report = missing(BACKED, ROLL)
        self.assertEqual(report["status"], "open")
        add, = report["support"]["additions"]
        self.assertEqual(add["observations"], [ROLL])
        self.assertEqual(len(add["routes"]), 4)
        reserved = missing(RESERVED, ROLL)
        self.assertEqual(reserved["status"], "supported")
        self.assertEqual(reserved["support"]["declared"], 2)
        for target in ("The US said it backed adoption",
                       "Argentina opposed giving the Assembly the final decision"):
            self.assertEqual(missing(target)["support"]["declared"], 0)

    def test_names_vs_positions(self):
        assumptions = missing(IDENTIFIED)["view"]
        self.assertEqual([int(a.split()[1]) for a in assumptions], [141, 149, 160, 171, 218])
        for match in assumptions:
            self.assertEqual(missing(POSITION, match)["status"], "supported")
            self.assertEqual(missing(PASSED, match)["status"], "supported")
            report = missing(IDENTIFIED, match)
            self.assertEqual(report["status"], "open")
            add, = report["support"]["additions"]
            self.assertEqual(add["assumptions"], [match])
        for leaf in ("Decision 79/565 and annex", "Draft decision L.105 and annex"):
            self.assertEqual(missing(POSITION, leaf)["status"], "open")
            self.assertEqual(missing(IDENTIFIED, leaf)["status"], "supported")
        for leaf in ("Vote and outcome on page 26", "Names in the record of Canada's motion on page 24"):
            self.assertEqual(missing(IDENTIFIED, leaf)["status"], "open")
            self.assertEqual(missing(POSITION, leaf)["status"], "supported")
        for target in ("All ten organizations attended the meeting in September",
                       "A Member State objected to number 218"):
            self.assertEqual(missing(target)["status"], "open")
