# What should a reader be able to check?

Two judges each have a 20% chance of voting against a proposal, a 10% chance of a draw and a 70% chance of voting for it. These are invented forecasts. A vote scores −1, 0 or +1. We ask how often both judges vote against and how often their mean score is negative.

## Predictions to test

These are counts per 400. The extra conditions in each row are all the conditions beyond the individual forecasts. In particular, “scores” refers to the signed scores. “Votes against” refers to the two yes/no indicators.

| Extra conditions | Both against | Negative mean |
| --- | ---: | ---: |
| None | 0 to 80 | 0 to 120 |
| Uncorrelated scores | 0 to 25 | 15 to 50 |
| Uncorrelated votes against | 16 | 16 to 96 |
| Both kinds of zero correlation | 16 | 16 to 34 |
| Independent verdicts | 16 | 32 |

Each endpoint needs a table with the specified row and column totals. The two columns can attain their extremes in different tables. An exhaustive count on a grid cannot by itself rule out a more extreme answer between grid points. Check a separate proof with arbitrary real probabilities.

## Ways the calculation could mislead us

1. Change one byte of the source, input or output. The old receipt must fail before the graph takes a record.
2. Give a false or incomplete result a fresh receipt. A second implementation must reject bad totals, a missing condition, an extra or absent row, an impossible witness and a weaker bound with a valid witness.
3. Grant zero correlation of the scores alone. The graph must leave the 4% point estimate open. A view granting zero correlation of the votes against must support it.
4. Withhold the scoring rule. Conclusions about a negative score must disappear. Conclusions about the votes against that need no scores must survive.
5. Withdraw the computation. All conclusions that need it must lose support. A separate record about the rules must survive. Restoring the computation should recover the original answers.
6. Check a change in the joint forecast that keeps each individual forecast fixed. Keep expected score separate from the chance of a loss.
7. Never infer what the judges actually believed, which forecast fits them or whether the proposal was good.
