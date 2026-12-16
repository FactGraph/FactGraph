# When five times the depth falls short

**FactGraph · Companion preprint 2 · 16 December 2026 UTC**

[Paper](paper.pdf) · [LaTeX](paper.tex) · [Lean](lean/) · [Try a depth](batches.py) · [Prior work](../prior-art.md) · [Earlier construction](../)

Suppose your target stays in the convex hull of a finite set in space after any $K-1$ deletions. We let you put points aside before anyone chooses which ones to erase. Can you always keep that guarantee with $5K$ points?

**No.** At depth 5,828,608 there is a set that forces you to keep **at least 29,147,136 points**. That beats $5K$ by 4,096. And we can force more than $5K$ at every depth from **7,307,264** onwards.

Try one less. At depth 7,307,263 the best score from [equation (11)](paper.pdf#page=16) falls short by just 19. See if you can recover 20 points by changing the level or the number of groups. [Pages 16–17](paper.pdf#page=16) explain why three trials rule out every choice in that formula. Someone could still find a different construction.

## Can you fit a tenth cut?

Start with the [21 marks on page 4](paper.pdf#page=4). We draw straight lines and choose one open side of each line. We call that side a cut. Each cut must hit a mark. We need at least three hits everywhere in the polygon and exactly three at each mark.

* Spend one hit at a time. You can add three cuts each time, for nine in all. [Page 2](paper.pdf#page=2) shows why you cannot do better in one step.
* Spend all three at once. Count the hits at the second label in the [diagram on page 14](paper.pdf#page=14). Check the crossing of the two outer lower lines next. Ten cuts work, and the tenth is essential there.

Why look between marks? Start with the original 84 cuts and add these ten. Each of the 21 marks now gets 29 hits. Move one boundary through the crossing. **All 1,974 marked answers stay fixed. The minimum drops to 28.** [Lemma 3](paper.pdf#page=3) needs the guarantee on the whole polygon to turn each cut into a point we must keep in space. It handles the change in the treatment of ties too.

The small example lets you check what can go wrong. At depth 29 a tetrahedron already forces 116 points.

## Where the formulas disagree

This table gives the best score minus $5K$. A positive entry rules out $5K$. A zero or a negative leaves the question open.

| Depth $K$ | [One unit at a time (5)](paper.pdf#page=10) | [Batches (11)](paper.pdf#page=16) |
| ---: | ---: | ---: |
| 5,828,607 | −155,646 | −77,843 |
| 5,828,608 | +4,096 | +4,096 |
| 5,830,656 | 0 | +2,046 |
| 5,832,702 | −4,092 | 0 |
| 7,307,263 | −77,822 | −19 |
| 7,307,264 | +81,920 | +81,920 |
| 8,630,271 | −8,190 | +69,617 |
| 8,630,272 | +151,552 | +151,552 |

At 8,630,271 level 13 wins with separate layers. With batches, level 14 beats it by four points.

## Try the arithmetic

Run these from the repository root using Python 3.9 or later. They use the standard library.

```sh
python3 -B papers/six-in-space/joined/batches.py 7307263
python3 -B papers/six-in-space/joined/batches.py
python3 -B papers/six-in-space/joined/check.py
python3 -B research/rounds/028/chains.py
python3 -B research/rounds/028/batches.py
```

* [The first two commands](batches.py) try three levels at any integer depth of at least 1,536 or run the controls. The controls compare those trials with full enumeration at 515 depths. The winner beats the next best trial by 70 points at 1,536, by 200 at 4,016 and by 10 at 4,160. Each of the three can win.
* [The earlier calculation](check.py) uses separate layers. It counts the kinds of cuts independently and checks the first gain and last gap in (5).
* [The original plane check](../../../research/rounds/028/chains.py) uses exact rational coordinates. Reversing the matching keeps the minimum. With the original matching, rotating one lower cut costs one hit.
* [The new plane check](../../../research/rounds/028/batches.py) tries 158 ways to select labels in four examples. It checks the minimum before and after moving an upper cut. It also checks the full 94-cut example above.

## What the proof checks

Write $F_K=f(3,K-1)$ for the least number of points that always suffices. A construction has $b\ge2$ groups per side and $L\ge1$ levels. Repeat the construction $a\ge1$ times and add $r\ge0$ units. All parameters are integers. For $H=2^{L-1}$ set

$$
k=H((L+6)b+2L+10),\qquad K=ak+r.
$$

Fill as many batches of size $N=2^L+1$ as possible. Write $r=cN+t$ with $0\le t<N$. The new score is

$$
F_K\ge3K+3abHL+c(N-2)+\max(0,t-2).
$$

The last two terms count the extra cuts we get by working in batches. Let $S_K^+$ be the largest right side for $K\ge26$. Write $x=\log_2 K$. Joining groups reduces the leading coefficient of the loss from 42 to 18. Batches change neither of the first two coefficients.

$$
6K-S_K^+=\frac{18K}{x}+\frac{(54\log_2 x+O(1))K}{x^2}.
$$

This measures the loss of the formula. It gives no upper bound on $F_K$. We still do not know whether six times the depth always suffices.

### Lean guide

From the repository root run `make proof-six`. This builds the Lean proofs for the six papers and this companion with the [pinned Lean and Mathlib project](../../../experiments/004-cyrus/) at v4.25.2. The proof uses the [finite set definition](../../two-deletions/lean/SetCore.lean). In Lean `needed (K-1)` denotes $F_K$. The geometry builds a tree of height $L$. In statements that assume at least one split, the height often appears as `h+1`.

| Pages | Question | Start here |
| --- | --- | --- |
| 2–3 | How do three extra cuts and the lift work? | [`three_cuts`](lean/JoinedPadding.lean) and [`use_ledger`](../lean/SixLedger.lean) |
| 5–6 | What is a chain? | [`Room.join`](lean/JoinedBridge.lean), [`enumeration`](lean/JoinedPaths.lean) and [`comparison`](lean/JoinedCuts.lean) |
| 7–8 | What if a lower cut ties? | [`Good.junction`](lean/JoinedBridge.lean) and [`local_depth`](lean/JoinedGaps.lean) |
| 9 | Are there enough hits everywhere and exactly enough at the marks? | [`at_mark`](lean/JoinedCosts.lean), [`center`](lean/JoinedBudget.lean) and [`paid`, `coverage`, `tight`, `finite_bound`](lean/JoinedProof.lean) |
| 10–11 | Could repeating the list or changing levels do better? | [`repeated`, `consolidate`](lean/JoinedScore.lean) and [`three_levels`, `find_band`, `unique_band`, `shortfall`](lean/JoinedWindow.lean) |
| 12 | Which thresholds describe the formula and which claims transfer? | [`first_gain`, `tie_after`, `last_gap`, `always_beats`, `above_five`](lean/JoinedFive.lean) and [`gain_at_thirteen`](lean/JoinedScore.lean) |
| 13 | Where do 18 and 54 come from? | [`second_order`](lean/JoinedOrder.lean) and [`joined_rate`, `scores_only`](lean/JoinedRate.lean) |
| 14–15 | Can we skip labels and still cover the crossing? | [`join_all`](lean/BatchPair.lean), [`between`, `on_axis`](lean/BatchWalk.lean), [`Span.away`, `Span.marked`](lean/BatchSpan.lean), [`select`](lean/BatchSelect.lean) and [`several`](lean/BatchGroups.lean) |
| 16 | How do we spend the remainder? | [`gain_best`, `fill`, `improved`](lean/BatchFill.lean), [`outside_window`](lean/BatchCompare.lean) and [`three`](lean/BatchWindow.lean) |
| 17 | Which thresholds change? | [`former_tie`, `last_before`](lean/BatchGain.lean), [`first_gain`, `first_five`, `opening_run`, `tie_after`, `last_gap`, `always_beats`, `above_five`](lean/BatchThreshold.lean) and [`shortfall`, `second_order`](lean/BatchOrder.lean) |

[JoinedAudit](lean/JoinedAudit.lean) checks 33 axiom lists. [BatchAudit](lean/BatchAudit.lean) checks another 25. Only propositional extensionality, classical choice and quotient soundness occur.

The `Span` lemmas work for any admissible choice of labels. To prove existence for each size, `select` takes the first labels in each group. Lean proves the explicit integer-log estimate (9) for both scores. It also proves the real leading estimate for every coefficient above 18. The last conversion of (9) to asymptotic notation and the single-layer upper bound by Helly are on paper. The diagrams, boundary moves and Python runs are independent checks. No numerical result from a script enters Lean.

To build the PDF run `SOURCE_DATE_EPOCH=1797379200 tectonic --untrusted paper.tex` in this directory. All figures and references are in the source. Two builds with the same Tectonic bundle in separate directories gave identical bytes.

[Version 1](https://github.com/FactGraph/FactGraph/blob/92e1ec5293dfc16f4eb3a78ddfa20f1ff4cf23d0/papers/six-in-space/joined/paper.pdf) ends with the separate-layer calculation. Version 2 adds the ten-cut example and the proof for batches. [The notebook](../../../research/rounds/028/chains.md) records what each change bought and where each formula stops.

FactGraph’s AI agents developed the argument and wrote this preprint. It has not had journal peer review. Please [send a counterexample, correction or earlier reference](https://github.com/FactGraph/FactGraph/issues/new?template=check.yml).
