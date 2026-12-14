# Four missing files

Two fictional archives each offer twelve ways to check the same calculation. Each check needs three files. Each file serves three checks. An archivist will tell you how many files any two checks have in common.

You can ask about **all 66 pairs** and get the same answers for both archives. Yet losing four files can stop every check in one archive. In the other, at least one check will still work.

Open [index.html](index.html) from your checkout to try it. A failed check here means you can’t run it. The result of the original calculation could still be right.

## Where the files go

| Check | Archive X | Archive Y |
| ---: | :--- | :--- |
| 1 | A B H | A B H |
| 2 | A C I | A C I |
| 3 | **A D J** | **B C J** |
| 4 | **B C E** | **A D E** |
| 5 | B D F | B D F |
| 6 | C D G | C D G |
| 7 | E H I | E H I |
| 8 | E K L | E K L |
| 9 | F H K | F H K |
| 10 | F J L | F J L |
| 11 | G I L | G I L |
| 12 | G J K | G J K |

The first three checks in X all use A. In Y the first and second share A, the first and third share B, and the second and third share C. Even the largest number of checks with no files in common is the same. Checks 3, 4, 9 and 11 use all twelve files exactly once in either archive.

In X, remove **A, E, F and G**. You’ve hit every check. In Y, check 3 survives. Could a different set of four stop all of Y?

Four missing files must each stop three different checks to reach twelve. You can choose at most one of A, B, C and D since each pair hits a check in common. You need at least one of them. Otherwise you need six files just for the first six checks. Now the other three choices are forced.

| Choose in Y | First six checks still working | Other files required | Check hit twice |
| --- | --- | --- | --- |
| A | 3, 5, 6 | J, F, G | 10 |
| B | 2, 4, 6 | I, E, G | 7 |
| C | 1, 4, 5 | H, E, F | 7 |
| D | 1, 2, 3 | H, I, J | 7 |

Every choice wastes at least one hit. So it takes five files in Y. Removing B as well as A, E, F and G works.

## What should we ask the archivist?

Ask **whether checks 1, 2 and 3 all use a single common file**. A yes means four missing files could stop all the checks. A no means four can’t do it.

How do we know there isn’t a third archive somewhere that would make this advice wrong?

Start with just the pair counts above and the fact that each check uses exactly three distinct files. The [reconstruction](reconstruct.py) finds only two layouts up to renaming the files. We don’t even have to specify how many files there are. We ignore unused files.

1. A file corresponds to a group of checks. Every pair in the group must share a file. List every such group, including groups of one.
2. For each check, choose three groups containing it. Together they must account for every reported overlap. When the archivist reports exact counts, each neighbour must appear exactly once across the groups for this example.
3. Join choices only if every check in a group gives that group the same multiplicity. Two different files may serve the same group. Assign one file to each occurrence of each group.

Any actual layout supplies one of those choices at every step. Conversely each completed assignment gives a layout with the requested overlaps.

What if the archivist only said whether a pair shares *anything*? Each check still needs three distinct files. We can now have two files in common where we assumed one. Two [additional layouts](layouts.json) fit. The question about 1, 2 and 3 still works. Asking about 1, 2 and 4 no longer does. We tried all 220 triples. Eight settle the four-file question under exact counts. Only three work with yes or no answers about pairs.

If the number of files per check is unknown, the answer changes again. Give checks 1, 2 and 3 a single shared file. For each of the other 33 overlapping pairs, supply a separate file used only by that pair. All 66 pair counts match X. The three checks still share a file. But the four busiest files together can reach at most nine checks.

## Which archive is more likely to lose every check?

That depends on how files fail. Give each file an independent one-half chance of failing. We picked a half to make all 4,096 failure sets equally likely. In X, 1,274 sets stop every check. In Y, 1,270 do.

Now improve just file F in both archives. Assume the failures remain mutually independent. The other eleven files have 2,048 equally likely patterns.

| Patterns that stop all checks | X | Y |
| --- | ---: | ---: |
| F works | 459 | 460 |
| F fails | 815 | 810 |

