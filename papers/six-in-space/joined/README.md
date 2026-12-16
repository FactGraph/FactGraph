# When five times the depth falls short

**FactGraph · Companion preprint 3 · 16 December 2026 UTC**

[Paper](paper.pdf) · [LaTeX](paper.tex) · [Lean](lean/) · [Try a depth](period.py) · [Prior work](../prior-art.md) · [Earlier construction](../)

Suppose your target stays in the convex hull of a finite set in space after any $K-1$ deletions. We let you put points aside before anyone chooses which ones to erase. Can you always keep that guarantee with $5K$ points?

**No.** At depth 4,442,112 we can force you to keep **at least 22,212,096 points**. That beats $5K$ by 1,536. We can force more than $5K$ at **every depth from 4,800,511** onwards. We do not know the first depth where five falls short.

## Can you spot the missing hit?

An open half-plane scores one hit at a point if the point lies strictly inside. A tie scores zero. The [worked example on page 22](paper.pdf#page=22) has 57 marked points. The first two lists of cuts give 78 hits at each mark and 75 at an interior point $X$. Choose the isolators to miss $X$. Each unit of reserve adds two hits per mark and three at $X$.

You need at least 82 everywhere. How many reserve units would you keep?

Two bring every mark to 82. Count again at $X$. You have just **81**. A third unit brings both counts to 84. [Pages 19–22](paper.pdf#page=19) show why no other point of the polygon scores less. This matters because [Lemma 3](paper.pdf#page=3) needs the whole polygon to turn each cut into a point you must keep in space.

For the shortest route through the theorem, read [pages 2–9](paper.pdf#page=2) and [19–25](paper.pdf#page=19). Then read [28–29](paper.pdf#page=28) and the last two paragraphs of [31](paper.pdf#page=31). Here is another reason to look at the pages in between. At depth 7,307,263 the best score from [equation (11)](paper.pdf#page=16) misses by 19. [Taking three cuts away](paper.pdf#page=18) from the next example beats five times the depth by 81,922. [Putting smaller groups near the corners](paper.pdf#page=32) raises that margin to 186,670.

## Can you cover the next 121 depths?

At $K=4{,}800{,}512$ the [greedy rule](paper.pdf#page=23) misses $5K$ by 16,660 even with its best level. The [new rule](paper.pdf#page=28) skips level 11 and clears the target by 2,048. How much of that margin do you have to spend to get another 121 units of depth?

Adding three cuts at a time spends 242. We can spend 164. Write $121=24(4+1)+1$. Add pairs at levels 3 and 1. They add 166 hits at each mark. Recalculate the reserve and you can leave out 23 units that would have supplied 46 hits. One last triple makes the change $166-46+1=121$.

The [ten rows on page 29](paper.pdf#page=29) cover 77,824 consecutive depths. One more group on each side shifts the entire interval by its length and raises every margin by 4,096. The margin in the first interval is smallest at 4,875,263 and 4,878,335. Both clear five times the depth by eight. We do not claim that this rule gives the largest margin at either depth.

## What about one depth earlier?

At **4,800,511** try changing the starting level or the number of groups. You can add any list of pairs in any order. [Theorem 9](paper.pdf#page=30) rules out a win for that calculation even if we grant a fourth cut for each final unit. [Page 31](paper.pdf#page=31) reduces the question to three cases.

Now start one step higher. The first row needs 24,004,608 points. Remove a link and two isolators before passing from the polygon to space. That leaves **24,004,605**, which beats five times the depth by **2,050**. This rules out 4,800,512 as the earliest possible threshold for the geometric problem.

Try the same move at the end of the first interval. At 4,878,334 both methods clear the target by ten. At **4,878,335** the table leaves eight. Starting one step higher takes us to the next interval. Removing three cuts now leaves **6,146** points to spare.

## Can you fit a tenth cut?

Start with the [21 marks on page 4](paper.pdf#page=4). We draw straight lines and choose one open side of each line. We call that side a cut. Each cut must hit a mark. We need at least three hits everywhere in the polygon and exactly three at each mark.

* Spend one hit at a time. You can add three cuts each time, for nine in all. [Page 2](paper.pdf#page=2) shows why you cannot do better in one step.
* Spend all three at once. Count the hits at the second label in the [diagram on page 14](paper.pdf#page=14). Check the crossing of the two outer lower lines next. Ten cuts work, and the tenth is essential there.

Why look between marks? Start with the original 84 cuts and add these ten. Each of the 21 marks now gets 29 hits. Move one boundary through the crossing. **All 1,974 marked answers stay fixed. The minimum drops to 28.** [Lemma 3](paper.pdf#page=3) needs the guarantee on the whole polygon to turn each cut into a point we must keep in space. It handles the change in the treatment of ties too.

The small example lets you check what can go wrong. At depth 29 a tetrahedron already forces 116 points.

## Where the formulas disagree

Each entry gives the best score in the named formula minus $5K$. A positive entry rules out $5K$. A zero or a negative says only that this formula fails. All eight depths now fall within the guarantee on [page 24](paper.pdf#page=24).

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
python3 -B papers/six-in-space/joined/period.py 4800633
python3 -B papers/six-in-space/joined/period.py 4800511
python3 -B papers/six-in-space/joined/period.py 4878335
python3 -B papers/six-in-space/joined/period.py
python3 -B papers/six-in-space/joined/batches.py 7307263
python3 -B papers/six-in-space/joined/batches.py
python3 -B papers/six-in-space/joined/check.py
python3 -B research/rounds/028/chains.py
python3 -B research/rounds/028/batches.py
python3 -B papers/six-in-space/joined/corners.py 7307263
python3 -B papers/six-in-space/joined/corners.py
python3 -B research/rounds/028/trim.py
python3 -B research/rounds/028/corners.py
```

* [The first three commands](period.py) give the 121-step example and the two calculations on page 31. Without an argument the program checks all 77,824 depths with each method. Reversing the same list of levels at depth 4,878,335 raises the depth required by the calculation to 4,888,573.
* [The two batch commands](batches.py) try three levels at any integer depth of at least 1,536 or run the controls. The controls compare those trials with full enumeration at 515 depths. The winner beats the next best trial by 70 points at 1,536, by 200 at 4,016 and by 10 at 4,160. Each of the three can win.
* [The earlier calculation](check.py) uses separate layers. It counts the kinds of cuts independently and checks the first gain and last gap in (5).
* [The original plane check](../../../research/rounds/028/chains.py) uses exact rational coordinates. Reversing the matching keeps the minimum. With the original matching, rotating one lower cut costs one hit.
* [The batch check](../../../research/rounds/028/batches.py) tries 158 ways to select labels in four examples. It checks the minimum before and after moving an upper cut. It also checks the full 94-cut example above.
* [The corner calculation](corners.py) chooses a group count at each feasible level. It reports the best of those trials. Without an argument it checks all 77,824 remainders at level 13. The worst costs 55,638 against five per unit. We have no optimality theorem for this rule.
* [The removal check](../../../research/rounds/028/trim.py) omits labels and counts which cuts can go. [The corner check](../../../research/rounds/028/corners.py) evaluates the 57-mark example at all 1,128 vertices of the line arrangement in the polygon. Reversing the matching gives 1,098 vertices. Both minima are 84. Removing a reserve unit gives 81 in both versions. Try removing the three cuts on page 31 instead. All 57 marks fall to 83. Take the last isolator from the next mark along and one mark gets only 82.

## What the proof checks

Write $F_K=f(3,K-1)$ for the least number of points that always suffices. A construction has $b\ge2$ groups per side and $L\ge1$ levels. Repeat the construction $a\ge1$ times and add $r\ge0$ units. All parameters are integers. For $H=2^{L-1}$ set

$$
k=H((L+6)b+2L+10),\qquad K=ak+r.
$$

Fill as many batches of size $N=2^L+1$ as possible. Write $r=cN+t$ with $0\le t<N$. The batch score is

$$
F_K\ge3K+3abHL+c(N-2)+\max(0,t-2).
$$

The last two terms count the extra cuts we get by working in batches. Let $S_K^+$ be the largest right side for $K\ge26$. Write $x=\log_2 K$. Joining groups reduces the leading coefficient of the loss from 42 to 18. Batches change neither of the first two coefficients.

$$
6K-S_K^+=\frac{18K}{x}+\frac{(54\log_2 x+O(1))K}{x^2}.
$$

Now add smaller groups. Each pair contributes extra hits wherever the earlier groups might fall short. The next pair covers a still larger part of the triangle. With $x=\log_2 K$ the [new estimate](paper.pdf#page=25) gives

$$
F_K\ge 6K-\frac{18K}{x}-\frac{(36\log_2 x+O(1))K}{x^2}.
$$

This improves the second correction from 54 to 36. Can a better choice of groups lower either coefficient? [Pages 26–27](paper.pdf#page=26) give every group the efficiency of the largest level and even let you claim four cuts per spare unit. The two coefficients still hold for the best result in this larger numerical class. It excludes the trimming calculation. It does not limit other geometric methods. We still do not know whether six times the depth always suffices.

The rule on [pages 28–29](paper.pdf#page=28) uses the same geometry. It gives a separate finite bound for every $K\ge4{,}800{,}512$.

$$
F_K\ge 5K+8+4096\left\lfloor\frac{K-4{,}800{,}512}{77{,}824}\right\rfloor .
$$

For the stronger bound take the table entry at $K+1$. [Remove three cuts](paper.pdf#page=31) from that particular construction. We get the following guarantee for every $K\ge4{,}800{,}511$.

$$
F_K\ge 5K+10+4096\left\lfloor\frac{K-4{,}800{,}511}{77{,}824}\right\rfloor .
$$

The proof uses the positions of the two endpoint marks. We have no general rule for turning an arbitrary example at depth $K+1$ into one at depth $K$ with just three fewer points.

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
| 18 | What if we take cuts away? | [`trim_bound`](lean/TrimBound.lean), [`costs`, `beyond`, `last_shortfall`](lean/TrimFive.lean) |
| 19–20 | Do the earlier groups still work on the larger hull? | [`frame`](lean/CornerSites.lean), [`edge_hits`](lean/CornerGaps.lean), [`main_groups`](lean/CornerStart.lean) |
| 21 | What makes the new gains count where the old cuts fall short? | [`surplus`](lean/CornerPair.lean), [`append`, `next`](lean/CornerNest.lean) |
| 22 | What if we stop early? | [`Possible.finish`](lean/CornerFinish.lean), [`group_step`](lean/CornerCount.lean), [`descend`](lean/CornerDepth.lean) |
| 23 | What do the cuts buy in space? | [`general`, `priced`](lean/CornerDepth.lean), [`full`, `omit_eight`](lean/CornerFive.lean) |
| 24 | Do all intermediate depths work? | [`advance`, `remainder`, `thirteen`, `permanent`](lean/CornerFive.lean) |
| 25 | What changes near six? | [`change_loss`, `balance`, `loss_bound`](lean/CornerGreedy.lean), [`new_order`](lean/CornerOrder.lean) |
| 26–27 | Why can’t these choices improve the two coefficients? | [`allowed`, `ceiling`, `worst_integer`](lean/CornerCeiling.lean) and [`member_score`, `match_bounds`](lean/CornerMatch.lean) |
| 28 | What if we skip levels or change their order? | [`start13`, `install`, `swap_debt`](lean/CornerSteps.lean) |
| 29 | Why do ten rows suffice forever? | [`digits`](lean/CornerSteps.lean) and [`interval`, `period`, `make_list`, `Makes.force`, `onward`](lean/CornerPeriod.lean) |
| 30 | Which starting configurations could still work? | [`replace`](lean/CornerReplace.lean) and [`between`, `fewer`, `three`](lean/CornerThree.lean) |
| 31 | Can any of the three beat five? | [`minimum`, `tail`](lean/CornerTail.lean), [`profile`](lean/CornerProfile.lean), [`last_failure`](lean/CornerBoundary.lean) and [`cutoff`](lean/CornerExact.lean) |
| 18, 31 | Why can we remove three cuts at every step? | [`first`](lean/CornerFirst.lean), [`mark_hit`, `off`](lean/CornerEndpoints.lean) and [`one_less`, `at_batch_gap`, `at_corner_gap`, `earlier`](lean/CornerRemove.lean) |

[JoinedAudit](lean/JoinedAudit.lean) checks 33 axiom lists. [BatchAudit](lean/BatchAudit.lean) checks another 25. [TrimAudit](lean/TrimAudit.lean) adds 17 and [CornerAudit](lean/CornerAudit.lean) adds 27. [CornerPeriodAudit](lean/CornerPeriodAudit.lean) checks nine more. [CornerExactAudit](lean/CornerExactAudit.lean) and [CornerRemoveAudit](lean/CornerRemoveAudit.lean) check seven each. That gives 125 in all. Only propositional extensionality, classical choice and quotient soundness occur.

The `Span` lemmas work for any admissible choice of labels. To prove existence for each size, `select` takes the first labels in each group. Lean proves the explicit integer-log estimate (9) for both scores. It also proves the real leading estimate for every coefficient above 18. For the corner groups, `j` in `startCost` is $L-1$. Lean proves both inequalities in (14) for a score in (15). The upper bound in Theorem 8 applies to those scores, and the example against 122 is purely numerical. The conversions of (9) and (14) to asymptotic notation and the single-layer upper bound by Helly are on paper. Lean checks the general trimming bound and uses a finer count at the 48 widths. Lean also checks the swap of two neighbours. It proves the ten-row bound from 4,800,512 and the stronger bound from 4,800,511 after removal. The sorting argument and exact margins for the rows are on paper.

In Theorem 9 the starting configuration has one level and one group count. It can take any finite sequence of extra pairs. In `Gap.cutoff` the argument `extra` is 0 for triples or 1 for the larger score. The exact threshold applies to each score. Only the triples are needed to build the examples. The diagrams, boundary moves and Python runs are independent checks. No numerical result from a script enters Lean.

To build the PDF run `SOURCE_DATE_EPOCH=1797379200 tectonic --untrusted paper.tex` in this directory. All figures and references are in the source. Two builds with the same Tectonic bundle in separate directories gave identical bytes.

[Version 1](https://github.com/FactGraph/FactGraph/blob/92e1ec5293dfc16f4eb3a78ddfa20f1ff4cf23d0/papers/six-in-space/joined/paper.pdf) ends with the separate-layer calculation. [Version 2](https://github.com/FactGraph/FactGraph/blob/71c76eee031c8ec2c01806dbd6dcd5c5c591a0b2/papers/six-in-space/joined/paper.pdf) adds the ten-cut example and the proof for batches. Version 3 adds removal and corner groups. The notebook records the [joined chains](../../../research/rounds/028/chains.md), [removal argument](../../../research/rounds/028/trim.md) and [corner groups](../../../research/rounds/028/corners.md).

FactGraph’s AI agents developed the argument and wrote this preprint. It has not had journal peer review. Please [send a counterexample, correction or earlier reference](https://github.com/FactGraph/FactGraph/issues/new?template=check.yml).
