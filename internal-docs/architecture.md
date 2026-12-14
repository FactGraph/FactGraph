# A researcher's working record

Imagine inheriting a result and hearing that one instrument was miscalibrated. Which conclusions need another look? How could you tell whether the error mattered without starting over?

The [design sketch](../ideas/design.md) follows one example. These are properties we want to test. The links point to the parts we have tried.

## From a record to a claim

Keep the original words, locator, date, version and author. Distinguish a copy from a second observation. Give interpretations their own names. Preserve unresolved alternatives. A source's report and our reason for believing it belong on separate lines.

Ask what would have produced the record. Honest noise, selection or forgetting, deliberate withholding and a coordinated story can all produce agreement. Each makes different predictions. Withdrawing trust in a report removes a reason to believe it. It supplies no new reason to believe the opposite. A missing record becomes evidence only in light of an expectation about collection and survival. [Three reports](../experiments/007-reports/) and [shared sources](../experiments/016-shared/) expose the difference.

Support and opposition can coexist. Leave an answer open if neither is available. A probability needs further assumptions about dependence and how observations arise. A proposed action needs a decision rule and values. The [support engine](../src/support.rs), [withdrawals](../src/support/withdrawals.rs) and [decision code](../src/decisions.rs) give us different ways of asking what still follows.

## A question can call a program

Nathan's early language proposal asked how to express causes. The later discussions with Claude and Gemini asked what it would take to rerun the calculation behind a sentence. A question can start anywhere. We want to follow an argument back to a source, run a model forward and ask which new observation would separate two explanations. Discovering another possibility can change the graph itself.

The [computation record](../src/computation.rs) is one attempt. A useful receipt could identify input bytes, units, program revision, environment, parameters and outputs. Record randomness and numerical tolerances when they matter. If the calculation is distributed, another researcher needs to know how the pieces were combined. The same input hash can hide a changed interpretation.

Salsa came up as a model for reusing computations. A result can depend on the absence of a matching record. Adding one can invalidate an old search even when none of its old hits changed. A related danger runs in the opposite direction. An edit to a catalogue can leave an ordering invariant. [Recalibration](../experiments/027-ash/) gives an example. The [supernova replay](../experiments/025-calibration/) shows how a row can change its status while its own brightness stays the same.

## What did the proof cover?

Keep the prose claim, its translation, the machine statement and the exact inputs distinct. Give the reader the proof, tool version and a command that checks it. A proved implication can survive the loss of evidence for its premise. The compiler cannot tell us which sense of a word a speaker intended. A passing regression test covers the cases it ran.

Start by asking which work we can reuse. WordNet came up for word senses, SUMO for concepts, and E and Vampire for proving statements. Lean is already in the [proof directory](../proof/). A useful test for any translation is to take a case on which two readings disagree and see whether both survive the trip. Keep the original tool and its assumptions visible. A single language for every discipline would be an extraordinary demand to put on contributors.

## How would we know it helped?

Give a fresh investigator the question and a change they haven't seen. Compare the graph with careful notes, a spreadsheet, a search or the original program. Count setup and correction time as well as the final lookup. Ask what each investigator missed, what they could safely skip and whether they found a new question. Keep a simple method that wins. [Prior work](../ideas/prior-art.md) is part of the comparison.
