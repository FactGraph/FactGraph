# A construction with integer coordinates

Take integers $k\ge2$, $n\ge p\ge k+1$. Put $b=k-1$ and $s=n-p+b$. There will be

$$
p+s\binom p b
$$

vectors. Each has a different positive ray. They form a minimal positive $k$-spanning set in dimension $n$. The same list yields a minimal $k$-fold cover by open half-spaces in dimension $n-1$.

## Write down the vectors

Describe each vector by its dot product with $z\in\mathbb R^n$. Call the first $p$ coordinates the core. The others are auxiliary. Put $Z=\sum_{i=1}^n z_i$.

1. For each core index $i$, take $A_i(z)=z_i$.
2. For every $b$-element subset $T$ of the core, let $U$ consist of $T$ and **all** auxiliary indices. Thus $|U|=s$. Write $D=\sum_{i\notin U} z_i$. For each $j\in U$, take

$$
B_{T,j}(z)=(s+1)(z_j-D)-Z.
$$

A B vector has entry $s$ at $j$, entry $-1$ elsewhere in $U$, and entry $-(s+2)$ outside $U$. This identifies $U$ and $j$ even after positive rescaling. The A vectors each have just one nonzero entry.

For example, take $n=9$, $p=8$, $k=3$. The auxiliary index is 9. Each of the 28 pairs of core indices gives three B vectors. For $T=\{1,2\}$ and $j=9$ the vector is

$$
(-1,-1,-5,-5,-5,-5,-5,-5,3).
$$

Together with the eight A vectors this gives $8+28\cdot3=92$.

## Why every vector matters

Fix $T,j$. Use the test direction $w=\mathbf 1_U+e_j$. Its entries are 2 at $j$, 1 elsewhere in $U$ and 0 outside. Here $Z=s+1$. Exactly the $b$ core indices in $T$ give positive A values. Within the chosen block, only $B_{T,j}$ is positive.

Every other block omits a member of $T$, so its $D$ is at least 1. Its chosen coordinate is at most 2. Thus every B value there is at most $(s+1)(2-1)-(s+1)=0$.

Exactly $k$ vectors work at $w$. Removing any one of those $k$ ruins the guarantee. Every B has this test, and each A occurs in at least one such test.

## Why every nonzero direction gets enough

Let $a$ be the number of positive core coordinates. If $a\ge k$ the A vectors suffice. Otherwise pick a smallest core coordinate $z_i\le 0$.

Use every block $T$ that contains all $a$ positive core indices and omits $i$. There are at least $k-a$ such blocks. Indeed there are at least $k-a$ other nonpositive indices available since $p\ge k+1$. Pick $k-a$ of them and leave out one in turn to finish $T$.

In each of these blocks, choose $j$ maximizing $z_j$ on $U$. Since $Z\le s z_j+D$,

$$
B_{T,j}(z)\ \ge\ z_j-(s+2)D.
$$

All coordinates outside $U$ are nonpositive and include $z_i$, so $D\le z_i\le0$. The set $T$ is nonempty, so $z_j\ge z_i$.

* If $z_i<0$, the lower bound is at least $-(s+1)z_i>0$.
* If $z_i=0$ and $z_j>0$, the same lower bound is positive.
* Otherwise $z_i=z_j=0$. Every core coordinate is zero and all auxiliary coordinates are nonpositive. Since the direction is nonzero, $Z<0$. The exact formula gives $B_{T,j}(z)=-Z>0$.

The $a$ hits from A and one per chosen block give at least $k$.

## Use the same witnesses in an affine space

Every witness lies on $Z=s+1$. Every point on this plane is nonzero. Restrict the inequalities to the plane, which has dimension $n-1$. Each defines a proper open half-space because the coefficients vary within its vector. Two coinciding half-spaces would have defining forms proportional by a positive constant on this plane, hence everywhere since it spans $\mathbb R^n$. So they are distinct. The same witnesses still rule out every deletion.

[Main result](README.md) · [Upper bound](upper.md)
