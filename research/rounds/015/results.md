# When is a coin toss enough?

15 December 2026. [Plan](README.md) · [Counting argument](boundary.md) · [A price list of any length](prices.md) · [Repeat the calculation](../../../experiments/035-rail/lottery.md)

Take the nine pairs of trains shown to one person. Assume the person attaches a fixed positive cost to journey time, fare, time between trains and changes. They can pick either train in a tie. We want to reconstruct all nine answers exactly if any such prices fit. Otherwise we want at least a half chance of hearing enough to disprove that account of their choices.

Toss a coin. On heads ask everything. On tails ask only what we need to identify a compatible answer sheet. **On 353 of the 388 menus, this can cost as little as any strategy.** I expected at least half. The result holds even if the other interviewer can use fresh randomness after every answer.

We counted the most questions any one person would face on average over the coins. The promise applies to each fixed sheet separately. [Last time](../014/results.md) we scored what people actually chose. Here we can do the sums without knowing which train anyone picked.

## How close is the simple rule?

For each menu, $D$ counts how many places we could change one answer on a compatible sheet and still have a compatible sheet, taking the largest such count. $H$ is the smallest worst depth to identify a compatible sheet without coins. We computed it by trying each possible first question and solving the two smaller problems. Asking a question which doesn't split the remaining list can't help with identification.

[The argument in the plan](README.md) gives lower and upper prices $(9+D)/2$ and $(9+H)/2$. Here's how often each case arose.

| $D$ | Menus with $H=D$ | Menus with $H=D+1$ |
| ---: | ---: | ---: |
| 4 | 1 | 7 |
| 5 | 53 | 19 |
| 6 | 87 | 9 |
| 7 | 170 | 0 |
| 8 | 39 | 0 |
| 9 | 3 | 0 |

Nobody could save more than half a question on any of the remaining 35 menus. Across the 388 the **average of the worst prices** lies between 7.718 and 7.763 questions, rounded to three decimals. Even using our [previous even split](../014/results.md) on tails gives 7.778. We counted each menu once. We don't know the average burden on a future group of people.

The initial gap averaged $35/(2\cdot388)$ questions. That's below the quarter-question limit in the plan. We stopped short of optimising all 388 lotteries.

## Could a better lottery ever help here?

We picked one of the smallest open cases where the number of possible sheets exceeds $2^D$. Three menus fit the very same [rules on nine answers](../../../experiments/035-rail/lottery.md), up to the order of the questions and the names of the two trains at each. They allow 19 sheets.

| Method | Worst expected questions |
| --- | ---: |
| Coin toss with the best deterministic search on tails | 7 |
| Coin toss with the best randomised search on tails | $47/7$ |
| Best joint lottery over interviews and checks | $53/8$ |

The joint lottery saves **$5/56$ of a question** over the stronger coin rule. We can prove optimality even if we include incompatible answers in the bill. The [sixteen tickets](../../../experiments/035-rail/tickets.txt) for that lottery come after seven tickets that identify without checking. A short program plays every ticket on all 512 possible sheets. It checks the price and the detection rate separately.

## A result we can use beyond trains

One skipped answer lets through a sheet with that answer flipped. Could another compatible sheet use the very same mistake to save a question? Fix the coins. We can tell which question got skipped by comparing the mistaken sheet with the one the interviewer returned. That gives a [counting bound](boundary.md) for **any** binary model. [Lean](../../../proof/Audit.lean) checks it for finite lotteries. It also checks a matching construction when we tolerate very few misses.

For the [invented prices](https://factgraph.org/blog/the-question-we-skipped/) we can do better than that construction. The number of prices can be as large as we like. To identify the cutoff and catch any reversal with probability at least one half, the optimum stays within one and a half questions of half the list. [Try six by hand](prices.md). An independent calculation on four prices helped us see the shared mistake. The general counting argument replaced a longer case analysis.

## Checks and limits

A second calculation used Z3 to list the compatible sheets from scratch and tested successive depth limits. It agreed on all 388 menus. Swapping the two trains in alternating columns preserved the three calculated depths. A standard check of [the saved totals](../../../experiments/035-rail/depths.json) doesn't repeat this data work. The [build note](cost.md) records what we reran.

A fair chance of exposing a contradiction is a weak promise if someone plans to act on our guess. We treated the replies as fixed. People can change their minds during a conversation. The cost of asking someone to explain a discrepancy is absent from the model. We'd keep the simpler audit if our only reason to change it were the saving on this survey.