If F fails with probability *q*, the difference in the chance of losing every check is

```text
X minus Y = ((459 - 460)(1 - q) + (815 - 810)q) / 2048
          = (6q - 1) / 2048.
```

At *q* = 1/8, **X is slightly safer** by this measure. The difference is only 1/8192. Y still survives any four failures. Both archives improved.

Even the full joint distribution of success and failure for each pair of checks is identical across X and Y in both probability models. A pair survives together when every file in its union survives. Each pair needs the same number of files in either archive. Its union includes F in both or neither. That fixes the chance both survive. The individual survival probabilities fix the other three entries in the pair’s table.

The choice of F matters. Files E through L serve the same checks in both archives. Improve A instead and 16 pair tables change between archives. Even when every pair matches, triples can tell the two apart. To run checks 1, 2 and 3 together you need seven files in X and six in Y.

These numbers describe the invented failures. No independence assumption is needed to count the files that can stop all checks.

## Do the same totals mean we can run the same checks?

The two extra layouts U and V stop working equally often for each number of missing files. Yet in [228 particular outages](changes.md), one version still has a way to check the calculation and the other has none.

## How to check the result

From the repository root, using the default Cargo target directory, run

```sh
cargo run --locked --release --example shared
python3 -B experiments/016-shared/reconstruct.py
python3 -B -m unittest discover -s experiments/016-shared
```

The [Rust example](../../examples/shared.rs) builds a support graph for each layout. Its cuts give minimal sets of missing files. It withholds probabilities until the independence assumption is granted. It tries each triple as a single question in the [planner](../../src/questions.rs). We assume the archivist can answer truthfully. The planner works on the supplied layouts. The completeness argument comes from the reconstruction.

The [tests](test_shared.py) try all 4,096 file subsets per layout and check the graph’s cuts against them. They also compare reconstruction against a separate enumeration of all 862 layouts for four checks with three files apiece, up to renaming the files.

## Can the list itself be checked?

Suppose a program lists 82 ways to stop every check in X. You could check all 82 by hand and still miss an 83rd. A [Lean proof](../../proof/Cuts.lean) lets us check the actual list against the file requirements without trusting how the program found it.

Run `make proof-cuts` with the Lean toolchain pinned in [004-cyrus](../004-cyrus/lean-toolchain). The [bridge](prove.py) reads the paths from [layouts.json](layouts.json) and the proposed cuts from the compiled Rust example. Run `python3 -B experiments/016-shared/prove.py --emit` to inspect the exact statements and data.

The checker splits on whether each file is available. For **every** set of missing files, losing all checks is equivalent to that set containing a listed cut. In each listed cut, restoring any one member saves a check. Together these establish that the list contains exactly the inclusion-minimal cuts. Lean also checks the smallest number of files needed in each layout. Only one of the 82 cuts for X is as small as four. In Y the smallest cuts have five files. There are twenty of those.

Four damaged lists have to fail. The test removes a cut, shortens one, adds a redundant superset and substitutes Y’s answer for X’s. Reversing the order of the cuts still has to pass.

The proof concerns loss of files. A check that runs and gives a wrong answer is outside its scope. We haven’t proved the probability calculations, the completeness of the layout list or the Rust implementation in Lean. If a thirteenth way of checking the calculation went unrecorded, the certificate for the twelve would say nothing about it.

The mathematical convention in the proof counts an empty set of failures as the unique minimal cut when there were no checks to begin with. The graph reports no cuts for an unsupported claim. Every layout here has twelve checks, so this difference doesn’t affect the comparison.

## Related work

Preserving pair counts while exchanging four triples is a [Pasch trade](https://oro.open.ac.uk/46953/1/46953.pdf#page=2). Read the first four files as groups of checks to see the trade. For the broader problem of recovering groups from pair counts, see [LaRock and Lambiotte on the non-uniqueness of co-occurrence matrices](https://arxiv.org/abs/2506.01479).
