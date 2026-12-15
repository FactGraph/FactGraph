# How much does the option to switch buy?

A route needs all its parts at once. Different routes can share parts. We know the number of minutes each part is down in each block of time. There are no other constraints. Within a block, the minutes could occur in any order. The only payoff we count is whether a route works.

For a fixed route, call a minute **missed** if that route fails and another works. Add the missed minutes over all blocks. The smallest total among the fixed routes is the gain from being able to switch at will. This comparison gives the fixed choice the benefit of hindsight.

## One block

Let $d_e$ be the downtime of part $e$. Write $K$ for the largest possible number of minutes in which **every** route fails. For any fixed route $r$, at least one part is down for $m_r = \max_{e\in r} d_e$ minutes. At most $K$ of them can be common to all failures. So the missed time is at least

$$
(m_r-K)_+ = \max(0,m_r-K).
$$

**One history attains every one of those lower bounds.** Start with any history where every route fails together for $K$ minutes. Put these minutes first. For each part, leave its failures in that stretch in place. Move as many of its remaining failures as will fit into that stretch. Put any excess immediately after it, starting every part's excess at the same point.

The first $K$ minutes are still lost to everyone. There cannot be another such minute because we started at the maximum. Outside the first $K$ minutes the failures on every route are nested. The longest one decides how much that route misses. This proves equality even when the same part belongs to several routes.

## The whole calendar

Index the blocks by $b$. The least gain consistent with the counts is exactly

$$
\min_r\ \sum_b \left(\max_{e\in r}d_{be}-K_b\right)_+ .
$$

Use the construction separately in each block. It minimises every term for every route, so we can take the minimum over routes at the end. Taking it inside the sum would let the fixed choice change with the calendar.

There is a short way to decide whether the answer is positive. Remove each part whose downtime exceeds $K_b$ in **any** block. If a route remains, it can miss zero minutes. If none remains, the option to switch must add time.

[Entrances.lean](../../proof/Entrances.lean) proves the statements for finite menus and whole slots. `sharp` gives a single history for a block. `across` assembles the blocks. `zero_iff` proves the deletion test. Run `make proof-entrances` from the repository root. The next step is to find $K_b$ for a particular menu.

## The two-lift routes

The [Sixth Avenue example](README.md) has one street lift and one platform lift per route. No lift plays both roles. For a block of $T$ minutes,

$$
K = \min\left(T,\ \min_{(p,s)} (d_p+d_s)\right).
$$

The sum for a pair bounds how often it could fail. For equality, take the first $K$ minutes. From the left, fill as much of each platform lift's downtime as fits there. Do the same from the right for each street lift. For every pair the two stretches meet or overlap, so all routes fail for this whole period. The same lift gets the same assignment on every route. This works even with EL610 shared between two western entrances.

For the examples in [the third entrance](third.md), we put excess east failures immediately after the first $K$ minutes and excess west failures at the end of the block. Each route stays on one side of the avenue, so the failures in its excess are still nested.

For an upper bound, a fixed pair can't miss more minutes than the sum of its downtimes. In these data the sum of **all five** counts fits in every block. Give each lift a different stretch. There's always at least one complete route. Every fixed pair now misses its entire sum.

[choices.py](choices.py) constructs both histories and recounts missed minutes from the resulting bit sets. The [tests](test_choices.py) also enumerate all $2^{15}$ possible histories of five lifts in three minutes. The lower construction works on dense examples too. The code declines to certify the disjoint upper example when the minutes won't fit.

## Other networks

For a directed network with all paths between two given vertices allowed, give each edge length $d_e$. Then $K$ is the shortest path length capped at $T$. This is a finite version of the reachability result in Chen, Padmanabhan, Lim and Natarajan, [*Correlation Robust Influence Maximization*](https://arxiv.org/pdf/2010.14620), Corollary 1. Their graph quantity is the probability of reachability under the worst dependence. Here we additionally compare with a route fixed across blocks.

For a direct proof assume at least one path exists. Every common failure must interrupt even the shortest path. For the reverse bound let $D(v)$ be the shortest distance from the start to $v$, capped at $K$ (use $K$ for an unreachable vertex). For each integer $t=0,\ldots,K-1$, close all edges $u\to v$ with $D(u)\le t<D(v)$. Every path must cross such an edge. Edge $u\to v$ is used at most $d_{uv}$ times by the shortest path inequality. Fill out each edge's remaining failures anywhere in the block. This realises the bound.

For an arbitrary list of packages, we may have to find $K$ another way. Try three parts with two minutes down each and allow any two of them to make a working pair. Each pair could lose four minutes. Blocking **all** the pairs takes at least two failures per minute, so six failures buy at most three common minutes. Give each pair a minute to fail together and three are possible.

The shortest path argument and the concrete construction of $K$ are on paper. Lean takes the menu as given and characterises the answer in terms of its maximum common outage. It doesn't check the MTA files, how we read the maps or which trips a person can make.
