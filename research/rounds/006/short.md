# Two percentages tell us who won

We worked this out **after** seeing [the paired answers](results.md). Suppose we can see only the two distributions below. Each figure is a percentage of the same sample, rounded to the nearest whole percent.

| Rating | Community | Country |
| --- | ---: | ---: |
| Excellent | 4 | 2 |
| Good | 41 | 25 |
| Only fair | 41 | 44 |
| Poor | 14 | 29 |

Someone who always guesses “Only fair” for the country will be right about 44% of the time. Will someone who copies the community rating do better?

Suppose the keeper of the records will answer questions about how many people rated **both** economies at or below given levels. We can choose a different level on each side. Ask just these two.

* How many rated both economies **Only fair or worse**? 52%.
* How many rated both **Poor**? 11%.

These are our calculations from [the table](ratings.csv). The Federal Reserve gives access to the [source data](choice.md). We invented the restriction on questions.

## Even if every figure was rounded against us

**Good twice.** At least 40.5% chose Good locally and at least 24.5% did nationally. The people who rated both economies Only fair or worse occupy at least 51.5% of the sample. That leaves at most 48.5% to hold everyone who answered Good to either question. So at least $40.5+24.5-48.5=16.5$ percent answered Good twice.

**Matching at the bottom.** Of the 51.5% or more who put both in the bottom two categories, how many could disagree? At most 14.5% answered Poor locally and at most 29.5% did nationally. At least 10.5% answered Poor twice. So at most $14.5+29.5-2(10.5)=23$ percent answered Poor exactly once. Subtracting all of those leaves **at least 28.5%** in agreement in the bottom two categories.

The two groups of matches add to **at least 45%**. The largest national category has **at most 44.5%**. We can ignore everyone who answered Excellent twice.

The second percentage settles the simpler Poor versus the rest comparison too. Copying changes a constant prediction of “outside Poor” only for people who answered Poor locally. The gain is at least $2(10.5)-14.5=6.5$ percentage points. In both contests, beating the popular answer also [beats the average shuffle](results.md#check-it-by-hand).

## Could one question have done it?

Even with exact counts, any one threshold question leaves room for the popular answer to win on the four ratings.

1. If the community cutoff separates Good from Only fair, take 774 people who answered Only fair twice and 774 who answered Poor twice.
2. For either other interior cutoff, take 774 who answered Good twice and 774 who answered Only fair twice.

Exchange national answers between the groups. The [source table](results.md#check-it-by-hand) has enough people in each cell. Both distributions stay the same. The community cutoff puts all 1,548 people on the same side, so its joint count stays the same for **every** national cutoff. But 1,548 agreements disappear. Copying now gets 5,714 right, one behind 5,715.

These exchanges make fictional tables. They prove that two such questions are necessary **to certify the wins on this table** from the separate distributions. Which question we ask first makes no difference. A keeper who could directly tell us who won could spare us the calculation.

## Knowing who won leaves the score open

If we take the two exact counts, 6,640 and 1,462, the same lower bound gives $2,247+4,051=6,298$ exact matches. This fictional table attains it. Each row is a community rating. The order on both sides is the same as above.

| | Excellent | Good | Only fair | Poor |
| --- | ---: | ---: | ---: | ---: |
| Excellent | 0 | 478 | 0 | 0 |
| Good | 248 | 2,247 | 2,831 | 0 |
| Only fair | 0 | 432 | 2,589 | 2,294 |
| Poor | 0 | 0 | 295 | 1,462 |

The real table has 7,262 matches. To reconstruct that number using only thresholds and the two distributions we need [seven joint counts](../../../experiments/031-pairing/cuts.md#other-scores-and-other-surveys). Every cell of the real table has at least one person. Exchanging the answers of two people in adjacent rows and adjacent columns can change just one of those seven counts and change the total with it.

[Check the two bounds and the exchanges](test_winner.py) with `python3 -B -m unittest discover -s research/rounds/006`. These tests use the aggregate table. The [ZIP check](results.md#reproduce-the-counts) is separate.
