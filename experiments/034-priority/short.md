# A ceiling someone else can check

Suppose a researcher says the least upper bound on H is 5 in units of L. Ask for three things.

1. A list of positive values fitting all the replies.
2. A list reaching 5 when wins may become ties. Keep exact ties. Set L to one and allow zero for any other item.
3. A sum of replies proving H cannot be worth more than 5.

Both [lists can use whole numbers](lists.md) if we allow a different unit for each list. The first two lists matter. An inconsistent record could imply anything. A sum proving a limit of 5 would also be valid when the real limit was 3. With L set to one in both lists, moving from the second list even a little towards the first gives a genuine fit. So we can approach 5 as closely as we like.

## What goes in the sum

For each comparison put the winner on the left. Count items on the left minus those on the right. For a tie we can take either orientation. In addition to copies of these rows, allow one-item rows $e_j$ representing “a benefit of type $j$ is worth more than nothing”.

The rows should add up to

$$
p e_L-q e_H
$$

for positive integers $p,q$. Take the dot product with any fitting values. Each term is nonnegative, so $q w_H\le p w_L$. This proves an upper bound of $p/q$. Check the two lists above at that ratio to establish that it is the least upper bound.

**Can we reach it?** If a single term is a strict preference or a one-item row, every fit falls short. Otherwise all the terms are exact ties and **every** fit reaches the limit. I [expected](../../research/rounds/010/challenge.md) one calculation to leave this question open. I was wrong.

Take a single tie $H+X=2L$. We have to add the fact that X has positive value to get $2L-H>0$. Missing that step could make 2 look attainable. There is also a limit to the argument. Suppose we admit the weaker answer “two Ls are at least as good as H”. That reply alone permits equality at 2. If someone also tells us that two Ls beat H plus X, equality is impossible. A calculation using only the weak reply misses this difference.

## How long could the calculation be?

Take H and L to be distinct. Use the [same model](argument.md) of $m$ replies over $n$ types with at most $k$ items on each side. Write $r=\min(m,n-1)$. If the replies have a fit and the least upper bound $R$ is finite, there is a sum at $p/q=R$ with

* at most $r$ different replies,
* at most $k^{r-1}$ copies of each reply, and
* $p,q$ and the count of each one-item row at most $k^r$.

These are counts of terms. Copying a reply gives it a larger coefficient in the calculation. It adds no independent evidence.

### A proof on paper

Include both signs of every tie among the rows. Call the matrix of all rows, including the one-item rows, $A$. The weak inequalities are $Ax\ge0$. Impose $x_L=1$. The first list above exists by assumption. By the interpolation argument, the supremum on the weak inequalities is still $R$. A finite optimum of a linear function on a nonempty polyhedron is attained. Call a maximiser $z$.

Every vector $x$ with $Ax\ge0$ satisfies $x_H\le R x_L$. When $x_L>0$, divide by it. If $x_L=0$ and $x_H>0$, we could add arbitrarily large multiples of $x$ to the first list and contradict the bound.

By [Farkas' lemma and the conic form of Carathéodory's theorem](https://people.math.harvard.edu/~shlomo/212a/ex03.pdf), $R e_L-e_H$ is a nonnegative combination of linearly independent rows of $A$. Drop any unused rows. Each remaining row has zero product with $z$, since the combination does. There are at most $n-1$ of them. Opposite orientations of a tie cannot both occur. Hence at most $r$ replies occur.

The chosen rows stay independent after deleting coordinate L. A combination that vanishes elsewhere would be a multiple of $e_L$ perpendicular to $z$, which has $z_L=1$. Complete the restricted rows to a square matrix $B$ with additional coordinate rows. Assign the extra rows coefficient zero. We now have a combination of the rows of $B$ equal to $-e_H$ on the remaining coordinates.

Take $q=|\det B|$. Multiply all coefficients by $q$. By Cramer's rule the resulting integers are the absolute determinants obtained by replacing the corresponding row of $B$ by $-e_H$. For $p=qR$, put back the original L column in place of the H column. The absolute determinant is $p$ because the same combination, before multiplying by $q$, has value $R$ there and zero on the other retained columns. Equivalently, the deleted column is a linear combination of the basis columns with coefficient $-R$ on H.

Apply the [determinant bound](argument.md#why-no-mixture-beats-the-chain) to each matrix. Restricting or reordering coordinates cannot increase a row's width. For a reply coefficient we've replaced one of the wide rows by a unit row, leaving at most $r-1$ wide rows. This gives the stated bounds.

The chain of ties in the first proof needs $r$ replies and $k^{r-1}$ copies of the last one. It forces numerator $k^r$. Reversing the roles of H and L forces denominator $k^r$. The integers in a certificate needn't be relatively prime. We can halve the fraction $2/2$ even when we can't halve the number of copies of a reply.

### What Lean checks

Run `make proof-priority` from the root. [Certificate.lean](../../proof/Certificate.lean) proves the result a second way. Start with **any** valid upper bound. Write $-e_H$ as a sum of reply rows and one-item rows. The negative coefficient on the L row records the price. Among representations that cost no more than the proposed bound, pick one with the fewest rows. A dependence would let us move the coefficients until one row disappeared without raising the price. So the rows are independent. One is the L row. This leaves at most $n-1$ replies. The [determinant argument](../../proof/Priority.lean) makes every coefficient an integer after multiplication by a common denominator.

* `certificate_iff` shows that a bound is valid exactly when a short sum gives that bound or a stronger one.
* `least_certificate` shows that the sum gives the exact ratio at the least upper bound.
* `Certificate.attainment` checks the equality test at the ratio in the sum. The L row used to record the price is on the other side of the equation. It doesn't count as an extra item.
* `check_ceiling` shows that the two lists and a sum suffice to check the least upper bound. A positive L value is essential in the second list.

The first list gives the proof a way to tell wins from ties. Check that list against the actual replies before using the theorem. Lean checks the implication. It doesn't read an interview or search for the lists.
