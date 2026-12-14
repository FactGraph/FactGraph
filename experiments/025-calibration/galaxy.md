# Three supernovae in one galaxy

We wanted to know why a change elsewhere in the catalogue could [take 1997bq off our review list](which.md). Before looking for a cause in the update, it helps to ask why 1997bq was so close to our cutoff in the first place.

Three supernovae went off in [NGC 3147](https://academic.oup.com/mnras/article/527/3/8015/7440008). Pantheon+ lists exactly the same coordinates for the host galaxy each time. The distance table uses two different redshifts.

| Supernova | Redshift file | Has group data? | Host zHD | Group zHD | zHD in distance table |
| --- | --- | --- | ---: | ---: | ---: |
| 1997bq | [102](https://github.com/PantheonPlusSH0ES/DataRelease/blob/82af1443540fa9e046c317545c9b93cbbad573f8/Pantheon%2B_Data/1_DATA/all_redshifts_PVs.csv#L102) | Yes | 0.01044 | 0.01079 | [0.01079](https://github.com/PantheonPlusSH0ES/DataRelease/blob/82af1443540fa9e046c317545c9b93cbbad573f8/Pantheon%2B_Data/4_DISTANCES_AND_COVAR/Pantheon%2BSH0ES.dat#L124) |
| 2008fv | [101](https://github.com/PantheonPlusSH0ES/DataRelease/blob/82af1443540fa9e046c317545c9b93cbbad573f8/Pantheon%2B_Data/1_DATA/all_redshifts_PVs.csv#L101) | Yes | 0.01044 | 0.01079 | [0.01079](https://github.com/PantheonPlusSH0ES/DataRelease/blob/82af1443540fa9e046c317545c9b93cbbad573f8/Pantheon%2B_Data/4_DISTANCES_AND_COVAR/Pantheon%2BSH0ES.dat#L125) |
| 2021hpr | [668](https://github.com/PantheonPlusSH0ES/DataRelease/blob/82af1443540fa9e046c317545c9b93cbbad573f8/Pantheon%2B_Data/1_DATA/all_redshifts_PVs.csv#L668) | No | 0.01044 | | [0.01044](https://github.com/PantheonPlusSH0ES/DataRelease/blob/82af1443540fa9e046c317545c9b93cbbad573f8/Pantheon%2B_Data/4_DISTANCES_AND_COVAR/Pantheon%2BSH0ES.dat#L120) |

Galaxy motions complicate estimates of distance from redshift. One approach uses the average redshift of a group of galaxies. [Carr et al.](https://www.cambridge.org/core/journals/publications-of-the-astronomical-society-of-australia/article/pantheon-analysis-improving-the-redshifts-and-peculiar-velocities-of-type-ia-supernovae-used-in-cosmological-analyses/04703793D11AF4039A59FF5D6BAC0B74) describe both sets of columns. Here `zHD` is the redshift used to place the supernova on the Hubble diagram.

The release warns that some [photometry headers](https://github.com/PantheonPlusSH0ES/DataRelease/blob/82af1443540fa9e046c317545c9b93cbbad573f8/Pantheon%2B_Data/1_DATA/README) are out of date. We checked the overrides for redshift in the cosmic microwave background frame. The numbers for [1997bq](https://github.com/PantheonPlusSH0ES/DataRelease/blob/82af1443540fa9e046c317545c9b93cbbad573f8/Pantheon%2B_Data/1_DATA/header_overrides/REDSHIFT_CMB.txt#L1051) and [2008fv_comb](https://github.com/PantheonPlusSH0ES/DataRelease/blob/82af1443540fa9e046c317545c9b93cbbad573f8/Pantheon%2B_Data/1_DATA/header_overrides/REDSHIFT_CMB.txt#L1477) match the group column. The number for [2021hpr](https://github.com/PantheonPlusSH0ES/DataRelease/blob/82af1443540fa9e046c317545c9b93cbbad573f8/Pantheon%2B_Data/1_DATA/header_overrides/REDSHIFT_CMB.txt#L1653) matches the host column. The [velocity override](https://github.com/PantheonPlusSH0ES/DataRelease/blob/82af1443540fa9e046c317545c9b93cbbad573f8/Pantheon%2B_Data/1_DATA/header_overrides/VPEC.txt) is −255.9029 km/s for all three.

The files show the split. They don't tell us why the group fields are empty for 2021hpr.

## How much does the choice matter here?

We ran two extra fits for each catalogue. In the first we copied the redshift pair from the distance row for 2021hpr onto all three rows. In the second we used the pair from 1997bq for all three. The pair consists of `zHD` and the heliocentric redshift `zHEL`. We took the printed distance-table values throughout. The residuals below are for 1997bq. The flag counts cover all 1,590 rows.

| Values used on the three rows | Residual before | Residual after | Flags before | Flags after |
| --- | ---: | ---: | ---: | ---: |
| As released | −3.3144σ | −2.9834σ | 11 | 11 |
| All at 0.01044 and 0.00938 | −1.7325σ | −1.4015σ | 10 | 11 |
| All at 0.01079 and 0.00973 | −1.8438σ | −1.5129σ | 10 | 11 |

With either common pair, 1997bq starts well inside the cutoff. The original result depends on a choice we inherited before we compared the two brightness files.

These are sensitivity checks on our explorer. We changed only the redshifts used in the predictions. We held the brightness corrections and covariance fixed. A new analysis of the observations would have to revisit those choices too. We haven't established that any particular treatment is right.

All three rows are marked as calibrators. Our fit uses supernova brightnesses and the seven DESI bins. We do not use the Cepheid distances. The [Pantheon+ analysis with Cepheid anchors](https://arxiv.org/pdf/2202.04077#page=6) uses a different residual for those hosts in equation 14. This example tells us nothing about a change to the published Hubble constant.

## Check it

Run `make fetch` from the repository root. If you already have the two brightness files and the original data, `make fetch-redshifts` adds just the [three source files](../../data/Redshifts.sha256). Then run `make check-galaxy`.

[The check](verify_galaxy.py) joins the three records by name and line. It checks the host coordinates and both overrides. For each changed redshift it recomputes the distance at all 501 grid points. It compares the winning grid point and all 1,590 residuals in each of the six fits with [an independent Rust calculation](../../examples/refit.rs).
