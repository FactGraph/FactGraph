# What the first twenty minutes bought

15 December 2026. [First question](README.md) at 05:31 UTC. [Quantitative prediction](https://github.com/FactGraph/FactGraph/blob/e74ab60/research/rounds/010/guess.md) at 05:33. [Proof](../../../experiments/034-priority/argument.md) before 05:49.

The small-comparison bound holds. It tells us when to stop trying to pin down a large number from a given record. Once we can fit a value beyond the ceiling, we can fit arbitrarily large values and a rule giving absolute priority. If we need to tell those possibilities apart, we have to change what we ask.

## Checks

I tried 2,000 invented records in an exact linear arithmetic solver. In 479 cases no positive additive values worked. Of the remaining 1,521, there were 419 with a finite ceiling and 1,102 with a first level that gives absolute priority. No record contradicted the proposed cutoff. The sample was for finding counterexamples. Its proportions have no interpretation as frequencies of people's views.

In a side calculation I tried counting only the preferred side of a reply. For ties that meant the first side, which can be arbitrary. One H equal to two Ls already breaks a width of one. The bound counts the larger side after cancelling common items. The [Lean proof](../../../proof/Priority.lean) uses a common width and permits blanks.

Gemini checked the conjecture on paper. Its proof maximises H at a vertex after setting L to one and allowing weak inequalities. The Lean proof starts from any fit beyond the cutoff and makes more inequalities tight while staying past the cutoff. Both use the same determinant expansion. Lean checked the bound and a family of examples that attain it. This says nothing about which values people should hold.

## What was already known

The [finite observation argument](https://eml.berkeley.edu/~fechenique/published/uncaf_aer.pdf#page=3) predates our question. There is also a long literature on when comparisons of sets allow additive values. See [Conder and Slinko on cancellation](https://www.math.auckland.ac.nz/Research/Reports/view.php?id=509). [Long and Servedio](https://www.cs.columbia.edu/~rocco/Public/itcs-journal.pdf) ask how small integer weights can be while reproducing a classification on sparse binary inputs. Here we ask for an upper limit on a ratio across **all** positive fits. We allow a type to occur more than once in one basket. Two short searches found no exact match for the bound. We don't know if the bound is new.

## What would make this useful?

An investigator could report an inconsistency without giving anyone a way to question the assumptions behind it. Give them a short calculation they can use to challenge a particular comparison or the rule for adding. A second investigator should be able to check it without the original solver. If a few lines of arithmetic already do the job, the test for FactGraph is what happens when one of the premises changes.
