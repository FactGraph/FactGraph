# What if we can ask for threshold counts only?

15 December 2026. In [round five](results.md) we saw why one might want three summary statistics. Suppose an archive offers a more limited interface. We can count respondents above threshold $i$ for one answer and above threshold $j$ for the other. We want totals we can verify across different scoring rules. We don't assume this is how IDinsight shares data.

We could answer the questions by requesting all 25 combinations of thresholds from the [six brackets](../../../experiments/031-pairing/). That would expose the full table. Can we ask for fewer? Earlier [work on questions](../../../experiments/028-adaptive/) suggests asking one at a time might help.

## Predictions

* Direction, counting the difference between the numbers on either side of the diagonal. I think eight counts suffice and are necessary even when we can ask one at a time. Use the pairs of neighbouring thresholds in both orders.
* The exact match score takes 13. The binary match score takes one. The 13 together should settle all three.
* If every unordered pair is also available, I expect four counts to settle the direction. The match scores would already be known.

These claims concern **exact totals**. If an archive can answer the substantive questions directly, three totals settle them. For the lower bounds, try swapping a single pair of labels in neighbouring rows and columns. For the last claim try [reversing three arrows](../../../experiments/031-pairing/labels.md). We need a *single* possible table for each lower bound, so every strategy faces the same obstruction. The small column containing only two people could matter. Try making the direction score zero so that the conclusion about who leads requires as many counts as the exact score.

Allow 15 minutes for this test. A useful result needs to apply beyond this one survey and survive the small column. Stop if it reduces to an existing calculation without telling us which fields we could leave out. Spend time on a formal proof only for a rule we can use on other datasets. The alternative is to find an open set of linked answers where we could try the forecasts on actual replies.
