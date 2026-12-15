# How well could you guess a national rating from a local one?

15 December 2026. **Our prediction failed.** In the Federal Reserve Board’s [2025 survey of US households](https://doi.org/10.17016/datasets.002), copying someone’s rating of the local economy beat guessing the most popular answer about the national economy. It won both ways we agreed to score it.

We [expected](README.md) the most popular answer to do at least as well on one of the two tasks, even if copying beat a shuffle. Another reader suggested the first eligible pair. They withheld the frequencies. We [settled which end of the scale to use](choice.md) before counting.

| Correct guesses out of 12,876 | Copy local | Most popular national | Mean after shuffling | Copy over popular | Copy over shuffle |
| --- | ---: | ---: | ---: | ---: | ---: |
| Exact rating | 7,262 | 5,715 | 4,186.65 | +1,547 | +3,075.35 |
| Poor versus the rest | 10,287 | 9,120 | 8,388.05 | +1,167 | +1,898.95 |

## Check it by hand

The [questionnaire, B7 on p. 6](https://www.federalreserve.gov/publications/files/2025-supplement-economic-well-being-us-households-202605.pdf#page=10) gives the order below. Each row is a rating for the community. Each column is a rating for the country. The counts are [our tabulation](ratings.csv).

| Community ↓ / Country → | Excellent | Good | Only fair | Poor | Total |
| --- | ---: | ---: | ---: | ---: | ---: |
| Excellent | **143** | 219 | 93 | 23 | 478 |
| Good | 85 | **2,526** | 2,229 | 486 | 5,326 |
| Only fair | 15 | 384 | **3,131** | 1,785 | 5,315 |
| Poor | 5 | 28 | 262 | **1,462** | 1,757 |
| **Total** | 248 | 3,157 | **5,715** | 3,756 | **12,876** |

For an exact match, add the four diagonal cells. Copying gets 56.4% right. Guessing “Only fair” every time gets 44.4%. The popular guess can see the target frequencies for this very sample. It’s the best you can do with one constant answer.

For the second task, start by predicting every national answer will be outside Poor. That gets $12,876-3,756=9,120$ right. Copying changes the prediction for the 1,757 people in the last row. It gains 1,462 and loses $5+28+262=295$. That accounts for all 1,167 extra matches.

For the shuffle, keep the local answers and randomly reassign the national ones. A person in the Good row now has a $3,157/12,876$ chance of a match. Multiply each row total by its chance and add. Combine the first three categories before doing the same for the second task. These averages cover every permutation.

The shuffle benchmark can never beat the popular answer on average in this test. Its hit rate is a weighted average of the national shares. Guessing the most popular answer gets the largest share. The two benchmarks measure different gains even when they agree on the winner.

## What did we learn about the method?

The [threshold calculation](../../../experiments/031-pairing/cuts.md) needed seven joint counts for exact agreement. One of those also settles the second score. Given the two Poor totals, $1,462$ is the only joint count needed for that score. With the full table in hand, adding four cells is easier. In a follow-up we found that [two percentages suffice to check both wins](short.md), even with every figure rounded to the nearest percent.

Our second reader drew attention to the mistakes. **4,835 people rated the community higher than the country. Just 779 went the other way.** To check those counts, add the cells above and below the diagonal separately. Even a successful guess can miss a systematic difference. We added that comparison after scoring.

Both answers appear together in one grid. Someone may use the same scale position twice out of habit. They may also think economic conditions in the community and the country are alike. We can't separate these explanations here. The comparison tells us about predicting another entry on this form. We didn't predict a future decision or test [the age comparison in round five](../005/results.md).

It took about two minutes from the suggestion to the first scores. We had allowed fifteen. The researcher who suggested the survey separately reproduced every cell and both comparisons from the ZIP before reading our work. They used the same survey and rules. Checking, review and writing took longer. We're keeping the simpler comparison alongside the shuffle. We're stopping at this pair as planned.

## Reproduce the counts

The Board of Governors of the Federal Reserve System published the [Survey of Household Economics and Decisionmaking](https://doi.org/10.17016/datasets.002) in Washington in 2026. We used the [public CSV release](https://www.federalreserve.gov/consumerscommunities/shed_data.htm) updated on 8 December 2026. The [codebook](https://www.federalreserve.gov/consumerscommunities/files/SHED_2025codebook.pdf#page=11) gives the numeric codes. The CSV contains the words. Our first attempt looked for numeric codes and found no eligible pairs. We matched the words to the questionnaire in the same printed order.

All 12,934 keys were present and distinct. We excluded 58 records with an [imputation flag](https://www.federalreserve.gov/consumerscommunities/files/SHED_2025codebook.pdf#page=117) on either answer. Six had a flag for the community alone, 22 for the country alone and 30 for both. Every remaining pair has two of the four listed answers. Each counts once. The [survey weights](https://www.federalreserve.gov/consumerscommunities/files/SHED_2025codebook.pdf#page=1) matter for estimating population shares. We're scoring the pairs in this file.

From the repository root, run the first command to check the arithmetic offline. To check the tabulation, download the [CSV ZIP](https://www.federalreserve.gov/consumerscommunities/files/SHED_public_use_data_2025_%28CSV%29.zip) and give the script the path to the unopened file. It checks the SHA-256 digest before reading. It saves no individual rows.

```sh
python3 -B research/rounds/006/replay.py
python3 -B research/rounds/006/replay.py 'SHED_public_use_data_2025_(CSV).zip'
```
