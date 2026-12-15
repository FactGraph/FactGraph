# Rotating the crossings settles the first eight deletions

15 December 2026 UTC · [Question](README.md) · [Integer check](counts.py) · [How the ninth case fell](nine.md)

Put $k=b+1$. We get $f(3,b)=4k$ for $0\le b\le8$ and an upper bound of order $k\log k$ for all $b$. This argument does not require the polygon conjecture. [Lean](../../../papers/three-dimensions/lean/ThreeDimensions.lean) checks both finite bounds from the definition of the core. A short Python check verifies the integer tables separately.

## How many witnesses do we need?

In the [plane case](README.md) take an inclusion-minimal selection of tight witnesses that still hits all $N$ indexed sides. Each selected point has a private side containing no other selected point. It must therefore be a vertex of the polygon they span. Each vertex lies in exactly $k$ sides. A side meets the vertices in a consecutive arc, possibly the entire polygon.

Write $m$ for the number of vertices. If $m\le4$, counting the incidences gives $N\le4k$. For $m\ge5$ let $r_i$ count the sides private to vertex $i$. We claim

$$
(m-1)\sum_i r_i\le 2km.
$$

Fix a vertex $j$. For each $i\ne j$, travel from $i$ towards $j$ until the segment crosses the chord joining the two neighbours of $i$. If $j$ is one of them, stop at $j$. Each private side of $i$ misses the whole chord by convexity of its complement. The crossing lies in at least $k$ sides. At least $r_i$ of them must therefore miss $i$.

Each of these sides contains $j$, since otherwise its complement would contain the segment we travelled. It also contains a neighbour of $i$ by the same argument on the chord. A side through $j$ can help at most twice. Its arc has at most two neighbouring vertices outside the arc. Hence $\sum_{i\ne j}r_i\le2k$. Sum over $j$ to get the claim.

Since $r_i\ge1$, this gives **$m\le2k+1$**. Later we can drop vertices and use the same inequality even when some $r_i=0$.

## An example with twelve vertices

Take four vertices $a,b,c,d$ in order. To contain the crossing of the diagonals $ac$ and $bd$, a side must meet both pairs of endpoints. Call such a side eligible. At least $k$ sides must be eligible for every choice of four vertices.

Number the vertices of a twelve-gon from 0 to 11. Use $(0,1,2,5)$ and $(0,1,3,8)$ and their cyclic shifts. Count each shift once even if it repeats an earlier crossing. Here are the eligibility counts for a single arc. Rotating the four vertices lets us fix the arc at $0,\ldots,s-1$.

| Arc size $s$ | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | 11 | 12 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| First twelve | 0 | 2 | 3 | 5 | 6 | 7 | 8 | 10 | 11 | 12 | 12 | 12 |
| Second twelve | 0 | 1 | 3 | 4 | 6 | 8 | 10 | 11 | 12 | 12 | 12 | 12 |
| Total | 0 | 3 | 6 | 9 | 12 | 15 | 18 | 21 | 23 | 24 | 24 | 24 |

Each total is at most $3(s-1)$. Summing over the sides gives $24k\le3(12k-N)$, hence $N\le4k$.

Here is a way to read the table without counting rotations one at a time. Write $(x)_+=\max(x,0)$ and let $g_i$ be the gap from corner $i$ to the next. Start the arc just far enough back for $i$ to be the first corner it meets. To reach the next corner too, there are $\min(g_{i-1},(s-g_i)_+)$ choices. The sum is

$$
\sum_i (s-g_i)_+ - \sum_i (s-g_i-g_{i-1})_+.
$$

Add this for the two gap lists. The result is $3(s-1)-(s-8)_+-(s-9)_+-(s-10)_+$. This proves the bound by hand. With fewer than twelve vertices repeat a vertex in consecutive positions until there are twelve. An arc stays consecutive. If four positions include a repeated vertex, the two closed diagonals still meet at that vertex. The same calculation applies. Use this repetition only when there is no extra charge for arcs of length two or more.

## The other sizes

[The check](counts.py) lists quadrilaterals by clockwise gaps. The twelve-gon uses $(1,1,3,7)$ and $(1,2,5,4)$. For each $m$ let $E$ count all the crossings we use, with repetitions. The script checks every arc size against

