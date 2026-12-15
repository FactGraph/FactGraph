# Which counts between the endpoints are possible?

15 December 2026, 00:44 UTC. We found a possible rule while deciding what to show in the [calculator](../../../docs/overlap/). We had already looked at small tables, including two rows of three columns with three people, and three rows of three columns with two people. In every case we examined, the only number ever missing inside the range for *extra* was one below the size of the population.

## A prediction to try to break

Use the assumptions in [the proof](../../../experiments/030-overlap/proof.md). Call a row unprotected if none of its entries is zero. Call a column unprotected if none of its entries equals the population size. Count all unprotected rows and columns together. Now count cells strictly between zero and the population size touching at least one unprotected row or column. Count such a cell only once.

We suspect that an interior number is impossible exactly when all of the following hold.

* The number is one below the population size.
* The maximum is the population size.
* The two counts above are equal.

This concerns the rule that requires a hit in every column and a miss in every row. We expect no gaps for either of the two other rules.

The idea is to exchange a single entry between two people. A step that skips a number must change the status of both people. Could we use a third person to get a step of one? If everyone starts in the group, which tables force us to drop two people at once?

Allow 15 investigator minutes for a mathematical argument and a search for counterexamples. Use the existing tests and try a different method on larger examples. A counterexample is a good reason to keep giving only the endpoints until we understand it. A proof plus checks would let us tell a reader whether a proposed count is compatible with their table. Giving people actual examples is another use of that time. It would settle one count at a time. Formal verification and publishing have separate costs.

## What happened

The prediction survived. We used about five minutes of investigator time after writing it down. The small examples and the main exchange argument preceded the prediction. We found [a proof](../../../experiments/030-overlap/gaps.md) and a simpler description of the exceptional tables. A two-by-two square forces the gap even in larger tables if its borders have the right counts.

We checked all possible counts for every table in the original enumeration. Exactly 44 of the 30,276 have a gap. As a second check, Z3 solved 700 membership questions across 140 tables. We asked directly whether the first k people could qualify while the rest fail. See [the checks](../../../experiments/030-overlap/gaps.md#checks-and-scope).

The [17-region example](../../../experiments/030-overlap/) has no gap. Between zero and 65 people could need multiple marked regions. Every one of those 66 counts fits. The question that gave us the extra result came from having to tell someone what they could infer from the two ends of a range.

We [tried to formalise the exchange argument](exchanges.md) and find which parts survive outside a rectangle.
