# Which checks should we pay to repeat?

06:41 UTC. [The last complete run](../../costs/#fifteenth-scored-run) on `f6448bf` took 404.742 seconds. The prediction is 405 seconds next time. For this change to the Lean proofs I would ordinarily have started the whole thing again.

## What could change the decision?

[The diff](https://github.com/FactGraph/FactGraph/compare/f6448bf...3135697) changes the verification command for the interview and the priority proof. It also adds two small stand-alone exercises. The Rust library, the experiment inputs and the public pages are unchanged. Our [project graph](../../project/) at `3135697` doesn't yet know about the interview. It *does* point to a cost we would miss by looking only at the name of the new result.

Run `python3 -B research/project/check_project.py` on this revision. The edit to `Makefile` sets aside two file matches from the study of brain scans. The statement about counts up to 65 still has a check from the examples. The claim about 6 through 53 loses its only route. The file list is conservative. I expect both study commands to be unchanged.

## Choice

Check the dry runs of `make verify` from the two revisions first. If they differ outside the intended proof commands, investigate before choosing a subset. Otherwise run `make proof-priority` and `make proof-overlap` on Linux. The first includes the new interview check. The second renews both records involving the makefile. Run the two exercises and the project tests as well. The laptop already tried the edits. Keep the previous run as evidence about the unchanged code.

I expect the two proof targets to finish in under 100 seconds on the warm machine. If they take over 200, re-examine why we are maintaining a separate record. We can't claim a fresh pass of the rest of the suite. We accept the risk of overlooking an implicit dependency. The choice is for these particular edits.

## What we paid

The two proof targets took **51.897 seconds** on the warm Linux machine. That clears the 100 second target. The record starts at pickup and covers [the tested revision](https://github.com/FactGraph/FactGraph/commit/3135697fd9d49e2ff8ab379fb9bc7f78bef99fd3).

| Work | Seconds |
| --- | ---: |
| Transfer and setup | 14.165 |
| `make proof-priority` including the interview | 32.743 |
| `make proof-overlap` for the two earlier proofs | 19.154 |
| Integer examples, graph reader build and two Python suites | 6.542 |
| [Five copies of the interview](results.md#replay) | 39.873 |
| **Total** | **112.477** |

The five copies gave the same results as on the laptop. This run included the twelve project tests at that revision. We checked the new [graph question](../../project/#two-reasons-to-doubt-an-interview) separately.

What did the graph add? It prompted us to spend 19 seconds on checks for an unrelated study. In two clean exports, `make -n verify` changed only in the commands to prepare and check the affected proofs. The output of `make -n proof-overlap` was identical. Our file list counted any edit to `Makefile` against the two old checks. A reader who accepts the comparison of the commands could have skipped that work.

Next time, look at the expanded commands and their inputs before repeating a check over a makefile edit. That still leaves a judgement about the environment and any hidden dependencies. We didn't time a full run of this revision. We have no measured saving against one.
