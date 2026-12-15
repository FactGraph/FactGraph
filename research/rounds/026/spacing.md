# Two clusters per block cut the example to 309 deletions

[First example](bow.md) · [Return theorem](lean.md) · 15 December 2026 UTC

The wider spacing gives **$f(3,309)\ge1242$**. Four rays give 1240. Varying two parameters gives

$$
\liminf_{k\to\infty}\frac{f(3,k-1)}{k}\ge\frac{21}{5}.
$$

Our [previous example](https://github.com/FactGraph/FactGraph/tree/6a00272/research/rounds/026) needed 592 deletions. We can halve the inward cuts by counting both ends of a block together. Lean checks [the finite bound](../../../papers/beyond-four/lean/BeyondFour.lean) and [the lower limit](../../../papers/beyond-four/lean/AllDepths.lean). We count repeated cuts separately. The points in space are distinct.

## The construction

Fix integers $b\ge1$, $n\ge1$. For the small example use $b=4,n=13$. In the plane $A+B+C=1$ take the three coordinate corners as tests. Along each side put $b$ blocks of $s=2n+4$ tests. Use the same prescription in all three rotations.

On $AB$ use $t=(1+B-A)/2$ and take the bow
$$
 C=-h(t),\quad h(t)=\epsilon t(1-t),\quad B=t-C/2,\quad A=1-t-C/2.
$$
Take $\sigma=2/(9b)$ and $\epsilon=\sigma4^{-n}/10$. Block $j$ for $0\le j<b$ has
$$
 t=(j+1/2)/b+\sigma(x-2).
$$
Use the $n+2$ positions $u_i=1-4^{-i}$ for $0\le i\le n$ followed by $u_{n+1}=1$. Also take their reflections $4-u_i$. Thus $0,3/4,15/16,\ldots,1$ lie at one end of the block, and $3,\ldots,4$ at the other. Reversing the side reverses both orders.

Every test satisfies $0\le t\le1$ and $C\ge-h(t)$. For example tests on the other bows have $C>0$, and the difference of their other two coordinates is strictly between $-1$ and $1$ since $3h(t')/2<\min(t',1-t')$ for their own parameter $t'$. By strict convexity every test on $AB$ is exposed. The same holds on every side. Work first on the hull away from the tests, where $C>-h(t)$, every coordinate is less than 1 and at most one is nonpositive.

## Cut across two sides at once

Write $L=2n$. Use the $n$ gaps $(u_i,u_{i+1})$, $1\le i\le n$, and the $n$ reflected gaps in every block. For each gap at corner $A$ draw the cut $A>a$ where $a$ is the coordinate of the far endpoint as counted from $A$ along $AB$. The same threshold results from $AC$. Use all three corners and add $n$ copies each of $A>0,B>0,C>0$.

In the positive triangle fix $i$, and sort the two lists of $b$ thresholds together at one corner. In order from the bottom they are no greater than
$$
 \frac{j+0.3}{b},\quad\frac{j+0.8}{b},\qquad j=0,\ldots,b-1.
$$
Indeed, in reverse order of blocks, the scaled values are $j+1/2+(2-x)\cdot 2/9+bh(t)/2$. Take $x=4-u_i\ge3$ in the first list and $x=u_{i+1}\ge3/4$ in the second. The height correction is at most $1/90$. Thus a coordinate $v$ gives at least $2bv-0.6$ hits. Add over the three corners. We get at least $2b-1.8$ hits, hence at least $2b-1$ since the count is an integer. Over the $n$ pairs of lists the inward cuts bring this to $(b+1)L$.

When $C\le0$, pair the two parallel families at $A,B$ using each physical gap on $AB$. If $p<q$ are its two parameters along the side, the pair is
$$
 A>1-q+h(q)/2,\qquad B>p+h(p)/2.
$$
Their thresholds sum to less than 1 since $q-p\ge\sigma4^{-n}$. Thus each pair gives at least one hit. If both hit call the second a bonus. Together with the two inward families we have $(b+1)L$ hits before bonuses.

## What costs a bonus?

Fix one $AB$ block. Extend $x$ affinely and set
$$
 z=x(4-x)-\frac{C+h(t)}{\epsilon\sigma^2}.
$$
The quadratic terms cancel. We have $z<x(4-x)$. A **closed** cap $[p,q]$ means $z\ge(4-p-q)x+pq$. The **open** cap $(p,q)$ uses $>$. Any hit requires $p<x<q$. Each cap lies in $C<0$ within the hull, since the line interpolating $h$ at two internal parameters $p',q'$ has height $\epsilon((1-t)p'q'+t(1-p')(1-q'))>0$ for $0\le t\le1$.

Use the following indicators.
* $D=[0,1]$, $D'=[3,4]$.
* $P_i=[u_i,4-u_i]$ for $1\le i\le n$.
* $N_i=(u_i,3)$ and $N'_i=(1,4-u_i)$ for $0\le i<n$.

Add the **open complements** of $D,D'$ and the $P_i$, plus the open $N_i,N'_i$. This contributes $n+2-F$ hits, where

$$
 F=D+D'+\sum P_i-\sum(N_i+N'_i).
$$

We claim $F$ is at most the bonuses in this block when $C\le0$. Else it vanishes. By symmetry assume $x\le2$. Then $D'=0$.

1. When $D=0$, each $P_{i+1}$ implies $N_i$. Put $\delta=4^{-i}$. The open threshold is at most $3-\delta$ and the closed threshold is $3-\delta/2-\delta^2/16$, strictly larger. Hence $F\le0$. This is why no middle bonus is needed.
2. When $D=1$, $0<x<1$ and $z\ge3x>x$, paying for $N_0$. For every $P_i$ that hits we have $x>u_i$ and the $B$ cut for gap $i$ hits. Indeed $C$ is on or below the chord through the two tests in $(t,C)$ coordinates. Along this chord $B$ is strictly increasing. For $i=n$, $D$ likewise gives the $A$ hit at the far endpoint 1. For $1\le i<n$, either $N_i$ also hits or
   $$
   3x\le (1-u_i)x+3u_i,\qquad
   x-u_i\le (1-u_i)/3.
   $$
   In the latter case $u_{i+1}-x\ge5(1-u_i)/12$. This much horizontal room gives the $A$ hit as $C\le0$ and $\epsilon=\sigma4^{-n}/10$. Thus every $P_i$ has either its own $N_i$ or its own bonus.

So the depth away from tests is at least
$$
 k=(b+1)L+3b(n+2).
$$

## Count at the tests instead of adding prices

At a test in an $AB$ block the parallel pairs each hit exactly once, since no gap has a test in its interior. Only two inward families hit. On the block itself $F=1$. To see this, take the left test $u_i$. The closed end counts once, exactly $\min(i,n)$ central caps count and exactly $\min(i,n)$ open caps count. Elsewhere $F=0$. Thus the test gets $k-1$ hits. Each corner gets $k-n$. Add a cut isolating each noncorner test, and $n$ such cuts per corner.

Now every test has exactly $k$ hits. Every cut hits at least one test, including the complements and each open cap. Thus the [return theorem](lean.md) gives a lower bound equal to the number of cuts,
$$
 3bL+3n+3b(3n+2)+3b(2n+4)+3n
 =4k+b(n-6)-2n.
$$
At $b=4,n=13$ this is $4\cdot310+2$.

## What happens between examples?

For a fixed polygon we can gain one unit of depth with **three** new cuts. Isolate corner $A$, then use $B>0$ and $B<tC$ for a positive $t$ smaller than every positive $B$ at a test. At $A$ neither inequality holds. Everywhere else $B+C>0$ since $A<1$. If $B\le0$ the second inequality holds. If $B>0$ at a test, then $B>t\ge tC$. The three cuts add exactly one hit at each vertex. Each contains a vertex.

Write $k_0=5bn+2n+6b$ and $N_0=21bn+6n+18b$. For any integer $r\ge0$, repeating those cuts gives
$$
 f(3,k-1)\ge N_0+3r=4k+(6bn-k),\qquad k=k_0+r.
$$
So $(b,n)$ beats four rays on the entire integer interval $[k_0,6bn)$. The eight pairs
$(5,15),(7,11),(5,16),(9,9),(7,12),(5,17),(8,11),(7,13)$
cover 435 through 545. For $k\ge530$, take $b=4$ and $n=\lfloor(k-24)/22\rfloor$. Then $n\ge23$ and $22n+24\le k\le22n+45<24n$.
So the formula fails **after every deletion count from 434 on**. The first failure remains unknown.

For $b=n$ the depths $5n^2+8n$ are $10n+13$ apart. Filling the gap with $r\le10n+12$ gives $21k-5(N_0+3r)=48n+6r\le108n+72$. This proves the lower limit above. See [`three_cuts`](../../../papers/beyond-four/lean/ThreeMore.lean), [`layers`](../../../papers/beyond-four/lean/BeyondFour.lean) and [`all_large` and `lower_limit`](../../../papers/beyond-four/lean/AllDepths.lean).

## Why check the crossings too?

Run `python3 -B recount.py` in [the paper directory](../../../papers/beyond-four/). It uses integer determinants and rational comparisons. It needs Python 3.9 or later and no packages.

| Spacing within each half of a block | Hits at every vertex | Fewest on the chords | At the central crossing |
| --- | ---: | ---: | ---: |
| Geometric | 310 | 310 | 310 |
| Even | 310 | 302 | 302 |

For both runs we used the same lists of arcs and the same 363 vertices by index. Each arc means the open side through its two endpoints. For an isolating cut these are the two neighbours of the vertex. The script checks every vertex sign, including all zeros. Then it moves along each chord. It removes all departures at a crossing before adding any arrivals, since a point on a line misses both open sides. The hits at a vertex of a closed cell persist on the relative interior of that cell. This covers the polygon including its boundary. The check uses the actual cuts, so it needs no further subdivision by other diagonals.

Here is the discrepancy by hand. Keep the two clusters in each block and change the first to $u_i=i/14$. The other is its reflection. The two open caps $N_0,N'_0$ miss their common crossing $(x,z)=(2,2)$. All other $N$ cuts miss too. The closed middle cap $P_i$ hits when

$$
(i/14)(4-i/14)\le2.
$$

Exactly the first eight hit. Neither end cap hits and there is no gap bonus at the centre. We lose eight hits. In the clustered construction even the first middle threshold is $39/16>2$. All the middle complements hit.

This calculation checks one finite cover. The proof for every pair of parameters uses no crossing enumeration.
