# An upper bound by counting small covers

Fix $n,k\ge2$. Set $b=k-1$ and $P_k(N)=\max_{0\le s\le N}s\binom{N-s}{b}$. We will show

$$
H(n,k)\le P_k(n+2b),\qquad M(n,k)\le H(n,k)+kn.
$$

Here $H$ counts members of a minimal $k$-fold cover of affine $(n-1)$-space by open half-spaces. $M$ counts vectors in a minimal positive $k$-spanning set in $n$-space. We work with finite indexed families. Two equal half-spaces can contribute two hits if they have different indices. The [lower bound](vectors.md) uses distinct half-spaces and distinct rays.

## 1. Keep a small part of an affine cover

Consider the indices of **all** ordinary covers of size at most $n$ within the family. Call each such index set an edge. A subfamily covers the whole space at least once if and only if it contains an edge. This follows from Helly's theorem on its closed complements in dimension $n-1$. An empty intersection has a subfamily of at most $n$ with empty intersection.

A transversal is a set of indices meeting every edge. Its deletion destroys every ordinary cover, leaving a point with no hits. So the smallest transversal has size at least $k$ exactly when every point had at least $k$ hits to start with.

Discard edges until no more can be discarded while keeping transversal number at least $k$. Denote the retained edges by $E_1,\ldots,E_m$. For each $i$ there is a set $B_i$ of at most $b$ indices meeting every retained edge except $E_i$. It must miss $E_i$, and it has size **exactly** $b$ since adding one member of $E_i$ gives a transversal.

The union of the retained edges still gives a $k$-fold cover. Otherwise the fewer than $k$ indices hitting some point would meet every retained edge. In a minimal $k$-fold cover the union therefore contains every index. This step converts minimality under removal of half-spaces into a separate statement about removal of edges.

## 2. Pay for the indices outside the transversals

Let $U=\bigcup_i B_i$, $A_i=E_i\cap U$ and $x_i=|E_i\setminus U|$. Then $A_i\cap B_i=\varnothing$, while $A_i$ meets every other $B_j$. The latter intersections survive restriction to $U$.

