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
