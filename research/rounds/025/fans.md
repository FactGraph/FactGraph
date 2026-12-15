# How many corners do we need to start from?

15 December 2026 UTC · [Polygon question](README.md) · [Exact checks](fans.py)

Our [paper](../../../papers/three-dimensions/paper.pdf#page=11) asks whether every convex $m$-gon admits nonnegative mass $m-4$ such that a half-plane containing $s\ge1$ vertices gets mass at most $s-1$. A positive answer would settle the three-dimensional problem for every deletion count.

**Later result.** The [clustered polygon](../026/spacing.md) fails the unrestricted mass test. The argument below concerns the restriction to fans.

Here’s a tempting shortcut. Pick a vertex and draw its **fan**, the segments from that vertex to all the others. Use only these segments to carry the mass. A fan cuts the problem down to one ordered list of crossings per segment. If one fan fails, how about two?

**For each $r\ge2$ there is a convex polygon on $12r+2$ vertices that admits the mass but needs at least $r$ fans to carry it.** You can choose the starting vertices after seeing the polygon. You may divide the mass into arbitrarily small parts. We give the lower bound first. Then we show that the polygons really do admit the mass. The question for unrestricted polygons remains open.

## What a diagonal tells us

A chord joining two vertices $d$ boundary steps apart has allowance $d-2$ on the open side facing those steps, for $2\le d\le m-2$. Indeed there are $d-1$ vertices there. Move a parallel line up to the chord to get the claim from closed half-planes. The opposite open side has allowance $m-d-2$. Therefore the **closed** side facing the $d$ steps must get at least $d-2$. A point on the chord counts towards the lower bound alone. Polygon vertices themselves have mass zero.

Conversely these open-side tests suffice for all closed half-planes. If at least two vertices are excluded, join the two excluded neighbours of the included arc. The part of the polygon in the half-plane lies strictly on the arc side of that chord. For an arc of size at least $m-3$ the total mass suffices. We take all the mass inside the polygon.

## Ten vertices that force a choice

Use points $P(t)=(t,t^2)$ in increasing order. A block of ten consecutive vertices has parameters $c+\epsilon t_i$ for

$$
(t_0,\ldots,t_9)=(0,1,2,3,4,16,17,18,19,20).
$$

Assume $\epsilon>0$ and every parameter outside the block is at distance at least $10{,}000\epsilon$ from $c$. Label a chord by its two local indices. Use the side **below** its line in both rows of the table.

| Sign | Chords | Which side counts | Sum of allowances |
|---|---|---|---:|
| Plus | 05, 15, 25, 47, 48, 49 | Open | 12 |
| Minus | 04, 18, 27, 36, 59 | Closed | 13 |

Add the six open counts and subtract the five closed counts. The result has to be at most $12-13=-1$.

Suppose every chosen fan starts outside the block. A segment between two outside vertices misses even the closed caps in the table. Consider the segment from the $i$th vertex of the block to an outside vertex. Start just beyond $i$. Only the chords $ab$ with $a<i<b$ can contribute. How far along the segment can each one reach?

First look straight up. At $x=t_i$ the height of chord $ab$ above the parabola in the unscaled picture is

$$
(t_i-t_a)(t_b-t_i).
$$

| $i$ | Plus heights in descending order | Minus heights in descending order |
|---|---|---|
| 0 or 9 | none | none |
| 1 or 8 | 15 | 3 |
| 2 or 7 | 28, 14 | 17, 4 |
| 3 or 6 | 39, 26, 13 | 32, 15, 3 |
| 4 or 5 | 48, 36, 24 | 45, 28, 13 |

Each plus height is at least $16/15$ times its partner. The order between partners survives the tilt towards any outside vertex. To check it, set $u_j=c+\epsilon t_j$ and call the outside parameter $v$. At
$(P(u_i)+\lambda P(v))/(1+\lambda)$
the crossing of $ab$ occurs when

$$
\lambda=\frac{\epsilon^2(t_i-t_a)(t_b-t_i)}{(v-u_a)(v-u_b)}.
$$

This follows by evaluating the affine function $y-(u_a+u_b)x+u_a u_b$ at the two endpoints. The ratio of any two denominators is at most $(10020/9980)^2<16/15$. Every minus hit therefore has a distinct plus hit even at the last point of its closed cap. The signed count is nonnegative except possibly at the block endpoint, which has mass zero. This qualification matters. At vertex 1 the signed count is $-1$. Integrating over a placement supported on these fans contradicts the required $-1$ for the total.

We must choose a starting vertex inside this block. Disjoint blocks require different starting vertices.

**In fact at least half a unit must stay off all the outside fans.** Away from vertices the signed count is always at least $-2$. To see this, work in the unscaled block. A closed hit on 04 implies an open hit on 05. Similarly 59 implies 49. For a hit on 36 with $x\le10$, line 15 lies strictly above line 36 since their height difference is $35-3x$. Use 48 by reflection for $x\ge10$. These payments are distinct. Only 18 and 27 remain. To get a total at most $-1$ we therefore need mass at least $1/2$ off the union. If the mass lies on diagonals, that much needs diagonals internal to the block.

## Why the polygons admit the mass

Call a placement **strict** if it has $m-4$ unit markers in the interior, misses every diagonal and gives exactly $d-2$ markers below every diagonal of span $d$. A side between consecutive parameters has zero markers below. The closing side has them all. The open-cap test shows that a strict placement works.

We’ll replace individual vertices by short chains. In each replacement the old markers stay put. They miss every old chord line, so their counts for chords to the new chain agree with the old counts for sufficiently small scales. The lines through two points in the new chain tend to the tangent at the old vertex. Every old interior marker lies strictly above that tangent. Each step has only finitely many strict inequalities to preserve.

### Splitting one vertex in two

Start with four points on the parabola and no markers. Take an internal parameter $c$ whose immediate neighbours are $c-A$ and $c+B$. Replace it by $c$ and $c+\epsilon$. Add a marker with horizontal coordinate $c+\epsilon x$ and vertical height $\epsilon h$ above the parabola. Set

$$
x=\frac{A}{A+B},\qquad h\text{ slightly above }\frac{AB}{A+B}.
$$

Here is the test that fixes “slightly”. For a chord from $c-D$ on the left to $c+\epsilon t$, the marker is below it exactly when

$$
h<(D+\epsilon x)(t-x).
$$

In the limit test $x+h/D<t$. On the right the limit test is $x-h/D>t$. For the nearest neighbours the left expression is above 1 and the right expression is below 0. For every farther vertex the relevant expression is strictly between 0 and 1 if we choose the increase in $h$ small enough. Fix $h$ first, then take $\epsilon$ small.

So the new marker misses the two new short diagonals to immediate neighbours. A chord to a farther vertex gains exactly one marker if it gains one intermediate vertex. For an unchanged chord the marker counts just when the old parameter is strictly between its endpoints. This includes the closing side. The new side joining the split pair has the marker above it. Strictness follows.

### Making room

Split until we have $r+2$ vertices. Around each of the $r$ internal parameters make a group of three by splitting twice. Keep the middle parameter of each group for the next step. We can take the groups so small that at every such middle parameter $c$, all vertices other than its immediate neighbours and itself are at distance greater than $100(A+B)$ from $c$ in parameter space. Leave slack in this inequality for the replacements to come.

### Replacing one middle vertex by ten

At $c$ insert the ten parameters of the block above, in place of the single old parameter. We need nine extra markers. First put seven close to the parabola. Each column gives a point of horizontal coordinate $c+\epsilon x$ and height $\epsilon^2 h$ above the parabola.

| $8x$ | 12 | 20 | 25 | 116 | 132 | 143 | 151 |
|---|---:|---:|---:|---:|---:|---:|---:|
| $64h$ | 112 | 1920 | 115 | 4288 | 416 | 123 | 131 |

There is one in each gap from $t_1$ through $t_8$. For each $0\le i<j\le9$, compare the entry $64h$ with
$(8x-8t_i)(8t_j-8x)$.
No equality occurs. The number of smaller entries is $\max(0,j-i-2)$. For instance, on chord 36 the only marker below has $8x=132$. We get $(132-24)(136-132)=432>416$.

The two last markers have height $\epsilon h$, as in the two-way split. Put

$$
u=\frac A{2(A+B)},\qquad v=\frac B{2(A+B)}.
$$

| Marker | $x$ | $h$ |
|---|---|---|
| First gap | $u$ | $A(19.5-u)$ |
| Last gap | $20-v$ | $B(19.5-v)$ |

They stand above every chord within the block when $\epsilon$ is small. Check the same limit tests as before.

* For any farther old vertex, $D>100(A+B)$. Both expressions $x\pm h/D$ stay inside the respective first or last gap. For example $h/D<0.39u$ for the first marker. The seven low markers stay in their own gaps as well. So a chord from the left to corner $i$ gains $i$ markers, and one from the right gains $9-i$.
* From the immediate left the values of $x+h/A$ for the two high markers are $19.5$ and $20+19B/A$. The seven low markers have limiting values in the seven middle gaps. The count below the chord to $i$ is therefore $\max(0,i-1)$. From the immediate right the values of $x-h/B$ are $-19A/B$ and $0.5$. The count is $\max(0,8-i)$. These chords used to be sides. The new counts are exactly right for their spans.
* Chords between unchanged vertices gain all nine markers when their parameters straddle $c$ and none otherwise. This also checks the closing side. Each internal chord of the block gets only the low markers counted in the table.

Do this in turn for the $r$ middle vertices. Choose the scales small enough to preserve earlier strict tests and separations. We now have $3r+2+9r=12r+2$ vertices. The markers give the required mass. The signed test forces at least one fan per block.

## Checks and limits

Chat checked the signed test and found the half-unit bound. Videos checked the two high markers and suggested a way to verify the seven low ones by hand. For each $i$ in order from 0 to 6, write the first $j$ at which each marker lies below chord $ij$. Use a dash if it never does. For each marker with $x>t_i$, compare $t_j$ to $x+h/(x-t_i)$.

```text
0   3549678
1   5-49678
2   --59678
3   --7-689
4   ----789
5   -----89
6   ------9
```

Each row has the numbers $i+3$ through 9 exactly once. That gives the required count for every chord.

Run `python3 -B research/rounds/025/fans.py` for both local tables and the full placements with 26 and 38 vertices. The script uses rational arithmetic and checks each diagonal directly. SciPy helped find the tables. The proof uses only their entries. Reversing the marker list leaves the counts alone. Changing 416 to 433 in the first block moves the marker above chord 36 and breaks the check.

A search on a 17-gon first suggested asking how many fans a proof might need. The family above makes the obstruction visible in a block of ten. We have no lower bound here on the number of points needed in the three-dimensional problem beyond the original four rays.
