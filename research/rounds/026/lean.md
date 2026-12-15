# Why the number of points is a covering problem

[Round 26](README.md) · [Lean proof](lean/ReturnTest.lean) · [Axiom checks](lean/ReturnAudit.lean)

Here is the part of the polygon argument that works in every dimension. Take $d\ge1$, $k=b+1$, and any finite list $v_1,\ldots,v_m$ in an open hemisphere. Equivalently some $g$ gives $g\cdot v_j>0$ for every $j$. Repetitions are fine. No normalization is needed.

For each vector $u$ use the side $w\cdot u>0$. Charge one per hit on the list after the first, or zero for no hits. Take a finite list of sides covering the entire convex hull of the tests at least $k$ times. Write $C$ for the total charge.

**Theorem.** A bound of $q$ points suffices for the $b$-core in dimension $d$ if and only if both of the following hold.

1. $q\ge(d+1)k$.
2. For every such test list and cover, $mk\le q+C$.

The bound concerns ordinary sets, even though we allow both lists to repeat entries.

## What each proof checks

* [test_iff](lean/ReturnTest.lean) gives the equivalence. The theorem's Lean name is `ReturnMap.test_iff`. It uses [the finite-set definition](../../../papers/two-deletions/lean/SetCore.lean) directly.
* [recover](lean/ReturnTest.lean) starts with a minimal set. Take a tight test for each point. Unless the simplex bound already applies, all tests lie in an open hemisphere by the [earlier dichotomy](../../../papers/set-pairs/lean/Core.lean). Add a small positive multiple of $g$ to each translated point. On the tests precisely the old nonnegative hits become positive. Everywhere on their hull there are at least $k$ positive hits, since $g$ is positive there. Each side has a hit. The total charge is $mk$ less the size of the minimal set.
* [inward](lean/Inward.lean) moves the sides the other way for the reverse implication. Compactness preserves a strict cover. The old open hits on the test list are exactly the new closed hits.
* [backup](lean/SeparateMisses.lean) finishes the cover in finitely many steps without mentioning the sphere. For each set of at most $b$ original indices that might be lost, take the closed cone of directions where all remaining products are nonpositive. It misses the compact test hull. Strictly separate the two. The separating form is strictly negative on the tests and nonnegative on the cone. Indeed the cone contains zero, and any negative value on it could scale to minus infinity.
* [complete and budget](lean/CoverBudget.lean) add $k$ copies of each backup. Distinct norms turn the whole list into a set. If a direction gets fewer than $k$ nonnegative hits from the originals, use precisely those hits as the lost indices. All copies of that backup now hit. At a test, every backup misses. Counting the hits in a successful subset gives $mk\le q+C$.

The formal proof uses neither cyclic order nor a duality theorem for linear programs. The steps from polygons to maximal cuts, finite subdivision and fractional covering in [the note](README.md) are separate arguments on paper.
