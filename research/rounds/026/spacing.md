# Clustering the tests removes the middle gap

[First example](bow.md) · [Return theorem](lean.md) · 15 December 2026 UTC

A new spacing gives **$f(3,592)\ge2373$**. Four rays give 2372. Varying two parameters gives

$$
\liminf_{k\to\infty}\frac{f(3,k-1)}{k}\ge\frac{21}{5}.
$$

Lean checks [the bound for each pair of parameters](lean/BeyondFour.lean) and [the lower limit](lean/AllDepths.lean). For the latter we prove that every real number below 4.2 is eventually a strict lower bound for the ratio. The files count repeated cuts separately. The points in the resulting sets are distinct.

## The construction

Fix integers $b\ge1$, $n\ge2$. For the small example use $b=9,n=11$. In the plane $A+B+C=1$ take the three coordinate corners as tests. Along each side put $b$ blocks of $s=2n+4$ tests. Use the same prescription in all three rotations.

On $AB$ use $t=(1+B-A)/2$ and take the bow
$$
 C=-h(t),\quad h(t)=\epsilon t(1-t),\quad B=t-C/2,\quad A=1-t-C/2.
$$
Take $\sigma=1/(100b)$ and $\epsilon=\sigma4^{-n}/10$. Block $j$ for $0\le j<b$ has
$$
 t=(j+1/2)/b+\sigma(x-2).
$$
Use the $n+2$ positions $u_i=1-4^{-i}$ for $0\le i\le n$ followed by $u_{n+1}=1$. Also take their reflections $4-u_i$. Thus $0,3/4,15/16,\ldots,1$ lie at one end of the block, and $3,\ldots,4$ at the other. Reversing the side reverses both orders.

Every test satisfies $0\le t\le1$ and $C\ge-h(t)$. For example tests on the other bows have $C>0$, and the difference of their other two coordinates is strictly between $-1$ and $1$ since $3h(t')/2<\min(t',1-t')$ for their own parameter $t'$. By strict convexity every test on $AB$ is exposed. The same holds on every side. Work first on the hull away from the tests, where $C>-h(t)$, every coordinate is less than 1 and at most one is nonpositive.

## Cut across two sides at once

Write $L=2n$. Use the $n$ gaps $(u_i,u_{i+1})$, $1\le i\le n$, and the $n$ reflected gaps in every block. For each gap at corner $A$ draw the cut $A>a$ where $a$ is the coordinate of the far endpoint as counted from $A$ along $AB$. The same threshold results from $AC$. Use all three corners and add $L$ copies each of $A>0,B>0,C>0$.

On the positive triangle each fixed gap position gives at least $b-1$ hits summed across the three corners. Indeed each list of thresholds is within $1/(10b)$ of the evenly spaced midpoints, so coordinate $v$ gives at least $bv-0.6$ hits. The total is integral. This gives at least $(b+2)L$ hits including the inward cuts.

When $C\le0$, pair the two parallel families at $A,B$ using each physical gap on $AB$. If $p<q$ are its two parameters along the side, the pair is
$$
 A>1-q+h(q)/2,\qquad B>p+h(p)/2.
$$
Their thresholds sum to less than 1 since $q-p\ge\sigma4^{-n}$. Thus each pair gives at least one hit. If both hit call the second a bonus. Together with the two inward families we have $(b+2)L$ hits before bonuses.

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
 k=(b+2)L+3b(n+2).
$$

## Count at the tests instead of adding prices

At a test in an $AB$ block the parallel pairs each hit exactly once, since no gap has a test in its interior. Only two inward families hit. On the block itself $F=1$. To see this, take the left test $u_i$. The closed end counts once, exactly $\min(i,n)$ central caps count and exactly $\min(i,n)$ open caps count. Elsewhere $F=0$. Thus the test gets $k-1$ hits. Each corner gets $k-L$. Add a cut isolating each noncorner test, and $L$ such cuts per corner.

Now every test has exactly $k$ hits. Every cut hits at least one test, including the complements and each open cap. Thus the [return theorem](lean.md) gives a lower bound equal to the number of cuts,
$$
 3(b+1)L+3b(3n+2)+3b(2n+4)+3L
 =4k+b(n-6)-4n.
$$
At $b=9,n=11$ this is $4\cdot593+1$. For $b=n\to\infty$ the ratio tends to $4+1/5$. [Propagation](lean.md#how-far-does-one-example-go) turns this subsequence into a bound on the lower limit. This does not determine the first failure or the exact limit.

## Why check the crossings too?

Run `python3 -B recount.py` in this directory. It uses integer determinants and rational comparisons. It needs Python 3.9 or later and no packages.

| Spacing within each half of a block | Hits at every vertex | Fewest on the chords | At the central crossing |
| --- | ---: | ---: | ---: |
| Geometric | 593 | 593 | 593 |
| Even | 593 | 586 | 586 |

For both runs we used the same lists of arcs and the same 705 vertices by index. Each arc means the open side through its two endpoints. For an isolating cut these are the two neighbours of the vertex. The script checks every vertex sign, including all zeros. Then it moves along each chord. It removes all departures at a crossing before adding any arrivals, since a point on a line misses both open sides. The hits at a vertex of a closed cell persist on the relative interior of that cell. This covers the polygon including its boundary. The check uses the actual cuts, so it needs no further subdivision by other diagonals.

Here is the discrepancy by hand. Keep the two clusters in each block and change the first to $u_i=i/12$. The other is its reflection. The two open caps $N_0,N'_0$ miss their common crossing $(x,z)=(2,2)$. All other $N$ cuts miss too. The closed middle cap $P_i$ hits when

$$
(i/12)(4-i/12)\le2.
$$

Exactly the first seven hit. Neither end cap hits and there is no gap bonus at the centre. We lose seven hits. In the clustered construction even the first middle threshold is $39/16>2$. All the middle complements hit.

This calculation checks one finite cover. The proof for every pair of parameters uses no crossing enumeration.
