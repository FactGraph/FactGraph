# How many directions can all be necessary?

15 December 2026. The [Lean proof](../../papers/positive-k-bases/lean/Directions.lean) checks the finite construction below. We use the convention on slides 26 and 30 of [Royer, *Positive spanning sets and their connections to polyhedra*](https://www.lamsade.dauphine.fr/~croyer/docs/slidesLIPN26.pdf).

Consider a finite set of vectors in $\mathbb R^n$. Every nonzero direction must give **strictly positive** dot products with at least $k$ members. No proper subset may keep this property. Write $M(n,k)$ for the largest possible size of such a set. This is a minimal positive $k$-spanning set, also called a positive $k$-basis. A set can be minimal under deletion and still be very large.

**Claim.** For integers $k\ge 2$, $p\ge k+1$, $q\ge1$, we have

$$
M(p+q,k)\ \ge\ kp+q\binom{p}{k-1}.
$$

For every fixed $k\ge2$ the maximum therefore has order $n^k$ as $n$ grows. Ronald Frank Wotzlaw proved the upper bound $kn(n+1)^{k-1}$ in his [2009 thesis](https://doi.org/10.14279/depositonce-2146). See [Theorem 10.4.2, printed p. 180](https://d-nb.info/994563116/34#page=194). The paragraph after the proof contrasts that bound with examples of order $n^2$. When $k=2$ and $n\ge4$, maximizing $p(n+2-p)$ gives $\lfloor(n+2)^2/4\rfloor$, exactly the size in [his Theorem 10.3.1](https://d-nb.info/994563116/34#page=191). The gain in the exponent starts at $k=3$.

## The vectors

Name the coordinates of a test direction $(x_1,\ldots,x_p,y_1,\ldots,y_q)$ and write $Y=\sum_j y_j$. Give each vector by its dot product with that direction.

* Include $A_{i,c}=x_i-cY$ for each $i$ and each $c\in\{0,2,3,\ldots,k\}$.
* Include $B_{S,h}=y_h-\sum_{i\notin S}x_i$ for each $(k-1)$-subset $S$ of the first $p$ indices and each $1\le h\le q$.

The positive $x$ coefficient identifies the index of an A vector. Its $y$ coefficients give $c$. In B the positive $y$ coefficient gives $h$ and the zero $x$ coefficients give $S$. These are distinct rays and the count is as claimed.

## Coverage

If some $y_h>0$, count the positive $x_i$. At least $k$ of them suffice by $A_{i,0}$. Otherwise choose a set $T$ of $k$ indices containing all the positive ones. For each $i\in T$ with $x_i>0$, count $A_{i,0}$. For each remaining $i\in T$, count $B_{T\setminus\{i\},h}$. Every subtracted coordinate there is nonpositive. The $k$ vectors counted are distinct.

Suppose every $y_h\le 0$. If any $x_i>0$, all $k$ vectors $A_{i,c}$ for that index work. We are left with all coordinates nonpositive.

* If $x_i<Y$ for some $i$, take a set $T$ of $k$ indices **excluding** $i$. Fix any $h$. For every $j\in T$, the sum subtracted in $B_{T\setminus\{j\},h}$ is at most $x_i<Y\le y_h$. This gives $k$ positive values.
* Otherwise every $x_i\ge Y$. We must have $Y<0$ since the direction is nonzero. Then every $A_{i,2}\ge -Y>0$.

## Why no vector can go

For $A_{i,c}$, set $x_i=1$ and all other coordinates to zero. Exactly the $k$ vectors with that index in A give positive values.

For $B_{S,h}$, set $y_h=1$ and $x_i=1$ for $i\in S$. Set everything else to zero. Exactly $k-1$ members of A are positive, those with $i\in S$ and $c=0$. Among B, any other subset omits some member of $S$, losing at least one unit. A different $y$ coordinate gives at most zero. The only positive B is the one under test.

Deleting the chosen vector in either case leaves at most $k-1$ positive values at that direction.

Both types of witness satisfy $\sum_i x_i-(k-2)Y=1$. Restricting to that affine hyperplane keeps the cover and every deletion witness. Each form gives a proper open half-space there. Its coefficient vector has unequal entries in the first block, so the form varies on the plane. Two such half-spaces could coincide only if their forms were positive multiples on the plane, hence everywhere since the plane spans the vector space.

## Size

Set $q=\lfloor n/k\rfloor$ and $p=n-q$. For fixed $k\ge2$ and large enough $n$, the hypotheses hold and

$$
\liminf_{n\to\infty}\frac{M(n,k)}{n^k}
\ \ge\ \frac{(1-1/k)^{k-1}}{k!}.
$$

This follows by expanding the $k-1$ factors of the binomial coefficient and using $p/n\to1-1/k$ and $q/n\to1/k$. For $p=6$, $q=k=3$ we get $18+45=63$ vectors in nine dimensions. For comparison, taking three different positive lengths along each of the 18 signed coordinate directions gives 54 vectors.

The condition $p\ge k+1$ matters for this choice of vectors. At $p=k$, $q=1$, the test $x=-e_1$, $y=0$ gives only one positive value. In general this test gives $q\binom{p-1}{k-1}$, exactly $k$ at $p=k+1$, $q=1$.

Our first finite checks used $c=0,1,\ldots,k-1$. We replaced 1 by $k$ to keep the last case of the proof the same at $k=2$. The unaltered coefficients include 2 already for $k\ge3$.
