# Can every extra point be accounted for?

**Update.** This is an earlier draft. Read [what survived the checks](results.md) and the [paper with Lean proofs](../../../papers/set-pairs/).

15 December 2026, 12:47 UTC. This is a progress record. We already have the six Lean files for the upper bound.

The [arrow paper](../../../papers/positive-k-bases/) leaves a gap. In one part of the proof we kept all the indices that occur in a short list. Then we paid for each kept index every time we saw it. Could we count each index just once?

## A question of Tuza

Take pairs of finite sets $(E_i,B_i)$. Each long side $E_i$ has at most $n$ points and each short side $B_i$ has $b$. The two sides in a pair are disjoint. Every long side meets every other short side. How many distinct points can occur?

Take $p=n+b-s$ points, where $s=\lceil n/(b+1)\rceil$. Use every possible short side on them. Give each long side the complement of its partner and $s$ fresh points. This is [Tuza's construction](https://arxiv.org/pdf/2611.36499v1#page=2).

The [upper bound](../../../papers/set-pairs/lean/Parameters.lean) we got today is exactly $p+s\binom p b$ for each fixed $b\ge2$ once $n$ is large enough. A missing one-point replacement on a short side leaves room in the permutation proof of Bollobás's inequality. When few replacements are missing at a point, a whole family of short sides through that point has to occur.

The dimension required by the proof is huge. This says nothing new about the maximum at nine dimensions. [Iarovikova, Kupavskii, Liu, Lobatskii and Shubin](https://arxiv.org/abs/2611.36499) proved the asymptotic result over a wider range, including equal sides. They explain why an exact claim across that whole range would fail.

## What could still be wrong?

* The code might formalize the wrong question. Check the disjointness conditions, the thing counted and the quantifier on $b$. Compare small families by hand. Keep an example where a single order witnesses several missing replacements.
* Test whether every extremal family must have the displayed form. A strict loss in the order count should force every replacement to occur. Find where the argument would fail if an order was charged just once.
* Follow the references for exact results, especially those on critical hypergraphs and Helly numbers. Keep the proof if we find an earlier one and correct the credit.
* Before spending more time improving the upper bound on arrows, check whether this closes the **affine** question with a fixed number of allowed errors. The construction in the first paper already gives the right number. The bridge in the other direction needs checking.

A researcher could use an exact threshold for how many constraints they may need to keep. A loose sufficient value for when the theorem starts applying limits that use. We will keep the numerical tests that work below the sufficient value. Stop before claiming a practical saving or a solution for arbitrary positive bases.
