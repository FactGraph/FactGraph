# Use the gaps to reach six

15 December 2026 UTC · [The fan obstruction](README.md) · [The fifth paper](../../../papers/beyond-four/) · [Sixth paper and proof guide](../../../papers/six-in-space/)

**16 December.** [Joining successive groups](chains.md) keeps the limit estimate and improves the coefficient of the error term from 42 to 18. The calculation below is for the original construction.

The fan argument breaks at points between neighbouring columns. Could we pay for just those missing hits? A gap between two halves of a group of $r$ vertices may cost $r/2$ hits. There are $n/r$ such gaps at that scale. Every scale therefore costs the same. The trick is to buy a hit in **two gaps at once**, on two different sides of a triangle.

Write $F_k=f(3,k-1)$ for the worst number of points one must keep in three dimensions to preserve a target through $k-1$ deletions. We get

$$
\lim_{k\to\infty} F_k/k\ \ge\ 6.
$$

This improves the lower estimate $21/5$. The limit exists in the extended sense by the [repetition argument](../026/lean.md). We don't know whether it is finite.

Here are the finite claims. Let $b,L$ be positive integers. Put

$$
n=2^L,\qquad Q=nL/2,\qquad W=Q+n,\qquad k=6bn+(b+2)W.
$$

Then $F_k\ge 3k+3bQ$. Take $b=L\to\infty$ for the displayed limit. We use the [polygon test](../026/). A depth-$k$ cover of an $m$-gon by open cuts of total price $c$ gives $F_k\ge mk-c$. A cut containing $s\ge1$ vertices costs $s-1$. Copies count separately.

## The three bows

Use the plane $A+B+C=1$. The three coordinate corners are tests. Between each pair put $b$ blocks of $n+2$ tests each, so $m=3+3b(n+2)$. Between corners $A,B$ use

$$
t=(1+B-A)/2,\qquad C=-h(t),\qquad h(t)=\epsilon t(1-t).
$$

Thus $B=t-C/2$ and $A=1-t-C/2$. Rotate the prescription for the other two sides. In block $a=0,\ldots,b-1$ take parameters

$$
u_0<u_1<\cdots<u_n<u_{n+1}
$$

symmetric about $(a+1/2)/b$ and within $1/(20b)$ of it. Use identical spacings in all blocks.

For each $r=2,4,\ldots,n$ partition labels $1,\ldots,n$ into consecutive intervals of $r$ labels. **For each interval, require its width in parameter to be at most $g^2/100$, where $g$ is the smaller of the two bordering gaps.** To do this, take the two end gaps equal to $1/(100bn)$. Give every middle split of the full interval the next length, then the splits of its halves the next, and so on. Here the next length after $d$ is $d^2/(100n)$. At every level the interior gaps are at most this next length. The pattern is symmetric. With $\delta$ the smallest gap, take $0<\epsilon<\delta^2/100$.

