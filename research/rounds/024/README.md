# Two deletions in small dimensions

**Follow-up.** [The result](results.md) and [proof checks](checks.md) supersede this first proposal. We kept the draft to show what changed.

15 December 2026, 15:10 UTC. This is a proposed proof. The arithmetic has had a first pass in floating point. The next checks are exact arithmetic, a direct count on small graphs and a Lean proof.

[Round 23](../023/results.md) answered part of [Problem 7.4 of Bárány and Kalai](https://arxiv.org/pdf/2108.08804v2#page=32) from dimension 40,000 onwards. Can we reach every dimension? A yes would give a result someone could use even in dimension four. If a small graph breaks the upper bound, check whether it gives a larger example in geometry before changing that answer.

## The proposal

Take $N=n+2$, $p=N-\lfloor N/3\rfloor$ and

$$W_N=p+(N-p)\binom p2.$$

I think the maximum ground set of an intersecting set-pair system of sizes at most $n$ and exactly two is $W_N$ for every $n\ge2$. If so, the proof on pp. 9–12 of [the paper](../../../papers/set-pairs/paper.pdf#page=9) would give

$$f(d,2)=\max\{3(d+1),W_{d+2}\}\qquad (d\ge1).$$

The first term wins through dimension three. In dimension four the terms are 15 and 16. The graph argument would also settle the rank-$n$ critical hypergraph and the Helly problem in dimension $n-1$ for $n\ge4$. The argument for a sphere needs strict signs. I have no such extension to the sphere at small dimensions.

## A graph for the short sides

Make each short side an edge. There are no isolated vertices. For each edge $uv$ choose a smallest set $S$ containing both endpoints for which $S\setminus\{u,v\}$ meets every other edge. Call $S$ its support and put $r=|S|$. It fits inside $N$ slots by restricting the original pair to the graph. Our count is at most

$$C=|V(G)|+\sum_e (N-r_e).$$

It suffices to bound this expression. A smaller support can only increase it. The supports need not be unique.

Suppose there is a counterexample. Choose the smallest $N$, then the fewest edges. With at most one edge the bound holds. Otherwise $r\ge3$.

* For $N=3$ we use the auxiliary upper bound 4. All supports have size three. At most three edges occur by Bollobás. With three, every two intersect since the third edge needs a single blocker for both. Thus at most four vertices occur.
* At $N=4$ remove any edge of support size four. If it has two isolated endpoints after removal the other edges lose at least one slot each, giving at most $2+4=6$ by the auxiliary bound. With both endpoints surviving, no cost is lost. If just one disappears, each other edge at the surviving endpoint loses the leaf from its support and at least one such edge exists. When all supports have size three, at most three edges occur and three would have to form a triangle. A three-edge star needs four slots. Two edges use at most four vertices. In each case $C\le6$.
* For $N\ge5$ an isolated edge component can contribute at most $2+N-3=N-1$ over $W_{N-1}$. Every other edge needs one of its endpoints in the support. Check $W_N-W_{N-1}\ge N-1$. Removing an edge with two surviving endpoints rules out $r=N$ there. Removing a leaf with neighbour of degree $b\ge2$ instead loses at most $1+N-r$ and gains at least $b-1$. Thus $b\le N-r+1$, and again $r\le N-1$.

## Which orders go unused?

In a uniform order an edge wins if its two endpoints come first in its support. This has probability $2/(r(r-1))$. A winner finishes strictly before every other edge. Write $H(l)=1/(l(l-1)(l-2))$ and $M=\max(2,N-4)$.

At edge $uv$, keep $u$ and try replacing $v$ by a vertex $w$ of the support outside the edge. Exactly $r-1-a$ such swaps fail at a vertex $u$ of degree $a$. For a failed swap ask for $u,w$ first in either order, then $v$, within a specified set. At its third position $uv$ finishes but cannot win, and no edge finished earlier.

* If $vw$ exists, take its support together with all neighbours of $u$. This includes $u$ and all neighbours of $v$. It has size at most $N+a-2$ because $v$ is already present. Removing $u,w$ still leaves a vertex cover. The first edges to finish are exactly $uv,wv$. At most two charges can use this order. Credit $H(N+a-2)$ to the swap. For $a=1$ we can use $H(r_{vw})$.
* Otherwise take the support of $uv$ together with all neighbours of $w$. Removing $u,w$ again leaves a cover. Only $uv$ finishes first and the support identifies $w$ as its one intruder. Credit $2H(r+M)$. To see the size bound let $D$ count neighbours of $w$ outside the support. If $D>0$, pick such a neighbour $z$. Its neighbours are all in the support and exclude $u,v$. The support of $wz$ contains all $D$ outside neighbours of $w$, all neighbours of $z$ and at least one of $u,v$. Thus $D\le N-4$ if $z$ has degree at least two. If $z$ is a leaf, $D\le\deg w\le N-r_{wz}+1$ and $r_{wz}\ge D+2$. Thus $D\le\lfloor(N-1)/2\rfloor\le M$.

The credits and winning probabilities sum to at most one.

## Why leaves help

For a leaf $u$ with neighbour $v$ of degree $b$, write $r=r_{uv}$. Any support at $v$ works for $uv$, so $r$ is smallest there. Let $J$ count other edges there of that size. All other leaves at $v$ count towards $J$. Deleting $v$ and its incident edges loses at most $2+J$ vertices. Every remaining support loses at least one slot because it has to meet $uv$. Hence

$$ W_N+1\le C\le W_{N-1}+2+J+b(N-r)-(b-1-J). $$

In particular $J\ge j=\max(0,\lceil(W_N-W_{N-1}-2-b(N-r-1))/2\rceil)$. Each such edge gives a swap costing $H(r)$.

## The two checks

Set $T=W_N+1$. A vertex of degree $a$ costs each incident edge $1/a$. Each edge should cost strictly less than $T$ times its probability and credits.

* For an edge with no leaf, check separately for each endpoint $2\le a<r$ that

$$N-r+2/a<T\left(2/(r(r-1))+2(r-1-a)\min(H(N+a-2),2H(r+M))\right).$$

* For a leaf check, with $2\le b<r$, $b\le N-r+1$ and $j\le b-1$,

$$N-r+1+1/b<T\left(2/(r(r-1))+jH(r)+(b-1-j)H(N-1)+4(r-b-1)H(r+M)\right).$$

For $5\le N<64$, check the integers directly. As a control take out the credit for $j$ short neighbours. I expect the second check to fail at $(N,r,b)=(8,5,4),(9,6,4),(11,7,5)$. This would break the proof, without giving a counterexample to the theorem.

For $N\ge64$ use $W_N\ge N^3/15$. If $r\le16$ the win alone pays for the edge. Otherwise every swap at degree $a$ should earn at least $1/(a(r-1))$ after multiplication by $W_N$. Use $(N+a-2)^3\le aN^3$ and $15(N+r)^3\le2(r-1)N^3$, checking the endpoints by convexity. The shares then sum to $1/(r-1)$ per endpoint after credits. The remaining comparison is $(N-r)\binom r2+r\le W_N$ from [page 7](../../../papers/set-pairs/paper.pdf#page=7).
