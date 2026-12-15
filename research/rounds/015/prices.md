# How to check a price list

Would you pay one franc to save a minute on a train? What about two, three or six francs? In [our fictional interview](https://factgraph.org/blog/the-question-we-skipped/), asking about six first works beautifully for one passenger and badly for another.

Suppose there are $n\ge2$ prices in increasing order. The model allows one cutoff. At cutoff $t$ the first $t$ answers are yes and all the rest are no. Both endpoints are possible.

We want the exact cutoff whenever there is one. Otherwise, we want at least a one-half chance of hearing a no followed **in price order** by a yes. Even one reversal anywhere on the sheet counts. Replies are fixed before the first coin toss.

**The least possible worst expected cost** is

$$
\frac{n+3-1/m}{2},\qquad m=\lfloor n/2\rfloor.
$$

This holds whether we charge only for sheets that fit or for **every** sheet. With six prices it is $4\frac13$ questions. Half the time asking everything and half the time doing the best possible search would cost $4\frac12$. For a hundred prices the respective costs are 51.49 and at least 53.32. Neither figure values an interruption or explains a passenger's decision.

## Try six by hand

Choose odd or even prices with equal chances. Ask those three. Flag a contradiction as soon as the answers give one.

Find the last yes and the first no in price order. If all three answers were no, use a free yes at zero. If all three were yes, use a free no at seven. If there's a price in between, ask it. For example, three yeses at one, three and five leave us needing the answer at six. Three yeses at two, four and six already settle the cutoff.

If the first no was at a price on the chosen list, we may check the **next** higher price. If the last yes was on the chosen list, we may check the **next** lower one. At an interior cutoff exactly one boundary price was on our list. If neither was on it, stop. Read the chance of checking from the table. Stop if a check reveals a contradiction. Otherwise use the last yes as the cutoff.

| Selected price | 1 | 2 | 3 | 4 | 5 | 6 |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| If it's the first no, ask one higher | 1 | 2/3 | 2/3 | 1/3 | 1/3 | 0 |
| If it's the last yes, ask one lower | 0 | 0 | 1/3 | 1/3 | 2/3 | 2/3 |

Try `yes, yes, no, yes, no, no`. With the odd prices, three is the first no. We check four with probability $2/3$. With the even prices, four is the last yes. We check three with probability $1/3$. The chance of seeing the reversal is exactly one half.

This version asks all three selected prices up front. It reaches the stated cost **on sheets that fit**. To keep the same price on every sheet we change the order below.

## Why we can't spend less

Take the $m$ sheets with cutoffs $1,3,\ldots,2m-1$. Each has $n-2$ incompatible neighbours one answer away. Flipping either of the two boundary answers would just move the cutoff.

Two of our sheets can share an incompatible neighbour only when their cutoffs differ by two. Then they have exactly one shared incompatible neighbour. Flip the two intervening answers in opposite orders. One intermediate sheet fits, the other has a reversal. No neighbour is shared by three. This leaves $m(n-2)-(m-1)$ distinct incompatible neighbours. The [counting bound](boundary.md) gives exactly the price above.

For comparison, even a random search identifying the cutoff without checks has worst expected cost at least $\log_2(n+1)$. A fixed tree has $n+1$ distinct leaves for the cutoffs, so its uniform average depth is at least this large by Kraft's inequality. Randomising the tree preserves that bound.

At six prices we can sharpen it to three. Take cutoffs 1, 3 and 5. Each requires its two boundary questions. These three pairs partition the six prices. The first question costs an extra question for two of the cutoffs. Two cutoffs give the same first reply. They must hear another common question before their paths separate. That's at least one further extra question because their mandatory pairs are disjoint. The sum of the depths is at least nine. Bisection takes at most three.

## The rule for any length

Choose one parity uniformly. For describing the search, give price 0 a free yes and price $n+1$ a free no. Find two consecutive prices $i,j$ on the selected list, including the two free endpoints, with yes at $i$ and no at $j$. For now imagine we've checked the entire selected list. Reject if it contains a reversal.

If $j-i=2$, ask the intervening price. We now have adjacent answers yes and no at prices $t,t+1$. Apply a check only for a real selected price at this boundary. There is at most one.

* If $t+1$ was selected, check $t+2$ with probability $1-\lfloor(t+1)/2\rfloor/m$.
* If $t$ was selected, check $t-1$ with probability $\lfloor(t-1)/2\rfloor/m$.

Skip a check outside the list of real prices. Reject on a contradiction. Otherwise return $t$.

**Detection.** If either parity contains a reversal we catch the sheet at least half the time. Suppose both subsequences fit but the whole sheet doesn't. Let $j$ be the earliest no and $i$ the latest yes on the full sheet. Now $j<i$ and they have opposite parity. Every position of $i$'s parity up to $i$ says yes. Every position of $j$'s parity from $j$ on says no. The two possible extra checks therefore reveal a contradiction whenever made. Their probabilities sum to

$$
1-\lfloor j/2\rfloor/m+\lfloor(i-1)/2\rfloor/m\ \ge\ 1.
$$

**Cost when the model fits.** At an interior cutoff the two choices of parity cost $n$ selected questions between them, plus two intervening questions. The two extra probabilities sum to $1-1/m$. Divide by two. At either endpoint we need only one intervening question and at most one extra between the two choices. This is within budget.

## What about the cost on a sheet with a reversal?

A second reader suggested `yes, no, yes, no, yes, no` at six prices. The odds all say yes. We ask six and hear no. With chance $2/3$ we check four and catch a reversal. The evens all say no. We ask one and hear yes. With chance $2/3$ we check three and catch a reversal. Either way the bill averages $4\frac23$. That's **over** our budget of $4\frac13$.

We can move the check earlier.

1. Bisect the selected list between the free yes and no. Use the lower middle when there's a choice. Keep the half between a yes and a no. Even on a sheet with reversals the search finds a consecutive such pair, and the replies so far agree with the bracket.
2. Ask the intervening question if any. Do the extra check from the rule above **now**. Stop on a contradiction.
3. Check all remaining selected prices against the inferred cutoff. Stop at the first mismatch. For $n\ge12$, toss one more coin for ascending or descending order. For shorter lists use ascending order.

On any sheet we would hear the same verdict as before. If the selected parity fits, bisection finds its unique boundary. If it doesn't, we have to find a mismatch by the end.

On that alternating sheet we now ask two selected prices and one intervening price. The fourth question either detects a reversal or finishes the selected list. We always pay four.

For $n\ge12$, each selected list has at least six entries. Bisection on $s\ge6$ entries reads at most $\lceil\log_2(s+1)\rceil\le s-3$ of them. At least three remain. Before early stops, each choice of parity costs at most $2-1/m$ questions in addition to the selected list. An extra check has probability one only if the first no is at one or the last yes is at an odd $n$. Neither needs an intervening question. In all other cases the extra probability is at most $1-1/m$.

* If one selected list contains a reversal, that branch saves at least one selected question in expectation. Either we stop before step 3, or a mismatch remains among at least three positions. Pick any such mismatch. In one of the two orders we can reach it from the left and in the other from the right. On average at least one position lies after it.
* If both lists fit but the whole sheet has a reversal, the two probabilities of stopping at step 2 sum to at least one. Each such stop saves at least three selected questions.

In either case the sum over both parities is at most $n+2(2-1/m)-1\le n+3-1/m$. This proves the cost bound. For $2\le n\le11$, [the finite check](../../../experiments/035-rail/threshold.py) covers every sheet and every draw. It also checks that every flag has two conflicting replies and every returned cutoff is uniquely determined by what was asked.

```sh
python3 -B experiments/035-rail/threshold.py 13
```

Our first implementation asked an unnecessary question on some all-yes sheets. It passed the worst-cost check. A first fix then failed the detection test on three prices. We now check which boundary price was actually selected. [A separate test](../../../experiments/035-rail/test_lottery.py) compares the entire set of asked questions for every cutoff and every ticket through 23 prices.

For a detection target $a$ between one half and one, mix this interview with asking everything. Use the interview with probability $2(1-a)$. Its price still matches the lower bound. We haven't settled lower targets in general.

[Testing if an Array Is Sorted](https://cs-people.bu.edu/sofya/pubs/TestingSortednessEncyclopedia.pdf) surveys checks aimed at arrays far from sorted. Here the interviewer also has to identify the entire sorted sheet and detect a single reversal with a specified probability. This exercise uses fixed replies. Asking prices in this order could change how someone answers.
