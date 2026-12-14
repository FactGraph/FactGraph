# Eleven rows before, eleven after

Which supernovae should we take a second look at?

We tried a simple rule in the [sky explorer](../../web/). Compare each observation with what the others predict for it. Flag a row if the difference is more than three conditional standard deviations in either direction.

Using the original Pantheon+ magnitudes we flagged eleven rows. Taylor Hoyt [published an update](https://github.com/tjhoyt/panplus_CorrectedLowZ/tree/59ccc4bbee7764094840477f5fee7b00d44ed645) that changed 114 magnitudes. On our 501-point grid the new fit also flagged eleven.

Two entries on the list of jobs for the next reader changed.

| Supernova | Original magnitude | Revised magnitude | Original residual | Revised residual |
| --- | ---: | ---: | ---: | ---: |
| [1997bq](https://github.com/PantheonPlusSH0ES/DataRelease/blob/82af1443540fa9e046c317545c9b93cbbad573f8/Pantheon%2B_Data/4_DISTANCES_AND_COVAR/Pantheon%2BSH0ES.dat#L124) | 13.81530 | [13.81530](https://github.com/tjhoyt/panplus_CorrectedLowZ/blob/59ccc4bbee7764094840477f5fee7b00d44ed645/Pantheon%2BSH0ES_HoytFixLowZbiasCorr.dat#L124) | −3.3144σ | −2.9834σ |
| [2017ciy](https://github.com/PantheonPlusSH0ES/DataRelease/blob/82af1443540fa9e046c317545c9b93cbbad573f8/Pantheon%2B_Data/4_DISTANCES_AND_COVAR/Pantheon%2BSH0ES.dat#L584) | 17.26470 | [17.33563](https://github.com/tjhoyt/panplus_CorrectedLowZ/blob/59ccc4bbee7764094840477f5fee7b00d44ed645/Pantheon%2BSH0ES_HoytFixLowZbiasCorr.dat#L584) | +2.7802σ | +3.1229σ |

1997bq came off the list by just 0.0166σ. Its own measurement didn't change. [Which corrections took it off the list?](which.md)

We selected the best grid point using all the rows. At that point we predicted each reading from the others. As a check we also left out each reading in turn when selecting the grid point. All four lists stayed the same, with and without DESI in both catalogues.

Some rows share a great deal of their uncertainty. In the published covariance matrix, 1997bq has a correlation of 0.93 with 2021hpr and 0.84 with 2008fv. None of those three magnitudes changed. [All three share a galaxy](galaxy.md), but the distance table uses two redshifts. The fit also estimates a common brightness scale. A change elsewhere can shift what the other rows predict for 1997bq.

For that row the square root of the covariance diagonal is 0.234 mag. Once we condition on the other rows at the best grid point, the standard deviation is just 0.036 mag. Checking only the changed inputs would have put 2017ciy on the list and left 1997bq there.

We chose this pair after seeing the results. A flag is a request to look again. We haven't found a fault in either observation.

## Try it

From the repository root, run `make fetch` and `make serve`. If you already have the original releases, `make fetch-hoyt` downloads just the extra files. Restart the server after the download.

1. Open [the explorer](http://127.0.0.1:48318/). It starts with the original release and the supernovae alone.
2. Open **Audit**. Click **Compare default fits with all DESI bins**. That uses 13 measurements in seven redshift bins and one ruler shared across the bins.
3. Click **1997bq**. Switch between **Original** and **Hoyt update**. Watch the conditional residual move. Now try **SN2017ciy**.

With the supernovae alone, 1997bq stays on the list. Its residual goes from −3.3554σ to −3.0329σ. In that run the count goes from eleven to twelve.

## Which other answers move?

We use the same matter grid and priors in both runs. We use the original covariance throughout. The [calibration check](calibration.md) explains what we could reproduce and where we rely on the authors.

| Question | Original | Hoyt update |
| --- | ---: | ---: |
| Mean matter fraction in flat ΛCDM from supernovae alone | 0.33226 | 0.34136 |
| Mean after adding all seven DESI bins | 0.30459 | 0.30637 |
| Log₁₀ Bayes factor against the exact mimic from supernovae alone | 0 | 0 |
| With all seven bins and a shared ruler | 37.405 | 37.032 |
| With all seven bins and a separate ruler per bin | 6.979 | 6.779 |

The alternative model coasts at constant expansion speed. We gave it a brightness change that matches the predictions of flat ΛCDM exactly. The [proof that the two brightness families tie](../../proof/Twin.lean) applies to either file. We could have kept that conclusion before seeing a single revised value.

Of the 127 nonempty subsets of the seven bins, five change which model they favour under the shared ruler. All five comparisons are close. The absolute log₁₀ Bayes factor stays below 0.25 in both runs. We looked at every subset, so picking those five gives us no new evidence for either model.

Which single comparison would teach us the most? We scored the expected reduction in uncertainty about the two models from a pair of distances in one bin. The forecast can use the supernova data and the errors on the distances. It can't see the measured distances. The bin at redshift 2.33 comes first both times. The runner-up changes. The forecast at 0.510 beats 1.321 by 0.079 bits in the original fit. In the update, 1.321 wins by 0.015 bits. These are rankings of single tests. A plan for a second measurement after hearing the first answer would be a different calculation.

## What did we need to redo?

The [engine](../../src/graph.rs) keeps the same row numbers in both releases. It includes the change in magnitudes as one extra column in the [covariance calculation](../../src/gaussian.rs). Switching releases reuses that work. For example, if we leave out all 113 changed rows in our sample, the second run can reuse the entire fit. All the original DESI observations and their errors stand either way.

The [tests](test_calibration.py) check both lists and all 128 subsets including the empty one. A [separate calculation](../../tests/independent.py) solves the covariance system afresh for 19 scenarios. These checks tell us which jobs change under the stated rules. We haven't measured whether a researcher with the graph finds them faster than a researcher with careful notes.

Run `make check-calibration` for the file and list checks. To repeat the separate calculation, run `uv run --no-project --with numpy --with scipy python tests/independent.py`. The explorer's JSON export includes a `request` object. You can pass it on one line to `target/release/factgraph batch`. A plain scenario still selects the original release.

[What if an import skipped some of the corrections?](../026-recheck/) Both files put 2009dc on the list. A partial import can take it off.
