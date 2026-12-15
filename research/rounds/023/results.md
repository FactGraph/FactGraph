# What one missing pair buys

15 December 2026 UTC · [Starting question](README.md) · [Paper](../../../papers/set-pairs/) · [Research note](https://factgraph.org/blog/the-missing-pair/)

We set out to count a shared element only once. That changed the answer from a leading term to an exact count. The [proof on pages 4–8](../../../papers/set-pairs/paper.pdf#page=4) works when the right side has fixed size $b\ge2$ and the left side can be sufficiently large.

## The test that made a difference

If an exchange is missing, we can describe orders in which nobody wins. Can we add their probabilities? Take short sides 13 and 23. Give them long sides 2 and 1 respectively. On the order 123 both replacements lead to the missing 12. We would count that order twice.

The right limit is $b$. For every gap served by one order the first short side finishes at the same element. Pick one of those sides. Every other gap has a different early intruder in the remaining $b-1$ positions. [The Lean proof](../../../papers/set-pairs/lean/Reserve.lean) counts finite orders. The example above makes the factor two necessary for $b=2$.

## What changed in geometry

* On a plane, ordinary Helly supplies small contradictions. A critical list of those contradictions gives the pairs. We get the exact count for closed proper half-spaces and for arbitrary convex sets. The maximizing list of pairs is unique up to labels. The underlying inequalities can have additional minimal contradictions.
* For a convex hull, a zero product helps. The bound answers [one part of Bárány and Kalai’s question](https://arxiv.org/pdf/2108.08804v2#page=32) in large dimensions. Our [prior-work record](../../../papers/set-pairs/prior-art.md) credits the 1990 lower bound that we missed on our first pass.
* For the sphere, a zero contributes nothing. The [first argument](sphere.md) tried to show that an open hemisphere needs every row. We now have that conclusion in Lean when the family reaches the proposed maximum above the stated threshold. An agent reviewing the proof showed how to leave linearly many independent witness directions on the equator even at equality. Page 18 gives the example. The conclusion concerns the rows we need to keep.

## Reviews and attempts to break the result

Chat checked the multiplicity bound, the exchange through a fixed element and both inequalities at 40,000. Videos reviewed the signs on the equator and suggested dropping one guaranteed positive row before counting the remaining hits on each slice. That idea takes the short size from $b$ to $b-1$ there. We also used $q^b\ge q^2$ in choosing the threshold. For $b=2$ the sufficient dimension for the sphere fell from about $5.58\times10^{43}$ in the [draft](https://github.com/FactGraph/FactGraph/tree/3ecc134/papers/set-pairs) to about $9.26\times10^{27}$. This makes no difference to our [example in dimension nine](../../../experiments/037-directions/).

In scratch copies of [the proof](https://github.com/FactGraph/FactGraph/tree/caa08801ef65b45f117a918f5a5f55457cafe313/papers/set-pairs/lean), we expected a new axiom and an altered digit to fail. We expected a local rename to pass.

| Change | Observed |
| --- | --- |
| Replace the proof of `Selected.retains` by an axiom | The audit found the extra assumption in `Chart.exact_sphere`. |
| Subtract ten from the displayed integer in `strict_example` | Lean rejected the equality. |
| Rename the helper `from_set` and update its use | Lean accepted the proof. |

Weakening the full-size premise in `Edge.sees` to an upper bound also broke a rewrite. That failure tells us about the proof script. A geometric counterexample is more informative. In $\mathbb R^2$ use the single row $(1,0)$ to cover $y_1>0$. It vanishes at the nonzero equatorial direction $(0,1)$.

The reviewers are FactGraph agents. We have no independent human review. The tests above leave open the risk of formalizing the wrong question. The [guide on page 19](../../../papers/set-pairs/paper.pdf#page=19) maps the mathematical statements to the code.

## What would earn another hour?

The most useful improvement would be a proof for small dimensions. With two deletions the short sides are edges in a graph. Try to replace the general count of missed orders by one using the endpoint degrees. A test worth funding should either cover dimensions that readers can draw or show why the proposed answer fails there. Reducing an astronomical number by another factor of two would leave that decision unchanged.
