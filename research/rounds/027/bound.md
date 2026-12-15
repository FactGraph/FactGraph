# A limit on the evidence needed for one question

15 December 2026 UTC · [The test on our graphs](results.md) · [Lean proof](Pruning.lean)

A proof of a claim might require four premises. There could be a million such proofs. If the only question is whether any proof survives the loss of up to two premises, **15 proofs using at most 16 distinct premises suffice**. The same selected list has to work for every permitted loss, including the ones that wipe out all support.

This is the representative family problem. In [Fomin, Lokshtanov, Panolan and Saurabh, Definition 3.1](https://arxiv.org/pdf/1304.4626#page=10), take every subset of leaves to be independent. Here independence is a mathematical convention about sets. It says nothing about whether two reports came from different sources.

## What stays the same?

An argument uses every leaf in a finite set $E$. It survives a withdrawal $X$ if $E\cap X=\varnothing$. A list gives support if at least one argument survives. We seek a sublist that gives the same answer for every $X$ of size at most $b$. Apply this separately to each side of a claim to preserve its status. Keep names fixed across every occurrence. Withdrawals can remove active premises. They cannot grant new ones.

Remove one argument at a time while this promise holds. Suppose none of the remaining arguments $E_i$ can go. For each $i$ there is then a test $B_i$ such that

* $|B_i|\le b$ and $E_i\cap B_i=\varnothing$,
* every other retained argument meets $B_i$.

Otherwise removing $E_i$ could never change a yes to a no. The test need only distinguish $E_i$ from the **retained** arguments. It need not distinguish it from the discarded ones. Fill out short tests to size $b$ using extra names that occur in no argument. This is why a bound from the papers applies even if some small withdrawals already killed every original proof.

## Count arguments

Suppose $|E_i|\le d$. Order all names uniformly at random. Give argument $i$ a win if every member of $B_i$ comes before every member of $E_i$. For $i\ne j$, choose $x\in B_i\cap E_j$ and $y\in B_j\cap E_i$. The two wins would require $x$ to precede $y$ and $y$ to precede $x$. So at most one argument wins. The win probability for each is $1/\binom{|E_i|+b}{b}$. This is [Bollobás’s set-pairs inequality](https://doi.org/10.1007/BF01904851). It gives at most $\binom{d+b}{b}$ arguments.

Take all $d$-subsets of $d+b$ names. Withdrawing the complement of one leaves just that argument. The bound is sharp.

## Count distinct leaves

Two arguments can use the same premise. How many names do we need if we count each one only once?

* For **one withdrawal**, if there are $r$ retained arguments, the $r$ singleton tests are distinct. Each argument contains the other $r-1$ test names. Even counting every spare place as a new name gives at most $r+r(d-r+1)\le\lfloor(d+2)^2/4\rfloor$. The [nine train replies](../../../experiments/035-rail/tolerance.md) attain nine when $d=4$.
* For **two withdrawals** and $d\ge2$, put $s=\lfloor(d+2)/3\rfloor$ and $p=d+2-s$. [Theorem 3 in the paper on two deletions](../../../papers/two-deletions/paper.pdf#page=3) bounds the union of the arguments and their tests by

$$
p+s\binom{p}{2}.
$$

This bounds the original names as well. For $d=4$ it gives $4+2\times6=16$. To attain the bound use $p$ core names. For each pair of core names, make an argument from all other core names and $s$ fresh names used only here. Each argument has size $d$. Removing the pair leaves only its argument. For $d\ge2$, $p\ge3$, so every core name occurs. This is the [construction due to Tuza](../../../papers/set-pairs/prior-art.md) in the language of arguments. For $d=1$, three singletons always suffice. For $d=0$ no leaf is used.

The two examples maximizing the counts differ. At $d=4,b=2$, the first needs 15 proofs using six names. The second needs six proofs using 16 names.

## Can a greedy pass miss the shortest list?

Yes. Let $b=1$. Use $DE$, $AB$, $AC$, $BC$, where two letters mean both premises are required. Remove $DE$ first and the other three are indispensable. Lose $A$, for instance, and only $BC$ remains. Yet $DE$ and $AB$ alone survive any single withdrawal. A one-pass deletion test gives an irredundant family. It may matter which argument the program tries first.

## Can we prune before expanding?

With names and the starting view fixed, yes for finite expressions built from **either** and **both**. For each particular $X$, alternative arguments give an OR of two answers. Requiring one argument from each of two lists gives an AND, since $X$ misses their union exactly when it misses both sets. Replacing the lists by representatives at each step preserves both answers, even when the lists share leaves. This proof makes no runtime guarantee for generating arguments or handling recursive rules.

If every withdrawal is allowed, any minimal argument can become the only one left. Remove every name outside it. A different minimal argument cannot be contained in it. Thus preserving the verdict for arbitrary withdrawals forces us to preserve **all distinct minimal arguments** if we are choosing a sublist. A graph may still describe them very concisely.

## Proof guide

Run `make proof-two-deletions` from the repository root. [Pruning.lean](Pruning.lean) imports the same [set-pair theorem](../../../papers/two-deletions/lean/Every.lean) the third paper uses.

| Step | Lean in namespace `Pruning` |
|---|---|
| Choose a subfamily and find its distinguishing tests | `trim` |
| Add unused names and obtain a set-pair system | `padded` |
| Count arguments by ordering names | `count` |
| Bound the union for any irredundant selection | `limits` |
| Specialize to two withdrawals | `two` |
| Compose the guarantees | `either`, `together` |
| [Ask which premises still matter](one-more.md) | `one_more`, `candidates` |
| Why arbitrary withdrawals force every minimal argument | `no_loss` |

The general leaf bound in `limits` is $\max_x x\binom{d+2b-x}{b}$ over integers from 0 to $d+2b$. It yields the one-withdrawal estimate by maximizing a quadratic. For two it also gives the stronger conclusion using `Two.W`. The simple reductions at $d=0,1$, the examples attaining the bounds and the interpretation in terms of reader statuses here are paper arguments.
