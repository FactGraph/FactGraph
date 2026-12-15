# Which answer survived?

15 December 2026 UTC · [Question and forecast](README.md) · [The bound](bound.md) · [An example with 35 checks](stress.md)

A roll call and four statements support [one claim in this graph](../../../experiments/019-paragraph/record.graph). Keep the roll and just three of the statements. Anyone who sets aside at most two premises gets the right verdict. If they set aside the roll, the claim loses support either way. Otherwise at least one of the three statements survives.

Which statement should disappear? A pass through the list drops Iran. Start at the other end and it drops Belarus. **Neither calculation says which statement a reader ought to see.** Take away the three we kept and the original claim still has support. Our shorter list has none.

This was the **only argument out of 138** we could drop while keeping every verdict through two withdrawals. We'd keep the full reader. A [follow-up](one-more.md) found a shorter way to show the shared roll that kept all four statements. It also found an existing reader method that answers the question without listing every argument.

## The test

We used the [14 input files](graphs.sha256) in our plan. Thirteen are complete graphs. The [reports template](../../../experiments/007-reports/reports.graph) needs a choice of where the reports came from. We filled it four ways using [its own replay](../../../experiments/007-reports/replay.py). The four views are alternatives. We report them separately below.

We took the minimal arguments active in each starting view. An argument is a set of named observations and assumptions. Losing one premise disables every argument that uses it. A claim can have support on its side, on the opposing side, on both or on neither. The answers are **supported, refuted, contested** and **open**, respectively. We shortened the list on each side separately. We counted each claim’s own list just once.

| Across the 13 complete graphs | Original | Allow one withdrawal | Allow two |
|---|---:|---:|---:|
| Claims | 129 | 129 | 129 |
| Claims without an active argument of their own | 26 | 26 | 26 |
| Arguments | 138 | 128 | 137 |
| Distinct premises, counted once per list | 427 | 419 | 426 |
| Lists that became shorter | | 8 | 1 |
| Lists where reversing the pruning order kept different arguments | | 7 | 1 |
| Claims that can give a wrong answer **one withdrawal later** | | 9 | 1 |

We had predicted a saving at one and less than a tenth saved at two. We tried deleting one argument at a time, then repeated the search in reverse. Both orders gave the shortest possible lengths here. We checked every candidate of smaller size. The choices in the table are from the forward pass. Lists had at most four arguments to start with. [A four-argument example](bound.md#can-a-greedy-pass-miss-the-shortest-list) shows why this agreement can fail.

The four versions of the template had six claims each. The copy, clock and separate-source versions each had four active arguments. The version with unknown provenance had two. None could lose an argument under either rule.

We wrote each shorter version to a temporary file and compared it with the original using [FactGraph](../../../src/support/withdrawals.rs). Every active premise remained available to withdraw, even if no remaining argument used it. There were 306 comparisons across both budgets and all 17 inputs. Each checked for differences at **any** number of withdrawals. We also enumerated the small withdrawals directly. No verdict changed inside its budget.

## Why nine wrong answers from eight changes?

In [the van example](../../../docs/try/depot.graph) three papers repeat one guard's account. Two papers suffice if you can withdraw only one premise. Give up the assumption that the guard identified the right van and all three arguments for early arrival fail. The gate log and the clock setting still support late arrival.

Now keep the assumption but withdraw both retained reports. With the third report still in the original, the two arrival claims remain contested. In the shorter version the claim of early arrival is refuted and late arrival becomes supported. **The unchanged list for late arrival gives a changed verdict** because we shortened the opposing list. The three changes here include the separate claim about what the guard said.

[The nine invented train replies](../../../experiments/035-rail/tolerance.md) pose a different trap. Three of six contradictions preserve every verdict through two withdrawals. They still use all nine replies. All nine minimum repairs survive. But the shorter version accepts **seven extra triples** as minimal repairs. For example, remove replies 4, 6 and 8. The omitted contradiction using 1, 2, 3 and 5 is still there. Anyone asking for *all* the ways to repair a record needs more than the answer we preserved.

## Does this save time?

We timed Python 3.14.7 on one Mac. The tests below use the same sets of names for all three methods. Each claim gets every allowed withdrawal among premises mentioned on either side, including no withdrawal. Other active premises cannot affect either side. We computed both sides every time. Timings are medians of nine batches of 50 passes, in milliseconds per pass. They exclude reading the graphs.

| One pass over the 13 graphs | At most one | At most two |
|---|---:|---:|
| Status questions | 574 | 1,648 |
| Prepare shorter lists | 0.076 | 0.123 |
| Prepare lists of minimal withdrawals | 0.019 | 0.044 |
| Check both orders and search for shortest lists | 1.169 | 2.055 |
| Answer using original arguments | 0.055 | 0.161 |
| Answer using shorter arguments | 0.055 | 0.159 |
| Answer using minimal withdrawals | 0.051 | 0.140 |

The result fits within a fraction of a millisecond either way. Small differences can change with the machine and the run. The Rust comparisons took 1.02 seconds altogether, including writing the files and launching a new process per claim. That checks our reduction against the actual reader. It does not measure the cost of answering a question in an open browser.

For one withdrawal, store whether the claim has any support and the names common to every argument. For two, also store each pair that kills support when neither member can do it alone. Each such pair must meet the first argument. Pick a member there, drop all arguments it disables and look for a name common to the rest. [The code](check.py) checks this shortcut against direct answers before timing it. The shortcut cannot tell a reader *why* a surviving argument works.

Videos pointed out that these timings start with the arguments in hand. [We timed the reader directly](one-more.md#a-smaller-test-using-the-existing-reader) on an invented example too.

A claim with many possible proofs could behave very differently. In [a case we chose after seeing these results](stress.md), eight examples cover over 34 billion possibilities for this narrow question. Two names turning out to denote the same source can break that guarantee. Keep the underlying graph.

## Repeat the check

From the repository root at this revision, run

```sh
cargo build --locked --release --example rehearsal_graph
python3 -B research/rounds/027/check.py --detail --time
python3 -B research/rounds/027/stress.py
```

If Cargo writes elsewhere, set `FACTGRAPH_REHEARSAL_GRAPH` to the built executable. A minus in the detailed report marks an argument removed from this trial. All source files stay intact. The [Lean proof](Pruning.lean) concerns sets of premises. It does not check the parser, the timing or the truth of a report.