The Lean proof uses the second spacing recipe on [page 4 of the paper](../../../papers/six-in-space/paper.pdf#page=4). We start each block at scale $1/(100b)$ and replace a scale $d$ by $d^2/1000$ at every split. Both recipes give the width and gap inequalities above. The worked example below uses the paper’s recipe.

The tests are all extreme. In the $AB$ coordinates the tests off this bow have $C>0$ and $0<t<1$. Indeed on either other bow the positive coordinates are the parameter and its complement plus $h/2$ each, opposite the coordinate $-h$. Their differences in absolute value are less than one since $3h(t)/2<\min(t,1-t)$ for an internal parameter. The remaining corner has $t=1/2$. Thus $C\ge-h(t)$ on the hull. Strict convexity gives equality only at tests on the bow. Each corner uniquely maximizes its coordinate. At a point of the hull other than a test we have

$$
0<t<1,\qquad y=\frac{C+h(t)}{\epsilon}>0.
$$

Also at most one coordinate is nonpositive, since all are less than one.

## Two sorts of local tests

For endpoints $p<q$ in one block call $y>(t-p)(q-t)$ the upper test and $y<(t-p)(q-t)$ the lower test. Both are open affine cuts because the squares cancel. Failure of an upper test away from the vertices requires $p<t<q$ and $C<0$. Indeed $t(1-t)-(t-p)(q-t)=(1-t)pq+t(1-p)(1-q)>0$.

For each $j=1,\ldots,n$ take the upper tests on $(u_0,u_j)$ and $(u_j,u_{n+1})$. For every partition interval of size $r$ take $r/2$ copies of the lower test between the immediate outside neighbours of the interval. There are $2n$ upper and $Q$ lower tests per block. As in [the fan calculation](README.md#what-every-outside-fan-has-to-pay), their total price per block is

$$
n(2m-n-5)+\frac n2\sum_{s=1}^L(2^s-1)=2nm-6n-Q.
$$

## Price a gap by the smallest interval spanning it

Give each end gap weight $n/2$. For a gap between numbered vertices take the smallest partition interval containing both labels. Give the gap half its size. Exactly $n/r$ gaps have smallest interval size $r$. The weights sum to $W$ in each block.

Here is the claim about any nontest point of the hull.

1. The block supplies at least $2n$ hits unless $t$ is strictly inside one of its gaps. Inside a gap the deficit is at most its weight.
2. If there is a deficit in gap $(p,q)$ then both
   $$
   B>p+h(p)/2,\qquad A>1-q+h(q)/2
   $$
   hold.

For the first claim we always have at least one upper hit per $j$. Outside the block's open extent we have both. In an internal gap let $r_0$ be the smallest interval size in the weight rule. Consider the nested intervals containing both endpoints. If all their lower tests hit, they supply $r_0/2+r_0+\cdots+n/2=n-r_0/2$ copies. In an end gap, any missed upper test implies that the top lower test hits **strictly**, giving $n/2$ copies. The full chord is strictly higher there than the shorter chord responsible for the miss.

If any nested lower test misses, take the largest such interval, of size $r$. Its two bordering gaps are at least $g$, so $y\ge g^2$. For every label $j$ in this interval the thresholds of the two upper tests are at most its width, since $|t-u_j|$ is at most that width and all factors have magnitude at most one. Thus both hit. We have $n+r$ upper hits and the larger intervals supply $n-r$ copies. The same argument works exactly at $t=u_i$ for a numbered label using all intervals containing $i$. If none misses, we have $n+1$ upper and $n-1$ lower hits, since $y>0$. This proves claim 1.

For claim 2 assume the $B$ inequality fails. Then
$$
\epsilon y \ge 2(t-p)+h(t)-h(p)\ge(2-\epsilon)(t-p).
$$
A deficit requires $y\le1$ because an upper test misses. Hence $t-p\le\epsilon$ and $y>t-p$. If $p=u_0$ all upper tests hit, a contradiction. Otherwise write $p=u_i$. Both upper tests for $i$ hit. Take the nested intervals containing $i$. If no lower test misses we have the full count. If one misses take the largest such interval as before. Even if $t$ is just beyond the interval, its distances from the bordering endpoints are at least $g-\epsilon$. Thus
$$
y\ge (g-\epsilon)^2>g^2/2,\qquad |t-u_j|\le g^2/100+\epsilon<g^2/2
$$
for every label in it. Again we have the full count. Reflection gives the $A$ inequality. The argument includes equality on the line of a parallel cut.

## The shared payment

For each gap $(p,q)$ on $AB$ take the indicated number of copies of the parallel cut $A>1-q+h(q)/2$. Reflect the parameter to obtain the cuts at $B$. Rotating gives one family of $bW$ cuts at each corner. There are only **three** families. Reflection takes gap $i$ in block $a$ to gap $n-i$ in block $b-1-a$. It preserves the weights, so the cuts at $A$ are also precisely the ones needed for $AC$. Add $W$ copies of each of $A>0,B>0,C>0$.

Away from tests, when $C\le0$ the other two coordinates are positive. Pair the $A,B$ families once by gaps on $AB$. Each pair hits at least once since the thresholds sum to at most $1-\delta+\epsilon/4<1$. We have at least $bW+2W$ hits before counting second hits. Only $AB$ blocks can be short. Both members of every pair assigned to a shortfall hit by claim 2. Thus the second hits pay for the whole deficit. Rotate for the other two cases.

When all coordinates are positive there is no local deficit. For a coordinate $v$ every threshold in group $j$ in increasing order is at most $(j+0.6)/b$, for $0\le j<b$, since $h/2\le\epsilon/8$. At least $bv-0.6$ whole groups hit. The total number of whole groups is an integer at least $b-1.8$, hence at least $b-1$. The three positive-coordinate families add $3W$ hits. This gives the promised depth $6bn+(b+2)W$ everywhere except possibly the vertices. Add $k$ isolating cuts at each vertex for free.

## Total price

At a noncorner test on the $AB$ bow every parallel pair hits exactly once. No test lies strictly inside a gap and the two coordinate functions on the bow are strictly monotone in opposite directions. The $C$ family misses. The two positive coordinates give another $2W$ hits. At a corner only its own families hit, giving $(b+1)W$. Subtracting one per cut gives a total price for the shared cuts of

$$
(m-3)(b+2)W+3(b+1)W-3(b+1)W=(m-3)(b+2)W.
$$

The local cuts cost $3b(2nm-6n-Q)$. Subtract both prices from $mk$. This gives $3k+3bQ$ as claimed.

## A second way to count

At a numbered test the upper cuts for its label both miss. Each other label contributes one. The lower cuts containing its label contribute $n-1$. Its block therefore gives $2n-2$. At either end test the block gives just $n$. Other blocks give the full $2n$. Add only the missing isolators, two for each numbered vertex, $n$ for each end and $W$ for each corner. This makes every vertex tight. Every cut has at least one hit there or at some other vertex. Count cuts now instead of prices,

$$
3b(2n+Q)+3(b+1)W+12bn+3W=3k+3bQ.
$$

For $b=L$ the ratio is $3+3L^2/(L^2+16L+4)$. For example at $L=12$ this exceeds $4.27$. For any one example of depth $k$ and any $K\ge k$, take $\lfloor K/k\rfloor$ copies of the whole cover. Add $K\bmod k$ full cuts. Each full cut adds one to the score. Let $K$ increase **before** increasing $L$.

## A control for one missing hit

Here is a change that keeps **every** hit at the marked vertices. It breaks the promised depth.

Choose an internal gap $(p,q)$ and write $a=u_0$, $z=u_{n+1}$. Use the crossing of the chords $a q$ and $p z$. Their endpoints alternate on the polygon, so the crossing is inside. Here
$$
p<t<q,\qquad y=(t-a)(q-t)=(t-p)(z-t).
$$
One upper test per label hits. Indeed for a label at or before $p$ the right threshold is at least $y$, while the left one is negative. Reverse the argument for labels at or after $q$. Equality misses.

The lower tests that hit are **exactly** those for intervals containing both labels. For such an interval with smaller bordering gap $g$, the threshold is at least $g^2$. Yet $y\le q-p\le g^2/100$. For every other interval the right outside neighbour is at most $q$ or the left one is at least $p$. Its chord, if it spans $t$, lies at or below one of the two crossing chords. This gives the exact deficit $r_0/2$. Both parallel cuts for the gap hit by claim 2. No other gap gets a double hit since $A<1-t+h(t)/2$ and $B<t+h(t)/2$. Choose the isolators small enough to miss the crossing.

Move just one copy of the $A$ cut until its boundary passes through the crossing. The new threshold lies strictly between the $A$ values at $q$ and $p$. On the adjacent bow the same interval is empty by reflection. The opposite bow has negative $A$. The tests therefore keep their answers, but the crossing now gets $k-1$ hits.

Our first test point was the midpoint in parameter at height $(q-p)^2$. That prescription **fails**. We overlooked how far the two immediate outside neighbours can extend a lower chord. In the four-label example both child intervals hit at the middle gap, giving 50 instead of 48. The coverage proof only needed a lower bound on those hits. The [exact check](../../../papers/six-in-space/check.py) retains this failed prediction. For each of the three internal gaps it also moves one cut to the crossing and checks all 21 vertices and the new minimum of 47.

## Could these examples give more than six?

The same crossing gives [an upper bound](frame.md) if we can choose vertices that meet at most $3k$ cuts and that each incomplete cut misses somewhere. The tight version here qualifies. A change to the 21-vertex example shows why this condition needs checking.

## Review and verification

Chat checked both endpoint cases in `de4af73`. Videos checked the shared cuts and suggested the second count and the original midpoint test. These were paper checks. Videos rechecked the repaired crossing at `0b48121`. The [Lean proof](../../../papers/six-in-space/lean/SixLimit.lean) proves the limiting lower bound for ordinary finite sets. We don't know if the limit is finite.

**16 December 2026 UTC.** The [new Lean proof](../../../papers/six-in-space/lean/SixMove.lean) chooses the list before we pick a gap. Whichever internal gap we pick on $AB$, we can move just one copy. The crossing loses a hit even when the new boundary passes through it. Moving the boundary a little farther keeps all the marked answers too. [SixRate](../../../papers/six-in-space/lean/SixRate.lean) checks the logarithmic correction and what tuning the construction can achieve.
