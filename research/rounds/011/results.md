# A proof still passed after ties became wins

We edited a copy of the [interview proof](../../../proof/Interview.lean). If two baskets have the same value, the interviewer now hears that the first basket won. Lean still accepted the file. Even the list of axioms behind the main theorem stayed the same.

The theorem says something true about the new rule. In the proof, two answering systems eventually agree on each question. If we silently replace every tie with a win on **both** systems, they still agree. A reader who lets an interviewee answer “they're equal” needs the original statement.

## Two things a reader could use

Take H for relief and L for a moment of pleasure. The [note](../../../experiments/034-priority/interview.md) makes a promise precise.

* **Counts.** Each option lists a whole number of Hs and Ls. Suppose the interviewer says “absolute” at most 5% of the time whenever one H is worth any positive whole number of Ls. Then the interviewer also says “absolute” at most 5% of the time when H actually has absolute priority. This works at any percentage, even if some interviews never end.
* **Amounts.** The interviewer can ask about fractional amounts of any finite number of types. Compare according to one list of weights or use a second list to break ties. There is a bound on the two kinds of error and the risk of never finishing. For this statement the bound on false positives has to cover every strictly positive list of real weights.

We wrote the two statements [after choosing the edits](README.md). For both, [a reader can describe a run](../../../proof/InterviewRun.lean) by giving the interviewer a limited number of steps. If we get a verdict with some finite allowance, it counts. The allowance can differ on every run. Lean checks this against the original definition by induction.

[The counts proof](../../../proof/InterviewCounts.lean) works directly with two integers. It uses the probability argument from the original file. [The amounts proof](../../../proof/InterviewAmounts.lean) gives its own rule for ties. Before using the original result it checks that the two rules agree for every question. Each file rejects any axiom beyond `propext`, `Classical.choice` and `Quot.sound` in the proof of its conclusion.

## What survived a fresh check?

| Change on its own | Original file compiles | Verdict agrees | Counts | Amounts |
| --- | --- | --- | --- | --- |
| None | Yes | Yes | Yes | Yes |
| Treat a tie as a win in the real scoring rule | Yes | Yes | Yes | Failed on a tie |
| Reverse the final verdict label | Yes | No | Stopped | Stopped |
| Assume the lemma about eventual positivity | Yes | Yes | Yes | Extra axiom |
| Rename a local variable | Yes | Yes | Yes | Yes |

The counts proof has its own integer arithmetic. It needs neither the real scoring rule nor the lemma we replaced by an assumption. Both proofs need the same interpretation of a verdict. A failed check tells us to review that route. It doesn't disprove the mathematics.

The most economical check on these particular edits would have been a diff. The changes were tiny. Someone deciding whether to reuse a result after many edits has another option now. They can review the shorter statement they intend to use, then ask Lean to check it again. We still have to review the reader's statement and the correspondence to the article. A matching mistake in both accounts could survive. We chose the edits ourselves and saw them before writing the checks.

## Replay

Use `make proof-interview` at the repository root. To try the four changes on disposable copies, follow it with

```sh
cd experiments/004-cyrus
lake env python3 -B ../../research/rounds/011/edits.py
```

The program copies the four files into a fresh directory for each case. It requires the unedited proof and both applications to pass. For a failure it checks where compilation stopped and looks for the expected diagnostic. That makes the exercise sensitive to changes in Lean's error messages. Use the pinned compiler.

The five cases took about 48 seconds of Lean time on one laptop. On the unchanged files the first compilation took 9.36 seconds and the three extra checks took 7.36 seconds together. Subsequent runs started faster. This measures neither the cost of writing the tests nor the time a reader would spend on a diff.

We [repeated the exercise on Linux](cost.md#what-we-paid). [One promise with two proofs](common.md) lets you test the distinction in [the project graph](../../project/#two-reasons-to-doubt-an-interview). Set aside the counts file, then question the step on paper that uses real weights. Either change alone leaves a proof. Together they leave the conclusion open.
