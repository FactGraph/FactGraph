# The one possible gap

Do the [endpoints](proof.md) tell us every possible answer? For the first two rules, yes. For the third there is one exception.

## Result

Start with a nonempty rectangular table. Every count is an integer from zero to *N* and refers to the same group of *N* people. The table tells us the number of people with a hit in each cell. Nothing else constrains the assignments.

* **Same.** A person has a hit in every cell of some row.
* **Varying.** A person has at least one hit in every column.
* **Extra.** A person has a hit in every column and a miss in every row.

For each rule, every integer between its minimum and maximum is attainable, with this possible exception for *extra*.

**The only possible gap is N − 1 when N is attainable.** To decide whether it occurs, cross out every row containing a zero and every column containing an N. Make those decisions on the original table. A gap occurs exactly when the remaining table is two by two of the following form and the two surviving rows and columns have the borders shown.

| | First column | Second column | Every other column |
| --- | ---: | ---: | ---: |
| First row | a | N − a | N |
| Second row | N − a | a | N |
| Every other row | 0 | 0 | anything |

Here 0 < a < N. The two rows and the two columns can be anywhere. The borders matter. A cell in a crossed-out column can still affect a row that survives.

With zero or one person there can’t be an interior gap. The two-person example with four ones has this form. So do two rows with counts (1, 2, 3) and (2, 1, 3) for three people. The possible extra counts there are 0, 1 and 3.

## Why this pattern forces a gap

The border cells already supply a miss in each other row and a hit in each other column. To qualify, a person needs one hit in each of the two remaining columns and one miss in each of the two remaining rows. Only the four cells of the square can supply them. The person's hits must form one diagonal.

Give one diagonal to *a* people and the other to the rest. All qualify. If all but one qualify, they use up exactly N − 1 hits in each row and each column of the square. The remaining person must also have one hit in each row and column, so they too qualify. Exactly N − 1 is impossible. Exchanging one cell between two people on opposite diagonals leaves N − 2 qualified. This really is an interior gap.

## Why no other number can go missing

