# What one fan can always do

[The obstruction](README.md) · [Earlier attempt on rapidly growing chains](../026/fast.md)

Fix a starting vertex in **any** convex polygon with $m\ge5$ vertices, all extreme. Write

$$
H_j=\sum_{h=1}^j\frac1h,\qquad K=\lceil H_{m-3}-1\rceil.
$$

Its fan can carry at least $m-3-2K$ units. This uses a method that fails if we try to keep all but a constant number of units. Here we can afford to lose about twice the natural logarithm of $m$.

## One random height per column

Send the chosen vertex to vertical infinity. For example put it at $(0,0)$ with all other vertices in $y>0$ by strict separation. Use $(x/y,1/y)$ as the new coordinates. The denominator is positive away from that vertex, so line tests keep their signs. The other vertices form a strictly convex lower chain, indexed $0,\ldots,m-2$ from left to right. Each ray upwards from a chain vertex corresponds to part of the fan. Horizontal coordinates are distinct because three polygon vertices cannot be collinear.

Start with one unit above each internal index $1,\ldots,m-3$. Drop $K$ at each end. If none remain use the empty placement. Otherwise put $A=K$ and $B=m-2-K$. Retain indices strictly between $A$ and $B$.

For a retained index $i$, choose $U$ uniformly from $(0,1)$. Among all chords from $a$ to $b$ with

$$
A\le a<i<b\le B,\qquad U\le\frac1{b-a-1},
$$

take the greatest height at column $i$. Place the unit according to the resulting distribution of heights. There is always at least the chord from $i-1$ to $i+1$. This is a finite split into rational weights. We use the distribution itself, so no draw has to pass all tests by itself.

## Below a finite chord

Consider the line from $a$ to $b$ with $d=b-a\ge2$. The only columns that can contribute below it are the $d-1$ internal columns. If any was dropped, we already have at most $d-2$ units. Otherwise $A\le a<b\le B$. At each internal column at least $1/(d-1)$ of the unit reaches the chord or higher by construction. This saves a whole unit in total.

## Above that chord

Before dropping any columns there are $m-3-(d-1)=m-d-2$ units at indices outside the open interval $(a,b)$. This is the entire allowance. How do we pay for any interior weight strictly above the line?

A chord with endpoints in $[a,b]$ cannot put a point strictly above $ab$, by convexity. Some eligible chord extends to the left of $a$ or the right of $b$.

* A left extension is possible only if $a>A$. In that case the $K$ columns dropped at the left are all exterior. At column $i$ this extension requires a chord from at most $a-1$ to at least $i+1$. Thus it requires $U\le1/(i-a+1)$. Summing over retained interior columns gives at most $1/2+1/3+\cdots+1/(m-3)\le K$. There are at most $m-4$ such columns since $a>A\ge1$.
* A right extension costs at most the $K$ exterior omissions at the right by the reversed calculation. If $b\ge B$ there is no such cost.

Videos observed that with $N=m-3-2K>0$ retained columns, a possible extension leaves at most $N-1$ interior columns. Thus any positive integer $K$ satisfying $K\ge H_N-1$ works too. For example $K=1$ retains two units on seven vertices.

The two sets of omissions are disjoint. We have paid for every strict upper hit. The same upper count works for an edge, with no interior columns.

Finally the vertical chord through internal index $j$ has at most $j-1$ units strictly left and at most $m-3-j$ strictly right. The placement respects every cut by the [chord test](README.md#which-tests-count).

## The order of the loss

For a polygon $P$ let $M_q(P)$ be the largest mass available using at most $q$ fans chosen after seeing it. For each fixed $q\ge1$,

$$
\max_{P\text{ on } m\text{ vertices}}\bigl(m-M_q(P)\bigr)=\Theta(\log m).
$$

The construction here gives the upper estimate on loss. For the reverse, take the largest $L$ such that $(q+1)(2^L+2)+3\le m$. Put any leftover vertices between the first end vertex and the first block in [the example](README.md). Rank all the extra gaps above the internal block gaps, keeping the outermost two largest overall. Both proofs still work. The loss is at least $3+L/4$. Even the loss **relative to unrestricted mass on the same polygon** has logarithmic worst case. Those examples admit $m-4$ and no placement can exceed $m-1$ by the cut taking every vertex.

This does not give a logarithmic lower bound for the unrestricted problem. We still only have a [logarithmic upper estimate on its loss](../025/crossings.md) and a [constant lower estimate](../../../papers/beyond-four/).
