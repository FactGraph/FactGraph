# Are we dating the same bed of ash?

A spreadsheet can tell us what happens to a date when we change a reference standard. It can’t tell us which rock someone picked up.

In 2010 [Sampson and colleagues](https://doi.org/10.1371/journal.pone.0012292) described two horned dinosaurs from Utah. One question was whether the dinosaurs of Utah and Alberta differed because they lived in different places or because they lived at different times. That made the dates of the rocks important.

[Fowler (2017, pp. 13 to 14)](https://doi.org/10.1371/journal.pone.0188426) argued that the comparison mixed dates calculated on different standards. [Ramezani and colleagues (2022, pp. 11 to 14)](https://doi.org/10.1038/s41598-022-19896-w) reported new uranium-lead ages from zircon crystals. They found substantial overlap between the fossil-bearing intervals. We tried a narrower check. Can we trace individual dates between the two studies?

## Two samples with the same date

[Roberts and colleagues (2005, Tables 1 and 2)](https://doi.org/10.1016/j.cretres.2005.01.002) reported two Utah ages of 75.02 ± 0.15 million years. The [original table on page 310](https://www.researchgate.net/publication/248573264_40Ar39Ar_age_of_the_Kaiparowits_Formation_southern_Utah_and_correlation_of_contemporaneous_Campanian_strata_and_vertebrate_faunas_along_the_margin_of_the_Western_Interior_Basin) gives them distinct laboratory numbers. Deleting one as a duplicate would erase a comparison.

| Bed | Lab ID | Original argon | Recalibrated argon | New uranium-lead |
| --- | ---: | ---: | ---: | ---: |
| KBC-109 | 22644 | 75.02 | 75.512 | 75.609 |
| KBC-144 | 22647 | 75.02 | 75.512 | 75.427 |

Ages are in Ma. The recalibrated estimates come from [rows 170 and 171](ages.csv) on Fowler’s Kuiper sheet. The last column comes from [Table 1 on page 8](https://www.nature.com/articles/s41598-022-19896-w.pdf#page=8). The two new estimates differ by 182,000 years. The earlier estimates have enough uncertainty for the difference to be easy to miss.

The names match across studies. The 2022 team collected new samples in 2016 and 2017. For KBC-144 the reported height changes from 490 to 498 metres. We keep the names, collection records and dates separate.

## One label, two localities

Take the Alberta age of 74.90 Ma that [reversed order](README.md) with KBC-109. Fowler’s row 61 gives the Lethbridge Coal Zone as the setting and Eberth and Hamblin (1993) as the reference. The new study has a date of 75.017 Ma for a sample labelled LCZ2. Can we use the second date to check the first?

Look up the old dates in [Supplementary Table S1](https://media.springernature.com/full/springer-static/esm/art%3A10.1038%2Fs41598-022-19896-w/MediaObjects/41598_2022_19896_MOESM3_ESM.pdf). For the same 1993 reference, the 74.9 Ma entry is at Onefour. It’s the **75.2** Ma entry that comes from near the new site in Dinosaur Provincial Park.

| Old entry | New sample | Distance between printed locations |
| --- | --- | ---: |
| Onefour tuff upper, 74.9 Ma | LCZ2 | 197 km |
| DPP tuff upper, 75.2 Ma | LCZ2 | 0.53 km |
| Plateau Tuff, 76.11 Ma | CD082717-1 | about 2 m |

[Evans and Reisz (2007, p. 385)](https://www.researchgate.net/publication/233376438_Anatomy_and_Relationships_of_Lambeosaurus_magnicristatus_a_crested_hadrosaurid_dinosaur_Ornithischia_from_the_Dinosaur_Park_Formation_Alberta) put the dated Onefour ash just below the basal coal. [Eberth and colleagues (2023)](https://doi.org/10.1139/cjes-2023-0037) describe the Park bentonite within the lowest few metres of the zone. A single ash fall can cover a great distance. The place names and coordinates alone can’t establish which beds correspond. We leave that match open.

## A check at Plateau Tuff

The last row gives us a better comparison. The name and location match closely. Eberth and colleagues also identify the older work on the Plateau Tuff in their description of the bed.

* The published argon estimate was 76.11 Ma. It differs from the 2022 uranium-lead estimate of 75.639 by 0.471 million years.
* Recalibration puts the argon estimate at 77.099 Ma. The difference grows to 1.460 million years.
* A second lab reported a uranium-lead estimate of 75.666 Ma in the [2023 paper, Table 1 and Figure 3](https://doi.org/10.1139/cjes-2023-0037). The gap still grows if we compare to that number.

Fowler’s comment on G232 mentions a revision to 75.3 Ma reported by Eberth in 2005. We haven’t traced the calculation behind it. The numbers above follow the 76.11 Ma input that Fowler actually used in G232.

We can [reproduce the arithmetic](README.md) and still end up farther from the new measurement. Ramezani and colleagues point out that a new standard won’t undo differences in how laboratories extracted gas and processed measurements. We haven’t identified the cause of this particular discrepancy.

None of these subtractions dates a fossil. To ask whether two species lived at the same time we’d also need the positions of their fossils and a model connecting those positions to the dated beds.

## Sources and checks

Run `python3 sites.py` for the distances. [The script](sites.py) uses a sphere of radius 6,371 km. Two metres describes the difference between numbers on paper. We don’t know the accuracy of the old coordinates. Run `sh sources.sh` to check the transcribed numbers against the two tables and the age extract against the spreadsheet. The program doesn’t decide whether two entries represent the same bed.

The coordinate and age entries in the script adapt [Ramezani et al. (2022), Table 1 and Supplementary Table S1](https://doi.org/10.1038/s41598-022-19896-w) under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). We selected the rows and calculated the distances.
