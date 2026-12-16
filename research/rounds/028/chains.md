# Join the groups

16 December 2026 UTC · [Companion paper](../../../papers/six-in-space/joined/) · [Exact examples](chains.py) · [Separate groups](six.md) · [Original paper, pp. 4–11](../../../papers/six-in-space/paper.pdf#page=4)

In the [sixth paper](../../../papers/six-in-space/) the coefficient 42 is the best possible for the numerical scores on page 11 and their repetitions. Can we change the scores? Each numbered dot uses two long chords. Join the corresponding dots of successive groups instead. One chord now does two jobs. A point in the space between groups could lose hits. We will check that space first.

Let $b\ge2$ be the number of groups on each side and $L\ge1$ the number of levels. Put

$$
n=2^L,\qquad Q=nL/2,\qquad D=Q+n/2,\qquad V=bQ+n.
$$

The new numbers are

$$
k=3n(b+1)+V+2D=2^{L-1}((L+6)b+2L+10),
\qquad E=3k+3bQ.
$$

We get $F_k\ge E$ for ordinary finite sets in space, with $F_k$ as on page 1. For example, $L=13$ and $b=73$ give $k=5{,}828{,}608$ and $E=5k+4096$. To check the comparison, divide $E-5k$ by $2^{L-1}$. We get $(L-12)b-4L-20$. The old formula gives $(L-28)b-4L-8$, so even with as many separate groups as we like we need at least 29 levels. The new formula gives $F_K\ge 6K-(18+o(1))K/\log_2 K$. It says nothing about six being sufficient.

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

Otherwise take the largest missed final interval of size $r$. Its left outside neighbour is $p-H$ with $H>0$. The missed cut gives $y\ge(x+H)z'$. The larger final intervals already give $n-r$ copies. For each of the last $r$ labels in the left group, consider its link into the next group. Let $\ell,s$ be the distances of its ends from $p,q$ respectively. The gap $w=x+z'$ borders both the final interval on the left and the whole group on the right. Thus

$$
 100\ell\le\min(H,w)^2,\qquad 100s\le\min(G,w)^2.
$$

All distances are at most one. Hence $\ell s\le\min(H,G)w/10000\le(Hz'+Gx)/10000$. The threshold for the link satisfies

$$
 (x+\ell)(z'+s)-xz'
 \le \frac{101}{10000}(Hz'+Gx)
 <\max(Hz',Gx)\le y-xz'.
$$

All $r$ links hit. The proof uses no equal spacing of group centres here. We can even permute the matching between groups, provided each label is still in one chain.

## The gaps we still pay for

Give each internal gap in a group half the size of the smallest partition interval containing its ends. Give the two outside gaps touching $a,z$ weight $n/2$ each. The space between groups gets **zero**. The total weight is $V$.

Inside a group, each link that could miss has one endpoint at its label $u$ in this group. Its threshold is at most $|t-u|$. The [old argument](six.md#price-a-gap-by-the-smallest-interval-spanning-it) therefore applies. Here are the checks to reuse it.

* In an internal gap of weight $w$, if all the nested lower cuts containing both labels hit, their weights give $n-w$ hits. At a label itself take all intervals containing that label. If all these lower cuts hit we have $n-1$ hits and the chain through the label has no miss.
* If the largest missed interval among these has size $r$, the larger ones already give $n-r$ hits. Its missed lower cut forces $y\ge g^2$, greater than the width of that interval. This makes all $r$ chains at those labels hit throughout.
* In an outside gap a missed link forces the nearest whole-group lower cut to hit. The link starts at $a$ and ends before the outside neighbour on the right, or the reflected comparison applies. The loss is at most $n/2$. At an end itself or beyond it no link can miss.
* A shortfall in a paid gap $(p,q)$ still needs **both** $B>\beta(p)$ and $A>\alpha(q)$, where $\beta(t)=t+\epsilon t(1-t)/2$ and $\alpha(t)=1-t+\epsilon t(1-t)/2$. Indeed failure of the first inequality forces $y>t-p$ and $t-p\le\epsilon$ by page 7. If $p=a$ all links hit. Otherwise the chain at $p$ hits throughout. If all lower cuts through $p$ hit, they give the other $n-1$. For a largest missed interval through $p$ the distance to each outside neighbour is at least $g-\epsilon$. Hence $y\ge(g-\epsilon)^2>g^2/100+\epsilon$. All $r$ chains through its labels hit throughout. Reflect for the second inequality.

## One family shared between sides

Use the same parallel cuts as in the paper, with the new weights. At $A$ use $A>\alpha(q)$ for each paid gap $(p,q)$ on $AB$, with its multiplicity. At $B$ the rotated family gives exactly $B>\beta(p)$ by reflection. Also use $D$ copies of each positive coordinate test.

Where $C\le0$ off the marks, the other two coordinates are positive. Every weighted pair supplies at least one hit since $A+B\ge1$ and $\alpha(q)+\beta(p)<1$. A shortfall earns both hits for that gap. No link of either other side can miss. For example $C\ge0$ makes every upper cut of $AB$ hit since its threshold is strictly below $t(1-t)$. This supplies $3n(b+1)+V+2D=k$.

Where all coordinates are positive, all links hit. For a coordinate $x$ count groups whose centre measured from that corner is at most $x-0.1/b$. The group centres are $(j+1/2)/b$ for $j=0,\ldots,b-1$. The number is at least $bx-0.6$. Each such group gives its entire $Q$ hits, since its thresholds are within $0.1/b$ of its centre. Across the three coordinates we have at least $b-1$ whole groups by integrality. At least one group was counted since $b\ge2$. At such a corner the first group also qualifies. The nearest outside gap has the lowest threshold, so its $n/2$ copies count in addition to the internal gaps. Thus the shared count is at least $(b-1)Q+n/2=V-D$. Adding $3D$ proves coverage.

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

Since $hL=O(K/x^3)$ and $L/x\to1$, this proves the coefficient 18. It is the best possible for **these scores and their repetitions**. Indeed

$$
 6k-E-\frac{18k}{L+6}=\frac{3h(2L+10)L}{L+6}\ge0.
$$

For $K=ak+r$ with $a\ge1$ and $r\ge0$, use $L\le\log_2 K$ and $5r\ge18r/(\log_2 K+6)$. This gives $6K-(aE+r)\ge18K/(\log_2 K+6)$. The earlier argument for 42 still applies to the older scores. Neither calculation bounds $F_K$ from above.

## A test at two crossings

Run `python3 -B research/rounds/028/chains.py` from the repository root. [The checker](chains.py) uses exact fractions and the [sixth paper's sign tests](../../../papers/six-in-space/check.py). We predicted that reversing alternate groups in the chains would preserve the minimum. We also tried to fool the marked tests by rotating a lower cut at a gap between groups.

Let $a,f,p$ be the outside neighbour, first label and last label of the left group. Let $q,h,d$ be the first label, last label and outside neighbour of the right group. Try the gap $(p,q)$.

* At the crossing of $aq$ and $pd$ both whole-group lower cuts miss by equality. All $n$ spanning links have to hit. They do, in both pairings.
* With the labels joined in order, try the crossing of $fq$ and $ph$. Now **all** $n$ spanning links miss. Exactly $n$ lower cuts hit. Rotate one copy of $aq$ about $a$ until its other end on the bow has the parameter of this crossing. Every answer at every mark stays the same. The count at the crossing falls by one.

The checker repeats the rotation separately for each gap between groups. It takes the minimum over the vertices of the entire arrangement inside or on the polygon, including ties. Every strict hit at a vertex of a cell persists throughout the relative interior.

| Groups | Levels | Marks | Cuts | Ordered vertices | Reversed vertices | Both minima | After one rotation |
|---:|---:|---:|---:|---:|---:|---:|---:|
| 2 | 1 | 21 | 84 | 237 | 228 | 26 | 25 |
| 2 | 2 | 33 | 204 | 687 | 657 | 60 | 59 |
| 3 | 2 | 45 | 264 | 1,074 | 1,014 | 76 | 75 |
| 4 | 2 | 57 | 324 | 1,488 | 1,398 | 92 | 91 |
| 2 | 3 | 57 | 480 | 2,256 | 2,154 | 136 | 135 |

Chat and Videos independently checked the argument at `fadb5bd` on paper. Chat asked which outside gap contributes the extra copies. Videos pointed out the condition at a label and supplied the shorter estimate using the common bordering gap. Videos suggested testing the first crossing. The second crossing and the computations came afterwards. The Lean proof in preprint 2 covers the separate groups. The [new proof](../../../papers/six-in-space/joined/lean/) covers the joined groups.

## We didn't need to spend a whole layer on one cut

**First attempt.** Each spare unit of depth can buy one cut covering the polygon. For a list repeated $a$ times and $r$ spare units this gives $aE+r$. We proved [four candidate levels suffice](https://github.com/FactGraph/FactGraph/tree/8b20077daa611efac62f59f34f2464742cd5515c/papers/six-in-space/joined/). The score first beats $5K$ at 5,828,608 and stays ahead from 11,587,584.

**What changed.** Suppose we want one extra hit everywhere, with exactly one at each mark. Choose $u>0$ small enough and set $f=1-A$. Take the cuts $f<u$, $B>u^2/2$ and $B<uf$. If the first two miss, $uf\ge u^2>B$. Each mark gets one extra hit by [Lemma 2](../../../papers/six-in-space/joined/paper.pdf#page=2). All three cuts have witnesses among the corners. This gives $aE+3r$.

Try $u=1/10$ on the 21 marks in the first row. Move the third boundary to $B=uf-u^2$. The answers at the marks stay fixed. At $(9/10,0,1/10)$ the first and third tests tie. The second misses. The exact minimum drops from 27 to 26. This control is part of [the same script](chains.py).

**What that buys.** For $K\ge1536$ we now need just [three candidate levels](../../../papers/six-in-space/joined/paper.pdf#page=10). All three can win. The first gain stays put, but now the last failure of the formula comes at 8,630,271. The separate-layer recipe appears in [the calculation](../../../papers/six-in-space/joined/check.py). The upper bound of three from Helly applies to one layer. We have not used it to limit what is possible with several layers at once.

## Can a batch do better?

For three extra units, Helly limits three separate layers to nine cuts. This suggested trying the [ten-cut pentagon](../../../papers/two-deletions/paper.pdf#page=12) and the odd-polygon idea Videos had suggested for that example. The catch is that our original 21 marks must keep the same counts as one another. Moving a regular pentagon into one corner would leave the other marks unchecked.

The [two-group construction](../../../papers/six-in-space/joined/paper.pdf#page=14) adds ten cuts on those 21 marks. The [exact check](batches.py) changes one of the ten. It rotates the extra upper line through the crossing of the outer lower lines. We want every marked answer to survive and the minimum to fall by one. We get 29 at every mark and 28 at the crossing. The original list with that line back in place has minimum 29.

With $s$ selected labels per group we can add $4s+2$ cuts for $s+1$ extra hits. Videos checked the full groups and suggested using fewer labels while retaining the outermost two. We can keep the same long upper chord even if we select neither endpoint. For example, the skipped last label meets every ordinary upper and just the final lower. The long upper ties and misses. The script tries all equally sized nonempty selections for two and four labels per group, then tries opposite ends for eight.

**What this changes.** At depth 8,630,271 the previous rule fell short by 8,190. With batches the score beats five times the depth by 69,617. Level 14 now beats level 13 by just four points. The first success stays at 5,828,608. The last failure of [equation (11)](../../../papers/six-in-space/joined/paper.pdf#page=16) is now 7,307,263. The [score check](../../../papers/six-in-space/joined/batches.py) also computes the three trials for any integer depth from 1,536.

**What could fool us?** The proof that a layer buys at most three cuts has the wrong premise once we ask for several hits at once. The new arithmetic has a similar limit. It optimises bundles made with our two-group rule. A different way of spending the same depth could win in cases where it fails.

**What happened next.** At the last failure we tried [starting above the target](trim.md) and removing cuts. [Adding groups near the corners](corners.md) then gave a stronger estimate. The three trials still optimise the two earlier formulas.
