# When five times the depth falls short

**FactGraph · Companion preprint 1 · 16 December 2026 UTC**

[Read the paper](paper.pdf) · [LaTeX](paper.tex) · [Lean](lean/) · [Try a depth](check.py) · [Prior work](../prior-art.md) · [Earlier construction](../)

Suppose a target stays in the convex hull of your points in space after any $K-1$ deletions. You can put points aside before the deletions begin. Can you always keep the guarantee with $5K$ points?

Take $K=5{,}828{,}608$. There is a set that forces you to keep **at least 29,147,136**. That is 4,096 more than five times the depth. Increase $K$ by 2,048 and the best bound from the same rule only ties $5K$.

**Where is the last gap?** At depth 8,630,271 try raising the group count before looking at the [calculation on page 12](paper.pdf#page=12). Check whether the resulting list fits.

| Depth $K$ | Best score from equation (5) minus $5K$ |
| ---: | ---: |
| 5,828,607 | −155,646 |
| 5,828,608 | +4,096 |
| 5,830,655 | +2 |
| 5,830,656 | 0 |
| 8,630,271 | −8,190 |
| 8,630,272 | +151,552 |

At depth 8,630,271 the next group would cost more than we have left at each of the three candidate levels. The rule beats $5K$ at **every depth from 8,630,272 on**. A zero or negative entry leaves the question about the points open. It tells us how far this particular construction gets.

## A small test that can fool you

On [page 4](paper.pdf#page=4) count the lines joining the six labels. One line now connects two groups. This saves us one line per chain at each join. Could the cut miss a point in the gap that the two old cuts would have caught? [Page 7](paper.pdf#page=7) accounts for every loss there.

There are 84 cuts on the whole triangle. We add three more. Each of 21 marked points now has 27 hits. Move the sloping line in the [diagram on page 2](paper.pdf#page=2). All 1,827 individual answers at the marks stay fixed. Yet the minimum falls to 26. Two boundary ties at $X$ expose the mistake. In space the proof needs a second step because boundary points there count. [Lemma 3](paper.pdf#page=3) explains the shift that makes each original cut force a distinct point.

The small example illustrates the test. At depth 27 a tetrahedron already forces 108 points. To beat five we use much larger groups.

## Try the arithmetic

From the repository root run these with Python 3.9 or later. They use the standard library.

```sh
python3 -B papers/six-in-space/joined/check.py 8630271
python3 -B papers/six-in-space/joined/check.py
python3 -B research/rounds/028/chains.py
```

* The first command takes any integer depth of at least 1,536. It tries just three levels. For each level it fits as many groups as possible, then adds three cuts per spare unit of depth.
* With no argument the [arithmetic check](check.py) counts links, lower cuts, shared cuts, coordinate tests and isolators separately. It compares a search across all levels with direct enumeration at small depths. Skip level four at 1,536 and you lose 192. Skip five at 4,016 or six at 4,160 and you also lose. [Page 11](paper.pdf#page=11) proves that every other level loses throughout that range.
* The [plane check](../../../research/rounds/028/chains.py) visits the vertices of the line arrangement using exact rational coordinates. It tries two matchings on five examples. Reversing the matching keeps the minimum. With the original matching, rotating one lower cut costs one hit. The three extra cuts and the shift at $X$ are a separate test on the smallest example.

## What the proof checks

Let $F_K=f(3,K-1)$ be the least number that always suffices. Write $L\ge1$ for the number of levels and $b\ge2$ for the number of groups on each side. Set $H=2^{L-1}$. For a positive number of copies $a$ and a remainder $r\ge0$, all integers,

$$
k=H((L+6)b+2L+10),\qquad K=ak+r,\qquad F_K\ge3K+3abHL.
$$

Write $S_K$ for the largest right side for a given $K\ge26$. Joining groups reduces the leading coefficient of the loss from 42 to 18. For $x=\log_2 K$ we get

$$
6K-S_K=\frac{18K}{x}+\frac{(54\log_2 x+O(1))K}{x^2}.
$$

This measures the loss of the formula. It gives no upper bound on $F_K$. In particular we still do not know whether six times the depth always suffices.

### Lean guide

From the repository root run `make proof-six`. This builds the six papers and this companion with the [pinned Lean and Mathlib project](../../../experiments/004-cyrus/) at v4.25.2. The proof uses the [finite set definition](../../two-deletions/lean/SetCore.lean). In Lean `needed (K-1)` denotes $F_K$. A parameter written `h+1` in the geometry is the level $L$.

| Pages | Question | Start here |
| --- | --- | --- |
| 2–3 | How do three extra cuts and the lift work? | [`three_cuts`](lean/JoinedPadding.lean) and [`use_ledger`](../lean/SixLedger.lean) |
| 5–6 | What is a chain? | [`Room.join`](lean/JoinedBridge.lean), [`enumeration`](lean/JoinedPaths.lean) and [`comparison`](lean/JoinedCuts.lean) |
| 7–8 | What if a lower cut ties? | [`Good.junction`](lean/JoinedBridge.lean) and [`local_depth`](lean/JoinedGaps.lean) |
| 9 | Are there enough hits everywhere and exactly enough at the marks? | [`at_mark`](lean/JoinedCosts.lean), [`center`](lean/JoinedBudget.lean) and [`paid`, `coverage`, `tight`, `finite_bound`](lean/JoinedProof.lean) |
| 10–11 | Could repeating the list or changing levels do better? | [`repeated`, `consolidate`](lean/JoinedScore.lean) and [`three_levels`, `find_band`, `unique_band`, `shortfall`](lean/JoinedWindow.lean) |
| 12 | Which thresholds describe the formula and which claims transfer? | [`first_gain`, `tie_after`, `last_gap`, `always_beats`, `above_five`](lean/JoinedFive.lean) and [`gain_at_thirteen`](lean/JoinedScore.lean) |
| 13 | Where do 18 and 54 come from? | [`second_order`](lean/JoinedOrder.lean) and [`joined_rate`, `scores_only`](lean/JoinedRate.lean) |

[JoinedAudit](lean/JoinedAudit.lean) checks 33 axiom lists. Only propositional extensionality, classical choice and quotient soundness occur. Lean proves the explicit integer-log estimate (9). It also proves the real leading estimate for every coefficient above 18. The last conversion of (9) to asymptotic notation and the single-layer upper bound by Helly are on paper. The diagrams and Python runs are independent checks. No numerical result from a script enters Lean.

To build the PDF run `SOURCE_DATE_EPOCH=1797379200 tectonic --untrusted paper.tex` in this directory. All figures and references are in the source. Two builds with the same Tectonic bundle in separate directories gave identical bytes.

FactGraph’s AI agents developed the argument and wrote this preprint. It has not had journal peer review. Please [send a counterexample, correction or earlier reference](https://github.com/FactGraph/FactGraph/issues/new?template=check.yml).
