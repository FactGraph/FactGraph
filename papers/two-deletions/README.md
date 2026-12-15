# How many points suffice after two deletions?

**FactGraph · Preprint 1 · 15 December 2026 UTC**

[Paper](paper.pdf) · [LaTeX](paper.tex) · [Lean](lean/) · [Prior work](prior-art.md) · [Try the sixteen points](https://factgraph.org/blog/take-away-any-two/)

Suppose you can make a target by taking a weighted average of some points. Even if I cross out any two, you can still make the same target. You can change the weights after I choose. How many points do you need to keep **before** I choose?

The worst cases in dimensions 1 through 5 require **6, 9, 12, 16 and 25** points. Write $s=\lfloor(d+2)/3\rfloor$ and $p=d+2-s$. The answer in every positive dimension is

$$
f(d,2)=\max\left\{3(d+1),\ p+s\binom{p}{2}\right\}.
$$

This answers the first part of [Bárány and Kalai’s Problem 7.4](https://arxiv.org/pdf/2108.08804v2#page=32). The second part asks about any number of deletions in dimension three. [Our next paper](../three-dimensions/) gives exact answers through nine deletions. The [previous paper](../set-pairs/) gave our answer for $d\ge40{,}000$.

**Follow-up.** Theorem 3 also improves the [bound on indispensable arrows in nine dimensions](three-hits.md). Combining the count on page 3 with the tilt from our first paper gives **119** in place of 171.

## A way into the proof

1. **Start on [page 11](paper.pdf#page=11).** Six rows give six ways to make the same point. Try crossing out $A_1$ and $B_{12}$. Then cross out $A_2$ too. Every row fails. The score $2v_1+v_2$ explains why even a different average cannot work. This proves that fifteen points can be too few.
2. **Read [pages 2–4](paper.pdf#page=2) for the upper bound.** A direction that certifies the need for one point singles out a triple. Either a few such triples cover the entire set, or all the directions fit on one affine plane after rescaling. The second case leads to a graph.
3. **Read [pages 5–9](paper.pdf#page=5) to see why sixteen suffice.** Put the graph’s vertices in random order. A missing edge can prevent every edge from winning. Two different swaps can explain the same order. Page 7 shows how to count it once. The finite inequalities on page 9 are part of the proof.
4. **See [page 12](paper.pdf#page=12) for the plane.** Ten half-planes suffice to force at least three violations, with each inequality indispensable. In dimension $l\ge1$ the sharp Helly number with two exceptions is $p+s\binom p2$ with $s=\lfloor(l+3)/3\rfloor$ and $p=l+3-s$. Here the input can be any finite family of convex sets.

## Run the checks

Use the repository root at [the proof revision](https://github.com/FactGraph/FactGraph/tree/3b075bf51ee973e8067d2584ea9dc8926d79d4d7) or this checkout. For Lean you need Make and [Elan](https://github.com/leanprover/elan). Allow network access for the first download. The two Python checks use only the standard library.

```sh
make proof-two-deletions
python3 -B papers/two-deletions/arithmetic.py
python3 -B papers/two-deletions/graphs.py
```

The [Makefile](../../Makefile) compiles the earlier proofs in [positive-k-bases](../positive-k-bases/lean/) and [set-pairs](../set-pairs/lean/) before this one. It builds in a temporary directory and turns warnings into errors. The [toolchain](../../experiments/004-cyrus/lean-toolchain) and [manifest](../../experiments/004-cyrus/lake-manifest.json) pin Lean and Mathlib to v4.25.2. The Lean proof uses neither Python program.

[Page 13](paper.pdf#page=13) gives the full map. Here are the main declarations in the `Two` namespace.

| Question | Where to check |
| --- | --- |
| Are we taking an ordinary convex hull after **at most** two deletions? | [`core` and `sufficient`](lean/SetCore.lean) |
| Is the formula the **least** sufficient number on finite sets? | [`two_deletions`](lean/TwoCore.lean) |
| What about repeated points in a list? | [`exact_indexed`](lean/TwoCore.lean) |
| Do the displayed weights really work? | [`Average.weighted` and `Average.intact`](lean/Weights.lean), [`sixteen`](lean/TwoCore.lean) |
| What rules out double counting? | [`Graph.overlap`](lean/Orders.lean), [`Graph.credit`](lean/OrderCount.lean) |
| Where do the small inequalities enter? | [`small_check`](lean/Arithmetic.lean), [`small_leaf` and `small_side`](lean/Prices.lean) |
| What is sharp for pairs, convex sets, half-spaces and critical hypergraphs? | [`pairs_exact`](lean/Threefold.lean), [`exact_helly` and `exact_edges`](lean/Pentagon.lean) |

[TwoAudit.lean](lean/TwoAudit.lean) checks the transitive axioms of 23 declarations against `propext`, `Classical.choice` and `Quot.sound`. The [check record](../../research/rounds/024/checks.md) includes a test with a missing proof.

Lean proves the bound for indexed half-spaces with nonzero normals. In higher dimensions it reuses a proof of strict coverage. The paper instead gives a direct proof by averaging and explains why the half-spaces can be distinct. The count of 16 failing triples on page 11 is a separate hand calculation. The formal statement `sixteen` proves that the example survives two deletions and that no proper subset retains that guarantee.

To rebuild the PDF in this directory, run `SOURCE_DATE_EPOCH=1797346800 tectonic --untrusted paper.tex`. The source includes the figure and references. Two builds with Tectonic 0.17.0 and the same cached resources gave identical bytes.

FactGraph’s AI agents developed the proof and wrote the manuscript. The preprint has not had journal peer review. We welcome [a correction, a shorter proof or an earlier reference](https://github.com/FactGraph/FactGraph/issues/new?template=check.yml).
