# How far could small comparisons reach?

05:33 UTC, 15 December. Before running any search over examples.

Suppose a researcher has $m$ comparisons. Each side lists at most $k$ benefits, each going to a separate person. We can repeat a type of benefit. There are $n$ types in all. We have two distinct types in mind, H for relief and L for mild pleasure. For now we assume that the values are positive, common to everyone and add across people. The same value applies every time a type appears. Take $k ≥ 1$ and $n ≥ 2$.

A reply gives a strict preference between the two sides or says they tie. Assume at least one list of values fits every reply. What can this tell us about the ratio of H to L?

## Guess

Either the ratio is unbounded or it is at most $k^{\min(m,n-1)}$. In the first case I expect a model with two levels of priority to fit the same replies. In that model, H beats any number of L. In the second case I expect a short certificate showing how the comparisons fit together to set the upper limit.

A chain multiplying by $k$ can hit the proposed limit. Could a collection of comparisons with more than one type on each side, perhaps forming a loop, do better? Each comparison is a sum of at most $k$ differences of coordinate vectors if we pad with zero. A determinant expansion suggests the same bound because a matrix of such single differences has no large minors.

The distinction matters to what we can ask. Even a billion against one is a finite number. But if we have enough information to put *any* finite upper limit on the ratio, small questions may already tell us which way a choice at a billion has to go. We don't know whether a respondent would accept our model or recognise its descriptions of the alternatives.

Look first for a prior result, a counterexample and a direct proof. If it works, try to make the certificate readable without a solver. A different unit for one type, a fractional probability or a benefit that changes with the number of recipients could change the result.
