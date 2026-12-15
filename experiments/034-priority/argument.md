# How much can a small comparison imply?

Take $n\ge 2$ types of benefit. H and L are two distinct types. A basket lists the benefits people receive. The same type can occur more than once. A person tells us which of two baskets they prefer or says they are worth exactly the same. We have $m$ such replies. Each basket has at most $k$ items, where $k\ge 1$.

Assume that a single list of positive real values $w$ fits every reply when we add up the items. Put the preferred basket first. For each reply write a row $c$ of counts in the first basket minus counts in the second. A strict preference means $c\cdot w>0$. A tie means $c\cdot w=0$.

## Two possibilities

Let $r=\min(m,n-1)$ and $K=k^r$. Exactly one of these statements holds.

1. Every fit satisfies $w_H\le K w_L$.
2. There is a first set of weights $v\ge 0$ with $v_H>0$ and $v_L=0$. Every strict preference has $c\cdot v\ge 0$ and every tie has $c\cdot v=0$.

In the second case, compare the two totals under $v$ first. If they tie, use $w$. This rule gives H priority over any finite number of L and reproduces every answer. The ordinary finite values $w+t v$ also fit every answer for each real $t\ge 0$. Their ratio of H to L grows without bound.

The ceiling in the first case is sharp for $r\ge 1$. Take $r$ ties. One H equals $k$ of the next type. One of those equals $k$ of the next, and so on down to L. This forces $w_H=k^r w_L$. Add unused types or repeat a tie to reach the desired sizes. With strict preferences alone the ceiling can be approached by replacing each factor $k$ by a value just below it. It cannot be attained in a bounded case. If it were attained we could raise H a little without breaking any of the finitely many strict inequalities.

## Proof

Start with a fit beyond the ceiling. We will find the first set of weights in case 2.

Write down all the comparison rows and the coordinate rows $e_j$. Look for a vector $x$ with the following properties.

* Every row has nonnegative product with $x$.
* Rows that gave zero with $w$ still give zero with $x$.
* $x_H>K x_L$.

The initial fit works. Choose a solution with the largest possible number of zero products. Call those rows tight. If $x_L=0$ we are done. Suppose instead that $x_L>0$.

### Why the tight rows determine the ratio

The tight rows together with $e_H$ span all $n$ dimensions. Otherwise there is a nonzero direction $u$ perpendicular to them. Choose its sign so $u_L\le 0$ and some coordinate is negative. This is possible even if $u_L=0$. Along $x+t u$ for $t>0$, H stays fixed and L cannot increase.

Stop at the first time a positive product reaches zero. Such a time exists because one coordinate decreases. In symbols, take the smallest $(a\cdot x)/(-a\cdot u)$ over rows $a$ with $a\cdot u<0$. No product has become negative. All the old tight rows are still tight and we have gained another one. This contradicts our choice of $x$.

Take any $n$ independent rows from this spanning family as an integer matrix $M$. It must include $e_H$ since every tight row annihilates $x$ and $x_H>0$. Replace that row with $e_L$ to obtain $N$. Then

$$
x_L\det M=x_H\det N.
$$

Indeed, putting $x_L e_H-x_H e_L$ in that slot makes every row perpendicular to $x$. Expand the resulting zero determinant in that row. Since $x_L>0$ and $M$ is invertible, $\det N$ is a nonzero integer. Thus $x_H/x_L\le|\det M|$.

### Why no mixture beats the chain

At most $r$ rows of $M$ come from comparisons. Write each as a sum of $k$ rows by pairing up the slots of the baskets. A blank contributes zero. Each summand is zero, a signed coordinate vector or a difference of two coordinate vectors.

Expand the determinant by multilinearity in these rows. There are at most $k^r$ terms. Each is $0$, $1$ or $-1$. To see this, a zero row kills the determinant. A signed coordinate row lets us expand along it and apply induction to a smaller matrix of the same kind. If only differences remain, the all-ones vector is in the kernel. The empty determinant is one.

So $x_H/x_L\le k^r$, contradicting the choice of $x$. This proves the claim.

We can charge each comparison its own width. Cancel common items and take the larger remaining side. A row of width zero never enters a basis. The product of the largest $r$ positive widths, padded with ones if necessary, gives the same argument. Only the rows in the chosen basis actually contribute factors.

The step with signed coordinate rows is the usual total unimodularity proof for directed incidence matrices. See [Schrijver, theorem 8.4](https://www-users.cse.umn.edu/~reiner/Classes/Schrijver2004.pdf). Pairing up slots lets us use that proof even when one basket contains several types.
