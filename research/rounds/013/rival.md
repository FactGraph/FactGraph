# How well would we do without knowing whose ticket it was?

07:10 UTC, after the first test. We [expected](README.md) 350 extra predictions from combining answers. There were 227. We got 191 right. A second reader reproduced the results independently and suggested we had selected easy questions.

That reader also tried two rules after seeing the answers. Choosing fewer changes, then a shorter interval between trains, got 2,536 right and 658 wrong. It left 298 open. Restrict it to the 1,466 pairs where we made a prediction and it got 1,213 right with 92 open. A simple weighted sum of time, fare, interval and changes using 2, 6, 1 and 30 got 1,281 right on those same pairs with 17 open. We know these results already. We hadn't looked at the head-to-head disagreements when we wrote this.

## Two stronger rivals

1. Try each of the 24 orders of the four attributes. Use the first cost that differs. Choose the order with the most right answers among the other 387 people. Resolve ties in favour of the earliest permutation of time, fare, interval and changes in that order.
2. Try common additive weights. Give one minute a cost of 4 points. Use 1, 2, 4, 8, 16, 32 or 64 per franc and 1, 2, 4, 8 or 16 per minute between trains. Price a change at 4, 8, 16, 32, 64, 128, 256 or 512. Choose the most accurate weights on the other 387 people. Resolve a tie between routes by the first cost that differs in the order above. For a tie between lists of weights take the first in the stated grid order. The grid includes the second reader's list up to a common multiplier. Its endpoints are choices we made.

For each person use none of their replies to pick either rival. A rival gets to use what the routes are. Compare on all questions first, then on the same questions that our test answers. Keep the 227 extra answers and the 766 answers that survived one withdrawal as separate cuts. Show how many times the methods disagree and how often each side wins. Report the number of people ahead, level and behind. The initial two rules can abstain. Count those cases separately.

I expect the two stronger rivals to gain at least five percentage points in accuracy just by restricting them to our 1,466. My bet is that the personal prediction still wins over half the disagreements against each on those 1,466. On the 227 extra cases I am less sure. If we lose either comparison there, we have a reason to look for better grounds to combine replies.

We are testing a new explanation after seeing the results. We can't make this an independent validation by hiding an answer a second time. The practical question is whether to recommend studying this method on another survey. The choice of questions to answer uses the person's other replies even when we let a common rule predict the answers.

[Read the results](results.md) · [Repeat the test](../../../experiments/035-rail/method.md)
