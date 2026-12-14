# One more row to check

Both catalogues put [SN 2009dc](https://github.com/PantheonPlusSH0ES/DataRelease/blob/82af1443540fa9e046c317545c9b93cbbad573f8/Pantheon%2B_Data/4_DISTANCES_AND_COVAR/Pantheon%2BSH0ES.dat#L300) on our list. Its brightness entry reads 15.0938 in both. What happens if someone imports only part of the update?

It depends on what can go wrong with the import. If it stopped partway down the file, 2009dc stays on the list. The same holds if all observations of each supernova move together. Let someone pick individual rows and 2009dc can disappear.

[Yamanaka and colleagues](https://iopscience.iop.org/article/10.1088/0004-637X/707/2/L118) reported the unusual brightness of 2009dc back in 2009. We’re testing what a reader can recover about [our rule for flagging rows](../025-calibration/). It flags a row when the observed brightness differs from the prediction by more than three conditional standard deviations. It can’t tell us which supernova deserves an astronomer’s time.

## Try it without the catalogues

Download [checklist.py](checklist.py) and [handoff.json](handoff.json) into one directory. The reader uses Python 3.10 or later and its standard library. The 9,912-byte file includes the rules for reading the numbers.

```sh
python3 checklist.py --use
python3 checklist.py --undo
python3 checklist.py --use 168 302 354 166 542 409 180 803 791 443 419 810 780 444 772 782 794 441 563 653 614 360 561
```

The first two commands give the original and revised lists. The third applies just 23 changes to the original file. Line 300 disappears. Leave out the last number, 561, and it returns. Even the most helpful 22 changes fall short by at least 0.00047σ on this grid.

Use `--undo 302` for the revised file except for the change on line 302. Use `--cids 2007ca` to change only the three observations of that supernova. Line numbers count the header. The reader rejects changes outside the 113 in our sample.

## What another reader can keep

We used all 1,590 rows in the fit, all seven DESI bins and one ruler. We kept the redshifts and covariance fixed. The two catalogues give us a choice of two magnitudes on each of 113 rows. Across every combination, **nine flags stay on and 1,578 stay off**. Three remain.

* **SN 2017ciy** is flagged exactly when we use its own correction on line 584.
* **1997bq** leaves the list in the complete update. Its measured brightness stays the same.
* **2009dc** can leave only if we split observations of at least one supernova.

[The calculation](families.py) finds every possible list under four different rules. Each entry below gives the flags to add to the same nine. A stands for 1997bq, B for 2009dc and C for 2017ciy.

| What can vary? | Choices | Possible additions |
| --- | ---: | --- |
| Take either complete file | 2 | AB, BC |
| Raise the [mass offset](../025-calibration/which.md) from zero to the published value | 102 distinct fits | AB, ABC, BC |
| Switch all rows of any supernova together | 2¹⁰¹ | AB, ABC, B, BC |
| Switch individual rows | 2¹¹³ | AB, ABC, B, BC, A, AC |

These last two rows describe artificial imports. A uniform mass offset would move all observations with the same host mass together. The offset path adds C just above 0.2934 and loses A just above 0.55549. Importing in file order visits the same three lists. C enters on the 59th change and A leaves on the 106th.

The two complete lists would have told a reader which flags could change in the first three cases. They would have missed B in the last one. Looking only at the rows with new magnitudes misses both A and B.

## Why A and B can’t both disappear

At each possible grid point the [conditional residual](../025-calibration/which.md#how-we-ruled-out-every-smaller-set) starts at a particular value. Each correction adds a fixed amount. One change can help A and hurt B. For instance, correcting line 167 moves A by +0.01357σ and B by −0.01090σ.

Add the two starting values. Then add the two effects of each correction **before** taking the positive ones. Even if we take every change that helps the sum, the result is below −6.005. If both rows cleared, each residual would have to be at least −3. Their sum would be at least −6.

So we can promise a colleague that there’s a flag among these two without being able to name one. [How many individual choices does it take to name one?](questions.md)

For observations tied by supernova identifier, add the effects within each group first. Even the upper bound for B alone is below −3.0049. Letting someone split just 2007ca is enough to lose that guarantee. There’s one other minimal way to lose it. Allow separate choices within all three of 2007co, 2008ar and 2008hj.

## What the file leaves out

Only points 152 and 153 of the 501-point grid can win. The sender [checks that bound](../025-calibration/influence.py) before exporting. The handoff records the score difference and the starting residuals for A and B at both points. Each change carries three increments. All numbers in those sums are integers in units of $2^{-30}$.

The reader allows 4,096 units of error on each final sum. The higher score wins. The file stores the score at 153 minus the score at 152. A positive difference picks 153. The reader checks both points if the interval includes zero. When the residual could fall on either side of the cutoff, it says **open**. [One deliberately awkward choice of 25 changes](test_checklist.py) leaves B open. The complete fit can still calculate a value.

Try `--undo 166 167 168`. This takes the update except for the three observations of 2007ca. Point 153 wins and 1997bq is flagged. Choosing the lower score by mistake would take 1997bq off the list. Checking the two complete lists alone wouldn’t catch that mistake.

The small file alone cannot justify the 1,587 fixed flags, the shortcut for C or the two candidate grid points. A reader relying on those facts has to trust the sender or repeat the checks. The digest in the reader identifies this copy. It cannot establish that the calculation is right.

## Try to break it

* Move each original magnitude by up to 0.00005 mag. Keep the corrections fixed. The nine flags, the 1,578 clear rows and the rule for C survive. The bound on A plus twice B stays below −9, so at least one of A and B is still flagged. The [questionnaire](questions.md) is more fragile.
* Change the last digits of three redshifts and even that last guarantee can fail. In a constructed mix of 77 changes, set the Hubble diagram redshift of 1997bq and 2008fv to 0.010786 and that of 2021hpr to 0.010444. All three still print as before to five decimal places. A and B now give −2.9978σ and −2.9990σ. Only the nine other flags remain. We have no evidence for those hidden digits. [The three share a galaxy](../025-calibration/galaxy.md).
* Try an offset of 0.62. The reader refuses. Seven further observations can change if we extend the path to the [upper endpoint of our sensitivity check](../025-calibration/calibration.md#where-we-relied-on-the-authors). We repeated the full calculation at all ten distinct correction sets between the two endpoints. The number of revised magnitudes in the full catalogue ranges from 110 to 121. Every fit gives the same eleven flags as the published update.

## Repeat the checks

Run `python3 families.py` here to inspect the six lists. Run `python3 -B -m unittest` for the offline tests. From the repository root run `make fetch` and `make check-recheck` for the sender’s checks.

[The sender](derive.py) uses the [pinned releases and analysis choices](../025-calibration/calibration.md). [Verification](verify.py) compares the saved integers with freshly computed coefficients. It bounds the discrepancy for every subset by adding absolute errors. It also gives [Rust](../../examples/refit.rs) complete catalogues for selected fits. The allowance covers representation of the computed coefficients. We haven’t proved error bounds for the matrix calculations that produced them.

This tests what information can travel with one decision. We haven’t measured how much time a reader saves or compared the method with a careful set of notes.
