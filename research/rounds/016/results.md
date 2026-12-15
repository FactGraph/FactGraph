# Same preview, opposite exit codes

15 December 2026. [Plan before the runs](README.md) · [Try the revised graph](../../project/#does-the-build-still-check-the-proof)

We put `0 = 1` into a copy of [one proof](../../../proof/Gaps.lean). Lean rejected it. Our published command `make proof-overlap` returned 2. Then we added one character to the Makefile. Lean gave the same error on the same line. **Make returned 0** and printed “ignored”.

We'd been thinking of saving time by comparing the commands Make would run. Even the dry run of the entire build showed exactly the same commands in both cases. The [GNU Make manual, section 5.5](https://www.gnu.org/s/make/manual/make.pdf) explains the leading minus sign. Make removes it before passing the line to the shell. Make itself decides what to do with the exit status.

## Which evidence survives?

We used the same directory for all four changes to [`b3051f8`](https://github.com/FactGraph/FactGraph/commit/b3051f8). Each row starts from the original files. Both previews are byte comparisons against the original. All four predictions held.

| Edit | `make -n proof-overlap` | `make -n verify` | Does the old proof match? |
| --- | --- | --- | --- |
| Add a comment above `serve` | Same | Same | Yes |
| Drop the study target from `verify` | Same | Changed | Yes |
| Ignore a failure in the Lean command | Same | Same | Yes |
| Append the false equality to the proof | Same | Same | No |

The first and third changes look alike by these checks. Reading `git diff` separates them immediately.

| Actual run of `make proof-overlap` | Exit | Seconds |
| --- | ---: | ---: |
| Original instructions and proof | 0 | 26.30 |
| Original instructions and false example | 2 | 15.04 |
| Ignore errors and keep the false example | 0 | 13.55 |

We used GNU Make 3.81 on a laptop. We reused the local Lean dependencies. Times include starting the commands and fetching cached files. The error stopped the shell before it reached the final proof in both altered runs. The only run of the parent target in this test was a dry run.

## What changes next time?

We [changed the graph](../../project/project.graph). A Makefile edit now sets aside both the evidence about the preview and the test of the exit status. The earlier results still apply to matching proof files and Lean inputs. A harmless comment costs us the two build checks too. Reading the change still takes judgement.

We tried the graph on the original files and all four copies. We also tried changing both the proof and the instructions. We had to restore both to recover the test of the build. Restoring just the proof recovered the argument about all the counts through 65. The [test](../../project/test_project.py) fails if we drop the exit observation or put the Makefile back among the mathematical premises. On our first attempt at the latter, we referred to a premise before declaring it. We fixed that and repeated the test with a valid graph.

We looked back afterwards. From [the last edit to the six proof and environment files](https://github.com/FactGraph/FactGraph/commit/bcd53246d2272faa2581ada4dddef2589e5ca88e) through `b3051f8`, the main line has **17 later commits touching the Makefile**. Every one kept the recipe text and named the study target under `verify`. We didn't pay for 17 extra builds. Several runs already had other reasons to repeat those proofs.

For a change like [the train proof](../015/cost.md), we'll read the change and keep the old mathematical evidence. We'll leave the checks on the new instructions open until there's evidence for them. If we only need the mathematics we can stop there. We spent 55 seconds running these three checks, more than the two earlier repetitions together. There's no measured saving yet.

## Repeat the failure

Use a disposable export of our own revision with [the Lean dependencies](../../../experiments/004-cyrus/) available. Here is the entire change to the proof.

```lean
example : (0 : Nat) = 1 := by decide
```

Append it on a new line in `proof/Gaps.lean`. From the root, save `make -n proof-overlap` and `make -n verify` to two files outside the tree. Run `make proof-overlap` and record its exit status. In the recipe for `proof-overlap` only, put a minus immediately after the tab at the start of [line 154](https://github.com/FactGraph/FactGraph/blob/b3051f8/Makefile#L154). Leave the spaces and backslash alone. Repeat the previews and the run. Compare the previews and the exit codes separately.

Use trusted files. Make can execute some commands even in a dry run. A test of one false equality tells us little about other possible mistakes. It doesn't establish that a successful build ran every check or that a theorem answers the question we meant to ask.
