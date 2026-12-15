# Can a reader check the values in whole numbers?

Suppose all you have are two replies.

* H beats two Ls.
* Three Ls beat H.

A researcher can set L to one and use any number between two and three for H. To use **whole numbers** the smallest choice is L = 2 and H = 5. The ceiling on the ratio is only three.

I [guessed](../../research/rounds/010/lists.md) that a chain of strict wins was the hardest record to write in whole numbers. Both my guesses would let us stop at four here. The two replies above break both. Searching only up to four would wrongly tell the researcher that no values fit.

## The size of a handoff

Use the [same assumptions](argument.md). There are $n\ge2$ types, $m$ replies and at most $k\ge1$ items on either side. Let $r=\min(m,n-1)$. Suppose strictly positive real values fit all the replies. We want to replace them with positive integers that preserve every win and every tie. Use the same value wherever a type occurs.

| Number of replies | A sufficient maximum for the largest value |
| --- | ---: |
| None | $1$ |
| $1\le m<n$ | $k^m+m k^{m-1}$ |
| $m\ge n$ | $n k^{n-1}$ |

The second list in the [ceiling check](short.md) can use integers from zero through $k^r$. This also works for the first level of an absolute priority rule when there is no finite ceiling. Use different units for the two lists if necessary. To check a ratio, multiply across.

As $k$ grows with $n$ fixed, both nonempty cases have the right leading term. Something changes between $n-1$ and $n$ replies. One more reply can raise the worst case by a factor approaching $n$. The [ceiling on a finite ratio](README.md#general-result) stays the same.

### Why the first list fits in the table

Scale a real fit until each value and each winning margin is at least one. There are only finitely many positive numbers to scale. Keep ties at zero. Take a vertex of this system. One exists because we have a feasible polyhedron with every coordinate bounded below. Equivalently, if the tight rows don't span, move along a direction that leaves them tight. Choose the sign so some coordinate decreases. Stop at the first new tight row. It adds a dimension to the span.

Pick $n$ independent tight rows and let $p$ of them be replies. The other $n-p$ fix coordinates at one. Multiply the vertex by the absolute determinant of this integer matrix. By Cramer's rule every entry becomes an integer. We multiplied by at least one, so all wins and lower bounds still hold.

If $p=n$, replacing a column by the right side puts in a zero for each tie and a one for each win. Expand along that column. Each of at most $n$ terms is a determinant of $n-1$ restricted comparison rows. Its absolute value is at most $k^{n-1}$ by the [basket expansion](argument.md#why-no-mixture-beats-the-chain). This is the case my prediction missed. Every coordinate can be larger than one.

If $0 < p < n$, delete the fixed coordinates and their rows. This leaves a square matrix $B$ of size $p$ with the same absolute determinant. To solve for a free coordinate put the following in its column.

* The right side of the reply, either zero or one.
* Subtract the sum of the original coefficients on the fixed coordinates.

Split the determinant into these two terms. The first costs at most $p k^{p-1}$ by the same expansion. In the second, take the minus sign outside. The new column simply merges all fixed types into one after dropping the type we are solving for. This cannot add items to either basket. So the second costs at most $k^p$. Fixed coordinates become $|\det B|\le k^p$. If $p=0$, every value is one.

The bound grows with $p$. At $p=n-1$ it is at most $n k^{n-1}$. This gives the table.

### Why the second list can be smaller

Keep the ties and let strict wins become weak. For a finite ceiling maximise H with L fixed at one. For an absolute first level fix H at one and L at zero. In each case take a vertex. The one row fixing the scale has right side one. All the others have right side zero. So after multiplying by the absolute determinant, each coordinate is a single minor on at most $r$ replies and any number of coordinate rows. It is at most $k^r$. In the finite case this argument uses the [existence of a weak maximiser](short.md#a-proof-on-paper).

### Why the extra comparison matters

With $1\le m<n$, use the chain $x_1>k x_2,\ldots,x_m>k x_{m+1}$. Positive integers require $x_1\ge 1+k+\cdots+k^m$. This has the same leading term as the table.

Now use $n$ replies. For $k\ge2$ write $t=k-1$. Pick values $x_1,\ldots,x_n$. Abbreviate one value and the adjacent differences by

$$
z_1=x_{n-1},\qquad z_{i+1}=x_i-x_{i+1}\quad(1\le i<n).
$$

Ask for $n$ strict wins with margins

$$
A_i=z_i-tz_{i+1}\quad(i<n),\qquad
A_n=z_n-\sum_{i<n} A_i.
$$

These really are small baskets. The first compares $x_{n-1}+t x_2$ with $t x_1$. Each middle comparison has $x_{i-1}+t x_{i+1}$ against $(t+1)x_i$. The last simplifies to $(t-1)x_1+x_{n-1}$ against $(t+1)x_n$. Cancel any common items. For $k=n=2$, one reply just says that a positive item beats an empty basket.

In any integer fit each $A_i\ge1$, so $z_n=\sum_i A_i\ge n$. Work backwards using $z_i\ge1+t z_{i+1}$. Since $x_1=z_1+\cdots+z_{n-1}$, this gives

$$
x_1\ge n(k-1)^{n-1}.
$$

The replies are consistent. Take $z_n=n$ and use equality at every backward step. Then $x_n=z_1-z_n>0$. Add the positive differences back in reverse order. Every margin is one. Extra copies of a reply can make up any larger $m$.

So for fixed $n$ the worst case lies between $n(k-1)^{n-1}$ and $n k^{n-1}$. This is a statement about growing baskets. It can give a poor estimate if we keep the baskets small and increase the number of types instead. We haven't found the exact answer for every $n,m,k$.

## What was checked

This argument is on paper. [Round ten](../../research/rounds/010/results.md#how-a-chain-lost) includes a small example where the first guess failed. The Lean proofs check the determinant estimate and the short sum for an upper bound. The distinction matters because the sum can be right for a record that no list fits.

[Von zur Gathen and Sieveking](https://vonzurgathen.online/old/files/gatsie78.pdf#page=1) give a general bound for integer linear systems in terms of subdeterminants. Here the option to rescale a fit lets us use a vertex directly. [Long and Servedio](https://www.cs.columbia.edu/~rocco/Public/itcs-journal.pdf) study integer weights for sparse binary inputs. An item in our baskets can occur several times. We don't know whether this particular bound is new.
