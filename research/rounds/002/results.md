# Which side of 0.05?

One row can move [a count in our replication](../../../experiments/029-retractions/) from 218 to 219 if we vary only the P values printed as 0.05. We found a plausible reconstruction of that row with P = 0.04884. We also found a way to reproduce all eight printed numbers with P = 0.05016.

**The published count of 218 reproduces. The original unrounded P value remains open.** The calculation below concerns the arithmetic of a review that included a trial subsequently retracted. It gives no basis for a treatment decision.

## The row

In [VITALITY I](https://osf.io/7eazq/), open the spreadsheet `All in one final - 30_Dec updated 3.xlsx`. Row 2391 of `Remove dup` has file `43_5` and analysis 5. The authors give a fixed Mantel-Haenszel risk ratio for two trials.

| Trials in the analysis | Risk ratio | 95% interval | P |
| --- | ---: | ---: | ---: |
| Both | 0.55 | 0.30 to 1.00 | 0.05 |
| One remains | 1.25 | 0.23 to 6.76 | 0.80 |

Column C identifies [Liu and colleagues' review](https://pubmed.ncbi.nlm.nih.gov/30983451/). Its abstract gives the first line for preterm delivery. The abstract also rounds P to 0.05. We could not verify the forest plot for this outcome.

## Two routes to 11 and 23

The [baseline file](https://files.osf.io/v1/resources/7eazq/providers/osfstorage/6781fce1f18b7f792985811c) identifies trial 43 by `RCT_ID`. [Ismail and colleagues' abstract](https://pubmed.ncbi.nlm.nih.gov/26810338/) reports 90 participants per arm and 67 and 59 live births. These are claims in a [retracted report](https://pubmed.ncbi.nlm.nih.gov/35670077/). We use them to propose two possible denominator pairs.

* [Partap and colleagues](https://pmc.ncbi.nlm.nih.gov/articles/PMC9379503/) list 126 participants for this study. [Supplementary figure 18](https://pmc-oa-opendata.s3.amazonaws.com/PMC9379503.1/bmjgh-2021-007537supp001.pdf#page=23) gives a risk ratio of 0.42 and limits of 0.22 and 0.79 for the study alone. Which event counts yield all three numbers?
* For the two-trial calculation we need a candidate for the other study. [Hamulyák and colleagues, analysis 4.6](https://pure.amsterdamumc.nl/ws/files/155927123/Aspirin-or-heparin-or-both-for-improving-pregnancy-outcomes-in-women-with-persistent-antiphospholipid-antibodies-and-rec.pdf#page=71) give 3 of 24 and 2 of 20 for Fouda 2011. These counts reproduce the entire second line above. [Liu's references](https://api.crossref.org/works/10.1080/14767058.2019.1608433) include both papers (`CIT0016` and `CIT0029`). We assume the Fouda counts entered the pool. Which event counts for the retracted study reproduce the first line?

We tried every pair of integer counts with at least one event and one non-event per arm. Each column is a separate search. We supplied the two possible denominator pairs in advance.

| Denominators for trial 43 | Events matching Partap's figure | Events matching the pooled result |
| --- | --- | --- |
| 67 and 59 | 11 and 23 only | None |
| 90 and 90 | None | 11 and 23 only |

The same event counts can explain both summaries if the reviews used different denominators. This is an inference. Neither summary gives us the table that Liu's team entered.

## What could change the answer?

Keep 11 and 23 events and the Fouda counts. Let each denominator vary independently up to 90. Seventeen pairs reproduce the whole first line. Eight give P below 0.05 and nine give P above it. There is no reason to assign the pairs equal probabilities.

| Assumed denominators | Risk ratio | Upper limit | P |
| --- | ---: | ---: | ---: |
| 90 and 90 | 0.54513 | 0.99692 | 0.04884 |
| 78 and 79 | 0.55111 | 1.00042 | 0.05016 |

The second pair is a mathematical example. We have no evidence anyone used it. The most useful additional record would be the two input tables for this outcome and the precise test used in the replication. A copy of the same rounded estimates would add little.

## Check the arithmetic

Run [the calculation](reconstruct.py) in this directory with Python 3.10 or later. It needs no downloads. The figures above are transcribed inputs. A second reader independently recovered the four cells of the search table from the supplied numbers.

```sh
python3 -B reconstruct.py
python3 -B -m unittest
```

We used [Deeks and Higgins, equations 3 and 4](https://documentation.cochrane.org/revman-kb/files/210600101/210600103/1/1654774257333/Statistical_methods_in_revman.pdf#page=5). For each trial write the counts as `a/n` and `c/m` and put `t = n + m`. Sum the contributions across trials.

```text
R = sum(a m / t)
S = sum(c n / t)
V = sum((n m (a + c) - a c t) / t²)

risk ratio = R / S
standard error of log risk ratio = sqrt(V / (R S))
```

We used a two-sided normal test on the log scale and rounded to the nearest hundredth. The workbook calls this row `Bin_Type 1`. The [VITALITY I supplement](https://pmc.ncbi.nlm.nih.gov/articles/PMC12015725/#supplementary-material1) describes using Comprehensive Meta-Analysis for this type on p. 365. The equations specify our reconstruction. We cannot certify the software settings used for this row.

[How we chose this check](README.md)
