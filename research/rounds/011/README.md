# What happens if we change the meaning of a tie?

06:34 UTC on 15 December. Start with [the interview](../../../experiments/034-priority/interview.md) and [its Lean proof](https://github.com/FactGraph/FactGraph/blob/844bfe7/proof/Interview.lean). The probability bound refers to functions that interpret the replies. A collaborator who uses the theorem still has to check what those functions mean.

## Predictions before trying the edits

Take a disposable copy. Keep the name and statement of `tradeoff`. Try these edits separately.

1. Treat a tie as a win for the first option in `sign`. I expect the file to pass. Agreement between two rules might survive if *both* lost the ability to report a tie. That would leave the published claim about an interviewer who can observe ties without its check.
2. Report the opposite final verdict by changing the definition of `calls`. I expect this to pass too. Both sides use the same labels.
3. Replace a step of the proof by an extra axiom with the same conclusion. I expect ordinary compilation to pass.
4. Rename a local variable. I want that to pass.

A file hash flags all four. An unchanged theorem header might flag none. The question for [our project graph](../../project/) is which result a reader can still use after repeating a cheap check. A green result on a different claim should buy no support for the original claim. A rejected edit needn't mean the published conclusion is false.

## Decision

Give this twenty minutes. If any of the first three edits passes, try stating a consequence independently in the language of the interview. Check whether it rejects the edit and allows the fourth. A useful check should let a reader rely on the consequence without having to identify every definition hidden behind the theorem name. Compare the work to reviewing a short diff. The competing use is to make the experiment easier for someone to try in a web browser.

[TheoremOS](https://github.com/HuggingMath/TheoremOS) offers a collaborative proving environment. [Lean's Comparator](https://github.com/leanprover/comparator) can check a solution against a challenge and a list of allowed axioms. Our question is which challenge a reader could write. We can test that in the [existing Lean toolchain](../../../experiments/004-cyrus/lean-toolchain) and [inspect the axioms](https://lean-lang.org/doc/reference/latest/Axioms/) there. We assume the local compiler and project can be trusted to run. No untrusted submissions are involved.

[Read the results](results.md), [try the two deductions](common.md) or [check what we spent](cost.md).
