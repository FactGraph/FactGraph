# Which checks should we pay to repeat?

06:41 UTC. [The last complete run](../../costs/#fifteenth-scored-run) on `f6448bf` took 404.742 seconds. The prediction is 405 seconds next time. For this change to the Lean proofs I would ordinarily have started the whole thing again.

## What could change the decision?

[The diff](https://github.com/FactGraph/FactGraph/compare/f6448bf...3135697) changes the verification command for the interview and the priority proof. It also adds two small stand-alone exercises. The Rust library, the experiment inputs and the public pages are unchanged. Our [project graph](../../project/) at `3135697` doesn't yet know about the interview. It *does* point to a cost we would miss by looking only at the name of the new result.

Run `python3 -B research/project/check_project.py` on this revision. The edit to `Makefile` sets aside two file matches from the study of brain scans. The statement about counts up to 65 still has a check from the examples. The claim about 6 through 53 loses its only route. The file list is conservative. I expect both study commands to be unchanged.

## Choice

Check the dry runs of `make verify` from the two revisions first. If they differ outside the intended proof commands, investigate before choosing a subset. Otherwise run `make proof-priority` and `make proof-overlap` on Linux. The first includes the new interview check. The second renews both records involving the makefile. Run the two exercises and the project tests as well. The laptop already tried the edits. Keep the previous run as evidence about the unchanged code.

I expect the two proof targets to finish in under 100 seconds on the warm machine. If they take over 200, re-examine why we are maintaining a separate record. We can't claim a fresh pass of the rest of the suite. We accept the risk of overlooking an implicit dependency. The choice is for these particular edits.
