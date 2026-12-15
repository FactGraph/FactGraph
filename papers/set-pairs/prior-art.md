# What was known about the count?

15 December 2026 UTC · [Paper](paper.pdf) · [How to check the proof](README.md)

We found the construction, an asymptotic solution over a wider range and earlier lower bounds in geometry. We did not find the exact result for every fixed short size $b\ge2$ and all sufficiently large long sizes $n$. That statement describes our search. A dated earlier proof would change the credit.

**Later result.** We removed the cutoff for two deletions. See [the full proof](../two-deletions/) and [the earlier graph argument](../two-deletions/prior-art.md).

## Counting pairs and counting elements

[Bollobás (1965)](https://doi.org/10.1007/BF01904851) bounds the number of pairs. Put the elements in random order. At most one pair has its entire short side before its long side. [Tuza (1985)](https://doi.org/10.1016/0095-8956(85)90043-7) asked how many **different elements** the pairs can use. We relied on the later accounts below for his construction and conjecture. We could check the bibliographic record but could not read the original paper in full.

* [Iarovikova, Kupavskii, Liu, Lobatskii and Shubin, Construction 2 and Theorem 2](https://arxiv.org/pdf/2611.36499v1#page=2) give the construction and solve the asymptotic problem as $n$ grows. They allow the short side to grow too. With $s=\lceil n/(b+1)\rceil$ and $p=n+b-s$, their main term is $s\binom{p}{b}$. Their [Corollaries 4 and 5](https://arxiv.org/pdf/2611.36499v1#page=3) cover the union of the long sides and the vertices of a critical hypergraph. They credit Tuza for turning critical edges into pairs. Their [Section 4, Case 1](https://arxiv.org/pdf/2611.36499v1#page=11) also restricts the pairs before applying Bollobás’s inequality.
* [Nagy and Patkós, Construction 3.1](https://arxiv.org/pdf/1501.00648v2) credit Erdős and Lovász for a construction that can beat Tuza’s when both sides are the same size. We give the $3,3$ example on page 2. A proof with a threshold independent of $b$ would have to confront this obstruction.
* [Fang, Feng and Wang](https://arxiv.org/abs/2604.27334) calculate exact sizes for partial ground sets of **skew** systems. Their intersection requirement depends on the order of indices. Our proof needs both cross intersections even for two indices.

The new step we propose is to count orders left unused when a single replacement on a short side is missing. A single order can be evidence of several missing replacements. The multiplicity bound on pages 4–5 lets us use that loss to pay for the $p$ shared elements exactly. It also lets us recover the shape of every maximizing family. A relative error tending to zero alone would leave the whole additive term unresolved.

## Three transfers to geometry

**Helly numbers.** A family of convex sets tolerates $b$ exceptions if some point lies in all but at most $b$ sets. The reduction of a minimal obstruction to a critical hypergraph is prior work. See [Montejano and Oliveros](https://doi.org/10.1007/s00454-010-9296-6) and [Kim and Lew, Theorem 6.6 and the following paragraph](https://doi.org/10.1007/s00493-023-00044-5) for the role of Eckhoff’s bound. [Nadler](https://doi.org/10.1023/A:1004985022580) and Montejano and Oliveros already give exact results for one exception. We apply the exact count for fixed $b\ge2$. At equality a prescribed list of small contradictions is necessary. Page 11 exhibits another minimal contradiction outside that list.

**Convex hulls.** [Bárány and Perles (1990), Theorem 3](https://users.renyi.hu/~barany/cikkek/36.pdf#page=2) give $n+b+(n-r)\binom{r}{b}$ as a lower bound on the Carathéodory number of the $b$-core for $n>r>b>0$. Taking $r$ near $bn/(b+1)$ gives the leading coefficient of our answer. We overlooked this in our first paper and [corrected it there](../positive-k-bases/prior-art.md). The [update to Open Question 3.9 in Blum, Hanneke, Pabbaraju and Saless](https://arxiv.org/pdf/2504.08377v4#page=7) led us to the original scan. We checked the formula on printed p. 186.

[Bárány and Kalai, Problem 7.4](https://arxiv.org/pdf/2108.08804v2#page=32) ask for $f(d,2)$ and $f(3,b)$. We answer the former for $d\ge40\,000$. We do not determine the first dimension where the formula holds or the answer for variable $b$ in dimension three. The upper bound uses finite lists, so repeated entries are allowed. The lower construction uses distinct points. Page 12 also treats infinite sets under the ordinary convex hull convention.

**Positive bases.** [Hare, Jarry-Bolduc, Kerleau and Royer, Definitions 4.3–4.4](https://arxiv.org/pdf/2306.06383#page=14) give the deletion and positive-product tests. [Wotzlaw, Chapter 10](https://d-nb.info/994563116/34#page=191) gives earlier constructions and a polynomial upper bound. [Our first paper](../positive-k-bases/) gets the leading coefficient for each fixed $k\ge2$. Here $k=b+1\ge3$. The new issue is whether every vector is already necessary on one open hemisphere. At the maximum in sufficiently large dimension this follows by applying the missing-exchange estimate twice. The equatorial example on page 18 shows why it would be too strong to require every chosen witness to lie in that hemisphere.

## What we looked for

We searched by the names of these results and by adjacent formulations. These included the ground set of an intersecting set-pair system, the union of one side, the maximum order of a transversal-critical hypergraph, tolerant Helly and Carathéodory numbers, robust prediction certificates, Gale diagrams and minimal positive spanning sets. We checked references in the papers above and the [search record for positive bases](../positive-k-bases/prior-art.md).

We also screened the titles in OpenAlex citation results for [Tuza](https://openalex.org/W1994539900), [Nagy and Patkós](https://openalex.org/W1749519282), [Montejano and Oliveros](https://openalex.org/W1971444741), [Bárány and Perles](https://openalex.org/W2039972827) and the [2026 preprint](https://openalex.org/W7241625247). A title screen can miss the same theorem in different language. The new preprint in particular had no indexed citing works in that search. Reading a theorem in a survey can also miss a qualification in the original. We relied on later accounts for Eckhoff’s result and the abstract and later accounts for Nadler’s.

If you know a matching statement, please [point us to the theorem and its hypotheses](https://github.com/FactGraph/FactGraph/issues/new?template=check.yml). The distinction between fixed and growing $b$ matters, as does the treatment of a zero dot product.
