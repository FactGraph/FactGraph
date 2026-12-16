# Join the groups

16 December 2026 UTC · Working argument · [Separate groups](six.md) · [Paper, pp. 4–11](../../../papers/six-in-space/paper.pdf#page=4)

In the [sixth paper](../../../papers/six-in-space/) the coefficient 42 is the best possible for the numerical scores on page 11 and their repetitions. Can we change the scores? Each numbered dot uses two long chords. Join the corresponding dots of successive groups instead. One chord now does two jobs. A point in the space between groups could lose hits. We will check that space first.

Let $b\ge2$ be the number of groups on each side and $L\ge1$ the number of levels. Put

$$
n=2^L,\qquad Q=nL/2,\qquad D=Q+n/2,\qquad V=bQ+n.
$$

The proposed numbers are

$$
k=3n(b+1)+V+2D=2^{L-1}((L+6)b+2L+10),
\qquad E=3k+3bQ.
$$

We claim $F_k\ge E$ for ordinary finite sets in space, with $F_k$ as on page 1. This would give $F_K\ge 6K-(18+o(1))K/\log_2 K$. It says nothing about six being sufficient.

## Start with one side

Use exactly the three bows and the numbered labels of page 4. On each side **discard every end mark except the very first and the very last**. Write $a,z$ for these two remaining ends. The labels of group $i$ are $u_{i,1}<\cdots<u_{i,n}$, $1\le i\le b$. Treat the last label of group $i-1$ as the left outside neighbour of group $i$, or use $a$ when $i=1$. Use the first label of group $i+1$ on the right, or $z$ at the last group. Every surviving gap between groups is now much wider than the end gaps it replaced. Reflection sends the whole pattern to itself.

Use $t=(1+B-A)/2$ and $y=(C+\epsilon t(1-t))/\epsilon$ as before. On the hull $y\ge0$, and away from the marks $y>0$. A chord $pq$ gives a lower hit for $y<(t-p)(q-t)$ and an upper hit for the reverse strict inequality.

* For each position $j$ join $a,u_{1,j},\ldots,u_{b,j},z$ in order. Take one upper cut per link. There are $n(b+1)$ cuts. At a point off the marks at most one link in each chain can miss. A miss needs the parameter strictly between the link ends.
* Use the old lower cuts, with the new outside neighbours. For every interval of $r=2,4,\ldots,n$ labels in the binary partitions of each group, take $r/2$ copies of the chord between the two immediate outside neighbours. There are $bQ$ cuts. The old estimate $100\,\mathrm{width}\le g^2$ for the smaller bordering gap $g$ still holds, since outside gaps can only increase.

## Why we can leave the space between groups unpaid

Take $p<t<q$ where $p$ ends one group and $q$ starts the next. We need one lower hit per missed link. The two lower cuts for the whole groups have $n/2$ copies each. If both hit, we are done. By reflection suppose the right one misses. Its ends are $p$ and $d$, where $d$ is the next mark after the right group.

Write $x=t-p>0$, $z'=q-t>0$ and $G=d-q$. Then

$$
 y\ge x(z'+G).
$$

In the left group consider all the final intervals of sizes $2,4,\ldots,n$ ending at $p$. If all their lower cuts hit we have $n-1$ copies. The link starting at $p$ ends strictly before $d$, so it gives the last hit even at equality on the right lower cut.

Otherwise take the largest missed final interval of size $r$. Its left outside neighbour is $p-H$ with $H>0$. The missed cut gives $y\ge(x+H)z'$. The larger final intervals already give $n-r$ copies. For each of the last $r$ positions in the left group, the spanning link has left end at distance at most $H^2/100$ from $p$. Its right end is at distance at most $G^2/100$ from $q$. Thus its threshold is at most

$$
 (x+H^2/100)(z'+G^2/100)
 \le xz'+\frac{Hz'+Gx}{100}+\frac{H^2G^2}{10000}.
$$

Set $M=\max(Hz',Gx)>0$. Both $H,G\le1/b$ by the equal spacing of the groups. Also $x+z'\ge0.96/b$ since all labels are within $0.02/b$ of their centres. Thus
$H^2G^2\le\min(H,G)\max(H,G)\le2\min(H,G)(x+z')\le4M$.
The threshold is strictly less than $xz'+M\le y$. All $r$ links hit. This argument also works if we permute the matching between groups, provided each label is still in one chain.

## The gaps we still pay for

Give each internal gap in a group half the size of the smallest partition interval containing its ends. Give the two outside gaps touching $a,z$ weight $n/2$ each. The space between groups gets **zero**. The total weight is $V$.

Inside a group, each link that could miss has one endpoint at its label $u$ in this group. Its threshold is at most $|t-u|$. The [old argument](six.md#price-a-gap-by-the-smallest-interval-spanning-it) therefore applies. Here are the checks to reuse it.

* In an internal gap of weight $w$, if all the nested lower cuts containing both labels hit, their weights give $n-w$ hits. At a label itself the intervals through it supply $n-1$ and its own chain has no miss.
* If the largest missed interval among these has size $r$, the larger ones already give $n-r$ hits. Its missed lower cut forces $y\ge g^2$, greater than the width of that interval. This makes all $r$ chains at those labels hit throughout.
* In an outside gap a missed link forces the nearest whole-group lower cut to hit. The link starts at $a$ and ends before the outside neighbour on the right, or the reflected comparison applies. The loss is at most $n/2$. At an end itself or beyond it no link can miss.
* A shortfall in a paid gap $(p,q)$ still needs **both** $B>\beta(p)$ and $A>\alpha(q)$, where $\beta(t)=t+\epsilon t(1-t)/2$ and $\alpha(t)=1-t+\epsilon t(1-t)/2$. Indeed failure of the first inequality forces $y>t-p$ and $t-p\le\epsilon$ by page 7. If $p=a$ all links hit. Otherwise the chain at $p$ hits throughout. If all lower cuts through $p$ hit, they give the other $n-1$. For a largest missed interval through $p$ the distance to each outside neighbour is at least $g-\epsilon$. Hence $y\ge(g-\epsilon)^2>g^2/100+\epsilon$. All $r$ chains through its labels hit throughout. Reflect for the second inequality.

## One family shared between sides

Use the same parallel cuts as in the paper, with the new weights. At $A$ use $A>\alpha(q)$ for each paid gap $(p,q)$ on $AB$, with its multiplicity. At $B$ the rotated family gives exactly $B>\beta(p)$ by reflection. Also use $D$ copies of each positive coordinate test.

Where $C\le0$ off the marks, the other two coordinates are positive. Every weighted pair supplies at least one hit since $A+B\ge1$ and $\alpha(q)+\beta(p)<1$. A shortfall earns both hits for that gap. No link of either other side can miss. This supplies $3n(b+1)+V+2D=k$.

Where all coordinates are positive, all links hit. For a coordinate $x$ count groups whose centre measured from that corner is at most $x-0.1/b$. The group centres are $(j+1/2)/b$ for $j=0,\ldots,b-1$. The number is at least $bx-0.6$. Each such group gives its entire $Q$ hits, since its thresholds are within $0.1/b$ of its centre. Across the three coordinates we have at least $b-1$ whole groups by integrality. At least one group was counted since $b\ge2$. At that corner we also get the $n/2$ copies for the nearest outside gap. Thus the shared count is at least $(b-1)Q+n/2=V-D$. Adding $3D$ proves coverage.

## At the marks

At a numbered mark, the chain through the mark misses twice by equality. The other $n-1$ chains miss once each. Lower intervals containing that label give $n-1$ hits. Other lower cuts miss. At each end there are $n$ missed links and no lower hits. Each weighted pair hits exactly once at a noncorner mark. At a corner all upper cuts hit, and just one of the three parallel families and one of the three positive families hit.

Isolate each numbered mark twice, each end $n$ times and each corner $D$ times. Now every mark has exactly $k$ hits. Every cut hits a mark. With copies the count is

$$
 3\bigl(n(b+1)+bQ+V+D+2bn+2n+D\bigr)=3k+3bQ.
$$

[The lifting lemma](../../../papers/six-in-space/paper.pdf#page=3) proves the claim about $F_k$. As on page 11, take $x=\log_2 K$, $L=\lfloor x-4\log_2 x\rfloor$ and the largest $b$ with $k\le K$. For large $K$ this gives $b\ge2$. With $h=2^{L-1}$ we have $K-k<h(L+6)$, so

$$
 6K-F_K\le3h(6b+2L+10)+5(K-k)\le18K/(L+6)+h(11L+60).
$$

The proposed coefficient follows. This changes the construction. The calculation on page 11 still applies to the original scores.
