# The supernova we left out

[Line 100](https://github.com/PantheonPlusSH0ES/DataRelease/blob/82af1443540fa9e046c317545c9b93cbbad573f8/Pantheon%2B_Data/4_DISTANCES_AND_COVAR/Pantheon%2BSH0ES.dat#L100) records SN 2013cs. The sky explorer has never used that row in its fit. Hoyt included it when fitting the correction we apply to 113 other rows. Removing it at that step changes those magnitudes by less than 0.00043 mag each. The median uncertainty from the covariance diagonal for those rows is 0.154 mag.

| Step | Redshift field | Rule | Rows |
| --- | --- | --- | ---: |
| Estimate the offset in galaxy masses | `zHEL` | Split at 0.15 and compare with another set of masses | See [the reported medians](https://github.com/tjhoyt/panplus_CorrectedLowZ/blob/59ccc4bbee7764094840477f5fee7b00d44ed645/mass_offset.json) |
| Fit two curves for the brightness correction | `zCMB` | Above 0.01 and below 0.15 | 713 |
| Fit the expansion models | `zHD` | Above 0.01 | 1,590 |

SN 2013cs has `zCMB = 0.01029` and `zHD = 0.00935`. It qualifies for the second step. It misses the third.

## What we could check

The [original file](https://github.com/PantheonPlusSH0ES/DataRelease/blob/82af1443540fa9e046c317545c9b93cbbad573f8/Pantheon%2B_Data/4_DISTANCES_AND_COVAR/Pantheon%2BSH0ES.dat) has the same SHA-256 digest as the input to [Hoyt's calculation](https://github.com/tjhoyt/panplus_CorrectedLowZ/tree/59ccc4bbee7764094840477f5fee7b00d44ed645). All 1,701 data lines look different in a text comparison with the [output](https://github.com/tjhoyt/panplus_CorrectedLowZ/blob/59ccc4bbee7764094840477f5fee7b00d44ed645/Pantheon%2BSH0ES_HoytFixLowZbiasCorr.dat). Numbers such as −9 can be written as −9.0. Read the numbers and only one column differs, `m_b_corr`. Three names also change. The [check](calibration.py) accounts for each and compares every field in order.

* **114 light curves** get new magnitudes. They have 102 different identifiers. The sky explorer retains 113 of the curves and 101 of the identifiers.
* **Six curves** contribute to the correction but miss the explorer's cut. Of those six, only 2013cs gets a new magnitude.
* **One name** changes in the rows we use. Line 125 goes from `2008fv_comb` to `2008fv`. We retain the original name.

Run `python3 -B experiments/025-calibration/calibration.py` after fetching the data. It fits the two cubics with exact fractions using the printed decimals. It checks the result against both the full file and the [list of changes](https://github.com/tjhoyt/panplus_CorrectedLowZ/blob/59ccc4bbee7764094840477f5fee7b00d44ed645/Pantheon%2BSH0ES_HoytLowZbiasCorr_corrections.dat). The largest difference from a published magnitude is less than 5 × 10⁻¹⁵ mag.

We repeated the calculation after removing line 100 **before** fitting those curves. We held the mass offset fixed. The same 113 corrections reached the explorer. Every one changed. The absolute differences range from 0.0000011 to 0.000429 mag. This is a test of which calculations depend on that observation. The released file includes the row in the calibration.

## Which way does the correction go?

[Appendix F of Hoyt et al.](https://iopscience.iop.org/article/10.3847/1538-4357/aeb099/pdf#page=29) reports a distance modulus shift of −0.073 mag for the affected observations. The authors say they applied the shifts in bias correction to the magnitude column before running their cosmology fits. Which quantity should we add?

The [released program](https://github.com/tjhoyt/panplus_CorrectedLowZ/blob/59ccc4bbee7764094840477f5fee7b00d44ed645/extract_lowz_bias_correction.py#L86-L95) fits one cubic to the published bias corrections for each of two host mass groups. For a row that crosses the mass threshold, it takes the high curve minus the low curve at that colour. It [subtracts that difference from the old magnitude](https://github.com/tjhoyt/panplus_CorrectedLowZ/blob/59ccc4bbee7764094840477f5fee7b00d44ed645/extract_lowz_bias_correction.py#L159-L165).

For SN 2013cs the reported bias term goes from 0.04590 to about −0.05363. The difference is about −0.09953. Subtracting it takes the magnitude from 13.08230 to about 13.18183. The change in the bias term and the change in the magnitude point in opposite directions.

All 114 magnitudes increase. The mean increase is 0.07220 mag for those rows and 0.01154 mag across the 713. The numbers in the appendix are close in size and have the sign of the change in the bias correction. A reader applying that sign directly to the magnitudes would move them the wrong way.

The matter fraction in [our fit](README.md) moves in the same direction as the authors’ [reported increase from 0.332 to 0.342](https://iopscience.iop.org/article/10.3847/1538-4357/aeb099/pdf#page=14). Our revised estimate rounds to 0.341. Our calculation uses the released magnitudes in the explorer's own model.

Three further choices matter if you repeat the check.

* The appendix describes splines. We used the single cubic per group that the code fits.
* The appendix gives a mass range up to 9.99. [Line 693](https://github.com/PantheonPlusSH0ES/DataRelease/blob/82af1443540fa9e046c317545c9b93cbbad573f8/Pantheon%2B_Data/4_DISTANCES_AND_COVAR/Pantheon%2BSH0ES.dat#L693) has 9.99601 and gets a new magnitude. We used the program's test. The old log mass must be below 10 and the shifted value above 10.
* The full output file still carries the original `MU_SH0ES`, `HOST_LOGMASS` and `biasCor_m_b` columns. The original distance modulus minus the original magnitude is 19.253 to within 0.0001 mag. That check fails for exactly the 114 revised rows if you keep reading the old distance modulus. The explorer reads `m_b_corr` directly.

## Where we relied on the authors

The high and low medians differ by about 0.59893 dex. We checked that subtraction. [The release](https://github.com/tjhoyt/panplus_CorrectedLowZ/tree/59ccc4bbee7764094840477f5fee7b00d44ed645#mass-offset) does not include the per-object mass table used to estimate the medians. We took the offset as given. As a sensitivity check, pairing the lowest reported high-redshift median endpoint with the highest low-redshift endpoint gives 110 corrections. Pairing the other two endpoints gives 121. We don't know the joint coverage of those endpoints. We also followed the authors in retaining the original statistical and systematic covariance. We haven't tested how a new covariance model would affect the answers.

The original measurements come from [Scolnic et al.](https://arxiv.org/abs/2112.03863), [Brout et al.](https://arxiv.org/abs/2202.04077) and [Riess et al.](https://arxiv.org/abs/2112.04510). The update comes from [Hoyt et al.](https://arxiv.org/abs/2601.19424). For the seven distance bins we use [DESI DR2](https://arxiv.org/abs/2503.14738). The [original checksums](../../data/SHA256SUMS) and [three additional checksums](../../data/Hoyt.sha256) pin the inputs.
