# What if we start above the requested depth?

16 December 2026 UTC · [Joined construction](../../../papers/six-in-space/joined/) · [Adding cuts](chains.md)

[Equation (11)](../../../papers/six-in-space/joined/paper.pdf#page=16) stops 19 short at depth 7,307,263. That is one unit below the cost of the next group at level 13. Can we start there and take cuts away?

**One step.** The first link from the outside end to the first label misses only those two marks. Remove it. Also remove one isolator at each endpoint. Every mark loses exactly one. Away from the marks the proof of coverage never relied on any isolators. The remaining list has minimum exactly one less and costs only three cuts. At the depth in question that gives a margin of 81,922 over five times the depth.

## Take several steps

Write $n=2^L$, $b\ge2$. Use the marks and cuts on pages 5–9 of the companion. Match adjacent groups in reverse order. The proof there requires only a bijection. In each group on every side stop using its first and last $u$ labels as marks. Retain the corners and both outside ends. Take $0<u<n/2$.

1. Between consecutive groups the $u$ links joining the deleted suffix to the deleted prefix now hit every remaining mark. The only parameters they miss lie in their closed spans. The other two bows and all corners give strict upper hits. We have at least $3(b-1)u$ such links. Remove any $d\le3(b-1)u$ of them.
2. Discard every cut that no longer hits any mark. Every such cut misses the whole smaller polygon since its complement is convex. Every remaining mark now gets $k-d$ hits and the polygon has depth at least $k-d$.
3. All other upper cuts hit a corner. The parallel and positive-coordinate cuts still hit corners. Only isolators and lower cuts can lose their last marked hit.

We discard $12bu$ isolators. A lower cut hits every label in its interval. It can vanish only if that whole interval is in a discarded prefix or suffix. At each power-of-two size the disjoint intervals in a group have at most $2u$ such labels in total, and weight half their size. When $u<64$, only sizes 2, 4, 8, 16 and 32 are possible. Thus we discard at most $15bu$ lower cuts. Lemma 3 of the companion gives

$$
F_{k-d}\ge E-d-27bu.
$$

## Which depths does this settle?

At level 13 put $k_b=77{,}824b+147{,}456$. We have $E_b-5k_b=4{,}096(b-72)$. By the companion's batch argument the formula beats five at every depth from $k_{88}=6{,}995{,}968$ onwards except possibly just before $k_{89},k_{90},k_{91},k_{92}$. Indeed, between $k_{b-1}$ and $k_b$, writing $K=k_b-d$ with $1\le d\le77{,}824$, the earlier choice with batches gives a margin of at least

$$
4096(b-73)-(77824-d)-20\ge d-12308.
$$

For $89\le b\le92$ and $1\le d\le12{,}308$ take $u=\lceil d/264\rceil\le47$. Then $3(b-1)u\ge d$ and $d\ge264(u-1)$. The margin from removing cuts is at least

$$
69632+4d-27bu\ge68576-1428u\ge1460.
$$

So $F_K>5K$ for every $K\ge6{,}995{,}968$. This is a sufficient threshold. [Putting new groups near the corners](corners.md) gets lower still.

## A different count in Lean

[TrimBound](../../../papers/six-in-space/joined/lean/TrimBound.lean) bounds the lower cuts lost per group by $P(2u)$, where

$$
P(t)=\sum_{j=1}^{13}2^{j-1}\left\lfloor t/2^j\right\rfloor.
$$

At each size this counts how many disjoint intervals can fit among all $2u$ discarded labels. We can avoid arguing about which end they use. Put $c(u)=4u+P(2u)$. For $0\le u\le47$, [TrimFive](../../../papers/six-in-space/joined/lean/TrimFive.lean) checks $c(u)\le429$ and

$$
3\cdot89\,c(u)+3665\le69632+4\cdot264\max(u-1,0).
$$

Each extra group per side increases the initial margin by 4,096 and costs at most $3\cdot429$. So the same 3,665 margin holds at all these widths for every $b\ge89$. At $7{,}307{,}263$ removing a single link and two isolators gives a margin of 81,922. [Lean checks that larger margin separately](../../../papers/six-in-space/joined/lean/CornerRemove.lean).

## Use two surviving labels

Chat pointed out that the free tails do not need trimming. Videos kept two more labels per trimmed end. Here is the resulting argument on paper. Work at level 13 unless specified. Call the interval between consecutive groups a junction. A gap next to an outside end is an end gap.

Choose a number $x$ of innermost links at each gap of interest. At a junction match in reverse order, so the closed spans nest. At an end gap use the $x$ links nearest the end. No link in this step meets a smaller group's marks in its closed span. The claims below still work on the enlarged polygon in the [corner construction](corners.md).

* For $x\ge2$ omit the nearest $t=x-2$ labels from each group edge facing that gap. Keep the next two labels. They miss two and one of those $x$ links respectively. Remove two isolators at the first and one at the second. At an outside end remove $x$ of its isolators too.
* For $x=1$ keep all labels. The nearest label on each participating edge loses one isolator. An outside end loses one too. For $x=0$ leave the gap alone.
* Remove the chosen links. Trimmed labels and the next two retained labels must stay disjoint from their counterparts on the other edge. Thus every retained mark loses exactly $x$ hits from this change. Off the marks, coverage used no isolators.

For total $d=\sum x$ the new depth is exactly $k-d$. Delete any cuts left without a marked hit. For $x\ge2$ we lose $2t$ isolators per participating edge from the discarded labels. The intervals are aligned at the edge, so $P(t)$ counts the lower cuts lost there. The total cuts lost, less $5x$, is at most

$$
\begin{cases}
2P(t)-2 &\text{at a junction},\\
P(t)-t-3 &\text{at an end gap}.
\end{cases}
$$

For $x=0,1$ use $0,-2$ respectively. At $b\ge88$ use six end gaps up to 2,049, 221 junctions up to 33 and another 40 up to 17. Their worst costs are 7,169, 96 and 32 respectively. Sum these to get $65{,}510$, less than the initial margin $65{,}536$. Every $d$ up to $20{,}267$ is a sum of integers within those capacities. The argument from below now overlaps this interval and gives $F_K>5K$ from $6{,}975{,}701$ on.

### A smaller example

At level 13 with 54 original groups per side stop after levels 12, 11 and 10 near the corners. [Page 23](../../../papers/six-in-space/joined/paper.pdf#page=23) gives a tie at depth $4{,}435{,}968$. Use $x=5$ at the 159 original junctions and $x=17$ at all 42 end gaps. The new groups contribute 36 of those ends. All have at least 1,024 labels. There is room on both edges. Since $P(3)=1$ and $P(15)=17$, the junctions cost nothing against five and each end saves one. Thus

$$
F_{4{,}434{,}459} \ge 5\cdot4{,}434{,}459+42 .
$$

This is an individual example. It does not settle all larger depths. The calculation uses the old cut lines on the smaller hull. Rebuilding lower cuts after omitting marks could change the surviving hits.

Run `python3 -B research/rounds/028/trim.py` from the root. The [check](trim.py) exercises the one-step removal, equal widths and facing edges on small polygons. It checks the cost bounds for the two retained labels arithmetically. It does not build a polygon with millions of cuts. The stronger examples in this section are outside the formal proof.
