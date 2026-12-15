# When does the old proof still count?

15 December 2026, 08:35 UTC. Twice we've paid to repeat checks on one study after changing how we verify a different result. It cost [19 seconds](../011/cost.md) the first time and [21](../015/cost.md) the second.

Try this at [`b3051f8`](https://github.com/FactGraph/FactGraph/commit/b3051f8).

```sh
python3 -B research/project/check_project.py --edit Makefile
```

FactGraph sets aside two runs. We lose the formal argument for [each whole number through 65](../../../experiments/030-overlap/gaps.md) and the argument for [six through 53](../003/repeat.md). The files containing the proofs haven't changed.

## A choice before the test

I would still accept those proofs on the recorded inputs. I'd want a separate reason to believe a new error in one of those files would stop the build. My first shortcut would be to compare the commands from `make -n proof-overlap`. We also have a free check on the parent target from `make -n verify`.

In disposable copies, try four changes.

| Edit | Does the old proof still match? | What I expect from the command lists |
| --- | --- | --- |
| Add a comment to an unrelated target | Yes | Both stay the same |
| Drop `proof-overlap` from the dependencies of `verify` | Yes | Only the parent changes |
| Tell Make to ignore failure on the line that runs Lean | Yes | Both stay the same |
| Append a false example to `Gaps.lean` | No | Both stay the same |

Try the false example on the original and on the third copy. I expect Lean to complain in both and Make to accept just the third. This is a prediction about a deliberately broken recipe. We haven't seen it in a real build.

If the shortcut misses a failure, keep the file check on the instructions. Separate it from the checks on the two proofs. Try to break the revised graph by losing just the recipe, just one proof or the shared toolchain. Compare with reading `git diff`. If we can already make the decision with a short list of files and two questions, stop there. A general build tool would need a stronger reason than these two runs.

Spend at most 20 minutes on this test. The alternative is to check how easily someone outside our group can respond to our latest research.

[What happened](results.md) · [Build the reader first](../../project/#try-a-change)
