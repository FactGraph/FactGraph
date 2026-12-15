# How many skipped answers can share one mistake?

An interviewer fills in two replies without asking. Either one might be the **only** mistake on the sheet. Now suppose two different interviews with two different people could lead us to miss exactly the same bad sheet. Can we count that miss twice?

## One missed sheet pays for at most one skip

Take [our promise](README.md) with $n\ge1$ binary questions, a nonempty family $F$ of compatible sheets and detection probability $a$. Choose the sheet before drawing the interviewer's coins. Let $b=1-a$. Write $C$ for the maximum expected number of questions on a compatible sheet.

Take any nonempty subset $S$ of $F$. Let $N(S)$ consist of the **incompatible** sheets differing in just one place from some member of $S$. Count each such sheet only once. Then

$$
C \;\ge\; n - b\,\frac{|N(S)|}{|S|}.
$$

Fix the coins. Every compatible sheet gets identified exactly. We can ignore a probability-zero exception because there are finitely many sheets. If we skip question $i$ on $x\in S$, change just that reply to make $y$. On $y$ the interviewer hears the very same replies and returns $x$.

* The sheet $y$ must be incompatible. Otherwise the interviewer has misidentified a compatible sheet.
* Given $y$ and the coins, we can recover $x$ from the interviewer's output. Comparing the two gives $i$. So two skips across $S$ cannot charge the same missed sheet.

The number of skipped positions summed over $S$ is at most the number of misses on $N(S)$. Average over the coins. The left side is at least $|S|(n-C)$, even if we allow wasted questions. The right side is at most $b|N(S)|$. This proves the bound. Charging for incompatible sheets too can only raise the price.

A single $x$ recovers [the degree argument](README.md). Several sheets together can give a stronger bound. For the [six prices](prices.md), a single sheet proves a lower bound of four questions. Three together give $4\frac13$.

## When we can attain the bound for every family

Put

$$
h=\min_{\varnothing\ne S\subseteq F}\frac{|N(S)|}{|S|}.
$$

If $b\le1/n$, the best worst expected price on compatible sheets is **exactly** $n-bh$.

Give each incompatible neighbour a unit to divide among its compatible neighbours. Can every compatible sheet get at least $h$ units? Yes. Write $h=p/q$ with $q>0$. Make $p$ copies of each valid sheet and $q$ copies of each outside neighbour. Connect all copies of adjacent sheets. Any set of left copies comes from some $S$, has size at most $p|S|$ and has $q|N(S)|$ neighbours. [Hall's marriage theorem](https://doi.org/10.1112/jlms/s1-10.37.26) gives a matching of every left copy. Each matched edge gives its valid endpoint $1/q$ units. Denote the allocation from $y$ to $x$ by $w(y,x)$. If $h=0$, use zero everywhere.

Pick a uniform position to leave until last. Ask the rest. With two compatible completions ask the last question. With none, flag a contradiction. With one compatible completion $x$ and one incompatible $y$, leave the last question unasked with probability $nb\,w(y,x)$. Otherwise ask it and flag if necessary. The probability is at most one under the stated restriction.

For each $y$ outside $F$ the chance to get through is $b\sum_x w(y,x)\le b$. On a compatible $x$ we save $b\sum_y w(y,x)=bh$ questions in expectation. This also works for a singleton family and for the whole cube.

The practical objection is strong. In this range even an optimal interviewer saves at most **one** question. For lower detection targets, the same counting bound still applies. We need another way to attain it. The two constant sheets on three questions already show it can be loose. Their six outside neighbours give a price of at least 1.5 at half detection. The [actual optimum](../014/checks.md) is 1.75.

## What if everyone pays?

Take $F$ to be the four sheets of length four with exactly one yes. Each has the all-no neighbour, and each pair shares a two-yes neighbour. A subset of size $s$ has $1+3s-\binom{s}{2}$ neighbours, so $h=7/4$. When $0<b\le1/4$, the optimum above is $4-7b/4$.

On the incompatible all-no sheet, leaving **two** questions unanswered would leave two compatible sheets. We could neither identify one nor signal a contradiction. Leaving one question unanswered misses the contradiction. The expected price on this sheet is at least $4-b$. A coin between asking everything and asking three fixed questions attains that bound when we charge everyone. The three fixed answers always identify at most one compatible sheet. Which people we count can change which check we choose.

## Related arguments

[Aaronson's Definition 3](https://www.scottaaronson.com/papers/certif.pdf#page=3) asks how to verify a claimed input with one-sided error. Here we have to learn which sheet to report as well. The [one-inclusion graph](https://mwarmuth.bitbucket.io/pubs/C10.pdf) connects two possible labellings that differ at one point. Here we count neighbours **outside** the proposed model. [Asilis and colleagues](https://proceedings.neurips.cc/paper_files/paper/2024/file/eb7295a8bc613b375726659c2ecd6f14-Paper-Conference.pdf) also use Hall's theorem in transductive learning. These arguments draw on the same combinatorics. We don't know whether this particular interview problem has an earlier solution.
