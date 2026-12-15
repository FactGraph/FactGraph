# A candidate failure after 3,017 deletions

15 December 2026 UTC · [Cover test](README.md) · [Proof of that test](lean.md)

Here is an explicit cover that would give $f(3,3017)\ge12078>12072$. This is a first proof for checking. The geometric inequalities below have yet to be formalized.

Work in the plane $A+B+C=1$ in three dimensions. Capital letters denote coordinates and also the three corners. Take these corners and $b=21$ blocks on each of the three sides. A block has $s=52$ points. Write $m=3(bs+1)=3279$ and $q=m-4$. We will cover their convex hull by open half-planes at depth $k=3018$ and total price $kq-6$. A cut hitting $a$ test points costs $\max(0,a-1)$. The [return theorem](lean.md) then requires at least $mk-(kq-6)=4k+6$ points in space.

## Put a shallow bow on each side

On side $AB$ use coordinate $t=(1+B-A)/2$, so $B=t-C/2$ and $A=1-t-C/2$. Set

$$
 d=25,\quad T=10000,\quad \sigma=10^{-7},\quad
 \epsilon=10^{-9},\qquad h(t)=\epsilon t(1-t).
$$

For $j=0,\ldots,b-1$ and $x$ in the ordered list

$$
 0,1,\ldots,d,\quad T-d,T-d+1,\ldots,T
$$

put a test at $t=(j+1/2)/b+\sigma(x-T/2)$, $C=-h(t)$. Call its index within the block $0,\ldots,51$. Use the same construction on the other sides. Reversing the side reverses the block order and the order within each block.

Every coordinate of a test is at most 1. For side $AB$ all tests have $0\le t\le1$ and $C\ge-h(t)$, with equality on the bowed side including its corners. The same inequalities hold on the hull. By strict convexity equality on the hull is possible only at those tests. Thus every test is exposed. Add $k$ copies of a tiny cut isolating each test at zero price. From now on consider only other points of the hull.

At most one coordinate is nonpositive, since equality in the bound 1 occurs only at a corner.

## Parallel cuts

For gaps $g=1,\ldots,49$ use weight 1 except at the middle gap $g=25$, which has weight 12. The total weight is $L=60$. At corner $A$ for every $j,g$ take this many copies of the cut

$$
 A>A_{j,g+1},
$$

where the threshold is the $A$-coordinate of test $g+1$ in block $j$ counted from $A$ on either incident side. Take the analogous cuts at $B,C$. Add $L$ copies of each inward cut $A>0,B>0,C>0$.

If all coordinates are positive, for each fixed $g$ the $b$ thresholds in a coordinate are within $1/(10b)$ of the $b$ values $(i+1/2)/b$. A coordinate $u$ therefore hits at least $bu-0.6$ of them. Summing the three integer counts gives at least $b-1$. Including the inward cuts gives at least $(b+2)L$.

Suppose instead $C\le0$. For each $AB$ block the $A,B$ cuts pair up. For gap $g$ the pair is

$$
 A>A_{j,g+1},\qquad B>B_{j,g},
$$

using the same indexing from $A$ for both thresholds. Indeed reflection sends $g$ to $50-g$ and preserves the weights. The two thresholds sum to less than 1, since the parameters increase by at least $\sigma$ and $0\le h\le\epsilon/4$. As $A+B\ge1$, the pair gives at least one hit. Call the second hit a bonus. The $b$ blocks and two inward cuts again give $(b+2)L$ before bonuses.

## A signed count within a block

Fix one $AB$ block. Extend its $x$ coordinate affinely to the plane. Use a second affine coordinate $z$ such that on the bow $z=x(T-x)$. Explicitly put $c=(j+1/2)/b-\sigma T/2$, $t=c+\sigma x$ and

$$
 z=Tx-\frac{C+h(c)+\epsilon(1-2c)\sigma x}{\epsilon\sigma^2}.
$$

At the points under consideration $z<x(T-x)$. Write $[u,v]$ for the closed cap above the chord through parameters $u,v$ in this chart, and $(u,v)$ for the corresponding open cap. These are tests of $z\ge(T-u-v)x+uv$ and $z>(T-u-v)x+uv$. A hit requires $u<x<v$. All caps here have $C<0$, since the chord interpolating $h$ at $t_1,t_2$ has value $\epsilon((1-t)t_1t_2+t(1-t_1)(1-t_2))>0$ for $0\le t\le1$.

Use the symbols also for hit indicators. Form
$$
 F=[0,d]+[T-d,T]+\sum_{i=1}^{d-1}[i,T-i]
   -\sum_{i=0}^{d-2}\big((i,T-d)+(d,T-i)\big).
$$

**Claim.** $F$ is at most the total bonus in this block. The claim concerns $C\le0$ only. Else $F=0$.

By symmetry take $x\le T/2$. If $F>0$, let $r$ be the number of central closed hits $[i,T-i]$. Their thresholds are $i(T-i)$, so they are the first $r$.

* If $x\le d+1$, each of those hits pays for a distinct open hit $(i-1,T-d)$. Indeed
  $i(T-i)>(d-i+1)x+(i-1)(T-d)$
  by $T=10000$. Thus $F\le1$, and positivity requires $[0,d]$. In particular $0<x<d$ and $z\ge(T-d)x$. If $r=0$ this already gives $(0,T-d)$, impossible. Hence $1\le r\le d-1$ and $x>r$.
* For $r\le d-2$ one must have $x<r+1/2$. Otherwise $(T-d)x>(d-r)x+r(T-d)$, giving one further open hit. Now $B>B_{j,r}$ because $x>r$ and $[r,T-r]$ puts the point on or below the chord in $(t,C)$ coordinates. Along this chord $B$ increases strictly with $t$. Also $A>A_{j,r+1}$ by the half-step margin and $\epsilon<\sigma$. At $r=d-1$ the same $B$ argument works, while $[0,d]$ and $x<d$ give $A>A_{j,d}$ since $A$ decreases along that chord. So gap $r$ gives a bonus.
* If $d+1<x\le T/2$, neither end cap hits. For every integer $0\le i<2r-d$ we have
  $$(d-i)x+i(T-d)\le(d+i)T/2-id<r(T-r).$$
  There are at least $\max(0,2r-d)$ open hits. Hence $F\le\min(r,d-r)\le12$. The point is more than one step from either end of the middle gap. Both parallel cuts for that gap hit, giving 12 bonuses.

This proves the claim, including equality on a cap line.

## Pay for the count with open cuts

Add the open complements of the $d+1$ closed caps in each block and the $2(d-1)$ open caps in the subtraction. They give $d+1-F$ hits per block. A positive $F$ spends only that block's bonuses. This proves depth
$$
 k=(b+2)L+3b(d+1)=3018.
$$

Here are the prices. A chord spanning $l$ steps has open cap price $l-2$ on that side when $2\le l\le m-2$. The two directions cost $q$ together. The parallel cuts cost $2js+2g+2$ each, since they span $2(js+g+2)$ steps. Their weighted mean price is $bs$. Each inward cut costs $2bs$. Hence the first two groups cost
$$
 3bLbs+3L(2bs)=(b+2)L(q+1).
$$

For a block the closed list's **corresponding open caps** have total price $2(d-2)+(d-1)^2$. The subtracted open caps cost $d(d-1)$. The difference is $d-3$. The block therefore costs $(d+1)q-(d-3)$. The gain over $4k$ is
$$
 kq-\text{total price}=3b(d-3)-(b+2)L=1386-1380=6.
$$
