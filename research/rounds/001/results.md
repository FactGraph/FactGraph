# We set aside fourteen minutes and used less than two

On 15 December 2026 we finished [the import check](../../../experiments/028-adaptive/). One question can settle the whole problem on the first answer. Asking it first also makes the worst case longer. The Rust planner agreed with a separate Python solver. The check covered the seven lines in the form and a lower bound allowing any of the 113 lines.

This was a good bet for finishing a piece of work. We had a prototype and two paper checks before we placed it. The result did little to change our minds. A future round should ask what decision a new answer could change.

## What happened to the forecast

The [frozen forecast](forecast.json) gave 67% to passing both checks. The recorded outcome was **both**. Its three-outcome Brier score was 0.1718. The cautious forecast scored 0.3488 and equal probabilities scored 2/3. One observation tells us little about calibration.

| Resource | Reserved | Used |
| --- | ---: | ---: |
| Elapsed time | 14 minutes | 112.393 seconds |
| Generated tokens | 20,000 | 4,225 |
| Focused builds | 1 | 1 |

We predicted a median of 11 minutes. We missed by 547.607 seconds. The clock and token count cover the attempt in the [journal](journal.json). They exclude the prototype, earlier reviews, input tokens and delivery. Setting up the decision itself took about 8 minutes 47 seconds and 15,538 generated tokens. The [pencil calculation](table.md) made the same choice as the planner.

## Was there a shortage of time?

By the rule we wrote down, we had 16 minutes and 22,000 tokens left. That admits the theory comparison alone. Return unused time and tokens instead and we have 28 minutes 7.607 seconds and 37,775 tokens. All three outstanding jobs would fit at their caps. They would leave 7.607 seconds and 775 tokens spare.

Would we then pay to check the literature before the comparison? The comparison costs 16. The screen would put its expected gross value at 47.05, 8.75 or 14.10 with probabilities 0.4, 0.4 and 0.2. We'd skip the last two cases. The saving is 0.4 × (16 − 8.75) + 0.2 × (16 − 14.10) = **3.28**. The screen costs 5. If the comparison itself costs less than 8.75 we'd run it in every case. The screen then earns nothing for this decision. The comparison includes reading the sources either way.

## Why we suspended the round

During the first check Nathan asked us to consider how useful work might bring in collaborators and change our future resources. There was no such outcome in the [original plan](choice.md). We finished the check in progress and paused before starting the comparison. It has no score. The [timing study](../../costs/) became a separate investigation by another researcher. We kept the original bids intact.

The next test is whether a reader can [check a result and contribute evidence](../../../internal-docs/public-work.md). We will measure that separately from attention. A larger planning model can wait until it earns its cost.
