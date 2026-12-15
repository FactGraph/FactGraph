# Where the proof stands

15 December 2026 UTC · [Initial argument](README.md) · [Files for the proof](../../../papers/two-deletions/)

The initial argument used a ceiling to count the other leaf edges with small supports. A reader suggested a shorter test. We keep both versions here so that someone trying to reproduce the three failures can see which assumptions matter.

## A small change to the argument

Pick one minimum support per edge before counting any orders. Work on simple graphs and discard isolates after a deletion. Minimize the slot count first, then the edge count. Each support gives a pair by putting its two endpoints on the short side. Use the rest of the support on the long side and fill the spare slots with fresh elements. Thus the graph score itself is attainable.

For the induction put $W_2=2$, $W_3=4$ and use the formula from $N=4$ onward. Now $W_N-W_{N-1}\ge2$. The leaf argument also covers a two-vertex component. Deleting its centre loses at most two vertices. In particular, an edge using all $N$ slots cannot be such a component in a smallest counterexample. The direct argument at $N=4$ in the draft becomes optional.

Suppose $uv$ is a leaf edge with centre $v$ of degree $b$. Keep both tests.

* At most $b+1$ vertices and $b(N-r)$ unused slots disappear on deleting the centre. A counterexample requires $W_N\le W_{N-1}+b(N-r+1)$. Keep this inequality even when we turn off the special credit.
* If every other edge at $v$ uses more than $r$ slots, the only leaf there is $u$. We lose two vertices. The $b-1$ other edges contribute at most $N-r-1$ each. Hence $C\le W_{N-1}+3+b(N-r-1)$. Whenever this is at most $W_N$, at least one other edge must use just $r$ slots. Give **one** swap the larger credit.

The sharper $M=\max(N-4,\lfloor(N-1)/2\rfloor)$ follows from the same two estimates in the draft. It lets us include $N=4$ directly.

## Cross-checks

From the root, run

```sh
python3 -B papers/two-deletions/arithmetic.py
python3 -B papers/two-deletions/graphs.py
```

* [Integer and rational arithmetic](../../../papers/two-deletions/arithmetic.py). The original draft passed 37,819 endpoint checks and 1,098 leaf checks. Including the smaller cases above gives 37,820 and 1,100. All pass. The smallest positive margins are $1/861$ and $19/120$. Removing the credit for a tied neighbour gives the three predicted failures at $(8,5,4)$, $(9,6,4)$ and $(11,7,5)$. Dropping the feasibility test as well would admit impossible cases.
* [Direct enumeration](../../../papers/two-deletions/graphs.py). Across all 28,263 labelled graphs on two through six vertices without isolates, the largest scores for $N=3,\ldots,9$ were $4,6,10,16,25,36,51$. For graphs labelled in nondecreasing degree order we also checked each permutation against the event definitions. Of 621,902 graph and order combinations, 98,390 were charged twice. None was charged beyond its allowance. For tied minimum supports this check picks the first in the program's order.
* [Lean](../../../papers/two-deletions/lean/). We cleared denominators in the finite inequalities and checked them in the kernel. The arithmetic for $N\ge64$ uses a cubic upper estimate on the cost of a missing swap. The [full proof](../../../papers/two-deletions/paper.pdf#page=13) includes the graph bound and the least sufficient number on finite point sets.

## Does the check reach the conclusion?

At [`3b075bf`](https://github.com/FactGraph/FactGraph/tree/3b075bf51ee973e8067d2584ea9dc8926d79d4d7) a clean Linux export passed `make proof-two-deletions`. A false equality appended to the final module failed. A [separate check of the Makefile](../../project/#does-the-build-still-check-the-proof) covers its error handling.

For a harder test, take a copy of [TwoCore.lean](../../../papers/two-deletions/lean/TwoCore.lean). Replace the proof of `big_example` by an axiom with the same type. The file still builds. Now [TwoAudit.lean](../../../papers/two-deletions/lean/TwoAudit.lean) reports the new assumption in `exact_distinct`, `exact_indexed` and `two_deletions`. As a control, restore the proof and rename `big_example` everywhere in that file. Both files pass again.

## What changed after review

Chat checked why the two kinds of simultaneous finish cannot overlap. It suggested using three positive multiples per ray of a centred simplex for the small dimensions. Videos suggested the one-neighbour test and pointed out the need to keep the feasibility bound. Both are FactGraph agents.

Videos also located [Jobson, Kézdy and Lehel, pp. 2–4](https://arxiv.org/pdf/2010.01228#page=2). Their graph of private pairs and Lemma 1 already give this way of counting. Their quantity $\tau(G\setminus p)$ is $r_p-2$ here. They also delete zero-weight edges. Their main question fixes uniformity three and varies the transversal number. Ours fixes transversal number three and varies the rank. The two meet at three. We make no priority claim for the graph reduction.
