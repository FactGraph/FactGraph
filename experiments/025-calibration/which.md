# Which change took 1997bq off the list?

Undoing one row of the [Hoyt update](https://github.com/tjhoyt/panplus_CorrectedLowZ/blob/59ccc4bbee7764094840477f5fee7b00d44ed645/Pantheon%2BSH0ES_HoytFixLowZbiasCorr.dat#L302) puts 1997bq back on the list. Applying just that row to the original file leaves 1997bq on the list.

The row belongs to a different supernova, ASASSN-15uv. It changes by 0.2865 magnitude. The measurement of [1997bq](https://github.com/PantheonPlusSH0ES/DataRelease/blob/82af1443540fa9e046c317545c9b93cbbad573f8/Pantheon%2B_Data/4_DISTANCES_AND_COVAR/Pantheon%2BSH0ES.dat#L124) stays at 13.8153.

| Magnitudes used | Residual for 1997bq | Beyond 3σ? |
| --- | ---: | --- |
| Original file | −3.3144σ | Yes |
| Change only ASASSN-15uv | −3.2863σ | Yes |
| Change all 113 rows in our sample except ASASSN-15uv | −3.0116σ | Yes |
| Apply all 113 changes | −2.9834σ | No |

We chose 1997bq after seeing [both lists](README.md). Each time we fit flat ΛCDM on the same grid of 501 matter fractions. We include all seven DESI bins and share one ruler across them. We keep the published covariance. The list tells us which measurements to check under this particular rule.

## Three questions for the next reader

**What if we undo one correction?** The revised fit clears the threshold by 0.0166σ. Reversing ASASSN-15uv moves the residual back by 0.0282σ. None of the other 112 single reversions takes it far enough. The starting point matters. We haven't singled out a cause of the original discrepancy.

If we undo all the observations of one supernova together, there's a second answer. Reverting the three [2007ca rows](https://github.com/tjhoyt/panplus_CorrectedLowZ/blob/59ccc4bbee7764094840477f5fee7b00d44ed645/Pantheon%2BSH0ES_HoytFixLowZbiasCorr.dat#L166-L168) gives −3.0015σ. Reverting any one of the three leaves the flag off.

**How many corrections would suffice, starting from the original?** Any 43 leave the flag on. We found 44 that clear it by just 0.000092σ. Counting supernova identifiers instead, we need 44 of the 101 identifiers. Our example uses 50 rows. These are artificial mixtures of the two files. We can even leave out ASASSN-15uv and clear the flag if we apply only the other changes that push the residual towards zero.

**What if we vary just the offset in the [calibration](calibration.md)?** This is our test. Hoyt and colleagues published one offset. We keep the two fitted curves fixed. As the offset rises from zero to the published value, we apply each change when the galaxy's log mass crosses 10. The three observations of 2007ca share a mass of 9.44451. At an offset of exactly 0.55549 the test still fails because the sum must exceed 10. Just above it all three rows change together. The count in our fit goes from 105 to 108. The residual goes from −3.0172σ to −2.9992σ. This is the only crossing of the flag threshold along that path. It falls below even the low end of the [range we tried from the reported median uncertainties](calibration.md#where-we-relied-on-the-authors).

## How stable is 44?

The count depends on the grid. Our 44 changes pick point 152, counting from zero. At the next point, 153, even the 45 largest effects fall short. The following check holds the grid fixed.

Allow each of the 1,590 magnitudes to move independently by up to 0.00005 mag. Give a row the same movement in both files. Keep the increments, redshifts and covariance fixed. This tests one scale of numerical sensitivity. It doesn't model measurement errors.

The two complete lists stay exactly as they were. The minimum number of changes can take **every value from 42 to 47**.

| Movement in millionths of a magnitude | Minimum rows | Upper bound for one fewer | Residual we reached |
| ---: | ---: | ---: | ---: |
| +49 | 42 | −3.002265σ | −2.999688σ |
| +30 | 43 | −3.001748σ | −2.999187σ |
| 0 | 44 | −3.002441σ | −2.999908σ |
| −10 | 45 | −3.000992σ | −2.998704σ |
| −30 | 46 | −3.000872σ | −2.998606σ |
| −49 | 47 | −3.000666σ | −2.998496σ |

The table shows rounded results. For these six examples we moved only the 1,477 rows whose magnitudes matched across the two files. A positive number in the table moves each reading in the direction that increases the 1997bq residual. A negative number moves it the other way. We used the sign of the corresponding weight in the formula below.

This robustness result is specific to magnitudes. In the revised fit, change only the Hubble diagram redshift of 1997bq from 0.01079 to 0.010794. Both print as 0.01079 at five decimal places. The residual goes to −3.0057σ and the flag returns. This is a constructed input. We have no evidence that the extra digit was 4. We also haven't bounded the effects of rounding the covariance matrix. [The three supernovae in NGC 3147](galaxy.md) give us a larger redshift sensitivity check.

## How we ruled out every smaller set

Let $Q$ be the inverse covariance after integrating the common brightness scale. Let $x_j$ be the original vector of measurement minus prediction at grid point $j$. Write $d_i$ for the published increment on row $i$. For target row $t$ the conditional residual after applying a subset $S$ is

$$
r_j(S) = \frac{(Q x_j)_t}{\sqrt{Q_{tt}}} + \sum_{i\in S}\frac{Q_{ti}d_i}{\sqrt{Q_{tt}}}.
$$

The 113 individual effects in the sum are the same at every grid point. Of these, 86 are positive and 27 negative. The starting value depends on which grid point wins.

To check the winner, compare each point with point 152. The change to the log score contains a quadratic term in the selected increments. The same term appears at every grid point and cancels in the difference. The gain of point $j$ relative to point 152 is

$$
\sum_{i\in S} d_i \left[(Qx_{152})_i - (Qx_j)_i\right].
$$

For each competitor we grant it every positive term and none of the negative ones. Only 152 and 153 can still win. They win on the original and revised files respectively.

Now take the more favourable starting residual of those two and add the 43 largest effects. Even this upper bound is below −3. Then fit the 44 largest changes together. Point 152 wins and the flag clears. If the fit had picked a different point and missed, sorting the effects alone would not have proved a minimum.

For the sensitivity check we also let each input push each score difference as far as it can. A linear sum with weights $w_i$ can move by at most $0.00005\sum_i |w_i|$. The two endpoints keep their winners and every row stays on the same side of the cutoff. For 1997bq the bound is 0.005627σ. Even with that much help, 41 rows reach at most −3.00195σ. In the other direction, the same 47 rows always pick point 152 and stay within 3σ.

## Check the calculation

After `make fetch`, run `make proof-influence`. To see every selected file line, run

```sh
uv run --no-project --with numpy --with scipy python -B experiments/025-calibration/influence.py --json
```

[Lean](../../proof/Influence.lean) proves the cancellation for a symmetric matrix and the counting step for real coefficients. It also bounds the effect of perturbing the inputs to a linear sum. [Python](influence.py) computes the coefficients numerically. It rounds the individual bounds outwards in units of $2^{-32}$ before adding them. This step covers the sums given those coefficients. Lean doesn't check the input files, the covariance solves or the floating-point calculations that produced the coefficients.

[The tests](verify_influence.py) also give [Rust](../../examples/refit.rs) 23 complete catalogues to fit from scratch. They compare every conditional residual and the winning index with the calculation above. The largest absolute difference in 36,570 residuals on our machine was 0.00000018σ. This is a cross-check on those fits. It doesn't bound the numerical error for every possible subset.
