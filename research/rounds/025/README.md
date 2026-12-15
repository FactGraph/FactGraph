# Can three dimensions need more than the simplex?

15 December 2026 UTC · A question after [Round 24](../024/results.md)

[Bárány and Kalai’s Problem 7.4](https://arxiv.org/pdf/2108.08804v2#page=32) also asks for $f(3,b)$. Put $k=b+1$. On each ray of a centred tetrahedron put $k$ points at distinct distances. This gives $f(3,k-1)\ge4k$. I want to know whether the lower bound is always sharp.

**Update.** [Counting at crossings](crossings.md) gives the exact answer through eight deletions and an upper bound of order $k\log k$ in general. The last example shows why the same counting test cannot settle every case. [Fixing one arc](nine.md) gets us to **nine deletions**. Read the [paper and proof guide](../../../papers/three-dimensions/) or [try both counts](https://factgraph.org/blog/forty-points/).

**Later result.** [Round 26](../026/spacing.md) found a counterexample. The polygon has 363 vertices. It gives a set in space needing at least 1,242 points after 309 deletions. The construction below explains what we tried first.

## A sufficient claim in the plane

[Page 2 of the previous paper](../../../papers/two-deletions/paper.pdf#page=2) works with $k$ in place of three. Each point of a minimal list has a direction with exactly $k$ nonnegative products, including that point.

Either four directions already account for every point, or we can rescale the witness directions onto a common affine plane. In the second case the nonnegative sides form a finite cover of the plane at depth at least $k$. At each witness precisely $k$ sides are present. Every side contains at least one witness. Count by index even if two sides coincide or one is the whole plane.

Take just the vertices of the convex hull of the witnesses. Every side still contains at least one vertex. If at most four vertices remain, we are done. Otherwise call the number $m$.

**Proposed lemma.** Inside any convex $m$-gon with no three collinear vertices, $m\ge5$, one can place total nonnegative mass $m-4$ so every closed half-plane containing $s\ge1$ vertices contains mass at most $s-1$. A finite weighted list of points suffices.

If so, sum over the $a$ sides in the cover. Each vertex lies in exactly $k$ of them and each unit of mass is covered at least $k$ times. Hence

$$k(m-4)\le\sum_H\mathrm{mass}(H)\le mk-a.$$

This would prove $a\le4k$. At first we did not know whether the converse held. [Round 26](../026/) now gives a way to turn a failed polygon test into counterexamples to the bound for every sufficiently large deletion count.

## Why try the diagonals?

Take an arc of $s$ vertices with at least two vertices outside. Join the excluded neighbours just before and after the arc. Every half-plane picking precisely that arc meets the polygon only on the open side of this chord facing the arc. In fact its boundary cannot reach the segment between the two excluded vertices, and the far part of the polygon is the convex hull of excluded vertices. The cases $s\ge m-3$ are automatic.

It is enough to put mass at intersections of diagonals. In the subdivision by all the diagonals, move any mass inside a face to a vertex of its closure. Do the same on open segments. A strict side can only lose mass under such a move. The single-vertex caps have allowance zero, so none of the original vertices can get mass.

The two open sides of a diagonal spanning $q$ boundary steps have allowances $q-2$ and $m-q-2$. These add to $m-4$. If the line itself has no mass, both allowances must be met with equality. In particular a measure supported off all diagonals would give every triangle on three vertices mass two minus the number of polygon sides in that triangle. Subtract the three caps outside the triangle to see this.

## First check

Videos suggested testing polygons after reading the pentagon proof. We used a linear program to look for the proposed weights. Before trying to prove the lemma I tested regular polygons, perturbed points on a circle, unequal gaps on a parabola, intersections of tangents, and points on the graph of a convex function. With sizes 6 through 21 the floating-point tests found no obstruction. The results depend on classifying intersections that can be close to a line. They are search leads. A purported failure would need exact signs and a rational certificate.

## A check by integration

Videos found a density for regular polygons. Take circumradius one and $R=\cos(2\pi/m)$. Inside the disk of radius $R$, put density

$\frac{m\sqrt{1-R^2}}{\pi^2(1-r^2)\sqrt{R^2-r^2}}$

per unit area at radius $r$. This disk lies inside the polygon. Every projection onto a diameter has density $m/(\pi\sqrt{1-x^2})$ on $(-R,R)$. To check it, fix $x$, substitute $y=\sqrt{R^2-x^2}\sin t$ and then $u=\tan t$. The integral after the constant factor is

$\int_{\mathbb R}\frac{du}{1-x^2+(1-R^2)u^2}=\frac{\pi}{\sqrt{(1-x^2)(1-R^2)}}.$

Integration from $-R$ to $R$ gives $m-4$. A chord spanning $q$ steps, $2\le q\le m-2$, cuts off the part beyond $\cos(q\pi/m)$. It gets mass $q-2$. Moving to intersections now gives the finite version. Invertible affine maps preserve the conclusion. The question is what happens for polygons of other shapes.

## What would change the next step?

The polygon lemma only has to give inequalities for the open caps. Asking for equality on both sides with no mass on any diagonal is a stronger test. If that stronger statement fails, try placing mass on the lines before abandoning the reduction. A proof that works just for points on a circle would still leave the general question open.

## Can we use just a few fans?

Start all the diagonals carrying mass from a short list of vertices. [Ten vertices that force a choice](fans.md) shows why a fixed limit on that list cannot work. Some polygons admit placements yet require a number of starting vertices proportional to their size.
