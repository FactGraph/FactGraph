# How much do we have to take on trust?

06:24 UTC, 15 December. To check the [ceiling](../../../experiments/034-priority/short.md), a second person needs two lists of values as well as a short sum. The first list fits all the replies. The second reaches the ceiling once zeros and extra ties are allowed. Can we ask for both lists in small whole numbers? That would let the reader do every check by counting. We could avoid relying on a particular solver or comparing decimal approximations.

Take the same $m$ strict replies or exact ties on $n$ types, with at most $k$ items on each side. Write $r=\min(m,n-1)$. We can scale each list separately. The small examples don't tell us how large those numbers might need to get.

## Predictions

I expect a second list with every entry at most $k^r$ whenever the ceiling exists. I expect the same bound for the first level of a rule giving H absolute priority when there is no finite ceiling. Both follow if we can use a single direction at the edge of the weak inequalities.

For the list that preserves all the wins, $k^r$ is too small. A chain of strict wins forces at least $1+k+\cdots+k^r$ for the largest entry. I suspect that may be enough. I have a looser bound of $k^r+r k^{r-1}$ in mind. Make every strict gap at least one. Set unused coordinates to one, then look at determinants after subtracting one from the remaining coordinates. The column for strict gaps can appear at most once in each term.

Allow twenty minutes to try to break the tighter guess. If that fails, keep any proved bound and label the gap. A second investigator should be able to use the result to check a handoff. A proof that only changes the last few bits of the largest allowed integer can wait. The alternative is to test the record of which files and checks a reader relies on.
