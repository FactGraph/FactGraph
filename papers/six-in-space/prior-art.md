# Earlier work and the factor six

15 December 2026 UTC · [Paper](paper.pdf) · [Proof guide](README.md) · [Where we got the gap idea](../../research/rounds/028/)

For each constant $c<6$, we get $f(3,k-1)>ck$ for all sufficiently large $k$. The points are distinct. We found no earlier paper giving this bound. Our search could miss work in another language or under a different name. Please [point us to earlier work](https://github.com/FactGraph/FactGraph/issues/new?template=check.yml).

## What was already known?

* [Bárány and Perles (1990), pp. 185–186](https://users.renyi.hu/~barany/cikkek/36.pdf#page=1) give the simplex lower bound, finiteness and the exact answer in the plane. They allow multisets. Here we put different positive lengths on a ray to distinguish copies. The higher-dimensional results in their Theorems 3 and 5 do not settle the growth in dimension three.
* [Bárány and Kalai, Problem 7.4](https://arxiv.org/pdf/2108.08804v2#page=32) ask for the precise numbers $f(d,2)$ and $f(3,t)$. For us $t=k-1$. They pose a question. We have no basis for attributing a conjecture about a particular constant to them.
* Our [fourth preprint](../three-dimensions/) gets $f(3,k-1)=4k$ through nine deletions. Our [fifth](../beyond-four/) gives $f(3,309)\ge1242$ and a limiting ratio of at least $21/5$. [Pages 12–13](../beyond-four/paper.pdf#page=12) supply the repetition argument and the link with multiple covers. The present paper uses the same repetition argument and improves the limiting lower bound. We still don't know the first deletion count at which the simplex answer fails.

## Two ways the same number can mean something else

**Strict positive products.** [Wotzlaw, Chapter 10](https://d-nb.info/994563116/34#page=191) and [Hare, Jarry-Bolduc, Kerleau and Royer, Definitions 4.3–4.4](https://arxiv.org/pdf/2306.06383#page=14) treat positive spanning. In this problem a test direction counts products strictly greater than zero. A minimal positive $k$-spanning set of size $6k$ in three dimensions is easy to construct. Take $k$ distinct lengths on each signed coordinate ray. Testing along a single axis forces its corresponding $k$ points. But for cores a zero product counts. Just retaining the two rays of one axis suffices for this example, since $k-1$ deletions leave both signs on that axis. This is why [Lemma 2](paper.pdf#page=3) moves the boundaries before using a marked point to force a choice.

**Open covers of a plane.** [Kim and Lew, published Section 6, Theorem 6.6](https://link.springer.com/article/10.1007/s00493-023-00044-5) give Nadler’s exact cases for $N(k,d)$, the largest size of a finite inclusion-minimal $k$-fold cover of all of $\mathbb{R}^d$ by open half-spaces. Those cases fix dimension one or coverage two. We need dimension two and growing coverage. By [the relation in our fifth paper](../beyond-four/paper.pdf#page=13), $F_k=\max\{4k,N(k,2)\}$. In particular the limiting lower estimate also holds for $N(k,2)/k$. The new proof in Lean concerns $F_k$. We used Kim and Lew’s account of Nadler.

## Joining neighbouring groups

On 16 December we checked the [companion](joined/) against [Problem 7.4](https://arxiv.org/pdf/2108.08804v2#page=32) and the [plane-cover formulation](https://link.springer.com/article/10.1007/s00493-023-00044-5) again. We looked for recent results on Carathéodory numbers for cores and on the size of minimal multiple covers by half-planes. We found no earlier estimate matching the finite bound on page 1. That search cannot establish priority.

[Equation (5)](joined/paper.pdf#page=10) counts the cuts we can force by joining groups, repeating the list and adding three cuts for each spare unit of depth. The first and last thresholds on [page 12](joined/paper.pdf#page=12) optimise that expression. They do not settle the first deletion count where $5K$ points fail. An earlier argument with a different formula might improve the geometry at depths where ours ties or loses.

## Adding depth on a fixed set of marks

[Jobson, Kézdy and Lehel, section 5.2](https://www.combinatorics.org/ojs/index.php/eljc/article/download/v28i3p43/pdf/#page=5) use five triangles and five quadrangles on a regular pentagon for the planar problem with two exceptions. Our [two-deletion paper, page 12](../two-deletions/paper.pdf#page=12) used their incidence pattern with half-planes. Ten is an old count. In the [companion example](joined/paper.pdf#page=14) we have to keep all 21 marks at the required depth, including marks on the other sides.

[Equation (11)](joined/paper.pdf#page=16) allows many units together. We checked again for earlier bounds under multiple coverings, minimal covers, cores and half-space depth. We found no match for the finite guarantee in Theorem 1. The threshold on [page 17](joined/paper.pdf#page=17) belongs to (11). A better way of adding depth on those marks might change it again.

## Smaller groups near the corners

For [version 3](joined/paper.pdf#page=19) we repeated the search on 16 December. We checked [Bárány and Kalai’s question](https://arxiv.org/pdf/2108.08804v2#page=32) and [Kim and Lew’s account of Nadler](https://link.springer.com/article/10.1007/s00493-023-00044-5) again. Both the depth and the ambient dimension matter here. The exact answer for twofold covers leaves the question for many covers in two dimensions open. We found no earlier match for the new estimate. The 36 in [equation (14)](joined/paper.pdf#page=25) belongs to a lower bound. [Theorem 8](joined/paper.pdf#page=26) proves necessity within an enlarged class of numerical scores. We have no proof that either coefficient is necessary for the original question about point sets.

## How we checked

We looked under Carathéodory numbers for cores, Helly problems with tolerance, half-plane covers, positive spanning, deletion and half-space depth. We compared the direction of the quantifiers in each result. A bound as dimension grows for fixed $k$ need not control the growth for fixed dimension. A result about partitioning a cover can leave the size of a minimal subcover open.

The [previous search record](../beyond-four/prior-art.md) describes our citation checks and the earlier paper we initially missed under a different name. The [first paper’s search](../positive-k-bases/prior-art.md) covers neighbouring work on positive bases. No journal review or external submission has taken place.
