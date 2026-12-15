# What if no mass lies on a diagonal?

[Round 26](README.md) · 15 December 2026 UTC

In the polygon question, a point on a diagonal costs nothing on **either** open side. Moving that point carelessly could overspend a whole side’s allowance. Here is why we can require exact counts away from the lines if we restrict attention to polygons in general position.

Take a convex $m$-gon with all $m\ge5$ vertices extreme. Assume first that no three diagonals meet in the interior.

## Split one weight into four

Suppose the polygon passes the test of [Round 25](../025/). We have mass $m-4$. We can place it all at diagonal crossings by moving each weight to a vertex in the closure of its cell. Polygon vertices receive zero because the singleton cuts have capacity zero.

Consider a diagonal from $i$ to $j$ spanning $d$ boundary edges in one direction. Its open sides have allowances $d-2$ and $m-d-2$. Add their unspent allowances. The result is exactly the mass on the line. We may therefore choose a fraction $p$ for that line and send the fraction $p$ of every weight on it towards the first side. Send the rest the other way. Use any $p$ if the line is empty.

What if a weight belongs to two lines? Their chosen fractions $p,q$ prescribe two different splits. Use four small displacements, one into each region at the crossing. Multiply the weight by

$$
pq,\quad p(1-q),\quad(1-p)q,\quad(1-p)(1-q).
$$

Then each line gets its chosen split. Choose the displacements small enough that no other diagonal is crossed. This works independently at every crossing, with no change to the total mass. Every line now has its **exact** count on each open side. All weights are in the interior and off the diagonals.

## Why this suffices for every shape

If every polygon without triple crossings admits such a placement, approximate any other polygon by these. Indeed, extremality in the given cyclic order is open, and each possible triple concurrence of chords with six distinct endpoints is a nontrivial polynomial equation in the coordinates. Moving one endpoint can break it. Avoid the finitely many equations by an arbitrarily small perturbation.

Move each placement back onto the crossings of its own polygon. Label a crossing by the four vertices, so that the list of possible labels is fixed. Pass to a subsequence on which every weight converges. The crossings converge to the corresponding crossings of the limiting polygon. Add weights with coinciding locations. Any strictly positive hit in the limit was strictly positive eventually. Thus no open side can exceed its allowance in the limit. The total is still $m-4$.

This proves an equivalence for the universal question. It does not try to split mass at a triple crossing into eight sectors. Three concurrent lines give only six.

## A link to pebble sets

A [pebble set in the sense of Iga and Maddox](https://seaver.pepperdine.edu/natural-science/content/polygon-paper-pebble.pdf#page=3) puts one point inside every triangle on polygon vertices, counting a common point for every triangle that contains it. It has $m-2$ points. We need a different assignment.

For an interior placement away from diagonals, the exact side counts above are equivalent to giving each such triangle mass $2-e$, where $e$ is the number of its sides that are polygon edges. Indeed the three boundary paths of the triangle have lengths adding to $m$. Each path of length $d\ge2$ cuts off mass $d-2$ outside the triangle. A path of length one cuts off zero. Conversely triangulate the part on one side of a diagonal spanning $d$ steps. There are $d-1$ triangles and $d$ polygon edges, giving $2(d-1)-d=d-2$.

Equivalently, reserve one point immediately inside each polygon edge. Choose it so close to the edge midpoint that it is in precisely the vertex triangles using that edge. There are only finitely many triangles and the midpoint lies in the closure of no other one. Add those $m$ points to the $m-4$ units. We now want **two** units inside every vertex triangle. Conversely any such placement including the reserved points gives the required assignment after removing them. Require positive weights to lie off every diagonal and in the polygon interior throughout this version.

Would two ordinary pebble sets work? Adjacent reserved points lie in the same ear triangle. A pebble set can therefore include at most $\lfloor m/2\rfloor$ of the reserved points. For every odd $m$ even a weighted mixture of ordinary pebble sets with coefficients adding to two falls short. Yet for a pentagon one unit in the central pentagon works. The obstruction is to that method of combining solutions.
