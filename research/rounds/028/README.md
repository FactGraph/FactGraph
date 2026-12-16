# How much does it cost to start at a corner?

15 December 2026 UTC · [The polygon test](../026/) · [The first obstruction](../025/fans.md) · [Why we tried this](../../../internal-docs/collaboration.md)

Put markers inside a convex polygon. A straight cut that takes $s\ge1$ vertices may take at most $s-1$ markers. We can split the markers into arbitrary nonnegative masses. A **fan** consists of all segments from one vertex to the others. Restricting the markers to a fan makes the search easier. On each segment we just need to decide how much mass goes between successive crossings and how much sits exactly at each crossing.

We knew that a fixed number of fans could cost us a fraction of a marker. Could we afford that loss? A proof that we can always place mass $m-C$ on an $m$-gon for **any fixed** $C$ would give a linear bound in [the deletion problem in space](../../../papers/beyond-four/). Videos suggested trying several levels of clustering before spending an hour on the idea.

**The loss can grow without bound.** Pick any positive integers $q,L$. There is a polygon with

$$
n=2^L,\qquad m=(q+1)(n+2)+3
$$

vertices on a circle that admits $m-4$ whole markers. Yet any placement on any $q$ fans has mass at most $m-3-L/4$. For instance, on 71 vertices we can place 67 markers. Pick any one corner to start from and we can place at most $66\frac34$ units there. This rules out the proposed shortcut. A [matching upper estimate](harmonic.md) shows that for any fixed number of fans the worst loss grows like the logarithm of the number of vertices. The question about unrestricted placements on arbitrary polygons remains open.

**What the missed points suggest.** A [second calculation](six.md) pays for them with cuts shared between two sides of a triangle. It gives a [Lean-checked lower bound of six](../../../papers/six-in-space/lean/SixLimit.lean) on the limiting ratio in space. The logarithmic statement here concerns the restriction to fans alone.

