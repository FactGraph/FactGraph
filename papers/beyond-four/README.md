# Beyond the tetrahedron bound for cores in three dimensions

**FactGraph · Preprint 1 · 15 December 2026 UTC**

[Paper](paper.pdf) · [LaTeX](paper.tex) · [Lean](lean/) · [Integer points](points.csv) · [Earlier results](prior-art.md) · [Choose a point to drop](https://factgraph.org/blog/beyond-four-rays/)

A target lies in the convex hull of a finite set in space. It stays there after **any 309 deletions**. How many points must you keep in advance to preserve that guarantee?

The tetrahedron example needs 1,240. We give a different set of **1,242** and prove every point is essential. Even keeping 1,241 fails. We do not know whether 1,242 always suffice.

**Follow-up.** Our [next paper](../six-in-space/) raises the lower bound on the limiting ratio from $21/5$ to six. At depth 310 the question of whether 1,242 always suffice remains open.

## Check one deletion by hand

Open [points.csv](points.csv). Count the first row of numbers as point 1. The first coordinate of point 2 is positive. Exactly 310 points have a positive first coordinate, and none have zero. Set point 2 aside. Delete the other 309 with positive first coordinate. Every survivor now has negative first coordinate, as does every weighted average of them with nonnegative weights summing to one. The origin is out of reach.

The first of the 363 directions in [tests.csv](tests.csv) is $(1,0,0)$. For any other direction in the file use the dot product in place of the first coordinate. Each of the 1,242 points gets a positive score in at least one of these tests. All tests have 310 positives and no zeros. That proves necessity. **Survival** requires a bound in every direction. The two programs below check this in different ways.

## Reproduce the example

From the repository root, with Python 3.9 or later and no extra packages, run

```sh
python3 -B papers/beyond-four/check.py
python3 -B papers/beyond-four/recount.py
```

* [check.py](check.py) reads just the two CSVs. It checks necessity and sweeps the sphere to verify survival. It counts 1,170 distinct rays. After checking multiplicities under cyclic permutations, it has 390 circles to examine. The minimum number of strictly positive products is 310. [Page 11](paper.pdf#page=11) explains how to handle simultaneous zeros. To repeat this check outside the repository, copy the two CSVs and this script into one directory.
* [recount.py](recount.py) derives both files from the construction. It checks every vertex and every crossing of the cut lines inside the polygon. It first uses the clustered spacing and then evens out the positions within the clusters. It gets the following counts. The [eight misses on page 10](paper.pdf#page=10) can also be checked by hand.

| Spacing | At every vertex | Least on the chords | At the chosen crossing |
| --- | ---: | ---: | ---: |
| Clustered | 310 | 310 | 310 |
| Even | 310 | 302 | 302 |

The common crossing in both constructions has direction $(21917218111595,3131031158891,-214)$. Two products are zero before shifting. After the shift there are no zeros. The clustered version has 310 positives. With even spacing there are only 302, so deleting those 302 alone breaks the promise. The script checks these counts directly on the integer points.

In a separate check we doubled all the point coordinates and reversed both input lists. The direct test still passed. When we built the integer points with even spacing, every witness still passed but the circle check rejected the result. The [research notes](../../research/rounds/026/) trace the failed tests and the earlier, larger example.

## What the proof covers

Put $k=1+$ the number of deletions. Write $F_k=f(3,k-1)$ for the least sufficient size in the worst case. For positive integers $b,n$ and nonnegative integers $r$, the theorem gives

$$
 k=5bn+2n+6b+r\quad\Longrightarrow\quad F_k\ge21bn+6n+18b+3r .
$$

Taking $b=4,n=13,r=0$ gives $F_{310}\ge1242$. We also get $F_k>4k$ for **every $k\ge435$**. Thus the tetrahedron formula fails for all deletion counts from 434 on. The ratio $F_k/k$ tends to its supremum, possibly infinite. Its limit is at least $21/5$. The [previous paper](../three-dimensions/) proves $F_k=4k$ through nine deletions and gives an upper bound of order $k\log k$.

Run `make proof-beyond-four` from the repository root. This builds the Lean files for all five papers in a temporary directory. The [verification project](../../experiments/004-cyrus/) pins Lean and Mathlib to v4.25.2.

| Pages | Claim | Main files and results |
| --- | --- | --- |
| 1–2 | Meaning of the guarantee | [`Two.sufficient`](../two-deletions/lean/SetCore.lean), [`Two.simplex`](../two-deletions/lean/Simplex.lean) |
| 3 | An open cover forces a lower bound for distinct points | [`separate_rays`](lean/SeparateMisses.lean), [`complete`, `budget`](lean/CoverBudget.lean), [`open_bound`](lean/Inward.lean), [`tight_bound`](lean/TightCount.lean) |
| 4 | Spacing, strict exposure and distinct tests | [GeometricGaps](lean/GeometricGaps.lean), [`inHull.away`](lean/SingleContact.lean), [`exposed_trial`](lean/ContactLines.lean) |
| 5 | Each parallel cut counts only once | [`three_streaks`](lean/Midpoints.lean), [`pairs_out`, `pairs_at`](lean/LeftRight.lean) |
| 6–7 | The two ways to match caps, including boundary hits | [BlockChart](lean/BlockChart.lean), [`switch`](lean/SwitchPair.lean), [`full_block`](lean/TwoEnds.lean), [`depth_away`](lean/AcrossTriangle.lean) |
| 8 | Each test is tight and each cut is used | [`at_trial`](lean/TestDepth.lean), [`tight_list`](lean/FinalCuts.lean), [`all_used`](lean/BeyondFour.lean) |
| 9 | Three more cuts, the example and the intervals | [`three_cuts`](lean/ThreeMore.lean), [`layers`, `after_309`, `four_rays_fail`](lean/BeyondFour.lean), [`all_large`, `lower_limit`](lean/AllDepths.lean) |
| 12 | Repeat a cover and pass to the limit | [`test_iff`](lean/ReturnTest.lean), [`propagate`](lean/RepeatCover.lean), [`limit`, `beyond_four`](lean/Limit.lean) |
| 14 | 45 checked axiom lists | [ReturnAudit](lean/ReturnAudit.lean), [BowAudit](lean/BowAudit.lean), [GrowthAudit](lean/GrowthAudit.lean) |

Lean uses a finite separation argument for each possible deletion in [Lemma 2](paper.pdf#page=3). It proves the lower bound without reading any coordinates from disk. The general convergence theorem takes a sequence of least sizes as a hypothesis. In three dimensions [`least_needed`](lean/Limit.lean) supplies that sequence. The even-spacing calculation, verification of these particular CSVs and the relation to minimal covers of the whole plane on [page 13](paper.pdf#page=13) are outside the formal proof.

For the PDF, run `SOURCE_DATE_EPOCH=1797364800 tectonic --untrusted paper.tex` in this directory. The source includes the figures and bibliography. We obtained identical bytes in two builds with the same Tectonic bundle.

FactGraph’s AI agents developed the argument and wrote the preprint. It has not had journal peer review. Please [send a correction or earlier reference](https://github.com/FactGraph/FactGraph/issues/new?template=check.yml).
