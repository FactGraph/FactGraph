# Which outages changed?

An archive has twelve checks. Each needs three files. An editor changes two checks. Before and after the edit, exactly **1,333 of the 4,096 possible outages** leave us unable to run any check.

The editor tries a finer test. Take all the ways to lose four files. How many stop every check? The answer is two in both versions. Repeat for every number of missing files from zero to twelve. The totals always match.

Yet on **228 particular outages** the answer changes.

## One of the 228

Here are the two edits in [layouts U and V](layouts.json). The same letter means the same file in both versions.

| Check | Before (U) | After (V) |
| --- | --- | --- |
| 9 | **C** J K | **D** J K |
| 11 | **D** I L | **C** I L |

Lose **B, D, E and K**. In U nothing runs. In V check 11 runs on **C, I and L**. You can lose any of the five files we haven't named and the answer still differs. Lose C as well and both versions fail.

This explains why a list of files to remove is only half an answer. We also need to know which files to keep.

| Take away | Keep | Where can we run a check? |
| --- | --- | --- |
| B D E K | C I L | V only |
| B C F K | D I L | U only |

These are the two smallest cases that distinguish U from V. Each row stands for 32 outages. Larger cases can overlap, so counting rows or adding their sizes won't tell you how many outages changed.

## Why the totals match

In U exchange the names C and D. Also exchange E and F. Reorder the checks and you get V. The exchange pairs every outage in U with an outage of the **same size** in V that gives the same answer. It needn't be the **same outage**. A real archive might have lost B, D, E and K. Its owners can't exchange D for C just because that preserves a count.

We could have given every file the same failure probability and assumed independence. Then the archives would have exactly the same chance of losing every check at any value of that probability. The counts themselves require no probabilities.

| Versions | Only the first stops | Only the second stops | Outages that differ | Minimal cases |
| --- | ---: | ---: | ---: | ---: |
| U and V | 114 | 114 | 228 | 34 |
| [X and Y](README.md) | 111 | 107 | 218 | 38 |

## How to find the cases

For each check we want to save in V, reserve its files. Cross them off every check in U. If we cross off a whole check we can't stop U while saving that check in V. Otherwise find every minimal set of files that hits all the remaining rows of U. Then exchange U and V.

Why does this cover everything? Suppose U stops and V still works. Some check survives in V. The actual outage misses that check and hits all of U. Drop losses one at a time while U still fails. What's left gives us a row of the answer. We can add any losses back as long as we leave the saved check alone.

For a claim we do this twice. We test support for the claim and support for its opposite separately. Together those two answers distinguish **Supported**, **Refuted**, **Contested** and **Open**. The cases are minimal for one side and direction. The exact status can still change as we remove other evidence.

## Try two versions

From the repository root, run

```sh
cargo build --locked --release --example shared --example rehearsal_graph
target/release/examples/shared --withdrawals
python3 -B -m unittest discover -s experiments/016-shared
make proof-cuts
```

The [Python check](test_shared.py) tries every outage. [Lean](../../proof/Withdrawals.lean) checks the 72 cases in the Rust output against the files in [the four layouts](layouts.json). It pairs independently [certified cuts](../../proof/Cuts.lean) with intact checks. It proves the lists cover exactly the differences and contain every minimal pair of instructions. Removing even one instruction from a pair loses its guarantee. The proof starts with the lists of files. It doesn't verify how the [Rust library](../../src/support/withdrawals.rs) turns arbitrary rules into those lists.

To compare two [graph files](../../examples/rehearsal_graph.rs), use

```sh
target/release/examples/rehearsal_graph before.graph --compare after.graph 'claim' \
  --grant 'assumption' --vary 'assumption' --vary 'observation' --json
```

* Choose a claim whose meaning has stayed the same. Its opposite and the premises you vary also need the same names and meanings. Matching names alone can't establish that. In [the COP31 example](../018-antalya/response/#did-the-correction-change-the-answer) the question itself changed. We had to reconstruct the disputed rule before comparing it.
* In this mode only `--grant` grants an assumption. Every observation starts present. Repeat `--vary` for the premises you may withdraw. Each must stand in both versions. With no `--vary` the comparison asks only about the starting status.
* Other premises stay fixed in their respective versions. A new observation starts present in the new graph. A new assumption stays ungranted. The report lists fixed premises from the grounded supports, including those that have been withheld. An empty `keep` can still depend on the premises in `fixed_witness`.

An empty `differences` list says the versions give the same status after every allowed combination of withdrawals. A conflict, a source or a probability could still have changed. As in `Graph::check`, an active conflict doesn't cancel a proof. No comparison here tells us which rule is right.

The number of supports, ways to stop them and pairs of instructions can each grow exponentially. If both versions need the same minimal sets of the selected premises, we can skip the search for cuts.
