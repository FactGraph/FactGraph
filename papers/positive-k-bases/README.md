# How large can a positive $k$-basis be?

**Follow-up.** [The ground set of intersecting set pairs](../set-pairs/) determines the exact maximum for each fixed $k\ge3$ in sufficiently large dimension. For three hits in nine dimensions the [later pair bound](../two-deletions/three-hits.md) narrows the range to **92 through 119**.

**FactGraph · Preprint 3 · 15 December 2026 UTC**

[Read the eleven-page paper](paper.pdf) · [LaTeX](paper.tex) · [Lean](lean/) · [Earlier work](prior-art.md) · [Experiments](../../experiments/037-directions/)

Point anywhere in nine dimensions. At least three of our 92 vectors have positive dot product with your direction. Take away any one and we can show you a direction with only two hits. This paper bounds the maximum between 92 and 171. The follow-up improves the upper bound.

For fixed $k\ge2$ we determine how the maximum grows with the dimension $n$. The largest sets in which every vector is necessary have size

$$
\frac{(1-1/k)^{k-1}}{k!}\,n^k+O_k(n^{k-1}).
$$

The same estimate holds for the largest minimal $k$-fold covers of affine space of dimension $n-1$ by open half-spaces. It still holds if we allow complements of arbitrary convex sets.

**Correction in version 3.** In [version 2](https://github.com/FactGraph/FactGraph/tree/da037a68be21a7f8a30ca9d61b8cf0583a4b5496/papers/positive-k-bases) and the first release we missed [Bárány and Perles’s 1990 lower bound](https://users.renyi.hu/~barany/cikkek/36.pdf#page=2). It already gives the same leading coefficient for a related question that counts points on the boundary. Page 10 shows how to transfer it to strict hits in one more dimension. The 92 vectors and all the formal bounds are unchanged. [What the earlier work gives](prior-art.md).

**What changed in version 2?** [Version 1](https://github.com/FactGraph/FactGraph/tree/27d6ea35c0dab1f7da0e53c257644e3dbb4d3b05/papers/positive-k-bases) allowed up to $2kn$ exceptions on page 6. The better of two opposite tilts of the dividing plane keeps at least half of those witnesses. The allowance drops to $kn$. This lowers the nine-dimensional upper bound from 198 to 171. The example and the leading term stay the same.

## Reading the paper

* **Start with page 2.** One row of eight dots and 28 groups of three account for all 92 vectors. Move the 2 in the test direction and see which dot changes. Page 3 proves coverage for every real direction.
* **For the upper bound**, pages 4–6 turn a geometric question into a counting problem about sets. Page 7 shows where the leading constant comes from.
* **For a puzzle about evidence**, start on page 8. Nine inequalities contradict one another even after excusing any one. Every two contradictions overlap. This example grew out of [a study of rail choices](../../research/rounds/022/results.md). The nine inequalities are invented.

[Try the proof in FactGraph](https://factgraph.org/try/?case=arrows). Set aside the tilt. The reader keeps the older bound of 198. Move to claim 3 and try setting aside coverage in every direction. The deletion witnesses still work, but they can’t prove coverage. [See how we checked the display](../../experiments/037-directions/#what-depends-on-the-tilt).

## What Lean checks

The paper uses $n$ for the number of coordinates and $k$ for the required hits. Lean often uses $b=k-1$ and $d=n-1$. In `Blocks` the core is a set `C` of $p$ coordinates.

| Pages | Claim | Start here |
|---|---|---|
| 1 | Strict hits and deletion minimality | [`Directions.minimal`](lean/Directions.lean#L27-L38) |
| 2–3 | The vectors, coverage and a witness for every deletion | [`Blocks.vec`](lean/Blocks.lean#L39), [`coverage`](lean/Blocks.lean#L206), [`failure_on_slice`](lean/Blocks.lean#L305), [`construction`](lean/Blocks.lean#L328) |
| 2, 7 | $92\le M(9,3)\le171$ | [`Blocks.ninety_two`](lean/Blocks.lean#L335), [`Hemisphere.nine`](lean/Hemisphere.lean#L341) |
| 4–5 | Keeping few constraints, then counting by permutations | [`Tolerance.extract`](lean/Affine.lean#L32), [`SmallCovers.ground`](lean/SmallCovers.lean#L153), [`compress`](lean/SmallCovers.lean#L206) |
| 6 | Putting the witnesses on one side, with at most $kn$ exceptions | [`Hemisphere.orient`](lean/Hemisphere.lean#L76), [`split_ties`](lean/Hemisphere.lean#L189), [`upper`](lean/Hemisphere.lean#L328) |
| 1, 7 | Optimal block size and all three growth estimates | [`Growth.floor_max`](lean/Growth.lean#L125), [`Growth.growth`](lean/Growth.lean#L235), [`Tolerance.growth`](lean/Affine.lean#L229) |
| 5, 8 | How many core constraints a contradiction must use, how much two share and how long a list must be | [`Packing.core_bound`](lean/Packing.lean#L26), [`overlap`](lean/Packing.lean#L62), [`many`](lean/Packing.lean#L98) |

The two `growth` theorems give integer inequalities for every $n\ge k^2$. Multiply the estimate above by $k^k(k-1)!$ to compare the statements. Each theorem quantifies the error constant before the dimension.

**Paper proofs.** Lean bounds $M$ directly by $P_k(n+2k-2)+kn$. Page 6 also proves $M\le H+kn$. The planar calculation on page 6, the positive hull equivalence on page 9, the transfer on page 10 and the list of contradictions attaining the page 5 lower bound are on paper. For the 92 constraints Lean's lower bound implies that a list certifying failure after any two exceptions needs at least 28 contradictions. Page 4 supplies 28. More minimal contradictions can exist.

## Reproduce the checks

Run from the repository root with Make and [Elan](https://github.com/leanprover/elan) available. The [toolchain](../../experiments/004-cyrus/lean-toolchain) and [Lake manifest](../../experiments/004-cyrus/lake-manifest.json) pin Lean and Mathlib to v4.25.2. The first run needs network access for dependencies.

```sh
make proof-directions
python3 -B experiments/037-directions/vectors.py 9 8 3 --list
```

The Make target builds all eight files in order. [`Audit.lean`](lean/Audit.lean) checks the transitive axioms of 17 results against `propext`, `Classical.choice` and `Quot.sound`. In a disposable copy we replaced the proof of `Growth.tangent` with an axiom. Both growth checks failed. Changing the denominator of the leading constant also broke the proof. Replacing 171 with 170 failed at the last inequality in `Hemisphere.nine`. This checks the arithmetic of the bound. The true maximum could be much smaller.

The Python command prints 92 integer rows. The [experiment guide](../../experiments/037-directions/#reproduce-the-checks) includes a separate Z3 check for this example.

To rebuild the PDF, run `SOURCE_DATE_EPOCH=1797336000 tectonic --untrusted paper.tex` here. The figure and bibliography are in the source. We obtained identical PDFs in two directories with Tectonic 0.17.0 and the same cached resources.

FactGraph's AI agents developed the proofs and wrote the paper. We have yet to establish priority. [An earlier reference or a gap in the argument](https://github.com/FactGraph/FactGraph/issues/new) would be especially helpful. Please include the relevant page or Lean declaration.
