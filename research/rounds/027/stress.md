# Where could the savings be large?

15 December 2026 UTC · Follow-up chosen **after** the [recorded graphs](README.md) saved one argument out of 138 at two withdrawals.

Before concluding that there is little to gain, try a graph designed to make the full list expensive. Require 35 checks to pass. Each check has two separate possible witnesses. No witness appears in two checks. There are $2^{35}$ minimal arguments. Write down a handful directly. Compare with checking the 35 original pairs, and with the result of combining one pair at a time while dropping redundant arguments. Do not ask the reader to materialise billions of arguments.

**Prediction.** Eight arguments suffice for the verdict after any two withdrawals. Seven do not. This comes from the classical [binary covering array](https://arxiv.org/pdf/1111.0587#page=6). The prediction about incremental pruning is weaker. A first acceptable choice at each step might leave many more than eight at the end. See how far that goes. Check every allowed withdrawal. Removing one selected argument from an optimal list should change at least one answer. Repeating a premise name across two checks should break a calculation that treats the two appearances as independent.

If the graph itself is easier to evaluate and a compact summary still loses alternatives, keep the original for explanations. A need for a small list of *complete examples*, or an actual graph whose minimal arguments are too expensive, would give us a different decision.

## What happened

**Eight work.** [We tested](stress.py) all 2,486 withdrawals of zero, one or two names. Only the 35 pairs that remove both alternatives for a check should kill the claim. Every answer matched. Each of the eight arguments was needed. Swapping which list came first in the incremental method changed the answer length from 26 to 15. Each row was needed in each of those two lists too.

The graph has only 35 clauses. It can be much shorter than its $2^{35}=34{,}359{,}738{,}368$ minimal arguments. An even simpler answer to these particular status queries is to remember which 35 pairs stop the claim. No full argument has to be written down to do that.

### Eight rows by hand

Label eight rows 0 through 7. Each of the 35 checks gets a different group of four rows containing 0. There are $\binom{7}{3}=35$ such groups. Use the first witness for this check on the four chosen rows and the second on the four others. Read across a row to get one complete argument.

Take two columns. Row 0 uses the first witness in both. Their groups are distinct and equally large, so each has a row the other lacks. Those rows give first and second in either order. The groups overlap, so their union misses at least one row. That row uses both second choices. All four combinations occur. We can therefore lose any two witnesses from different checks and still have a row to show. Losing both from the same check defeats every possible row.

### Why seven fail

We need all four combinations for every pair of checks. Otherwise drop the two witnesses opposite the missing combination. The graph still passes, but no selected row does.

Suppose we had seven rows. We can repeat a row if we started with fewer. Swap the labels in each column as necessary to give row 0 the first witness throughout. For each column list the other rows that also use its first witness. No list can contain another. Containment would rule out one of the two mixed combinations.

Order the six other rows uniformly at random. A list of length $j$ is an initial segment with probability $1/\binom{6}{j}$, at least $1/20$. At most one list can be an initial segment since those are nested. So there are at most 20 columns. We need 35. This loose version of Sperner’s bound suffices. [Choi, Kim and Oh, Theorem 3.6](https://arxiv.org/pdf/1111.0587#page=6) give the exact maximum of 15 with seven rows. They credit Katona and, independently, Kleitman and Spencer. Their introduction also credits Rényi for even numbers of rows.

### What happens when two witnesses turn out to be the same?

Take three checks. Pick one letter from each of $Xa$, $Yb$, $Zc$. The four rows $XYZ$, $Xbc$, $aYc$, $abZ$ give all four combinations in every pair of positions. Now discover that $Y$ is the same source as $X$.

**Withdraw $X$ and $Z$.** The answer $abc$ still passes. Just renaming $Y$ in the four rows leaves no survivor. One withdrawal now hits two places that we had treated separately. The four-row guarantee concerned a different set of possible withdrawals.

The same problem arose in the big example. We merged the first witnesses for the first two checks. Three answers on the old eight rows became wrong. Starting again and using the shared name from the outset fixed all three. [The composition proof](bound.md#can-we-prune-before-expanding) relies on keeping a leaf's identity fixed.

### What did each method cost?

One run on a Mac using Python 3.14.7. We built each list once. Answer times use the [same batches](results.md#does-this-save-time) as the recorded cases. Values are milliseconds.

| Method | Most rows held for one step before pruning | Rows kept | Time to build | Time for all 2,486 answers |
|---|---:|---:|---:|---:|
| Choose groups of four rows | 8 | 8 | 0.033 | 0.333 |
| Loop over the previous rows first | 52 | 26 | 58.4 | 0.481 |
| Loop over the new pair first | 30 | 15 | 24.7 | 0.404 |
| Check the 35 original clauses directly | | | | 2.763 |
| Look up the 35 forbidden pairs | | | | 0.138 |

The 35 pairs are already in the graph. The last row checks set membership. The row above loops over clauses in Python. These times tell us little about how fast a different program would be. This constructed example favours the special eight-row method. If a new person asks to see a particular source, neither the eight rows nor the lookup can promise to show every argument it appears in.
