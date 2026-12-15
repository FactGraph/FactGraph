# A signed answer with only one kind of negative entry

[Round 26](README.md) · [Why we may work off the lines](triangles.md)

For a convex $m$-gon with no triple crossings, there is a simple way to hit all the required totals **if we allow negative mass**. Draw the diagonals. Cut off every ear, meaning the open triangle formed by three consecutive vertices and the two short boundary edges, keeping its base. Let $K$ be what remains. Put

$$
\#\text{ sides of }R -4
$$

in each two-dimensional cell $R$ inside $K$. Place the charge at any interior point of the cell. Each triangle owes one unit. A quadrilateral breaks even. A pentagon has one unit to spare.

## The trimmed polygon

Number the vertices cyclically. Denote the ear base from $i-1$ to $i+1$ by $L_i$. The only ear bases that cross it are $L_{i-1}$ and $L_{i+1}$. Their crossings with $L_i$ are the ends of side $i$ of $K$. Indeed a different ear cuts off only its own vertex, so the portion between these two crossings is retained. The intersections occur in this order from $i-1$ to $i+1$, since they come from rays through $i$ to $i-2$ and $i+2$ respectively. Thus $K$ has $m$ sides.

Every diagonal spanning at least three steps in both directions joins two nonadjacent sides of $K$ when restricted to it. To see this, the diagonal $ij$ meets $L_i$ strictly between those two crossings. The rays from $i$ meet $L_i$ in the order of their destinations. The same holds at $j$. All other ear cuts contain neither endpoint of $ij$, so the entire segment avoids them. The no-triple condition keeps all crossings on a side of $K$ distinct. Inside $K$ each ordinary crossing has four incident cells. There are no other intersections to consider.

## One count works on either side

Take an $s$-gon cut up by straight segments joining boundary points. Suppose crossings in the interior are simple, no two segments have a common endpoint and no segment ends at a corner. Then

$$
\sum_R(\#\text{ sides of }R-4)=s-4.
$$

Add the segments one at a time. Each piece splits an old cell into two. The two new polygons together have four more sides than the old one. This pays exactly for the extra subtraction of four.

Apply this first to $K$. It gives total charge $m-4$. Next restrict to the part on one side of a diagonal spanning $d$ steps, with $3\le d\le m-3$. The part has $d$ corners of $K$ and two new corners at the ends of the diagonal. Thus its charge is $d-2$, as required. Ear bases already have the required counts, zero and $m-4$.

## Which changes preserve the counts?

At an interior crossing, add $t$ in two opposite cells and subtract $t$ in the other two. Every line sees the same mass on both sides as before. For a line through the crossing each side has one plus and one minus. For any other line all four cells lie on the same side.

These changes span **all** changes preserving the counts. One way to see this is to look at the functions $h$ on cells perpendicular to every allowed change. They satisfy

$$
h_1+h_3=h_2+h_4\tag{3}
$$

around each crossing in cyclic order. So the jump of $h$ across any given diagonal stays constant all along it, including past every crossing. Subtract the corresponding linear combination of side indicators. What remains has no jump across any segment. It is constant, since a path between cells can avoid the crossing points.

The functions perpendicular to the changes are therefore exactly the span of the constant function and the side indicators. Taking perpendicular spaces again gives the claim.

## The remaining question

Can the changes pay off every triangle without making another cell negative? By finite linear duality this is equivalent to the following statement about **any** nonnegative function on the cells satisfying (3),

$$
\sum_{R\text{ triangular}} h(R)
\le
\sum_{\#R\ge5}(\#R-4)h(R),\qquad \#R=\#\text{ sides of }R.
$$

Indeed a nonnegative final placement has nonnegative product with every such $h$. Conversely, if the prescribed counts are outside the cone of counts from nonnegative weights, separate from that finitely generated closed cone. The separating linear combination of count rows gives just such an $h$ with negative product against the signed placement.

This is another equivalent test for the universal question. It makes no assumption that a transfer can be made one at a time with every intermediate weight nonnegative. It does not yet prove the inequality.
