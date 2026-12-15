# Why the number of points is a covering problem

[Round 26](README.md) · [Lean proof](../../../papers/beyond-four/lean/ReturnTest.lean) · [Axiom checks](../../../papers/beyond-four/lean/ReturnAudit.lean)

Here is the part of the polygon argument that works in every dimension. Take $d\ge1$, $k=b+1$, and any finite list $v_1,\ldots,v_m$ in an open hemisphere. Equivalently some $g$ gives $g\cdot v_j>0$ for every $j$. Repetitions are fine. No normalization is needed.

For each vector $u$ use the side $w\cdot u>0$. Charge one per hit on the list after the first, or zero for no hits. Take a finite list of sides covering the entire convex hull of the tests at least $k$ times. Write $C$ for the total charge.

**Theorem.** A bound of $q$ points suffices for the $b$-core in dimension $d$ if and only if both of the following hold.

1. $q\ge(d+1)k$.
2. For every such test list and cover, $mk\le q+C$.

The bound concerns ordinary sets, even though we allow both lists to repeat entries.

## What each proof checks

* [test_iff](../../../papers/beyond-four/lean/ReturnTest.lean) gives the equivalence. The theorem's Lean name is `ReturnMap.test_iff`. It uses [the finite-set definition](../../../papers/two-deletions/lean/SetCore.lean) directly.
* [recover](../../../papers/beyond-four/lean/ReturnTest.lean) starts with a minimal set. Take a tight test for each point. Unless the simplex bound already applies, all tests lie in an open hemisphere by the [earlier dichotomy](../../../papers/set-pairs/lean/Core.lean). Add a small positive multiple of $g$ to each translated point. On the tests precisely the old nonnegative hits become positive. Everywhere on their hull there are at least $k$ positive hits, since $g$ is positive there. Each side has a hit. The total charge is $mk$ less the size of the minimal set.
* [inward](../../../papers/beyond-four/lean/Inward.lean) moves the sides the other way for the reverse implication. Compactness preserves a strict cover. The old open hits on the test list are exactly the new closed hits.
* [backup](../../../papers/beyond-four/lean/SeparateMisses.lean) finishes the cover in finitely many steps without mentioning the sphere. For each set of at most $b$ original indices that might be lost, take the closed cone of directions where all remaining products are nonpositive. It misses the compact test hull. Strictly separate the two. The separating form is strictly negative on the tests and nonnegative on the cone. Indeed the cone contains zero, and any negative value on it could scale to minus infinity.
* [complete and budget](../../../papers/beyond-four/lean/CoverBudget.lean) add $k$ copies of each backup. Distinct norms turn the whole list into a set. If a direction gets fewer than $k$ nonnegative hits from the originals, use precisely those hits as the lost indices. All copies of that backup now hit. At a test, every backup misses. Counting the hits in a successful subset gives $mk\le q+C$.

The formal proof uses neither cyclic order nor a duality theorem for linear programs. The steps from polygons to maximal cuts, finite subdivision and fractional covering in [the note](README.md) are separate arguments on paper.

## How far does one example go?

Write $F_d(k)=f(d,k-1)$. The same test gives a propagation rule in every positive dimension. For integers $t,k\ge1$ and $r\ge0$,

$$
F_d(tk+r)\ge tF_d(k)+r.
$$

If the simplex example is optimal at $k$, apply the simplex lower bound at $tk+r$. Otherwise take the cover supplied by a minimum selection that needs $F_d(k)$ points. Repeat every side $t$ times. Add $r$ copies of $g$, which hits the entire hull and costs $m-1$. This raises the score by $r$. See [replicate and propagate](../../../papers/beyond-four/lean/RepeatCover.lean).

Suppose the simplex answer fails after $b$ deletions. Put $k=b+1$. For $K=tk+r$ with $0\le r\le b$, the gain above $(d+1)K$ is at least $t-dr$. In particular the answer fails for every $K\ge(db+1)(b+1)$. This is [eventually_larger](../../../papers/beyond-four/lean/RepeatCover.lean). For $d=3$ and $b=10$ the cutoff is $K=341$, or 340 deletions. The premise for this example remains open.

In fact $F_d(K)/K$ tends to the supremum of the ratios at fixed $d$, possibly infinite. Keep $k$ fixed and divide the propagation inequality by $K$. The remainder stays below $k$, so the lower limit is at least $F_d(k)/k$. Lean now checks [this argument](../../../papers/beyond-four/lean/Limit.lean). In arbitrary dimension the proof assumes a sequence of least sufficient sizes. In dimension three it constructs the sequence using the earlier upper bound. The ratio can converge to a real number or grow without bound.

## Verification

We compiled the files in this order with Lean 4.25.2 and warnings as errors. Start with the [two-deletion build](../../../papers/two-deletions/) through SetCore.

`SeparateMisses CoverBudget Inward ReturnTest RepeatCover ReturnAudit`

The last file checks 15 axiom lists. The later limit argument uses `AllDepths` and `ThreeDimensions`. See the full build order in [the Makefile](../../../Makefile). For a negative control, we changed the price in CoverBudget from the number of hits less one to the number of hits less two in a scratch copy. Lean rejected the incidence inequality in budget. To see why that change matters, use $d=3$, $k=1$ and a regular pentagon. Take all five consecutive pairs. Their cuts cover the polygon, since the five open caps include its centre and each contains the full boundary edge between the two hits. With price zero they would give $5\le4$.

Positive rescaling of any individual cover vector leaves both its cut and price unchanged. In the proof [separate_rays](../../../papers/beyond-four/lean/SeparateMisses.lean) uses this invariance to replace arbitrary multiplicities by distinct points.
