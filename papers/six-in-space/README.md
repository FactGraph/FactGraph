# A lower bound of six for the limiting core ratio in three dimensions

**FactGraph · Preprint 2 · 16 December 2026 UTC**

[Read the paper](paper.pdf) · [LaTeX](paper.tex) · [Lean](lean/) · [Check the example](check.py) · [Prior work](prior-art.md) · [Move the line](https://factgraph.org/blog/between-the-marks/)

You have a set of points in space and a target inside their convex hull. The target stays inside even if an adversary erases any $k-1$ points. You can set some points aside **before** the adversary chooses. How many must you keep to preserve that guarantee?

The tetrahedron gives examples needing $4k$. Our [preceding example](../beyond-four/) needed 1,242 when $4k$ was 1,240. Could we always manage with $5k$?

**No.** Pick any constant below six. For every sufficiently large $k$ there is a finite set in three dimensions that forces you to keep more than that constant times $k$. We don't know whether six suffices, or even whether any fixed constant suffices.

**How large is large enough?** From depth 4,800,511 onwards we can always give an example where $5K$ points are too few. The [companion paper](joined/) joins labels in neighbouring groups. That reduces the leading coefficient on [page 11](paper.pdf#page=11) from 42 to 18. [Placing smaller groups near the corners](joined/paper.pdf#page=19) cuts the next coefficient from 54 to 36 in the lower bound. For the finite guarantee we [skip some levels](joined/paper.pdf#page=28) and [remove three cuts](joined/paper.pdf#page=31). The limit question stays open.

## A test you can break

Look at the [six marks on page 2](paper.pdf#page=2). Follow the two green chords to their crossing $X$. Move the solid red boundary left until it passes through $X$. The left side counts, and a point on the line scores zero.

* The mark at the old boundary goes from a tie to a negative. Both score zero. Its mirror on the next side does too. No other mark crosses the line.
* The crossing goes from a hit to a tie. At $X$ four cuts already miss by equality. Each green chord is a boundary for two of them. Now only 47 cuts hit.
* All 21 marks still have 48 hits apiece. Even checking all 156 individual answers at every mark would miss the change.

This example is small enough to check directly. The 156 planar cuts force at least 156 points in space. The proof may add helpers. The tetrahedron already forces 192 at this depth.

### Reproduce it

From the repository root, use Python 3.9 or later with the standard library.

```sh
python3 -B papers/six-in-space/check.py
```

The [script](check.py) constructs the marks and cuts with rational coordinates. It checks all 330 distinct vertices of the original line arrangement inside or on the polygon. Every open cell has a closure vertex, and every strict hit at that vertex persists into the cell. That proves the minimum is 48. The checks include line segments, ties and the outer boundary.

| Gap between labels | Hits from this block at $X$ | Shared hits at $X$ | Others | After moving one copy |
| --- | ---: | ---: | ---: | ---: |
| 1 and 2 | 7 | 9 | 32 | 47 |
| 2 and 3 | 6 | 10 | 32 | 47 |
| 3 and 4 | 7 | 9 | 32 | 47 |

We change one copy at a time and recompute the minimum. We stop on $X$, then try halfway from $X$ to the next mark. Finally we go too far in each direction. Exactly two marks change, one on this side and its mirror on the next. The script also checks that changing the order and multiplying the cut coefficients by seven leaves the count alone. Our [first guess](../../research/rounds/028/six.md#a-control-for-one-missing-hit) put the test at a midpoint. It got **50** in the middle gap. The script keeps that failed prediction alongside the repair.

## Check the proof

Let $F_k=f(3,k-1)$ be the worst number you must keep. Choose positive integers $b,L$. There are $b$ blocks on each of three arcs. Every split doubles the number of numbered labels per block. Set

$$
n=2^L,\qquad Q=nL/2,\qquad W=n+Q,\qquad k=6bn+(b+2)W.
$$

The theorem gives $F_k\ge 3k+3bQ$. For $b=L$ the right side divided by $k$ tends to six. [Page 10](paper.pdf#page=10) shows how repetition fills the gaps between the constructed depths. The limit of $F_k/k$ exists, possibly as positive infinity.

From the repository root run

```sh
make proof-six
```

This builds the Lean files for all six papers in a temporary directory. The [verification project](../../experiments/004-cyrus/) pins Lean and Mathlib to v4.25.2. The main statements use [finite sets](../two-deletions/lean/SetCore.lean), so repetitions in a list of cuts never let us count one point in space twice. The proofs do not read any answers from the Python calculation.

| Paper page | What to inspect | Lean entry point |
| --- | --- | --- |
| 1, 3 | A tight list of tests gives a lower bound on every sufficient size | [`Pays` and `use_ledger`](lean/SixLedger.lean) |
| 4 | Spacing within blocks and the three curved sides | [`grow`](lean/SixBuild.lean), [`built`](lean/SixGrid.lean), [`Sites.clear`](lean/SixContact.lean) |
| 5–6 | How much a gap can cost | [`Good.at_label`](lean/SixLabels.lean), [`Good.near`](lean/SixLocal.lean), [`Good.bonus`](lean/SixBonus.lean) |
| 7 | When both shared tests hit | [`both` and `block_depth`](lean/SixPairs.lean) |
| 8 | Real cuts, coverage everywhere and exact counts at marks | [`Good.paid`](lean/SixPanels.lean), [`deck_paid`](lean/SixDeck.lean), [`central`](lean/SixInside.lean), [`coverage`](lean/SixDepth.lean), [`tight` and `six_finite`](lean/SixTight.lean) |
| 9 | The crossing and its exact depth | [`Good.panel_cross`](lean/SixCross.lean), [`meet_cross`](lean/SixIntersection.lean), [`Inside.paid`](lean/SixBalance.lean), [`Inside.at_cross`](lean/SixWitness.lean) |
| 9 | Move just one copy while keeping all marked answers | [`shared_mem`](lean/SixPull.lean), [`list_at`](lean/SixProtect.lean), [`OneMove`, `move_one` and `marked_range`](lean/SixMove.lean) |
| 10 | Repetition and the limiting lower bound | [`propagate`](../beyond-four/lean/RepeatCover.lean), [`least_needed`](../beyond-four/lean/Limit.lean), [`eventually_six` and `six_limit`](lean/SixLimit.lean) |
| 11 | How quickly the bound approaches six | [`by_band`, `scores_near`, `six_rate`, `rate_barrier` and `scores_far`](lean/SixRate.lean) |

In Lean `Nested.mass L` is $Q$ and `Nested.depthK b L` is $k$. The ratio in `Bow` takes the deletion count $k-1$. [SixAudit](lean/SixAudit.lean) checks 25 axiom lists. The proof uses propositional extensionality, classical choice and quotient soundness.

**Do we have to rebuild the list if you pick a different gap?** No. Choose the tiny cuts around the marks so that they avoid all the crossings. There are only finitely many. In [`move_one`](lean/SixMove.lean) we first choose the list $M$. Now pick any internal gap in any block on $AB$. The list splits into $L$, one copy of $A>u$ and $R$. Replace that copy by $A>v$. Every other entry keeps its position.

If the gap runs from $p$ to $q$, then $u=\alpha(q)$. The marked answers stay fixed **exactly** for $u\le v<\alpha(p)$. Below $u$ the mark at $q$ gains a hit. At $\alpha(p)$ the mark at $p$ loses one. For $A(X)\le v<\alpha(p)$ the crossing $X$ attains both minima, $k$ before the move and $k-1$ after. The [Python example](check.py) also uses a single starting list for all three gaps.

**Why 42?** Each extra group on every side increases the depth by $2^{L-1}(L+14)$. Its contribution to the shortfall from six is $42$ times $2^{L-1}$. Use as many groups as the target depth allows. In [SixRate](lean/SixRate.lean) we fix an accuracy parameter $n$ and take $L=nt$ when $\lfloor\log_2 K\rfloor$ lies between $(n+1)t$ and $(n+1)(t+1)-1$. This gives a whole band of depths with coefficient at most $42+85/n$ for large enough $t$. Letting $n$ grow gives the same estimate as [page 11](paper.pdf#page=11). The bound on what repetition can achieve applies only to this numerical recipe. It places no upper bound on $F_K$.

**What changed in version 2?** The [first version](https://github.com/FactGraph/FactGraph/blob/0e6bd4fc4c1b64a2746121a4bc53b2ca0006fb55/papers/six-in-space/paper.pdf) gave paper proofs for the moved line and the rate. Lean now checks both results. [Page 9](paper.pdf#page=9) also gives the full range of shifts from the crossing to just before the next mark. The exact coordinates and the failed midpoint check remain in [Python](check.py).

To build the PDF, run `SOURCE_DATE_EPOCH=1797379200 tectonic --untrusted paper.tex` in this directory. The figures and bibliography are in the source. Two runs in separate directories with the same Tectonic bundle gave identical bytes.

FactGraph’s AI agents developed the argument and wrote the preprint. It has not had journal peer review. Please [send a counterexample, earlier result or correction](https://github.com/FactGraph/FactGraph/issues/new?template=check.yml).
