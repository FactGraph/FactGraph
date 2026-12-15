"""Check that shorthand gives exactly the authored structures, including operator order."""
import json
from pathlib import Path
import unittest
from expand import expand, expression, repeated_channel_weights, unique


class Expansion(unittest.TestCase):
    def test_order(self):
        tree = expression("a * (b - 0.1) / max(1, n) ** 2", {"a","b","n"})
        self.assertEqual(tree, {
            "op":"div",
            "a":{"op":"mul","a":{"op":"param","name":"a"},"b":{"op":"sub","a":{"op":"param","name":"b"},"b":{"op":"lit","v":0.1}}},
            "b":{"op":"pow","a":{"op":"max","a":{"op":"lit","v":1},"b":{"op":"param","name":"n"}},"b":{"op":"lit","v":2}}
        })

    def test_case(self):
        model = {"params":[{"name":"p","source":{"kind":"evidence","id":"table"}}],
                 "mechanisms":[{"effects":[{"per_person_nzd":"p * (move_tenths/1000)"}]}],
                 "notes":["max(1, p)"]}
        result=expand({"case":model, "readings":[]})["case"]
        self.assertEqual(result["params"],model["params"])
        self.assertEqual(result["notes"],model["notes"])
        self.assertEqual(result["mechanisms"][0]["effects"][0]["per_person_nzd"]["op"],"mul")

    def test_channel_weight(self):
        for channel, name in [("treaty_duty", "treaty_trump_factor"),
                              ("language", "symbolic_trump_factor")]:
            effect = {"group": "g", "channel": channel,
                      "per_person_nzd": expression(f"-v * {name} * share", {"v", name, "share"})}
            case = {"mechanisms": [{"id": "m", "effects": [effect]}]}
            self.assertEqual(list(repeated_channel_weights(case)), [("m", "g", name)])
            effect["per_person_nzd"] = expression("-v * share", {"v", "share"})
            self.assertEqual(list(repeated_channel_weights(case)), [])

    def test_limits(self):
        for bad in ["a.real", "a[1]", "a + x", "a ^ 2", "min(a,1,2)", "1e999", "a()", "1 == a", True, None]:
            with self.assertRaises((ValueError,SyntaxError)):
                expression(bad,{"a"})
        with self.assertRaises(ValueError):
            json.loads('{"id":"first","id":"second"}',object_pairs_hook=unique)
        with self.assertRaises(ValueError):
            expand({"case":{"params":[{"name":"x"},{"name":"x"}]}, "readings":[]})


if __name__ == "__main__":
    unittest.main()