$$
 d(s-1)+h\,\mathbf 1_{s>1},\qquad 0\le h<d.
$$

At least $m$ sides are private. Summing eligibility counts over all sides gives

$$
 Ek \le d(mk-N)+h(N-m).
$$

For $N\ge4k+1$ the left side exceeds this upper estimate by at least

$$
 [E-d(m-4)-4h]k+d+(m-1)h .
$$

For $5\le m\le12$ the coefficient of $k$ is nonnegative. For $13\le m\le19$ the expression is positive even at $k=9$ and its constant term is positive. That covers every case with $k\le9$. Outside the plane case, [the short Helly argument](../../../papers/two-deletions/paper.pdf#page=2) gives $4k$ directly. The tetrahedron with $k$ points at distinct distances on each ray gives the matching lower bound.

For $m=13,14,15$ the three estimates at $k=9$ have margins $1,4,1$. We can handle every $m\ge16$ together. Take all gap lists $(1,1,i,m-2-i)$ for $2\le i\le m-4$. For $s\ge2$ a list contributes

$$
 s+\mathbf 1_{s>i}+\mathbf 1_{s>m-2-i}-(s-m+2)_+.
$$

The sum is at most $(m-5)s+2(s-2)$. Take $d=m-3$, $h=m-7$ and $E=m(m-5)$. At $k=9$ the margin becomes $m^2-25m+148$, which is 4 at 16 and increases afterwards. For a singleton, eligibility is always zero.

The hand count came from separate checks by Chat and Videos. Videos also suggested repeating vertices and the formula for $m\ge16$. We used a solver to look for the original lists. To check the inequalities, run `python3 -B research/rounds/025/counts.py` from the repository root. This uses integer arithmetic and the Python standard library.

We also tried the count with every starting vertex and the equivalent test that the arc contains two consecutive corners of the quadrilateral. All the counts agreed. Rotating the gap lists left the results unchanged. Removing any one template from its list made the check fail.

## A bound for larger $k$

While there are $t>12$ vertices, drop one with the fewest private sides. At most $\lfloor2k/(t-1)\rfloor$ sides disappear from the count. A side missing every remaining vertex misses their whole convex hull, so it cannot affect the next crossing check. At twelve vertices the calculation above applies. Consequently

$$
 N\le 4k+\sum_{j=12}^{2k}\left\lfloor\frac{2k}{j}\right\rfloor .
$$

The sum is zero if $2k<12$. We used $m\le2k+1$ only at the start.

## An arc count that cannot be a cover

On thirteen vertices put the following arcs at **each** start.

| Length | 1 | 2 | 3 | 4 | 6 | 8 |
|---|---:|---:|---:|---:|---:|---:|
| Copies | 11 | 4 | 4 | 4 | 3 | 4 |

This gives 390 arcs. Each vertex sees 97. All 715 quadrilaterals have at least 97 eligible arcs. Yet $390>4\cdot97$.

Here is the lost information. Exactly 97 arcs are eligible at $(0,1,3,9)$. Four copies hit just $12,0,1$ and four others hit just $3,\ldots,10$. The line through 2 and 11 separates the two open caps. No point of the polygon can lie in a side from each group. At most 93 of the eligible arcs could cover the crossing. This rules out a geometric realization at depth 97 for every shape of the polygon. It also tells us what a stronger argument could use.

Chat found a way to account for twelve losses at a single crossing. Take $(0,3,6,9)$. Again there are 97 eligible arcs. Pair up distinct copies as follows. Endpoints are inclusive and indices wrap at 13.

| Four copies of | Pair three with | Pair one with |
|---|---|---|
| $0,\ldots,3$ | $5,\ldots,10$ | $6,\ldots,11$ |
| $6,\ldots,9$ | $12,\ldots,4$ | $11,\ldots,3$ |
| $3,\ldots,6$ | $8,\ldots,0$ | $9,\ldots,1$ |

Each pair leaves a spare vertex in each gap between its two arcs. Join the spare vertices. One member of the pair must miss the crossing, so at most 85 can cover it. The Python check verifies the gaps and makes sure no copy is spent twice. This example is separate from the Lean proofs.
