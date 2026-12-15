# What replaced 144 in the first proof?

16 December 2026 · [The 92 arrows](../positive-k-bases/) · [The team bound](README.md) · [Lean](lean/Threefold.lean)

In nine dimensions, how many arrows could each be indispensable if every direction needs three positive dot products? The first paper gave an example with **92** arrows and a ceiling of **171**. Reading the later proof about teams gives a lower ceiling of **119**. We still don’t know whether 93 is possible.

## Keep the tilt

For each arrow choose a nonzero direction in which removing it would spoil the guarantee. Exactly three arrows score above zero there, including the chosen one. Call that direction the arrow’s witness. Count one witness per arrow even if two arrows use the same direction.

[Page 6 of the first paper](../positive-k-bases/paper.pdf#page=6) gives a way to score the witnesses so that every score is negative or zero. At most 54 are zero. Tilt the scoring direction slightly one way or the other so that the negative scores stay negative and each zero turns negative for exactly one tilt. One tilt leaves at most 27 witnesses outside the negative side. Set their arrows aside **for the count**. We still use all the arrows to test directions.

## Change the count on the open side

Scale each direction with a negative score until it scores $-1$. These directions now lie in an eight-dimensional affine plane. Multiplying by a positive number preserves every sign. For each arrow mark where the arrow scores above zero on this slice. Call a set of arrows a team if their marks together cover the slice.

1. After any two arrows disappear, at least one hit remains at every point. Some team survives. By Helly’s theorem we can take a team of at most nine arrows. Apply it to the closed complements of the marks in eight dimensions.
2. Start with all teams of at most nine arrows. Drop whole teams until dropping another would break that guarantee. For each remaining team there are two arrows whose absence stops every other team and leaves this one intact. One absence cannot do that. If it could, removing one more arrow from this team would stop them all.
3. Every arrow with a witness on this slice belongs to a remaining team. Erase the other two hits at its witness. A team still covers the slice, and only this arrow can cover that point.
4. The [team bound in Theorem 3](paper.pdf#page=3) applies to teams of at most nine with these pairs of absences. In the notation of the paper, $N=9+2=11$, $s=\lfloor 11/3\rfloor=3$ and $p=8$. Their union therefore has at most $8+3\binom{8}{2}=92$ arrows.

The old estimate for this part was 144. Replacing it gives $92+27=119$. The two occurrences of 92 play different roles. One is a construction on the whole sphere. The other bounds what can be needed on a slice. An arrow whose chosen witness is outside the slice might still occur in a team. We did not prove that the extra 27 places are necessary.

## Recheck

The argument also gives $W(n+2)+3n$ in dimension $n$, where $W$ is the [exact pair bound](lean/Arithmetic.lean). If no witness is on the chosen open side, the outside count alone suffices. To check [`Two.three_hits` and `Two.nine_strict`](lean/Threefold.lean) from the repository root, run

```sh
make proof-two-deletions
```

The proof uses [`split_ties`](../positive-k-bases/lean/Hemisphere.lean), [`select_edges_in`](../set-pairs/lean/Selection.lean) and [`Two.pairs`](lean/Every.lean). [TwoAudit](lean/TwoAudit.lean) checks which axioms the two new statements use. Changing 119 to 118 at the last step makes the check fail. That tests the arithmetic of this argument. It leaves room for a better one.
