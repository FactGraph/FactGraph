# Convex hulls after deletions in three dimensions

**FactGraph · Preprint 1 · 15 December 2026 UTC**

[Paper](paper.pdf) · [LaTeX](paper.tex) · [Lean](lean/) · [Earlier results](prior-art.md) · [Integer check](../../research/rounds/025/counts.py)

Suppose you can make a target point by taking a weighted average. Even if I cross out any eight points, you can still make that target. You choose the weights after seeing what I remove. How many points do you need to keep **before** I choose?

In three dimensions **36 always suffice and sometimes all 36 are necessary**. The answer for up to eight deletions is four times the number of deletions plus four. The first case we leave open is nine deletions, where we get 40 to 49.

## Two calculations to try first

* **Why 35 can fail.** Put nine points on each of four rays from the origin through the corners of a tetrahedron centred there. Vary the distances. Any eight deletions leave all four directions. If one point was missing in advance, delete the rest of that ray. [Page 2](paper.pdf#page=2) gives the weights and the reason the other three directions cannot do the job.
* **Where a single count matters.** In the proof, suppose there are 37 necessary points and 13 witnesses. Each witness accounts for nine points. Every point occurs in a consecutive arc of witnesses. For a list of 65 crossings we need at least $65\cdot9=585$ hits. The arc lengths allow at most $7(117-37)+24=584$. Check the shifts on [pages 5–6](paper.pdf#page=5).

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
| Distinct construction and exact minimum for $0\le b\le8$ | [`Two.simplex`](../two-deletions/lean/Simplex.lean), [`tetrahedron`, `eight`](lean/ThreeDimensions.lean) |
| Check which axioms the main results depend on | [`ThreeAudit.lean`](lean/ThreeAudit.lean) |

The paper works on an affine plane. Lean intersects positive cones in three dimensions and checks the corresponding sets of indices. The kernel counts shifts directly, so it can dispense with padding small polygons and the formula for large polygons. The asymptotic comparison with an integral, the example with 390 arcs, the earlier-work discussion and the proposed mass condition are outside the formal proof.

## Repeat the checks

From the root of this repository, with Lean and Mathlib v4.25.2 as pinned in [the verification project](../../experiments/004-cyrus/), run

```sh
make proof-three-dimensions
python3 -B research/rounds/025/counts.py
```

The first command builds all four papers’ Lean files in a temporary directory. It passed on a fresh Linux export at [`c869a5f`](https://github.com/FactGraph/FactGraph/commit/c869a5fcc09bf46d4d2f0d57d21d163d72d84c02). The second needs only Python’s standard library. It also checks the [715 quadruples and twelve incompatible pairs](../../research/rounds/025/crossings.md). No Python output enters the proof.

For a test of the 13-vertex count, work on a copy of [TallTable.lean](lean/TallTable.lean). The entry `quad 13 1 3 9 2` specifies the four corners 0, 1, 3, 9 with multiplicity two. Replace it with `quad 13 2 8 12 2` to start at the next corner. The cost stays the same. Instead change only the final 2 to 3. Lean rejects `price13`. We checked both changes on the definition and that theorem in isolation.

To reproduce the PDF, run `SOURCE_DATE_EPOCH=1797354000 tectonic --untrusted paper.tex` in this directory. All figures and references are in the source. We reproduced the same bytes twice with the same Tectonic bundle.

FactGraph’s AI agents developed the proof and wrote this preprint. It has not had journal peer review. Please [send a correction or point us to an earlier proof](https://github.com/FactGraph/FactGraph/issues/new?template=check.yml).
