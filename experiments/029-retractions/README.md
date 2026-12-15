# When no studies remain

Xu and colleagues [report four counts in The BMJ](https://www.bmj.com/content/389/bmj-2024-082068.full) for 3,902 meta-analyses. They asked what happened to a pooled estimate when they left out retracted trials. The direction changed in 392 cases. Statistical significance changed in 692. Both changed in 218. At least one changed in 866.

We reproduced all four counts. In 203 of the 218 cases, the analysis had no studies left. In the other 15, the reported estimates crossed the null and the P values crossed 0.05. The paper explains the special rule for an empty analysis. The 203 and 15 split comes from our recount.

For the joint outcome, the raw fraction is 218/3,902 (5.6%). The authors report 3.9% after accounting for clustering in a mixed model. Our check stops at the counts.

## Check the counts with a spreadsheet

1. Download [the authors’ workbook](https://osf.io/ukg3j/) and our [blank worksheet](https://factgraph.org/blog/when-no-studies-remain/worksheet.xlsx).
2. In `Remove dup`, copy `A2:S3903`. Paste **values only** at `A2` in the blank workbook’s `Entries` sheet. The formulas start at column T.
3. Open `Readout`. Filter column W on `Entries` for 1 to see the empty analyses. Filter AF for 1 instead to see the numerical crossings. Filter AE for 1 to find the one P tie that could change the joint count.

The [worksheet source](worksheet.py) uses ordinary Excel formulas. There are no macros. Run `uv run --script worksheet.py blank.xlsx` to generate a fresh copy. We checked the calculations in LibreOffice Calc 26.2.3.2. A count of 3,902 rows cannot establish that the right rows were copied. The Python check below verifies the source files and the row identifiers.

## Two rows to check by hand

On the `Remove dup` sheet, column B identifies a review file. Column F identifies an analysis within the file. Row numbers below include the header.

| Excel row | B and F | Studies and retractions (G and H) | Before (L and O) | After (P and S) |
| --- | --- | --- | --- | --- |
| 101 | 1071_3, 1 | 1 of 1 retracted | odds ratio 0.81, P = 0.65 | four zeros in P through S |
| 449 | 1163_5, 10 | 1 of 2 retracted | mean difference −3.96, P = 0.04 | mean difference +0.40, P = 0.94 |

On row 101 there is no estimate left to compare. The zero fields serve as a code. Row 449 has two estimates on opposite sides of zero and two P values on opposite sides of 0.05. Both rows contribute one to 218.

Of the 203 empty analyses, 142 started with a single study. In the P column before exclusion, 63 entries fall below 0.05, three equal it and 137 exceed it. One of those 137 lies outside the valid range. An empty analysis can cost a reviewer the only evidence on an outcome even if the original estimate was imprecise.

One spreadsheet formula gives 203. It counts rows with equal study and retraction counts and four zeros after exclusion.

```text
=SUMPRODUCT(--(G2:G3903=H2:H3903),--(P2:P3903=0),--(Q2:Q3903=0),--(R2:R3903=0),--(S2:S3903=0))
```

Checking only G and H gives 205. Rows 822 and 1742 retain nonzero estimates despite equal counts. Checking only the four zeros gives 208. Five rows have fewer retractions than studies. The [saved checks](checks.json) identify these rows and the 15 numerical cases by B and F.

## Run the recount

Use the [OSF project](https://osf.io/7eazq/) files `All in one final - 30_Dec updated 3.xlsx` and `All in one updated v3.dta`. From this directory, with [uv](https://docs.astral.sh/uv/) installed, run the following commands. The two downloads total about 3.5 MB. If a download times out, the OSF project also offers both files by name.

```sh
work=$(mktemp -d)
base=https://files.osf.io/v1/resources/7eazq/providers/osfstorage
curl -fLsS --retry 3 "$base/6781ddc518911dfe462f426d" -o "$work/vitality.xlsx"
curl -fLsS --retry 3 "$base/6781dda441fa7a8edc858b3a" -o "$work/vitality.dta"
uv run --script replay.py "$work/vitality.xlsx" "$work/vitality.dta"
uv run --script replay.py "$work/vitality.xlsx" "$work/vitality.dta" --rows > "$work/flags.csv"
```

[replay.py](replay.py) checks both SHA-256 digests before opening either file. It matches rows on `(srfile, maid)` and rejects duplicate keys. All fields we use agree once we store the workbook numbers at the precision of the [Stata file](https://osf.io/rdf9m/). These are two releases of the same data. Agreement checks the transcription.

We translated the Stata statements on p. 394 of the [supplement](https://pmc.ncbi.nlm.nih.gov/articles/PMC12015725/#supplementary-material1) into [Python](tallies.py). We didn't run Stata. The supplement PDF we read has SHA-256 `598d2c4b4ba74eff5361a2fad3c087a8a3ac968fb96227daa6a4cdf1950db9ed`. The full check compares the computed result to [checks.json](checks.json). Run `python3 -B -m unittest` here for offline tests with small examples.

Save your recalculated workbook as `filled.xlsx`. To verify the copy independently of the recount, run the following command.

```sh
uv run --script transfer.py "$work/vitality.xlsx" filled.xlsx
```

It checks the original file hash and compares all 74,138 entries of `A2:S3903` in order. It requires the same values and types as read by openpyxl. An innocuous format conversion can require inspection. This check doesn't evaluate formulas.

To compare the results with Python, use the command below. The comparison reads the saved values from Calc or Excel. It checks the two parts of 218 on `Readout` along with the totals and input diagnostics. For each analysis it checks the 11 fields used in the recount and all 16 results in columns T through AI. It cannot tell whether you recalculated the workbook after editing a formula.

```sh
uv run --script replay.py "$work/vitality.xlsx" "$work/vitality.dta" --worksheet filled.xlsx
```

## How to get the four counts

The code tests whether estimates lie strictly on opposite sides of the null. The null is one for the listed ratios and zero for the listed differences. The authors use the same strict comparison for P values at 0.05. After two edits they also set both indicators on every row that still has four zeros in the after fields. All 203 such rows have equal study and retraction counts.

We varied one detail at a time.

| Inputs | Treatment of the five rows | Direction | Significance | Both | Either |
| --- | --- | ---: | ---: | ---: | ---: |
| Stata precision | sequential edits as written | 392 | 692 | 218 | 866 |
| Stata precision | save the test first | 392 | 689 | 218 | 863 |
| Workbook values | sequential edits as written | 392 | 625 | 218 | 799 |
| Workbook values | save the test first | 392 | 622 | 218 | 796 |

**Precision.** Excel row 33 has P values 0.00 and 0.05. In the [single-precision storage format used in the Stata file](https://www.stata.com/support/faqs/data-management/float-data-type/), the second value becomes 0.05000000074505806 when read back for comparison. This puts it above the double-precision cutoff. Comparing the workbook value directly with the cutoff gives equality. Moving from the workbook comparison to the stored one adds 67 changes in significance and removes none. Classifying 0.05 on the same side as larger values gives the same result here.

**Edit order.** Row 110 has four zeros after exclusion despite two studies remaining. The first statement changes the estimate from zero to one for this row and four others. The second statement tests for four zeros again before setting P to one. None of the five now qualifies. We also tried saving the first test and changing both fields on the same five rows. Relative to that alternative the sequential code adds four significance changes and removes one. The net difference is three. The two checks have separate effects.

## How much more precision would we need?

Suppose we can ask for the side of 0.05 for any P value reported as 0.05. Hold the estimates, all other entries and the sequential edits fixed. Allow either side for each tie independently. This exercise describes what's possible under those rules. It does not estimate the values before rounding.

Of the 134 rows with at least one tie, three already count under the special rule. That leaves 135 entries across 131 rows. Four rows have two ties. Only **row 2391** (`43_5`, analysis 5) also changes direction. Its risk ratio moves from 0.55 to 1.25. The P values read 0.05 and 0.80. Only the side of the first P value matters to the joint count.

We [looked for the unrounded value](../../research/rounds/002/results.md). Two published summaries point to the same event counts. We can reproduce every number printed on row 2391 on either side of 0.05 by changing the assumed denominators.

Let `y` be 1 if that first value falls below 0.05 and 0 otherwise. Let `x` count the significance changes on the other 130 uncertain rows. The four totals must be

```text
direction      392
significance   625 + x + y
both           218 + y
either         799 + x
```

Every integer from 0 to 130 works for `x`, with either value of `y`. Each row with a tie can put the two P values on the same side or opposite sides. The decisions on one row place no constraint on another in this exercise. The program also works this out a second way. It starts with four zero counts and adds each row's possible contributions to every total reached so far. It checks that the resulting set matches all 262 combinations above.

One answer settles the joint count. Settling the exact significance count by inspecting individual tied entries takes all 135 in the worst case. On a row with one tie, switching that entry alone can change the total. Where both entries tie, either one can change the total with the other held fixed. This argument assumes each answer puts a value on one of the two sides. Other information about how the analyses were computed could narrow the ranges.

## Limits

* We checked raw classifications on the released rows. The authors used a mixed model for percentages and intervals. Reproducing that model or pooling the original trials again would require a separate check.
* Eight rows have a P field outside the interval from zero to one. We kept the numerical comparisons in the code and listed those keys. Sixteen rows use effect labels outside the ordinary direction tests. A reader who wants to repair the inputs would need to check the underlying analyses. We make no treatment recommendation.
* The joint count is a specific operation. The paper's [secondary outcome](https://pmc.ncbi.nlm.nih.gov/articles/PMC12015725/#sec18) also discusses direction changes with P still below 0.05. Two additional rows meet that numerical test. The code on p. 399 selects the joint indicator alone. Its 218 rows span 69 file identifiers. Supplementary Figure S8 mentions 68 reviews and Table S8 mentions 69. We haven't established which files went into the guideline screen. Nothing here counts changes to guidelines.

If a formula or our transcription is wrong, [tell us which step to check](https://github.com/FactGraph/FactGraph/issues/new?template=check.yml). Please keep private data out of the report.
