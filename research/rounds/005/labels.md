# Can every agreement score miss the same thing?

15 December 2026. We found that the number of people in a higher bracket for the youngest child can exceed the reverse count or fall short of it. We can still get either verdict after imposing positive association at every pair of cutoffs within each age group. Our examples so far differ in their agreement scores.

## A stronger question

Suppose we knew every respondent's **pair** of brackets, including the comparison age, but someone had lost the labels indicating which answer went with which age. We also have the [published totals](../../../experiments/031-pairing/counts.csv). Could two assignments of the missing labels still give opposite verdicts among people in different brackets?

If the answer is yes, we could learn every possible agreement rate and still miss the direction. Grouping brackets in any way counts the same unordered pairs. This would also hold for any score that treats the two possible orders of a pair alike.

Consider three people in three different brackets. Put the arrows 1 → 2, 2 → 3, 3 → 1 between their answers. Reverse all three arrows. Neither the unordered pairs nor the total in any bracket at either end changes. Two moves up and one down become one up and two down.

My guess is that we can fit enough such changes into the actual margins. Try to keep the invented breakdown of under-five answers by comparison age close to proportional. Require positive association in both versions. For each of the three comparison ages, try all 25 pairs of cutoffs. In every case at least as many people must exceed both cutoffs as we'd expect under an independent permutation in that age group. This is a stress test we chose. The survey doesn't warrant the assumption.

## How far to take it

Allow another 15 minutes for a proof or a counterexample. If it works, ask which scores can **always** be recovered from the missing-label release. I think the difference a score assigns to the two orders must add to zero around every triangle. Look for prior results before calling that new. If the margins defeat the small example, keep the simpler [comparison of forecasts](two.md).