We use the same move as in the [library puzzle](https://factgraph.org/overlap/). Choose one cell and move a hit from one person to another who misses there. This preserves the counts. We can get from any assignment to any other by fixing one cell at a time.

A move changes at most two people's status. Under *same* or *varying*, the person losing a hit cannot start qualifying and the person gaining it cannot stop. A path between the endpoints therefore reaches every count.

For *extra*, think of one mark per person per cell. A hit puts the mark on the column. A miss puts it on the row. Call rows and columns **lines**. Someone qualifies if they have a mark on every line. A move exchanges which of two lines gets the mark for each of two people. A person can stop qualifying only by giving up their last mark on a line.

Take a path from the maximum to the minimum. If it skips a number on the way down, some move makes two people, A and B, stop qualifying. Just before the move both have their only mark on one line in that cell. They are protecting opposite lines.

### When someone already fails

Suppose C already fails on line L. Our aim is to make one more person fail.

* If the cell misses L entirely, C has the opposite mark to either A or B. Exchange with that person. They fail and C still fails on L.
* Otherwise let A protect L and B protect the other line M. A has a mark on M in a different cell. This second cell cannot touch L, since two distinct lines share at most one cell. B's only mark on M was in the original cell.

Try exchanging A and B in the second cell. If one fails, we are done. If both fail, use the first case with C at that second cell, starting again before the exchange. If neither fails, exchange the original cell too. A loses the last mark on L. B keeps the new mark on M.

So any skipped number has another way to reach it unless everyone qualified before the move. This leaves only N − 1 to check.

### When everyone qualifies

Assume N is attainable but N − 1 is an interior gap. A line is **protected** if some cell always gives its mark to that line. These are the rows containing a zero and the columns containing an N. A cell is **mixed** if its count is strictly between zero and N.

We claim that every unprotected line receives exactly N marks in total. We will also need that any mixed cell touching such a line has the same property at the other end.

1. **Get down to one mark.** Start with everyone qualifying. On an unprotected line pick a person. While they have more than one mark there, pass one to someone who lacks it in that cell. Every mark there comes from a mixed cell, so a recipient exists. The donor still qualifies. The recipient must too, since otherwise we have N − 1. Continue until the person has exactly one mark there.
2. **Look at that cell.** Exchange that mark with any person whose mark in this cell is on the other line. Both must fail, since losing just one person is impossible. Thus every person on the other side depends on this cell for their only mark there. Start over and pair one of them with each person on the first side. The same reasoning applies. Everyone has just one mark on whichever of the two lines this cell gives them.
3. **Rule out a second mark on either line.** Call the lines L and M. Suppose someone Q has two or more marks on L. By step 2 their mark in this cell is on M and is their only mark on M. Choose P whose mark here is on L. Move one of Q's marks on L to P using a different cell. P has no mark on L there. This other cell cannot also touch M, so Q keeps the only mark on M. Q still qualifies. If P fails we have N − 1. Otherwise exchange the original cell as well. Now Q loses the last mark on M while P keeps the new one on L. Again N − 1, a contradiction.

Thus L and M each receive exactly N marks. The totals depend only on the table. On a line with exactly N marks, everyone has one in any assignment where all qualify. For **any** mixed cell on that line we can therefore repeat steps 2 and 3. The other line also receives exactly N marks. It must be unprotected because a permanent mark plus a mixed cell would give it more than N.

Every mixed cell touching an unprotected line lies between two unprotected lines. Conversely, every intersection of an unprotected row and column is mixed. Outside that rectangle the two borders must have the values in the table above.

Suppose there are r unprotected rows and c unprotected columns. There must be an unprotected line or everyone would always qualify. Each unprotected line needs at least two mixed cells to receive N marks. The rectangle supplies N marks per cell and each of its lines receives exactly N. Thus rc = r + c, or (r − 1)(c − 1) = 1. The rectangle is two by two. Having N marks per line forces the opposite corners to agree. This proves necessity.

## The counting test

When N − 1 lies strictly between the endpoints, count unprotected lines and count mixed cells touching at least one such line. A gap occurs exactly when these counts agree, as [predicted](../../research/rounds/003/gaps.md).

To see sufficiency directly, each unprotected line receives at least N marks in total because N is attainable. A cell giving everyone the same mark contributes nothing to these lines. Each mixed cell can contribute at most N. Equality of the two counts forces every line to receive exactly N and every such cell to contribute all N marks. Both ends of each such cell are then unprotected. The minimum is below N, ruling out the case of zero unprotected lines. The last paragraph of the proof applies. Necessity follows by looking at the square.

## Which part needs a rectangle?

The square test needs every cell. Imagine three rows and three columns with **no diagonal cells**. Nobody gets a mark from those positions. Two people share the table. In each of the six existing cells, one person gets a hit and one a miss.

| | A | B | C |
| --- | ---: | ---: | ---: |
| 1 | absent | 1 | 1 |
| 2 | 1 | absent | 1 |
| 3 | 1 | 1 | absent |

Give one person hits at 1B, 2C and 3A. Give the other person the remaining hits. Both qualify. Exchange just 1B and neither qualifies. If one qualifies, six marks cover six lines exactly once each. Each line has two marks to share between people, so the other person also qualifies. There is a gap at one and no complete square. The counting test still works. Replacing an absent cell with zero would give both people a miss in its row. An existing cell whose count is unknown raises a different question again.

We can go further. Suppose each of *N* people answers the same questions. Each question has a menu of options and we know how many people chose each option. Everybody gives one answer per question. Someone qualifies if they used **every option** somewhere. In the table each cell is a question and its row and column are the two options.

**If any two questions have at most one option in common**, the same counting test works. Ignore options with zero takers on a question when checking this condition. A question may offer three or more options. A person who already fails can still help repair a double loss. Suppose their answer differs from both answers being exchanged. Pick one option they lack. Give them whichever of the two answers avoids that option. They still fail and the donor loses a last mark. In the counting test, count options without a guaranteed mark and questions that can supply at least one such option. When everyone can qualify, equality makes it impossible to leave exactly one person out. With every option guaranteed, the two counts are both zero and the minimum is already *N*.

Why restrict the menus? Ask four people to choose north or south on each of two days. On each day two people choose north. If *x* people choose north both times, exactly 4 − 2*x* people switch. The possible numbers covering both options are 0, 2 and 4. The missing 1 violates the single-gap rule. Both questions had both options.

## Checks and scope

Run `make proof-overlap` at the repository root. [Overlap.lean](../../proof/Overlap.lean) proves the endpoint tests. [Gaps.lean](../../proof/Gaps.lean) uses the same definition of who qualifies.

* `interpolate` and `one_short_iff` give the exchange argument and the counting test for option menus. `exact_between` combines them. For general menus we still need two feasible arrangements bracketing the requested count.
* `exact_extra_iff` supplies the complete rectangular test for exactly *k* using the earlier results for at least *k* inside and at least *N − k* outside. `all_marked` proves every count from 0 through 65 for the [17 activation rows](README.md).
* `monotone_between` handles every rule under which gaining hits can only help. `same_increasing` and `varying_increasing` check that assumption. The [endpoint formulas](proof.md) for those two rules and the reduction of the counting test to a square remain arguments on paper.

[Direct enumeration](test_overlap.py) agrees on all three sets of possible counts for 30,276 complete tables. We found a gap in 44. To repeat the [second check](check_gaps.py), run `python3 -B check_gaps.py` here with the Z3 executable on the path. The solver receives one Boolean per cell per person. We ask whether exactly the first k people qualify. We can always renumber people to put the qualifying group first.

Z3 5.3.1 agreed on all 700 decisions for 140 examples. Neither these finite checks nor the Lean proof verifies the implementation on every input. Additional constraints on individual answers could forbid the exchanges. We make no claim of priority.