In a uniform random ordering of $U$, the probability that all of $A_i$ precedes all of $B_i$ is $1/\binom{|A_i|+b}{b}$. No two of these events can occur together. An element in $A_i\cap B_j$ and one in $A_j\cap B_i$ would have to precede each other. This is [Bollobás's set-pairs inequality](https://web.vu.lt/mif/s.jukna/EC_Book_2nd/Bollobas.pdf). Since $|A_i|\le n-x_i$,

$$
\sum_{i=1}^m \frac{1}{\binom{n+b-x_i}{b}}\le1.
$$

We can count at most $b$ positions per transversal plus all the indices outside $U$, even allowing overcounting. The crucial substitution is $s=x_i+b$. It gives

$$
(x_i+b)\binom{n+b-x_i}{b}\le P_k(n+2b).
$$

Thus

$$
\left|\bigcup_i E_i\right|
\le\sum_i(x_i+b)
\le P_k(n+2b)\sum_i\frac{1}{\binom{n+b-x_i}{b}}
\le P_k(n+2b).
$$

For $k=2$ this gives $\lfloor(n+2)^2/4\rfloor$, the known sharp affine bound.

## 3. Put almost all witnesses on one side of a plane

Now take a minimal positive $k$-spanning set of vectors in $\mathbb R^n$. For each vector $v$, choose a nonzero test direction $w_v$ where exactly $k$ vectors are positive, including $v$. Such a direction exists because deletion of $v$ breaks coverage.

Let $C$ be the cone of nonnegative combinations of these directions. Its lineality space $L=C\cap(-C)$ consists of vectors for which both signs are available. Write $r=\dim L$.

**At most $2kr$ vectors have their chosen witness in $L$.** To see this, any nonnegative combination landing in $L$ can use only generators in $L$ with positive coefficients. For any term, its negative is the sum of the other terms plus the negative of the whole combination, all in $C$. So the witnesses in $L$ generate $L$ as a cone.

Choose a linear basis of $r$ of them. The negative of the sum of this basis is a nonnegative combination of at most $r$ more witnesses in $L$ by conical Carathéodory. For the short proof, whenever the terms are dependent, take a dependence with some positive coefficient. Subtract the largest multiple of the dependence keeping every weight nonnegative. At least one term drops out. Repeat.

The chosen at most $2r$ witnesses generate all of $L$ as a cone, since we can express the negative of each basis vector by adding the other basis vectors to the negative sum. This is the usual $2r$ positive spanning bound. Every $v$ with $w_v\in L$ must be positive at one of these chosen directions. Each has exactly $k$ positives. This proves the count, including $r=0$.

**Keep at least half of those witnesses as well.** First project the outside witnesses onto $L^\perp$. Their convex hull excludes zero. A convex combination projecting to zero would lie in $L$ and use an outside generator with positive weight, which we just ruled out. Take $g$ to be the point nearest the origin in that convex hull. Its dot product with every point of the hull is at least its own squared norm. To see this, take the first step towards that point. When there are no outside witnesses take $g=0$.

Now $g$ is strictly positive on all outside witnesses and zero on the others. Choose $h$ perpendicular to none of the witnesses. For small enough $\varepsilon>0$ both $g+\varepsilon h$ and $g-\varepsilon h$ keep every strict sign. Each of the tied indices gets a positive sign for exactly one of the two choices. Use the better choice $f$. At most $kr$ indices now have $f\cdot w_v\le0$. Perturb $f$ slightly to avoid being parallel to any original vector while preserving all signs. Both choices are possible because $n\ge2$ and a finite union of proper subspaces has empty interior.

On $f\cdot w=1$, **all** the original inequalities give a $k$-fold cover by proper open half-spaces. Retain both indices when two coincide. Whenever $f\cdot w_v>0$, scale $w_v$ onto the plane by a positive factor. Its $k$ hits stay the same, so any $k$-fold subcover must keep $v$. A minimal subcover therefore contains all but at most $kr$ indices. Hence $M(n,k)\le H(n,k)+kr\le H(n,k)+kn$.

## The direct proof used in Lean

[Hemisphere.orient](../../papers/positive-k-bases/lean/Hemisphere.lean) uses ordinary Helly twice. This version bounds $M$ directly without having to identify the affine section with $\mathbb R^{n-1}$.

Call a witness $w_i$ exceptional if every $h$ with $w_j\cdot h\le0$ for all $j$ gives $w_i\cdot h=0$. For each other witness pick such an $h$ giving strict inequality at that witness. Add the chosen $h$'s to get $g$. All the other witnesses satisfy $g\cdot w_i<0$.

Take a basis $B$ for the span of the exceptional witnesses from among them. Write $t=\sum_{w\in B}w$. On $t\cdot x<0$ some witness must satisfy $w_j\cdot x>0$. Otherwise every term of $t\cdot x$ vanishes by exceptionality. Ordinary Helly keeps at most $n$ such tests. Indeed, the closed half-spaces $w_j\cdot x\le0$ all contain zero, so any empty intersection must include the test region too.

If a vector fails these tests and the tests from $B$, it has $t\cdot x\ge0$ and all terms are nonpositive. It therefore vanishes on the span of $B$. This accounts for all vectors positive on any exceptional witness using at most $2n$ tests of $k$ hits each.

[`Hemisphere.split_ties`](../../papers/positive-k-bases/lean/Hemisphere.lean#L189) takes the better of two tilts. Lean rescales $g$ by a large factor before adding or subtracting $h$. This is equivalent to a small tilt. On $f\cdot x<0$ the same Helly argument keeps the edge size at most $n$. The first two sections count the vectors kept after the tilt.

## Relation to earlier bounds

The affine step is the tolerance form of Helly's theorem. See [Kim and Lew, Theorems 1.1 and 6.6 and the text following 6.6](https://doi.org/10.1007/s00493-023-00044-5). Tuza used set pairs to study critical hypergraphs. [Iarovikova et al., Section 4, Case 1](https://arxiv.org/pdf/2611.36499v1#page=11) discard elements of low degree for selected pairs. Here we restrict all the edges to the union of the transversals before applying the inequality. Their Corollary 5 applies to our edge family with rank bound $n$ and transversal number $k$. In their notation $K(n,k-1)=P_k(n+k-1)$. The extra $b$ places in our upper bound account for the union of transversals inside the same maximization.

[Main result](README.md) · [Integer construction](vectors.md)
