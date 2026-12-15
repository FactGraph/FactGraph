# Earlier work on the three-dimensional question

15 December 2026 UTC · [Paper](paper.pdf) · [Proof guide](README.md)

We looked for a three-dimensional example needing more than $4k$ points to survive $k-1$ deletions. We did not find one. The example here needs 1,242 at depth 310. We would welcome [a reference we missed](https://github.com/FactGraph/FactGraph/issues/new?template=check.yml).

## Who asked what?

* [Bárány and Perles, pages 185–186](https://users.renyi.hu/~barany/cikkek/36.pdf#page=1) credit Perles with asking the question at Oberwolfach in 1982. The paper uses multisets. Equation (1) gives the simplex lower bound in every dimension. Theorem 2 gives equality in the plane. Theorem 3 already shows equality can fail in other dimensions. Theorem 5 treats fixed dimension at least five and growing deletion count. See also the [journal record](https://doi.org/10.1007/BF02123009).
* [Bárány and Kalai, §7.3, Problem 7.4](https://arxiv.org/pdf/2108.08804v2#page=32) ask for $f(d,2)$ and $f(3,t)$. They ask for exact values. We have no basis to attribute a conjectured answer for three dimensions to either author.
* Our [two-deletion paper](../two-deletions/) treats the first part. The [next paper](../three-dimensions/) gives the answer to the second through nine deletions. Its [last open test](../three-dimensions/paper.pdf#page=11) led to the polygon in this paper. The earlier [search notes](../three-dimensions/prior-art.md) explain why results on small families of triples help for low deletion counts.

## Related problems

* [Kim and Lew, Section 6](https://doi.org/10.1007/s00493-023-00044-5) report Nadler’s bounds on finite minimal covers of Euclidean space by open half-spaces. We used their account. The cited exact cases are a one-dimensional space or coverage twice. Our depth grows while the half-spaces are in dimension two. [Page 13](paper.pdf#page=13) gives the connection we use. We make no priority claim for this connection.
* [Fabila-Monroy and Huemer](https://arxiv.org/abs/1509.04575) study finding large groups of points such that every choice of representatives contains the target in its convex hull. Here we ask about the smallest selection that retains a fixed depth under all deletions. Those quantities have different quantifiers.
* [Proofs as Explanations, Question 3.9](https://arxiv.org/pdf/2504.08377#page=7) uses the work of Bárány and Perles for a question about certificates. Their comparison concerns what happens as the dimension varies. A result for fixed deletion count and growing dimension need not apply when the roles are reversed.

## Where the search can miss

We checked papers citing Bárány and Perles, the discussion of Problem 7.4, and searches for Carathéodory numbers of cores, Tukey depth, minimal multiple covers, Helly numbers with tolerance and positive spanning sets. The OpenAlex citation list we saw for the 1990 paper had only six items. That is a reason to be cautious about coverage. We missed the 1990 paper on our first search under positive bases and [corrected the record](../positive-k-bases/prior-art.md).

We have not established priority. The argument does not determine the first failure of the simplex formula in dimension three or the exact normalized limit. We have made no journal submission and have not contacted the authors.
