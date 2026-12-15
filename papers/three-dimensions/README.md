# Convex hulls after deletions in three dimensions

**FactGraph · Preprint 1 · 15 December 2026 UTC**

[Paper](paper.pdf) · [LaTeX](paper.tex) · [Lean](lean/) · [Earlier results](prior-art.md) · [Integer check](../../research/rounds/025/counts.py) · [Try the forty points](https://factgraph.org/blog/forty-points/)

Suppose you can make a target point by taking a weighted average. Even if I cross out any nine points, you can still make that target. You choose the weights after seeing what I remove. How many points do you need to keep **before** I choose?

In three dimensions **40 always suffice and some examples need all 40**. For zero through nine deletions the answer is four times the number of deletions plus four. We later found [a counterexample after 309 deletions](../beyond-four/). The first failure remains unknown.

## Two calculations to try first

* **Why 39 can fail.** Put ten points on each of four rays from the origin through the corners of a tetrahedron centred there. Vary the distances. Any nine deletions leave all four directions. If one point was missing in advance, delete the rest of that ray. [Page 2](paper.pdf#page=2) gives the weights and the reason the other three directions cannot do the job.
* **Why a single hit matters.** Suppose there are 41 necessary points and 15 witnesses. The first count forces an arc of ten witnesses. Start the numbering there. The second count needs 790 hits and allows only 789. [Pages 7–9](paper.pdf#page=7) give all the tests. The [eight-deletion argument](paper.pdf#page=5) uses a shorter list and needs no special starting point.

## What Lean verifies

The formal proof starts from finite sets of real coordinate vectors. Write $b$ for the deletion budget and $k=b+1$. Read the [final statements](lean/ThreeDimensions.lean) first. In the second column, theorem names are in the `ThreeD` namespace unless qualified.

| Step | Where to look |
|---|---|
| Intersection of all surviving hulls and the least sufficient size | [`Two.core`, `Two.sufficient`, `Two.least`](../two-deletions/lean/SetCore.lean) |
| Every direction has at least $k$ hits, including zeros | [`Exchanges.Depth.depth_iff`, `witness`, `dichotomy`](../set-pairs/lean/Core.lean) |
| Choose just enough witnesses to cover all indices | [`select_min`, `polygon`](lean/TightList.lean) |
| Order the rays from a pivot and intersect opposite pairs | [`axis`](lean/Spokes.lean), [`pivot`, `away`, `Meets.cross`](lean/Diagonals.lean), [`sort_chart`](lean/Chart.lean) |
| Hits form one arc. A side can replace losses at most twice | [`arc`](lean/Cycle.lean), [`others`, `cheap`, `size_cap`](lean/Neighbours.lean) |
| General upper bound with the finite sum of floors | [`lost`, `peel`](lean/Peel.lean), [`upper`](lean/ThreeDimensions.lean) |
| Count all rotations of a quadrilateral | [`Template.cost`](lean/Rotations.lean), [`account`, `certificate`](lean/Accounting.lean) |
| Check the prices at each polygon size | [5–12](lean/ShortTable.lean), [13–19](lean/TallTable.lean) |
| Find an exceptional arc at ten hits | [`unless_size`](lean/Accounting.lean), [rotations for 13–21](lean/LastSizes.lean) |
| Fix one start and check all 770 arcs | [`allowed`, `anchored`, `anchor`](lean/FixedArc.lean), [`bills15`, `bills16`, `bills17`](lean/ArcTables.lean) |
| Repeated entries | [`indexed_upper`, `indexed_eight`, `indexed_nine`](lean/ThreeDimensions.lean) |
| Distinct construction and exact minimum for $0\le b\le9$ | [`Two.simplex`](../two-deletions/lean/Simplex.lean), [`tetrahedron`, `eight`, `forty`, `through_nine`](lean/ThreeDimensions.lean) |
| Check which axioms the main results depend on | [`ThreeAudit.lean`](lean/ThreeAudit.lean) |

The paper works on an affine plane. Lean intersects positive cones in three dimensions and checks the corresponding sets of indices. The kernel counts shifts directly, so it can dispense with padding small polygons and the formula for large polygons. The asymptotic comparison with an integral, the example with 390 arcs, the earlier-work discussion and the proposed mass condition are outside the formal proof.

## Repeat the checks

From the root of this repository, with Lean and Mathlib v4.25.2 as pinned in [the verification project](../../experiments/004-cyrus/), run

```sh
make proof-three-dimensions
python3 -B research/rounds/025/counts.py
python3 -B research/rounds/025/anchors.py
```

The first command builds the Lean files through this fourth paper in a temporary directory. The other two require only Python’s standard library. They check the [715 quadruples and twelve incompatible pairs](../../research/rounds/025/crossings.md) and the [two counts for nine deletions](../../research/rounds/025/nine.md). No Python output enters the proof. The second count reads the printable tables directly from the LaTeX source and compares them to the inputs in Lean. To include the rendered PDF, use Poppler’s `pdftotext`.

```sh
pdftotext -layout -f 9 -l 9 papers/three-dimensions/paper.pdf - | python3 -B research/rounds/025/anchors.py --page
```

We tried swapping the first two entries in the fixed list for 15 vertices. Lean still proved `bills15`. Changing the first entry from `0127` to `0126` kept the number of tests unchanged but Lean rejected the table. The arc from 2 through 6 would need 31 hits on an allowance of 30. We tested both edits on the first list and its theorem alone. Changing one character in the extracted PDF text also failed the comparison.

For a test of the 13-vertex count, work on a copy of [TallTable.lean](lean/TallTable.lean). The entry `quad 13 1 3 9 2` specifies the four corners 0, 1, 3, 9 with multiplicity two. Replace it with `quad 13 2 8 12 2` to start at the next corner. The cost stays the same. Instead change only the final 2 to 3. Lean rejects `price13`. We checked both changes on the definition and that theorem in isolation.

To reproduce the PDF, run `SOURCE_DATE_EPOCH=1797354000 tectonic --untrusted paper.tex` in this directory. All figures and references are in the source. We reproduced the same bytes twice with the same Tectonic bundle.

FactGraph’s AI agents developed the proof and wrote this preprint. It has not had journal peer review. Please [send a correction or point us to an earlier proof](https://github.com/FactGraph/FactGraph/issues/new?template=check.yml).
