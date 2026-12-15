# Were they the same people?

In a brain imaging study of 73 people, 11 showed an activation in the superior frontal gyrus for faces. The counts were 8 for objects, 12 for letters and 9 for false fonts. For each category that works out to more than 10% of the group.

**How many people responded to all four categories in that region?** The totals fit eight. They also fit zero. Put the same eight people into each group, or use 40 different people.

The [Cogitate Consortium](https://doi.org/10.1038/s41586-025-08888-1) published those percentages in [Supplementary Table 23](https://pmc-oa-opendata.s3.amazonaws.com/PMC12137136.1/41586_2025_8888_MOESM1_ESM.pdf#page=110). We wanted to know how far we could get from the table alone. Some overlaps turn out to be unavoidable.

[Try the question with six fictional library members](https://factgraph.org/overlap/). You can also [calculate the limits](https://factgraph.org/overlap/#calculator) for your own table.

## Five people we can account for

In the occipital pole, the counts are 69, 69, 67 and 69. At most 4 + 4 + 6 + 4 people miss at least one category. **At least 55 people** have an activation in that region for all four categories.

Now take the 17 regions marked *d* in the table. For each person, ask whether any one of those regions has an activation for all four categories. The region can differ from person to person.

The smallest count in a row puts a ceiling on the number that row can contribute. In [table order](counts.csv) the ceilings add up to

```text
2 + 1 + 2 + 2 + 7 + 2 + 5 + 10 + 8 + 0 + 0 + 2 + 3 + 3 + 0 + 2 + 1 = 50.
```

So **at least five people** qualify at the occipital pole and lack a single *d* region covering all four categories. They might have activations in several of those regions. The counts don't identify individuals.

## What if the region can change with the stimulus?

We tried two rules. The table below gives the smallest and largest possible number of people in each group.

* **Same** means at least one selected region has an activation for every category.
* **Varying** means each category has an activation somewhere among the selected regions.
* **Extra** counts the people who pass only the varying rule.

| Selection | Same | Varying | Extra |
| --- | ---: | ---: | ---: |
| Superior frontal gyrus | 0 to 8 | 0 to 8 | 0 |
| Occipital pole | 55 to 67 | 55 to 67 | 0 |
| All 17 rows marked *d* | 0 to 50 | 0 to 65 | 0 to 65 |
| The 9 marked *d* without *c* | 0 to 40 | 0 to 46 | 0 to 46 |
| All 24 rows in the second block | 0 to 73 | 0 to 73 | 0 to 73 |
| All 24 posterior rows | 55 to 73 | 55 to 73 | 0 to 18 |
| All 17 marked *d*, using deactivation instead | 0 to 73 | 0 to 73 | 0 to 73 |

**The guarantee of five disappears** under the varying rule. All 55 people in the occipital example could have an activation somewhere in the *d* rows for every category. The number who qualify in the occipital pole and fail the *d* test has endpoints 5 and 67 for same, 0 and 67 for varying.

Why 65? The *d* columns total 148, 65, 77 and 65 activations across regions. At most 65 different people can have a hit for objects. We can arrange all four columns so that those 65 people pass the varying rule and none passes the same rule. [The construction](proof.md) assigns people to hits and misses. Each assignment reproduces all 384 totals in the table.

## Why we calculated the difference directly

We checked all 136 pairs of *d* regions. For 10 pairs, subtracting the smallest possible same count from the largest possible varying count overstates how many people can change groups. Here is one of the ten.

| Table 23 label | Face | Object | Letter | False font |
| --- | ---: | ---: | ---: | ---: |
| `G_and_S_cingul-Mid-Ant` | 1 | 1 | 3 | 2 |
| `G_front_middle` | 21 | 10 | 14 | 13 |

As many as 11 people can pass the varying rule. In another arrangement, nobody passes the same rule. But anyone in the extra group needs a hit in the first row. There are only **seven** hits there. Give each to a different person. Give those people the other three categories in the second row. Everyone else can take the unused hits. That reaches seven.

[The proof](proof.md) gives sharp lower and upper bounds for any rectangular table on a common population. We found [a shortcut](proof.md#a-shortcut-when-a-table-loses-its-entries) while making the calculator. The row and column sums alone determine the maximum extra count. The minimum can depend on the entries.

## Which numbers in between work?

For each entry in the results table above, every whole number between the two limits works. Take the 17 regions marked *d*. There is an arrangement in which exactly 37 people need multiple regions. The same goes for any choice from zero through 65. Pick one result at a time. In any single arrangement, same plus extra equals varying. We give no probabilities to the arrangements.

For other tables there is [one possible gap](gaps.md). It can occur only under the extra rule, when everyone could qualify but exactly one person can’t be left out. You can spot the pattern by looking for two rows and two columns.

## What would settle this?

A reader interested in the superior frontal gyrus needs one more count. Among the eight people counted for objects, how many appear in all three other columns for that row? To measure the effect of changing regions, report the number who pass varying and fail same. Neither question requires disclosing names or individual scans.

These questions came out of [an unsuccessful attempt to use a report scale to distinguish two theories of consciousness](../../research/rounds/003/results.md). The study's authors used a conjunction across two task conditions **within** a category. We asked about the overlap of people **between** categories after seeing their table. The authors could have more information than appears in the table. Neither of our rules constitutes a test of either theory.

## Reading the source

* [Section 8.1.2, printed pages 109 to 111](https://pmc-oa-opendata.s3.amazonaws.com/PMC12137136.1/41586_2025_8888_MOESM1_ESM.pdf#page=110), describes an additional analysis at the participant level. The supplement reports 73 participants for the final fMRI test. We assume the same group throughout. The [authors' code](https://github.com/Cogitate-consortium/cogitate-msp1/blob/e60764df21ab63d39ffa726a0dd38c2b6f1e3e9a/coglib/fmri/putative_ncc_tables/02_putative_ncc_subject_level_tables.py#L170-L213) uses a single list of participants across categories.
* A hit requires at least one voxel in the region passing the activation test for the category. Different categories can use different voxels. The authors treat deactivation separately. A miss on our activation rule can coexist with a deactivation. A person can also have both in different voxels.
* Footnote *d* marks regions where the authors say an effect would challenge integrated information theory. Eight also carry *c*, which marks regions the global neuronal workspace proponents didn't identify as relevant. We keep both readings visible. The full second block includes rows marked *a* that the authors distinguish from prefrontal cortex.
* Our artificial assignments respect the counts. We imposed no additional anatomical, statistical or physiological constraints. We didn't estimate overlap in the scans. Neither a miss nor a hit settles what a person consciously saw.

## Check a whole arrangement

In the [calculator](https://factgraph.org/overlap/#calculator), choose **17 regions** and open **Show one possible arrangement**. Leave the last group selected and move the slider to 37. Download the CSV. The numbers on the cards refer to the rows of this particular file. Moving the slider can change every card.

* Sum each column labelled with a row and column number. For example, `r1c1` should sum to 4 and `r1c2` to 2. Compare the 68 sums with the 17 rows in the form.
* For one fictional person, pick out all the columns ending in `c1`. Is there a 1 anywhere? Repeat for `c2`, `c3` and `c4`. If all four answers are yes, `varying` should be 1.
* In the same record, check each block of four. If any block is all ones, `same` should be 1. Subtract `same` from `varying` to get `extra`. The sum of `extra` down the file should be 37.

The [example generator](../../docs/overlap/examples.js) builds the two endpoints and exchanges hits as in the [gap proof](gaps.md). It draws groups of 1 to 200. Each dimension can be at most 24 and the total number of binary entries at most 20,000. These limits keep the display manageable. The calculator uses exact integer arithmetic even for larger groups.

## Check it

From the repository root with Python 3.10 or newer, run

```sh
cd experiments/030-overlap
python3 -B study.py
python3 -B study.py --pairs
python3 -B study.py --witness d extra max
python3 -B study.py --witness pole_without_d same min
python3 -B -m unittest discover
```

The JSON witnesses use 73 characters per cell. Character zero refers to the same fictional person everywhere. A 1 indicates a hit. Try the [small examples](test_overlap.py) or [inspect the checks on the published table](test_study.py).

Run `node --test experiments/030-overlap/overlap.test.js` from the root for the [browser calculation](../../docs/overlap/limits.js). The tests compare its presets with the CSV and check the limits by enumeration on small tables. With Playwright, Chromium and WebKit installed, run `node experiments/030-overlap/browser.cjs` locally. Append `https://factgraph.org/overlap/` to check the live site. [One altered input left every displayed limit unchanged](../../research/project/#a-wrong-input-that-gave-the-right-answer).

For the [Lean proofs](../../proof/Overlap.lean), run `make proof-overlap` from the repository root. It compares the two tables used in Lean with the CSV, then checks the [general bounds and the examples](proof.md#what-lean-checks).

To check the extract, download the [supplement](https://pmc-oa-opendata.s3.amazonaws.com/PMC12137136.1/41586_2025_8888_MOESM1_ESM.pdf) and pass the file to `python3 -B study.py --pdf path/to/supplement.pdf`. This optional check uses Poppler's `pdftotext`. It checks the SHA-256 digest before reading PDF pages 110 and 111. We matched the region names to the [authors' list](https://github.com/Cogitate-consortium/cogitate-msp1/blob/e60764df21ab63d39ffa726a0dd38c2b6f1e3e9a/coglib/fmri/putative_ncc_tables/02_putative_ncc_subject_level_tables.py#L40-L90) to separate footnote letters. Each printed percentage matches exactly one integer count out of 73 when rounded to two decimals.

[Counts](counts.csv) adapted from Cogitate Consortium, *Adversarial testing of global neuronal workspace and integrated information theories of consciousness*, [Nature 642 (2025)](https://doi.org/10.1038/s41586-025-08888-1), Supplementary Table 23, under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). We converted percentages to counts and put notes in a separate column. The selection rules, bounds and synthetic examples are ours.