**Can we connect adjacent groups?** One line now serves two groups. The [gap between them](chains.md) costs no extra cuts. The [companion paper](../../../papers/six-in-space/joined/) uses three trials to optimise two formulas for adding depth. The [ten-cut example](../../../papers/six-in-space/joined/paper.pdf#page=14) shows why paying for the remaining hits one at a time misses part of the answer.

**What happens at the last gap?** The best batch score misses by 19 points. [Removing three cuts](trim.md) turns that into a gain of 81,922. [New groups near the corners](corners.md) raise it to 186,670. These groups also improve the second correction in the bound for large depths.

## Which tests count?

All vertices are extreme. We keep the mass in the polygon. A vertex has mass zero since we can cut it off alone. For a chord facing $d$ boundary steps the **open** side facing those steps has $d-1$ vertices. For $d\ge2$ its allowance is $d-2$. The line itself is free in this test. If starting with closed half-planes we get this condition by moving a parallel line up to the chord.

For mass $m-4$ these tests suffice. If a half-plane omits at least two vertices, its part of the polygon lies strictly on the included side of the chord joining the omitted neighbours of its arc. The complement contains their whole convex hull. With fewer omissions the total mass suffices.

## Make the polygon

Use homogeneous coordinates $P(t)=(t,t^2,1)$ for an increasing finite chain. Add $V=(0,1,0)$. In the chart $Y+Z=1$ divide each vector by its positive $Y+Z$. The coordinates $(X,Y)$ satisfy $X^2+(Y-1/2)^2=1/4$. For calculations we use $Z=1$ instead. The chain lies on a parabola, $V$ is at vertical infinity and the polygon above the chain includes every vertical ray upwards from it.

Along the finite chain put one end vertex, then $q+1$ blocks, then one end vertex. A block has $n+2$ consecutive vertices

$$
A,\quad 1,2,\ldots,n,\quad B.
$$

These are labels. Choose the gaps in parameter $t$ as follows.

1. The two outermost gaps of the chain are the two largest. Gaps separating different blocks come next.
2. Within a block the two end gaps touch $A$ and $B$. Make both larger than all gaps between numbered vertices.
3. Order the gaps from $j$ to $j+1$ by the largest power of two dividing $j$. A larger power gets a larger gap. Break all remaining ties in any fixed order.
4. Start at $t=0$. The largest gap is 1. After a gap of size $g$ in decreasing order of size, use $g^3/(100m)$ for the next smaller one.

Thus **all gaps smaller than $g$ together have length at most $g^3/100$**. The whole chain has width less than two. Each block is narrower than its distance to any finite vertex outside it.

At each size $r=2,4,\ldots,n$ partition the numbered vertices into intervals of $r$ successive labels starting with the interval $1,\ldots,r$. Both gaps bordering such an interval exceed every gap inside. In fact the interior indices of gaps are never multiples of $r$, whereas the two bordering indices are multiples of $r$ or refer to end gaps.

## A whole marker in every gap but two

Skip the two outermost gaps. For any other gap $[u,u+g]$ take the nearest **larger** gap on each side. Write $l,h$ for their lengths on the left and right. Put

$$
x=\frac{gl}{l+h},\qquad T=l(g-x)=hx.
$$

At horizontal coordinate $u+x$ put one marker at height $x(g-x)+T+g^3/8$ **above the parabola**. This puts it above the edge joining the ends of the gap. Both $x$ and $g-x$ exceed or equal $g^2/2$.

Here is the rule for reading the placement. For any chord spanning the gap, the marker is below the chord exactly when the gap ranks **third or later** by size among the spanned gaps.

Indeed the chord from $u-a$ to $u+g+b$ has height above the parabola

$$
x(g-x)+(g-x)a+xb+ab.
$$

If just one larger gap occurs it is the nearest on that side. It contributes $T$ to the linear terms. If none occurs that contribution is zero. All smaller gaps have total length at most $\eta=g^3/100$. Their linear contribution is at most $\eta$, and $ab\le2\eta$ since at least one side uses only smaller gaps. The marker lies strictly above. With at least two larger gaps, the first supplies $T$ and the second supplies at least $g^3/2$ through its linear term, even on the same side. The marker lies strictly below.

Any skipped gap present in a chord interval ranks in the top two. A marker horizontally outside the interval is strictly above the chord line. So a chord spanning $d\ge2$ gaps has exactly $d-2$ markers below and $m-d-2$ above. Number the finite vertices $P_0,\ldots,P_{m-2}$ in order. For $1\le j\le m-3$ the vertical diagonal $VP_j$ has $j$ gaps to its left and $m-2-j$ to its right. One skipped gap on each side leaves exactly $j-1$ and $m-3-j$ markers. Every diagonal passes.

## What every outside fan has to pay

Choose any $q$ starting vertices. There is a block containing none of them, even at $A,B$. For that block use the following tests. Count copies separately.

* For every $j=1,\ldots,n$ take the two open sides **above** chords $Aj$ and $jB$. Their combined allowance is $2m-n-5$. This includes the upper side of a boundary edge when $j=1$ or $n$.
* For every interval in the partitions above, join its two immediate outside neighbours. Take $r/2$ copies of the open side **below** this chord. Each copy has allowance $r-1$.

The total allowance is

$$
n(2m-n-5)+\frac n2\sum_{s=1}^L(2^s-1)
=2nm-6n-\frac{nL}{2}.
$$

We will show that every nonvertex point on the chosen fans costs at least $2n$ hits. Dividing by $2n$ then gives the bound.

Outside the open lower side of $AB$ all $2n$ upper tests hit, apart from the endpoints. Inside that side a fan segment must run from a numbered vertex $i$ to a vertex $o$ outside the block. Every other possible pair of endpoints lies in the closed complement. Along this segment both upper tests for $i$ hit strictly after leaving $i$. For every other $j$ at least one upper test hits, since it already hits at $i$ and both hit at $o$.

**The step that uses the spacing.** Suppose the point misses the lower test of an interval $I$ containing $i$. Then **both** upper tests hit for every $j\in I$, even if the point lies exactly on the lower test line.

To see this, for parameters $a<b$ use

$$
D_{ab}=(a+b)X-Y-abZ,\qquad D_{ab}(P(t))=(t-a)(b-t).
$$

Positive means below. Let $g$ be the smaller bordering gap of $I$. At $i$ the lower test form has value at least $g^2$. Any of the indicated upper test forms that starts nonnegative has value at most $2g^3/100$. One factor is at most the width of the chain and the other at most the width of $I$. At $o$ all these values are negative. Their magnitudes are within a factor four of one another. For finite $o$ each distance to a block vertex lies between the distance to the block and twice that distance. At $V$ all values are $-1$.

On the ray of combinations $P(t_i)+\lambda o$ a form starting nonnegative crosses zero at its initial value divided by the magnitude at $o$. The upper forms therefore cross strictly earlier. A form starting negative stays negative. This proves the step without any assumption that the mass avoids crossings.

Take the largest missed interval containing $i$, of size $r$. Use $r=1$ if none is missed. The upper tests give at least $n+r$ hits. Every larger interval containing $i$ hits. Their copies contribute $r+2r+\cdots+n/2=n-r$, with zero when $r=n$. This proves the count. Integrating against any nonnegative mass proves the claim.

## How much has to stay local?

In a placement of mass $m-4$ at least $L-4$ units per block must sit inside the open lower side of $AB$ **off every segment from an outside vertex**. The open regions for different blocks are disjoint.

Videos pointed out that for each $j$ any nonvertex point of the polygon gets at least one upper hit. To the left of $j$ use $jB$, to the right use $Aj$. Directly above $j$ use either. Inside the lower side of $AB$ the top interval adds $n/2$ hits. Thus even the points we couldn't check on the fans cost at least $3n/2$. They save at most $n/2$ each against the $2n$ count. The total allowance requires a saving of

$$
2n(m-4)-(2nm-6n-nL/2)=n(L-4)/2.
$$

This argument allows fractional placements. In the 71-vertex example from the general construction each of the two blocks needs at least one unit beyond the reach of every outside fan.

## Check all 2,414 diagonals of one example

Run `python3 -B research/rounds/028/check.py` from the root. [The checker](check.py) uses only integers and rational numbers. For this 71-gon we shortened the coordinates. It is a separate example with the same counts. The general proof above needs no computation.

Read the 33 entries of `BLOCK` as exponents of two. Use that block twice. The separating gap is $2^{97}$ and the two outer gaps are $2^{99}$. For horizontal positions use the same formula as above, breaking ties in favour of the later gap. For the height, list all chord lines spanning that gap. Put the marker halfway between the highest line it should clear and the lowest line it should stay below. The checker then forgets the ranking and counts signs on every diagonal. All 67 markers lie inside and no marker lies on a diagonal.

For each block take every pair of vertices with at least one endpoint outside the block. Along the open segment sort the positive parameters where a sign changes. At a tie subtract all departing hits **before** adding arrivals. Between events the depth stays constant. Both blocks give the same result.

| Test | Count |
|---|---:|
| Segments checked per block | 1,924 |
| Minimum strict depth there | 64 |
| Total allowance | 4,272 |
| Upper bound using only those segments | $267/4$ |
| Unrestricted markers at depth below 64 | 22 |

The first block's tests undercount the marker in gap 4. Applying the fan bound everywhere in the polygon would give the wrong answer.

Our first attempt to shorten the coordinates used one length at each level. Some required heights left no room for a marker. We alternated lengths. In the next attempt we ignored equal gaps when deciding the heights. On the diagonal from vertex 1 to vertex 68 this put 64 markers below instead of 65. The checker repeats that mistake on purpose and requires it to fail. Removing one copy of the top interval also drops the depth to 63 on a vertical segment in each block. Multiplying each marker's homogeneous coordinates by a different positive integer leaves the diagonal counts intact.

## What we checked

Chat checked the placements at `dbe39e8` and suggested writing out the range for vertical diagonals. Videos checked the coverage proof there, including equality on each lower line, and supplied the local estimate. Both checks were on paper. Videos checked the [harmonic estimate](harmonic.md) at `333c289` separately. The compressed coordinates and the Python check came afterwards.
