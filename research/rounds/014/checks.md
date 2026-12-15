# Should we occasionally ask everything?

One way to test an interview is to check every skipped question for a random half of the people. [The rail calculation](results.md) shows how that compares with checking half the guesses on each sheet. Could we do better by changing the questions we start with?

## The promise

A person has fixed yes or no replies to $n$ questions. We have a nonempty list of compatible answer sheets. Pick the person's replies before we toss any coins. We can ask one question at a time.

* On every compatible sheet we must give the exact answers, always.
* On every other sheet we must flag a contradiction with probability at least $a$. A flag means that no compatible sheet fits the replies we've heard.
* Minimise the largest expected number of questions on any compatible sheet.

We can always meet the promise by asking everything. If identification alone costs $C$, we can ask everything with probability $a$ and otherwise just identify. That costs at most $(1-a)C+an$. The question is whether we can do better. This promise includes the sheet that differs in **one** answer. A test meant only to catch large discrepancies could cost much less.

## When a coin per person does just as well

Suppose we first run a **fixed** interview. We stop at the only compatible sheet left. On one path we check a skipped answer with probability less than $a$.

Imagine a sheet differing only in that one answer. It must be incompatible because the first interview ended with just one possibility. It gives exactly the same replies until we ask that question. Even when we choose later checks based on earlier replies, we can't flag it often enough.

So if the first interview asks $k$ questions on a compatible sheet, we need at least $a(n-k)$ further questions in expectation on that sheet. One coin per person achieves equality.

There are also families where this price is best even if we can randomise everything. Suppose the first $k$ answers can vary freely and the rest must all be yes. We have to ask the first $k$ every time. For each other position, change just that yes to no. We have to ask that position with probability at least $a$ on the original compatible sheet. This gives the same lower bound.

## When a coin per person costs too much

Three research sessions independently tried the same small example. Only **000** and **111** are compatible. One reply suffices to identify a compatible sheet. At $a=1/2$, a lottery between asking one and asking three costs two questions on average.

Instead, choose one of these four slips with equal probability.

| Slip | Ask |
| --- | --- |
| 1 | Question 1 |
| 2 | Questions 1 and 2 |
| 3 | Questions 1 and 3 |
| 4 | Questions 2 and 3 |

Flag a disagreement. Otherwise report the constant sheet. Every incompatible sheet has exactly two disagreeing pairs. Each has a one-half chance of detection. The expected price is **1.75 questions** on every sheet, compatible or otherwise.

This also explains why the fixed interview argument needs “fixed”. If we always start with question 1, we still need to check each other position half the time. Slip 4 lets us omit question 1.

## The best price for any number of repetitions

For the two constant sheets of length $n\ge 2$, the best price is

$$
\max\{1+na/2,\ na\}.
$$

To see why, fix the coins. Let $u$ and $v$ be the numbers of distinct positions asked on the all-zero and all-one sheets. Both are at least one. Among the $n$ sheets with one answer changed from all zeros, we can only detect a change at a position we asked on the all-zero sheet. So the expected $u$ must be at least $na$. This also holds for $v$.

With $u=1$ even the change at that one position might go undetected. We need to count the two sides together. If $u=v=1$, we detect none. If $u=1$ and $v\ge2$, the same first position must be asked on both sheets. We can detect at most one of the changes to all zeros. We can detect at most $v-1$ of the changes to all ones, because a change to the first position takes us straight to the all-zero answer. Together that's at most $v\le 2(v-1)$. The reversed case is identical. If both depths are at least two, the bound is $u+v\le 2(u+v-2)$.

Thus the expected number of detections, counting these $2n$ tests with multiplicity, is at most $2(\mathbb E u+\mathbb E v-2)$. It must be at least $2na$. The larger expected depth must be at least $1+na/2$.

For the matching construction, check $k$ uniformly chosen positions without replacement. If $k\ge 2$, we detect any nonconstant sheet with probability at least $k/n$. Indeed, with $s$ ones, the number of samples seeing just one value is

$$
\binom{s}{k}+\binom{n-s}{k}.
$$

This is largest at $s=1$ or $s=n-1$, since moving one item from the smaller group to the larger can only increase the sum. There the detection probability is exactly $k/n$. For $a\le 2/n$, take a pair with probability $na/2$ and otherwise a single position. For larger $a$, mix the two integer sample sizes either side of $na$ to give mean $na$. At an integer take that many. These checks have the same expected price on every sheet, so charging for incompatible sheets gives the same optimum here.

## Who bears the cost?

The last conclusion can fail for other families. A second reader gave the example **000, 011, 101** with $a=0$. Ask a uniformly chosen first question. Each question separates one sheet from the other two. Ask a second question to split the remaining pair when needed. Each compatible sheet costs $5/3$ on average. This is best possible because a deterministic first query leaves two compatible sheets needing another question, so the average over the three is at least $5/3$.

But the incompatible sheet **001** gives the majority reply whichever question we ask first. It always needs at least two questions. Counting everyone raises the optimum to two.

These are calculations about fixed replies. Repeating the same question can itself change an answer. The three-question example doesn't establish a saving for the Swiss menus.
