# Can a bad polygon give a counterexample in space?

15 December 2026 UTC · [Round 25](../025/) · [The earlier paper](../../../papers/three-dimensions/) · [New paper](../../../papers/beyond-four/) · [Review and display checks](review.md)

We asked whether 44 points always suffice after ten deletions. Computing another table of crossings might settle that case. We chose to check what a failure of the [polygon test](../025/README.md) would mean first. We had only proved the implication in one direction. We could have spent a long time trying to prove a statement stronger than we needed.

**The test is equivalent to the proposed answer for all deletion counts.** If a polygon fails, the four-ray answer fails for every sufficiently large deletion count. One bad polygon cannot tell us where the first failure occurs. **We found one later in this round.** The [clustered construction](spacing.md) gives a polygon with 363 vertices at depth 310. It disproves the four-ray formula. [Three extra cuts](spacing.md#what-happens-between-examples) give a failure for every deletion count from 434 on. The lower limit of the ratio is at least 4.2. Lean checks [the finite bound](../../../papers/beyond-four/lean/BeyondFour.lean) and [the lower limit](../../../papers/beyond-four/lean/AllDepths.lean). The question about ten deletions stays open.

Here is an exact optimization for each deletion count and the argument for the equivalence. The [Lean proof of the lift](lean.md) works in every dimension. The Lean theorem [through nine deletions](../../../papers/three-dimensions/lean/ThreeDimensions.lean) does not depend on this note.

## Price a cut by the number of vertices after the first

Fix $k\ge1$. Write $F_k=f(3,k-1)$ in the notation of [Bárány and Kalai, Problem 7.4](https://arxiv.org/pdf/2108.08804v2#page=32). This is the least number of points one ever needs to keep to preserve a target after any $k-1$ deletions in three dimensions.

Let $P$ be a convex polygon with $m\ge5$ vertices $V$. All are extreme. For each nonempty arc $S$ of consecutive vertices take the biggest possible cut with those hits,

$$
C_S=P\setminus\operatorname{conv}(V\setminus S),\qquad
c_S=|S|-1.
$$

When at least two vertices are omitted, this is the open side of the chord between the two omitted neighbours, restricted to $P$. When only one is omitted, use a supporting line exposing that vertex. Take $C_V=P$. Every cut therefore has an affine function positive exactly on it within $P$. Any half-plane, open or closed, with these vertex hits meets $P$ only inside $C_S$. Its complement contains the hull of the omitted vertices.

Take an integer number of copies of each cut. Cover every point of $P$ at least $k$ times. Let $T_k(P)$ be the minimum total cost. Singleton cuts are free. This is a finite integer program. Draw every diagonal and impose the coverage inequality at each vertex of the subdivision, including the polygon vertices. Each point in an open face or open segment has at least the hits of a vertex in its closure. Indeed a strict inequality there is strict throughout that face or segment.

Then

$$
F_k=\max\left(\{4k\}\cup
  \{mk-T_k(P):5\le m\le2k+1\}\right). \tag{1}
$$

The braces range over all such polygons. There are finitely many incidence matrices at each size, although the order of crossings on a diagonal can depend on shape. The maximum is unchanged if we allow all $m\ge5$.

## From space to the cuts

Start with a set minimal for its target. [Pages 2–3](../../../papers/three-dimensions/paper.pdf#page=2) give either a bound of $4k$ or a polygon with $5\le m\le2k+1$. Each of the $N$ points gives one side covering at least one vertex. Every vertex has exactly $k$ hits and the entire plane has at least $k$ hits everywhere. Replace each side by the cut with the same hits. This cannot lose coverage on $P$. The cost is the total vertex incidence less the number of sides, namely $mk-N$. Thus $N\le mk-T_k(P)$.

## From the cuts to points in space

Here is the converse. Suppose the cuts cost $C$. We will make an instance in which any successful selection has at least $mk-C$ points. The original cover can have slack.

**Give each cut a vector.** Lift $v=(x,y)$ to $(x,y,1)$, and likewise lift the entire polygon. A cut now means $u_i\cdot w>0$ for one vector $u_i$. Take all copies. At every lifted point the $k$th largest product is positive. It is continuous, since it is the maximum over $k$-subsets of their minimum product. Its minimum on the lifted polygon is positive by compactness. Subtract less than this minimum from the last coordinate of each $u_i$, taking the change small enough to keep every positive product at a vertex positive as well. Now all omitted vertices have strictly negative products. This matters because the deletion problem counts zero as a hit.

**Finish the cover.** Every unit direction through the lifted polygon already has at least $k$ strict hits. For every other unit direction $w$ there is a vector $a$ with

$$
a\cdot w>0,\qquad a\cdot(v,1)<0\quad(v\in V).
$$

For negative last coordinate use the downward vertical vector. At height zero take $a=w-(0,0,M)$ for sufficiently large $M$. At positive height normalize to height one and strictly separate the resulting point from the polygon.

The directions with $k$ original strict hits form an open set. Together with the open hemispheres from these extra vectors they cover the unit sphere. Take a finite subcover. Keep all original vectors and put in $k$ copies of each selected extra. Every vector is nonzero, so distinct positive scalings make them all different points without changing any sign.

The origin now survives any $k-1$ deletions by separation. Suppose we can keep $q$ of these points and still have the same guarantee. At each of the $m$ lifted vertices at least $k$ kept points must give nonnegative products. The extras contribute nothing. Each kept original contributes exactly one more than its cost, and all costs are nonnegative. Counting the same incidences two ways gives

$$
mk\le q+C.
$$

This proves (1). The construction works for every $m$, so allowing larger polygons in the maximum changes nothing.

## What if the number of deletions is unrestricted?

Let $\tau(P)$ be the minimum cost of covering $P$ once with nonnegative fractional copies. The same finite subdivision works. The whole polygon covers everything, and all costs are nonnegative. The program has a rational optimum even for irrational vertices because only incidences enter the constraints. The dual puts nonnegative masses on the subdivision vertices. It maximizes their sum subject to

$$
\mathrm{mass}(C_S)\le |S|-1\qquad\text{for each } S.
$$

Thus $\tau(P)\ge m-4$ is exactly the test from Round 25. Scale the mass down if necessary. Each closed half-plane with those vertex hits lies in the cut within $P$. Conversely a finite placement obeying the closed half-plane bounds obeys the open cut bound, since a slight inward shift keeps all the finitely many hits in the open cut. Move each mass to a subdivision vertex in the closure of its face if needed. This can only lose hits.

There is an asymptotic version of (1),

$$
\lim_{k\to\infty} F_k/k
=\sup_{k\ge1} F_k/k
=\sup\bigl(\{4\}\cup\{m-\tau(P):m\ge5\}\bigr). \tag{2}
$$

Allow $+\infty$. Dividing an integer cover by $k$ shows the last expression bounds every ratio from above. For the reverse inequality fix one polygon and clear a common denominator $d$ in an optimal fractional cover. Write $k=td+r$ with $0\le r<d$. Repeat the resulting $d$-cover $t$ times. Add $r$ copies of the full polygon at price $m-1$ each. The construction gives

$$
F_k\ge td\bigl(m-\tau(P)\bigr)+r.
$$

Divide by $k$ and take the lower limit. The polygon was arbitrary, which proves (2).

In particular a deficit $\delta=m-4-\tau(P)>0$ forces a strict improvement on $4k$ whenever $td\delta>3r$. One failed polygon test would settle the question for every sufficiently large $k$ against the four-ray answer. A proof of the test for every polygon would give $4k$ for every $k$.

## What could go wrong in a search?

A candidate obstruction needs a cover cheaper than $m-4$ at **every** subdivision vertex. Missing the intersection of two diagonals or counting a boundary as a strict hit could manufacture such a cover. A positive result for one polygon can depend on the order of those crossings. And the [failure of a fixed number of fans](../025/fans.md) only rules out a restriction on where to put the mass. Those polygons actually pass the unrestricted test.

[An equivalent triangle test](triangles.md) explains when we can move all the mass off the diagonals. [Six explicit points](priority.md) meet every count on a regular decagon even though a ranking shortcut fails. The [exponential chain](fast.md) also has an explicit solution. On any polygon without triple crossings, [counting cell sides](cells.md) gives all the required totals if negative weights are allowed.
