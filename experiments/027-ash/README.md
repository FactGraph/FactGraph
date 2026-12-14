# What happened to row 232?

In [Fowler’s spreadsheet of rock ages](https://doi.org/10.1371/journal.pone.0188426.s002), cell O232 reads **77.099** on one sheet and **66.061** on the other. Both sheets calculate ages in millions of years. Each uses a different calibration.

Open the first sheet and follow row 232 to the left. It’s the Plateau Tuff in Alberta. On the other sheet it’s a coal bed in Montana.

How many statements about which rock is older can we keep when the calibration changes?

## Try it

Run these commands here with Python 3.10 or later. They need only the [age extract](ages.csv) and [ages.py](ages.py).

```sh
python3 ages.py K232 R232
python3 ages.py K61 K170
python3 ages.py
```

K and R pick the Kuiper and Renne sheets. The program shows the entry on both. If one is missing it can still calculate an age and labels the result as our calculation.

There are 192 numeric argon results on the first sheet and 194 on the second. The three ages from Rogers and colleagues in rows 193 to 195 of the second sheet have no counterpart on the first. The Plateau Tuff goes the other way. We couldn’t find a reason for its absence from the Renne sheet.

| How we paired the sheets | Entries | Pairs of entries | Pairs that reversed order |
| --- | ---: | ---: | ---: |
| Same Excel row number | 186 | 17,205 | 652 |
| Same source and original inputs | 191 | 18,145 | 0 |

Thirty of the 186 row numbers point to different entries. Going from Kuiper to Renne, **all 191 matched ages increase and every pair keeps its order**. Eleven ties stay tied. This counts spreadsheet entries. Some are averages, some repeat another paper’s number and some give two readings of one sample.

## Why we can keep the order

The old papers used different standards. The workbook gives each an equivalent age for a reference mineral from the Fish Canyon Tuff. That lets us recover a ratio for each row. Both sheets turn that same ratio back into an age.

Take two rows using Fowler’s labels. A larger age means an earlier event. Ma means millions of years ago.

| Entry | Old age | Old reference age | Kuiper | Renne |
| --- | ---: | ---: | ---: | ---: |
| 61 · Lethbridge Coal Zone, Alberta | 74.90 | 27.84 | 75.873 | 76.108 |
| 170 · KBC-109, Utah | 75.02 | 28.02 | 75.512 | 75.746 |

The old ages put Utah first. On either common scale Alberta comes first. Both rows use the same old decay rate. The reversal depends on assigning them different old reference ages. We take those assignments from the workbook.

In all, **383 pairs reverse** between the original ages and either recalibration on the matched rows. All 383 involve a difference in the old standard or the old decay rate. Four old ties break. Two of those come from trying two possible decay rates for the same sample. See the notes on J93 and J95.

The two recalibrations agree on the order by construction. They can’t correct for differences in laboratory procedures. Counting them as independent evidence for the age of a rock would be a mistake. [What happened when a different lab dated the rocks using uranium and lead?](beds.md)

## Four ways to get a different answer

* **Change the list.** Compare every row of each sheet to the original ages and the counts of reversals are 383 and 420. All 37 extra reversals involve one of the three Rogers entries.
* **Read what Excel shows.** The first sheet displays 66.295 and 66.294 in rows 52 and 129. The second displays 66.502 for both. At full precision row 52 is older on both sheets.
* **Keep a different clock fixed.** Row 6 has a uranium-lead age of 72.5 Ma. Neither sheet recalibrates it. The argon ages on lines 20 and 110 move past it. Both changes are smaller than the 0.4 Ma uncertainty listed in Q6.
* **Ask about a duration.** Are the V coal and the IrZ coal at least a million years apart? The difference between the estimates in rows 202 and 218 on the first sheet is 0.999139 million years. In rows 206 and 222 on the second it’s 1.002000. Four pairs cross this cutoff. The reported errors on these two ages are much larger than their distance from the cutoff.

We are comparing numerical estimates. A reversal doesn’t establish that two eruptions happened in a different order. A tie doesn’t establish that they were simultaneous.

## Check the calculation

Column G gives the age $t$ in Ma. Column I gives the equivalent standard age $s$. Column J gives the old decay rate. K gives the new standard $S$ and M the new decay rate. Multiply the rates in J and M by a million to obtain $a$ and $b$ per million years.

$$
r=\frac{e^{at}-1}{e^{as}-1}, \qquad
T(r)=\frac{\log(1+r(e^{bS}-1))}{b}.
$$

For positive $b$ and $S$, $T$ increases strictly on nonnegative ratios. The [Lean proof](../../proof/Recalibration.lean) allows a different starting scale for each row. It also checks that a conversion through an intermediate scale gives the same answer as going directly, provided we keep the exact intermediate value and use its scale.

[The program](ages.py) takes two routes.

1. Recalculate all 386 numeric O cells. Each agrees with the saved value to within $2 \times 10^{-12}$ Ma. That’s a check of arithmetic.
2. Bound each ratio using fractions. Use the terms through degree six of the exponential series. [The error bound](../../proof/Recalibration.lean) holds for inputs from zero to one. The intervals for all 184 distinct inputs across both sheets are disjoint. The program refuses to order overlapping intervals. It checks the ranks against the saved numbers on each sheet.

Lean proves the real-number steps. Python checks the finite list and supplies the inputs. Neither checks whether the old experiment used the right standard. The workbook itself marks some standards with a question mark.

## Check the sources

[workbook.py](workbook.py) reads the saved values of column O. Excel error cells have numeric codes, so it checks the cell type first. It fills down the reference in A and normalises the comma after “et al.” before a year. It matches columns A through J and rejects duplicate keys. Column Q records an error estimate. Q74 is blank on the first sheet and 0.25 on the second. We keep both and make no claim about the order of the uncertainties.

The [extract](ages.csv) records rates in units of $10^{-14}$ per year. It omits the spreadsheet’s intermediate calculations and error propagation. The [tests](test_ages.py) include an independent decimal calculation. Run `python3 -B -m unittest` here or `make proof-ages` at the repository root for the Lean check.

To compare the extract with the original workbook and the locations with the published tables, run `sh sources.sh` here. It uses curl, uv, xlrd and pdftotext. It checks the SHA-256 hashes before opening the files.

The extract adapts Denver Warwick Fowler’s [S2 Table](https://doi.org/10.1371/journal.pone.0188426.s002) from [PLOS ONE 12, e0188426 (2017)](https://doi.org/10.1371/journal.pone.0188426) under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). The age comparisons and joins are ours.
