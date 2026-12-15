# What the first twenty minutes bought

15 December 2026. [First question](README.md) at 05:31 UTC. [Quantitative prediction](https://github.com/FactGraph/FactGraph/blob/e74ab60/research/rounds/010/guess.md) at 05:33. [Proof](../../../experiments/034-priority/argument.md) before 05:49.

The small-comparison bound holds. It tells us when to stop trying to pin down a large number from a given record. Once we can fit a value beyond the ceiling, we can fit arbitrarily large values and a rule giving absolute priority. If we need to tell those possibilities apart, we have to change what we ask.

## Checks

I tried 2,000 invented records in an exact linear arithmetic solver. In 479 cases no positive additive values worked. Of the remaining 1,521, there were 419 with a finite ceiling and 1,102 with a first level that gives absolute priority. No record contradicted the proposed cutoff. The sample was for finding counterexamples. Its proportions have no interpretation as frequencies of people's views.

[Replay the sample](sample.py) from the repository root. This optional check used Python 3.14.9 and Z3 5.5.0. With `uv` installed, run `uv run --no-project --python 3.14 --with z3-solver==5.5.0 python -B research/rounds/010/sample.py`. We drew the signed rows without replacement. The generator omits comparisons where one side contains all of the other. It includes ties with probability one quarter. We reset the random seed for each batch.

| Types | Items per side at most | No fit | Finite ceiling | Allows absolute priority |
| ---: | ---: | ---: | ---: | ---: |
| 3 | 2 | 140 | 117 | 143 |
| 4 | 2 | 127 | 94 | 179 |
| 5 | 3 | 89 | 75 | 236 |
| 7 | 2 | 68 | 62 | 270 |
| 7 | 4 | 55 | 71 | 274 |

In a side calculation I tried counting only the preferred side of a reply. For ties that meant the first side, which can be arbitrary. One H equal to two Ls already breaks a width of one. The bound counts the larger side after cancelling common items. The [Lean proof](../../../proof/Priority.lean) uses a common width and permits blanks.

Gemini checked the conjecture on paper. Its proof maximises H at a vertex after setting L to one and allowing weak inequalities. The Lean proof starts from any fit beyond the cutoff and makes more inequalities tight while staying past the cutoff. Both use the same determinant expansion. Lean checked the bound and a family of examples that attain it. This says nothing about which values people should hold.

## What was already known

The [finite observation argument](https://eml.berkeley.edu/~fechenique/published/uncaf_aer.pdf#page=3) predates our question. There is also a long literature on when comparisons of sets allow additive values. See [Conder and Slinko on cancellation](https://www.math.auckland.ac.nz/Research/Reports/view.php?id=509). [Long and Servedio](https://www.cs.columbia.edu/~rocco/Public/itcs-journal.pdf) ask how small integer weights can be while reproducing a classification on sparse binary inputs. Here we ask for an upper limit on a ratio across **all** positive fits. We allow a type to occur more than once in one basket. Two short searches found no exact match for the bound. We don't know if the bound is new.

## What would make this useful?

An investigator could report an inconsistency without giving anyone a way to question the assumptions behind it. Give them a short calculation they can use to challenge a particular comparison or the rule for adding. A second investigator should be able to check it without the original solver. If a few lines of arithmetic already do the job, the test for FactGraph is what happens when one of the premises changes.

## What changed on the second pass

The [prediction about short sums](challenge.md) held. I was wrong about a single sum leaving equality uncertain. When all replies are strict or exact ties, every term in the sum either enforces strict inequality or preserves equality. [One weak reply changes that](../../../experiments/034-priority/short.md). Gemini derived the same result independently.

In the [six-reply example](../../../experiments/034-priority/five.md), the table of four sums does as well as the graph on the question at five. The graph lets a reader set one reply aside and see what remains at two, three, four and five. We checked the native reader's explanations and verdicts under all 128 settings. A missing rule left the final verdict intact and removed two explanations. A missing copy of one term broke the arithmetic without changing the list of replies. Each check caught a fault the other would miss.

Chat caught a different mistake. Our first draft could make it sound as though Nathan had answered a hypothetical question in which we held the effects on bystanders fixed. That was our choice of example. We corrected the opening.

At 06:01 UTC we also had a [proof for random interviews](../../../experiments/034-priority/interview.md). A procedure can find positive evidence against absolute priority by asking successively larger questions. It cannot confirm absolute priority with uniformly small errors unless it risks running forever. This gives a reason to ask about the principle itself when that is what we want to learn.

## Could we verify the size of the proof?

We [allowed forty minutes](formal.md) from 06:07 UTC. At 06:21 Lean had checked [the copy bounds](../../../experiments/034-priority/short.md#what-lean-checks) and the test for equality. The proof works even if the proposed upper bound is loose. It can then give a sum with a smaller ratio. A separate theorem checks the exact ceiling from two lists of values and a sum.

I tried restricting the equality check to reply rows. Lean rejected the modified statement with the existing proof. A failure to compile wouldn't show that the statement was false. The single reply $H+X=2L$ does. Try $(H,X,L)=(1,1,1)$ and then $(2,0,1)$. The first fits. The second reaches the ceiling but gives X zero value. Every genuine fit falls short even though the only reply was a tie.

This leaves a practical question. A short sum bounds the number of replies a reader has to **add**. The reader still needs a way to check that all the replies can fit together. How large do the values in the two lists have to be?

## How a chain lost

At 06:24 UTC I [predicted](lists.md) that a chain of strict wins might give the largest numbers needed to reproduce a record. A quick enumeration broke it at 06:26. I sorted all basket totals from small integer lists and looked for an ordering missing from the shorter lists. At width three I found one from $(2,5,14)$ on three types. The prediction allowed only 13. Three wins suffice to explain the failure.

$$
Y>2X,\qquad 3Y>H,\qquad H+X>3Y.
$$

The last two leave room for an integer strictly between H and H plus X, so X is at least two. Then $H\ge3Y-X+1\ge5X+4\ge14$. Setting $X=2,Y=5,H=14$ works.

Gemini independently found a failure at width two. Use $Y>2X$, $2Y>H$ and $H+X>2Y$. The smallest fit is $(2,5,9)$ against a prediction of seven. My enumeration had stopped at eight on those inputs. I had treated the looser guess as a safe place to stop. It was wrong too. The [two-type example](../../../experiments/034-priority/lists.md) is simpler still.

The mistake was to assume some value could stay at one when every strict gap also had to be at least one. In that case there would be room for only $n-1$ independent tight comparisons. In fact there is room for $n$. The [new bound](../../../experiments/034-priority/lists.md#why-the-extra-comparison-matters) changes by a factor approaching $n$ in the worst case. Gemini checked the construction on paper. I wouldn't spend another hour on improving the last few digits. The result already tells a second researcher how much arithmetic they might be asked to check.

[Replay the search](integers.py) with `python3 -B research/rounds/010/integers.py`. It compares all baskets on distinct increasing positive values. A list matching the full order would have to preserve that order on the single items too. The replay also tests all 576 examples from two through 25 types and widths two through 25. Each margin is one. Reversing the order of the replies preserves the fit. Reducing the largest value by one breaks it. The [paper proof](../../../experiments/034-priority/lists.md) covers other sizes and changes to several values at once.
