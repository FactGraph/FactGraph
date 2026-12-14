"""Source checks and redshift sensitivity for NGC 3147. See galaxy.md."""

import csv
from decimal import Decimal as D
from hashlib import sha256
import unittest

import numpy as np
from scipy.integrate import quad

from calibration import checked_files, DATA, table
from influence import LIMIT, Replay, sky
from verify_influence import rust_refits


def override(text, cid):
    """A missing or repeated key must not silently pick a value."""
    (value,) = [
        D(v) for _, name, v in map(str.split, text.splitlines()[1:]) if name == cid
    ]
    return value


class Galaxy(unittest.TestCase):
    def test_records(self):
        files = {}
        for line in (DATA / "Redshifts.sha256").read_text().splitlines():
            digest, name = line.split()
            path = DATA / name
            data = path.read_bytes()
            self.assertEqual(sha256(data).hexdigest(), digest)
            files[path.name] = data.decode()
        cat = table(checked_files(DATA)[0])
        host = {
            i: row
            for i, row in enumerate(
                csv.DictReader(files["all_redshifts_PVs.csv"].splitlines()), 2
            )
            if row["host"] == "NGC 3147"
        }
        self.assertEqual(set(host), {101, 102, 668})
        # Catalogue line, host line, name in both files, use of group fields.
        for line, i, cid, snid, use in [
            (120, 668, "2021hpr", "2021hpr", False),
            (124, 102, "1997bq", "1997bq", True),
            (125, 101, "2008fv_comb", "2008fv", True),
        ]:
            entry, row = host[i], cat[line]
            self.assertEqual((entry["SNID"], row["CID"]), (snid, cid))
            self.assertEqual(
                (entry["RA_host"], entry["Dec_host"]), ("154.223540", "73.400750")
            )
            self.assertEqual((entry["zHD"], entry["zhel"]), ("0.01044", "0.009380"))
            self.assertEqual(entry["in_group"], "1" if use else "0")
            self.assertEqual(entry["zHD_group"], "0.01079" if use else "")
            self.assertEqual(row["zHD"], entry["zHD_group" if use else "zHD"])
            self.assertEqual(row["zHEL"], "0.00973" if use else "0.00938")
            cmb = override(files["REDSHIFT_CMB.txt"], cid)
            self.assertEqual(cmb, D(entry["zcmb_group" if use else "zcmb"]))
            self.assertEqual(f"{cmb:.5f}", row["zCMB"])
            velocity = override(files["VPEC.txt"], cid)
            self.assertEqual(velocity, D("-255.902900"))
            self.assertEqual(f"{velocity:.3f}", row["VPEC"])
            self.assertEqual(row["IS_CALIBRATOR"], "1")

    def test_three_redshift_choices(self):
        fit = Replay()
        trio = np.flatnonzero(np.isin(fit.lines, [120, 124, 125]))
        requests, expected = [], []
        for z, hel, targets in [
            (None, None, (-3.314438, -2.983436)),
            (0.01044, 0.00938, (-1.732450, -1.401473)),
            (0.01079, 0.00973, (-1.843849, -1.512870)),
        ]:
            zs, hs, x = sky.z.copy(), sky.hel.copy(), fit.x.copy()
            if z is not None:
                zs[trio], hs[trio] = z, hel
                # Reintegrate at the new redshift for every matter fraction.
                dm = np.array(
                    [
                        quad(lambda t: (1 + m * ((1 + t) ** 3 - 1)) ** -0.5, 0, z)[0]
                        for m in sky.omega
                    ]
                )
                x[trio] = sky.mag[trio, None] - 23.8 - 5 * np.log10((1 + hel) * dm)
            for revised, target in enumerate(targets):
                shift = revised * fit.delta
                requests.append((sky.mag + shift, zs, hs))
                j, residuals = fit.refit(x + shift[:, None])
                self.assertAlmostEqual(residuals[fit.target], target, places=5)
                self.assertEqual(
                    np.sum(abs(residuals) > LIMIT), 11 if z is None else 10 + revised
                )
                expected.append((j, residuals))
        for (j, residuals), (index, rust) in zip(
            expected, rust_refits(requests), strict=True
        ):
            self.assertEqual(j, index)
            np.testing.assert_allclose(residuals, rust, atol=2e-6, rtol=0)


if __name__ == "__main__":
    unittest.main()
