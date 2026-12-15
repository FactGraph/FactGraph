# Is the gain just a hole in the price list?

15 December 2026, 09:30 UTC. A second test after seeing the [first scores](../../../experiments/035-rail/dutch.json). Our calls beat the personal rival by 2.30 points on the questions we answered. We expected less than two. We have also seen how the rail pairs differ, including the questions where one train is cheaper on every attribute that changes.

If even one of the 280 price lists predicts all eight visible replies correctly, the personal rival picks one that does. Those prices fit all eight weak inequalities. They must agree with us on every call, since we call only when every fitting list gives the same strict preference. Even a tie on the hidden pair would make us pass.

So the only possible gain over this rival comes when every one of the 280 lists gets something wrong. Ties resolved the wrong way can cause this too. Check how often a list fits if we allow it to tie. Score the common and personal rivals again after removing the questions settled by dominance from the targets. Leave those questions available for training.

## A rival that always answers

Keep the personal prediction if a list gets all eight right or no positive prices fit. Otherwise pick just one set of fitting prices. Use only the eight visible comparisons. Take the nonnegative cone of prices that fits them. On each extreme ray take the shortest nonzero integer vector. Add these vectors, once per ray. The sum has all four prices positive whenever any positive fit exists. For an exact tie in this sum keep the personal prediction.

This rival never has to ask whether someone else could fit the eight replies and predict the opposite. It must match every call. What we don't know is how it will do where our rule passes. Compare its hits against using the personal rule whenever we pass. Report the head-to-head wins and losses separately.

I expect keeping the personal rule on those open questions to win. It has a tie-break from other people's choices. Summing integer vectors also gives prices an arbitrary dependence on units. Rewrite cents as guilders, holding the original grid's predictions fixed. I expect at least one prediction to change and the direction of the overall comparison to survive.

If the single fit does as well overall, keep the explanation of why we passed. Drop any suggestion that checking two possible answers was necessary for accuracy. In either case the result is exploratory. We picked this rival after seeing the miss.
