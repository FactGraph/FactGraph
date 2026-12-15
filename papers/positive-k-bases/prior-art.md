# Which parts were known?

15 December 2026 UTC · Version 3 · [Paper and verification guide](README.md)

**Correction to [versions 1 and 2](https://github.com/FactGraph/FactGraph/tree/da037a68be21a7f8a30ca9d61b8cf0583a4b5496/papers/positive-k-bases).** We missed a geometric lower bound with the same leading coefficient. [Bárány and Perles, Theorem 3](https://users.renyi.hu/~barany/cikkek/36.pdf#page=2) gave it in 1990 for the Carathéodory number of the $b$-core. An [update to Question 3.9 in Blum, Hanneke, Pabbaraju and Saless](https://arxiv.org/pdf/2504.08377v4#page=7) led us there. The authors credit Shay Moran in their acknowledgements. The [original scan](https://users.renyi.hu/~barany/cikkek/36.pdf) gives the conventions on printed p. 185 and the construction on pp. 188–189.

## What transfers from the core?

Keep a point in the convex hull of a finite multiset in $\mathbb R^d$ after up to $b$ deletions. Translate that point to the origin. By separation, every nonzero direction must have at least $b+1$ **nonnegative** products. If every entry is necessary, each has a witness direction where it is one of exactly $b+1$ such entries.

Write $k=b+1$. For $d>r>b>0$, Bárány and Perles give an example with

$$
d+b+(d-r)\binom{r}{b}
$$

entries. Take $r=\lfloor bd/(b+1)\rfloor$. This choice in their displayed bound gives the coefficient $(1-1/k)^{k-1}/k!$ of $d^k$. Their next display uses a weaker constant to give the order of growth.

[Page 10 of version 3](paper.pdf#page=10) shows how to count only **strictly positive** products in one more dimension. Lift each vector $v$ to $(v,1)$. Test it at $(\lambda y,1)$ for an old witness $y$. The zeros become hits and for large enough $\lambda$ the negatives remain misses. A few more vectors cover the other half of the sphere without hitting any of those witnesses. Every lifted point survives trimming. Since $d=n-1$, this gives the same leading term for a lower bound in dimension $n$.

With the reductions below, the old construction and the recent hypergraph bound give the leading term. The explicit integer coordinates on page 3, the finite bounds on page 1 and the Lean proofs stand on their own. We have no evidence that Bárány and Perles stated the result for positive bases. We make no claim of priority.

## From directions to sets

1. **The geometric question.** [Hare, Jarry-Bolduc, Kerleau and Royer, Definitions 4.3–4.4](https://arxiv.org/pdf/2306.06383#page=14) define positive $k$-bases by deletion and describe the test with exactly $k$ strictly positive products. [Ronald Frank Wotzlaw's thesis, Theorem 10.3.1](https://d-nb.info/994563116/34#page=191) gives quadratic examples. [Theorem 10.4.2 and the paragraph after it](https://d-nb.info/994563116/34#page=194) give the order-$n^k$ upper bound and describe the gap. His $r$ is our $n$. For $k=2$ the quadratic construction already gives our count.
2. **Allowing mistakes.** In dimension $d=n-1$ a $k$-fold cover by open half-spaces leaves no point satisfying all but $k-1$ complementary inequalities. [Nadler](https://doi.org/10.1023/A:1004985022580) proved the exact answer for double covers. [Montejano and Oliveros, Theorems 3.1–3.2](https://doi.org/10.1007/s00454-010-9296-6) give a general bound and the exact result for convex sets with one exception. In their product of simplices the overlap property already follows for $d\ge3$. Page 9 gives the rectangle argument for this implication. [Kim and Lew, Theorems 1.1 and 6.6 and the paragraph after 6.6](https://doi.org/10.1007/s00493-023-00044-5) credit Eckhoff and Montejano–Oliveros for the general reduction to a critical hypergraph.
3. **The old pattern of indices.** [Tuza](https://doi.org/10.1016/0095-8956(85)90043-7) studied intersecting set pairs. We used [Iarovikova, Kupavskii, Liu, Lobatskii and Shubin, Construction 2](https://arxiv.org/pdf/2611.36499v1#page=2) for the construction and attribution. Substitute $a=n$, $b=k-1$, $X=I$ and $S=I\setminus T$. Then $S\cup P_S$ is one of the contradictions on page 4. Each is minimal. There can be others. Section 1.1 of their preprint credits Gyárfás, Lehel and Tuza with the special case $s=1$ and Tuza with passing from critical edges to set pairs.
4. **The upper bound.** [Corollary 5 of the same preprint](https://arxiv.org/pdf/2611.36499v1#page=3) gives the critical hypergraph bound with relative error $o(1)$. Their $K(n,k-1)$ equals our $P_k(n+k-1)$. The proof on page 5 of our paper instead needs only [Bollobás's set-pairs inequality](https://doi.org/10.1007/BF01904851). We keep the union of the transversals and include the cost of those indices in the maximization. This gives the explicit upper bound $P_k(n+2k-2)$ for the affine problem. [Section 4, Case 1 of the preprint](https://arxiv.org/pdf/2611.36499v1#page=11) makes a related restriction using degrees.

The lower bound needs an extra step. A large abstract family of sets need not describe contradictions between half-spaces in the proposed dimension. Page 3 gives integer vectors and puts every deletion witness on one affine plane. In the other direction, page 6 starts with arbitrary witnesses. It finds a plane that keeps all but at most $kn$ of them after positive rescaling. These two steps let us compare the geometric problems to the same accuracy.

## Search limits

We looked for positive spanning and positive independence, Gale diagrams, unneighborly polytopes, minimal multiple covers, Helly numbers with tolerance, depth and critical hypergraphs. We followed references from the papers above. We screened titles in the OpenAlex citations to [Wotzlaw](https://openalex.org/W2407583930), [Wotzlaw and Ziegler](https://openalex.org/W2964127967), [Nadler](https://openalex.org/W2913622239) and [Kim and Lew](https://openalex.org/W4379469249). The four lists returned 10, 3, 4 and 5 records respectively, with overlaps. Citation indexes miss papers and can lag preprints.

We checked the theorem statements and arguments in the sources linked above where accessible. For Nadler we used the publisher's abstract and Kim and Lew. We relied on later accounts for the original set-pair construction and Eckhoff's reduction. We found the abstract of [Kerleau's 2025 thesis](https://doi.org/10.70675/c4c6caf2z4727z4fdaz98ddze6a134622849) and could not check the full text. The search gives no guarantee of priority.

[Send a reference](https://github.com/FactGraph/FactGraph/issues/new) if you know of earlier finite bounds in the strict convention or a proof that passes between these questions without increasing the dimension.
