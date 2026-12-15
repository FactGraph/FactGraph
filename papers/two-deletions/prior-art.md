# Earlier results on two deletions

15 December 2026 UTC · [Paper](paper.pdf) · [Verification guide](README.md)

We found the question in a survey, the construction in an earlier paper and its graph formulation in work on triples. We did not find the exact answer to $f(d,2)$ for every positive dimension. A search can miss an earlier proof. Please [show us a reference](https://github.com/FactGraph/FactGraph/issues/new?template=check.yml) if you have one.

## Which question?

[Bárány and Kalai, §5.4](https://arxiv.org/pdf/2108.08804v2#page=25) define the core of a finite point set by intersecting the convex hulls that remain after at most a given number of deletions. In [§7.3, Problem 7.4](https://arxiv.org/pdf/2108.08804v2#page=32) they ask for two functions. Our answer fixes the number of deletions at two. We leave the case of a variable number of deletions in dimension three open in this paper.

[Bárány and Perles (1990), printed p. 186](https://users.renyi.hu/~barany/cikkek/36.pdf#page=2) already give $f(2,b)=3(b+1)$ and a lower bound $d+b+(d-r)\binom{r}{b}$ for $d>r>b>0$. For $b=2$ this has leading coefficient $2/27$ when $r$ is near $2d/3$. They also give the simplex bound $(b+1)(d+1)$. We missed their paper in the first two versions of [our initial study](../positive-k-bases/prior-art.md). The update to [Open Question 3.9 in Blum, Hanneke, Pabbaraju and Saless](https://arxiv.org/pdf/2504.08377v4#page=7) led us to the original.

## Three earlier ingredients

* **Set pairs.** [Bollobás](https://doi.org/10.1007/BF01904851) bounds the number of pairs. [Tuza](https://doi.org/10.1016/0095-8956(85)90043-7) asked how many distinct elements they can use. [Iarovikova, Kupavskii, Liu, Lobatskii and Shubin, Construction 2 and Theorem 2](https://arxiv.org/pdf/2611.36499v1#page=2) give Tuza’s example and an asymptotic solution that allows both sizes to grow. [Corollaries 4 and 5](https://arxiv.org/pdf/2611.36499v1#page=3) concern the union of the long sides and the order of a critical hypergraph. We rely on this account for Tuza’s work. We did not obtain his full text.
* **The graph.** [Jobson, Kézdy and Lehel, pp. 2–4](https://arxiv.org/pdf/2010.01228#page=2) take private pairs as edges. In their notation $m=n$, the number of slots on our long side. Their minimum cover after truncation has size $r_e-2$. Their weight is $m-(r_e-2)=N-r_e$. Lemma 1 gives the same upper bound as our graph score. Lemma 2 deals with edges of weight zero. Their main question fixes the hyperedge size at three and varies the transversal number. We fix the transversal number at three and vary the rank. The two questions meet at three. At four their proof uses additional restrictions arising from triples. The value 15 for their problem and 16 for ours are compatible.
* **Helly with exceptions.** [Montejano and Oliveros](https://doi.org/10.1007/s00454-010-9296-6) and [Kim and Lew, Theorem 6.6 and the next paragraph](https://doi.org/10.1007/s00493-023-00044-5) describe how critical hypergraphs bound the size of a minimal obstruction. We rely on later accounts for Eckhoff’s original bound. [Jobson, Kézdy and Lehel, §5.2](https://www.combinatorics.org/ojs/index.php/eljc/article/download/v28i3p43/pdf/#page=5) already give the sharp planar convex example for two exceptions. Their parameter $m$ is three. Five triangles and five quadrangles sit on a regular pentagon. Page 12 of our paper uses the same pattern of vertex memberships with one closed half-plane per set. Our coordinates give a small integer check.

## What the new argument does

[Our previous paper](../set-pairs/) counted unused orders to get the exact answer for each fixed short size of at least two when the long size is sufficiently large. For short size two that proof needed $n\ge40{,}000$. The proof here works from $n=2$. It locates the first edges completed by a permutation. An unused order can be charged once in full or twice at half price. At an edge incident to a leaf, deleting its neighbour sometimes forces another edge to have an equally small support. [Three failures](../../research/rounds/024/checks.md) show where the arithmetic uses that extra information.

The result gives a sharp count for finite sets under the usual convex hull convention. The related [positive basis problem](../positive-k-bases/) requires strictly positive scalar products. A point with scalar product zero counts in the core test on page 2. The proof here does not settle the strict problem in small dimensions.

## Search limits

We followed the references and citation searches in the [set-pair notes](../set-pairs/prior-art.md). We searched for the Carathéodory number of the two-core, the two parts of Problem 7.4, Helly numbers with two exceptions, the union of intersecting set pairs with a short side of size two, and the order of transversal-critical hypergraphs with transversal number three. The Szemerédi–Petruska literature was particularly helpful for checking the roles of the two integer parameters. A result stated as an extremal graph inequality could still have escaped those searches. The papers and the Lean checks are open to review.
