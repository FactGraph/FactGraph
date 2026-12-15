# How many cuts can miss the chosen vertices?

15 December 2026 UTC · [The construction](six.md) · [The polygon problem](../026/)

The crossing that detects a missing hit also gives a way to count cuts from above. Here is a class of covers for which the leading six in the [sixth paper](../../../papers/six-in-space/) is sharp. We do not know if six suffices in general.

Take a convex polygon with all vertices extreme. Use $N$ open affine cuts, counting copies. Each hits at least one vertex. Every point of the polygon has at least $k$ hits. Require **exactly** $k$ at each vertex. We call this a tight cover. These are the hypotheses we get [starting from a minimal example in space](../026/#from-space-to-the-cuts) if it needs more than $4k$ points.

Choose at least two vertices as a frame. Let $A$ count the cuts hitting at least one frame vertex. Suppose every cut that hits the whole frame also hits every vertex of the polygon. Then

$$
N\le 2A.
$$

In particular $A\le 3k$ suffices for $N\le 6k$. We can take more than three frame vertices if many of the same cuts hit them.

## Count crossings between consecutive frame vertices

Write one gap in cyclic order as $a,v_1,\ldots,v_h,z$, with only $a,z$ in the frame. Skip gaps with $h=0$. For $1\le i<h$ mark the intersection

$$
X_i=[a,v_{i+1}]\cap[v_i,z].
$$

The endpoints alternate, so the segments cross. For a cut $H$ in this gap's count, write

$$
D(H)=2\bigl(\#\{i:v_i\in H\}-\#\{i:X_i\in H\}\bigr)
       -[a\in H]-[z\in H].
$$

The sum over all cuts is at most $2(hk-(h-1)k)-2k=0$. This includes $h=1$, when there is no crossing.

* If neither end is hit, hitting $X_i$ requires hitting **both** $v_i$ and $v_{i+1}$. Otherwise the closed complement contains one of the two segments. Thus $D(H)\ge 2$ if any intermediate vertex is hit, and $D(H)=0$ otherwise. A run of $r$ hits permits at most $r-1$ crossings.
* If $a$ is hit but $z$ is missed, hitting $X_i$ requires hitting $v_i$. Reversing the gap gives the other case. Thus $D(H)\ge-1$.
* If both ends are hit, all intermediate vertices are hit. Indeed the omitted vertices form a single cyclic interval. One omission here would put every omission between $a$ and $z$, leaving the entire frame hit. Our assumption rules that out. So $D(H)\ge0$.

Sum over gaps. Every cut missing the frame contributes at least two. Its hits lie in one gap. Let $T$ count pairs of a cut and a nonempty gap for which just one end is hit. Each cut hits a single cyclic interval of vertices, so it contributes at most two such pairs. Hence

$$
2(N-A)\le T\le 2A.
$$

We can do better if we keep track of the intermediate hits too. Among the $T$ pairs, let $R$ count those where **all** $h$ intermediate vertices are hit. Their $D(H)$ is at least $2(h-(h-1))-1=1$. We had charged them $-1$. Thus

$$
N\le A+T/2-R.
$$

## How close does the example come?

In the [tight version](six.md#a-second-way-to-count), choose all three corners and both ends of every block. An upper cut misses one end of its own block. No lower cut hits the frame. Each shared cut hits a corner and misses another. An isolating cut hits just its designated vertex. Consequently the frame fits. The counts are

| Cuts hitting the frame | Number |
|---|---:|
| Upper | $6bn$ |
| Parallel and inward | $3(b+1)W$ |
| End isolators | $6bn$ |
| Corner isolators | $3W$ |

Thus $A=3k-6bn$ and $N\le6k-12bn$. The count $N=3k+3bQ$ has $N/k$ tending to six as $b=L$ grows. So no smaller constant works for the class with such a frame. This is a statement about tight covers. It gives no upper bound on an unrelated cover at the same depth.

The improved count is **exact for every block size in the construction**. Each nonempty gap between frame vertices is a block. Count the cuts that hit just one end of this block.

* All $2n$ upper cuts for the block qualify. Each misses at least one numbered vertex as well.
* The $2n$ end isolators qualify. They hit no numbered vertex.
* For every weighted gap inside the block the two parallel cuts qualify. This gives $2W$ pairs. A parallel cut at an end gap can take every numbered vertex while missing the adjacent end. Exactly one of the two directions does so at each end, giving $n/2+n/2=n$ pairs counted in $R$.
* The remaining cuts hit either both ends or neither.

Therefore $T=3b(4n+2W)$ and $R=3bn$. Inserting these numbers gives

$$
A+T/2-R=3k+3b(W-n)=3k+3bQ=N.
$$

For the [integer example](../../../papers/six-in-space/check.py), use zero-based indices $0,1,6,7,8,13,14,15,20$ in the list returned by `example()`. Directly counting the signs gives $A=120$, $T=96$, $R=12$. All nine crossings have depth 48. Using only the count $A$ gives the loose estimate 240. The refined count gives $120+48-12=156$. That is an upper bound for covers with these recorded incidences. It does not show that 156 points suffice for every set with 47 deletions.

## A frame can cost too much

Videos checked the gap argument and proposed this control. Double the [21-vertex example](../../../papers/six-in-space/check.py). We have $312$ cuts and $k=96$. At each vertex $v$, take an affine function $f$ uniquely maximized there. Choose

$$
\max_{u\ne v} f(u)<s<t<f(v)
$$

where $u$ ranges over the other vertices. Add $f>s$ and $f<t$. The two cuts cover every point and give each vertex one hit. The second cut misses only $v$ among the vertices. Thus a frame satisfying our assumption must include $v$. Do this at every vertex. Now $N=354$ and $k=117$, and the only frame has $A=354>351=3k$.

## A version that tolerates omissions

Keep the same proof and allow any frame of at least two vertices. Let $B$ count the cuts hitting some but not all frame vertices. For each cut $H$ hitting the entire frame let $t_H$ be the number of vertices it misses. They all lie in one gap if there are any. In the third case above each missed vertex can cost at most two in $D(H)$. We obtain

$$
N\le 2B+\sum_{H\text{ hits the whole frame}}(1+t_H).
$$

In the control we can keep the original frame. A new pair for a vertex outside it costs just two on the right. The single-vertex cut misses the frame and its partner misses only one vertex. A pair at a frame vertex costs at most four. This proves the six bound for the modified example as well.

For a frame of three vertices every cut hitting just one or two costs at most twice its number of frame hits. A cut hitting all three has the same property if it misses at most five vertices. The three vertices receive $3k$ hits altogether. Hence **if $N>6k$, then for each triple of vertices some cut contains all three and omits at least six other vertices**. This necessary condition is on the chosen list of cuts. It does not say such a cut forces the list to be large.

## Can we always choose a better frame?

Chat checked the condition on triples and found a way to defeat the last estimate **for every frame**. Start with the 354 cuts above. Tighten all inequalities a little. The minimum on the polygon of the 117th largest affine value is positive by compactness. Use a shift smaller than this minimum and every positive vertex value. The depth stays high enough and every vertex now has strict signs.

Replace each vertex by a cluster of 702 extreme vertices in the polygon with those same signs. Repeatedly cutting off a corner very close to it adds one extreme vertex at a time. The smaller polygon inherits coverage. If a frame skips one cluster, the cut missing just that cluster costs $703>6k$ on the right. If it meets every cluster, all 354 cuts hit and miss the frame, so $2B=708>6k$. Neither failure says the cover itself needs more than $6k$ cuts.

One could keep just one vertex per cluster. More generally we can always discard vertices while retaining a hit for every cut. Tightness and coverage continue to hold on the smaller hull. Can we then always get the desired estimate?

**Still no.** Take $r=100{,}000$ copies of the clustered cover. At each of its $m=21\cdot702=14{,}742$ vertices add one pair as above. The singleton cut now forces that vertex to stay in any thinning. The new depth is $K=117r+m$. In the estimate using $B$ and the omissions, the previous two alternatives cost at least $703r$ and $708r$, respectively. Even $703r>6K$ since $r>6m$. The new total $354r+2m$ still satisfies the desired bound by a wide margin. Here removing the extra pairs as complete layers would expose the simpler example. A proof by frames would need some further move of this kind.

This calculation is on paper. The Lean proof in the sixth paper concerns the lower bound.
