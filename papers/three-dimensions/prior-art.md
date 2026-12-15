# Earlier bounds for cores in three dimensions

15 December 2026 UTC · [Paper](paper.pdf) · [Verification guide](README.md)

**What may be new.** We did not find the exact values for four through nine deletions or the upper bound of order $b\log b$ in dimension three. The proof of the latter gives the same upper bound for finite minimal covers of the plane by half-planes at depth $b+1$. This is a report of our search. We would welcome an [earlier reference](https://github.com/FactGraph/FactGraph/issues/new?template=check.yml).

## Where we found the question

[Bárány and Perles, pp. 185–186](https://users.renyi.hu/~barany/cikkek/36.pdf#page=1) credit Perles with posing the problem in 1982. They use multisets. Their equation (1) gives the simplex lower bound $(b+1)(d+1)$. Their Theorem 2 gives the exact answer in the plane and Theorem 4 deals with one deletion. [Bárány and Kalai, Problem 7.4](https://arxiv.org/pdf/2108.08804v2#page=32) ask for two functions. We treat the first in [our paper on two deletions](../two-deletions/). This paper treats part of the second.

## The small cases we exclude from the priority question

For zero deletions use Carathéodory’s theorem. For one, two or three deletions one can combine Helly’s theorem with [Jobson, Kézdy and Lehel, Proposition 2.2](https://doi.org/10.1007/s40879-021-00466-9) ([Proposition 1 in the preprint](https://arxiv.org/pdf/2010.01228#page=2)). The deduction is on [page 12](paper.pdf#page=12). In their notation $m$ is our $b+1$. In the planar case their three bounds are 6, 10 and 15. In the other case the bounds are 8, 12 and 16. The simplex realizes the larger number in each pair. Their proposition concerns triples. We have not seen the authors state this consequence for cores.

Even if that triple bound held for every $m$, the next number would be 21. The four-ray example needs 20 points. The proof has to use more information to get 20 as the upper bound.

## Nearby results

* [Kim and Lew, Section 6](https://doi.org/10.1007/s00493-023-00044-5) give Nadler’s results on minimal covers by open half-spaces and the relation to critical hypergraphs. We relied on their account for Nadler. The polygon count works for open and closed half-planes. It uses the extra fact that each side meets a consecutive arc on a convex polygon.
* [Kézdy and Lehel](https://arxiv.org/abs/2208.11573) give an asymptotically sharp bound of quadratic order for the problem about triples. The proof of the upper bound on page 12 also explains why a result on triples alone can be too large. Convex sets with arbitrary shapes need not obey the arc count.
* We followed the citation trails in [our notes on the two-core](../two-deletions/prior-art.md) and [set pairs](../set-pairs/prior-art.md). We missed the 1990 paper on the first pass through adjacent literature. See [the correction](../positive-k-bases/prior-art.md).

## Limits

We searched for the Carathéodory number of the $k$-core, Problem 7.4, minimal multiple coverings, Helly numbers with tolerance, the Szemerédi–Petruska problem, Tukey depth and balanced point configurations in convex position. We checked open papers and citation records. This can miss results in older books or proceedings and work under different terminology. We have not asked the authors or submitted the paper for review.
