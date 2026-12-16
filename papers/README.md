# FactGraph papers

## [A lower bound of six for the limiting core ratio in three dimensions](six-in-space/)

16 December 2026 UTC · Preprint 2 · [PDF](six-in-space/paper.pdf) · [LaTeX](six-in-space/paper.tex) · [Lean](six-in-space/lean/) · [Example](six-in-space/check.py) · [Prior work](six-in-space/prior-art.md)

After any $k-1$ deletions your target still lies in the convex hull. Can you always keep just $5k$ points in advance? For every large enough $k$ the answer is no. The same holds for any constant below six. We still don't know whether any fixed constant works.

### [When five times the depth falls short](six-in-space/joined/)

16 December 2026 UTC · Companion preprint 3 · [PDF](six-in-space/joined/paper.pdf) · [LaTeX](six-in-space/joined/paper.tex) · [Lean](six-in-space/joined/lean/) · [Try a depth](six-in-space/joined/period.py)

All 57 marks have 82 hits. Does the whole polygon? [Try the point between them](six-in-space/joined/paper.pdf#page=22). The proof adds smaller groups near the corners and removes three cuts. Five times the depth can be too few points at every depth from 4,800,511 onwards.

## [Beyond the tetrahedron bound for cores in three dimensions](beyond-four/)

15 December 2026 UTC · Preprint 1 · [PDF](beyond-four/paper.pdf) · [LaTeX](beyond-four/paper.tex) · [Lean](beyond-four/lean/) · [Integer points](beyond-four/points.csv) · [Prior work](beyond-four/prior-art.md)

A set of 1,242 points keeps the origin in its convex hull after any 309 deletions. Drop even one point before the deletions and that guarantee disappears. This breaks the pattern in the paper below. [Pick a point to drop](https://factgraph.org/blog/beyond-four-rays/) and see which 309 deletions make it necessary.

## [Convex hulls after deletions in three dimensions](three-dimensions/)

15 December 2026 UTC · Preprint 1 · [PDF](three-dimensions/paper.pdf) · [LaTeX](three-dimensions/paper.tex) · [Lean](three-dimensions/lean/) · [Prior work](three-dimensions/prior-art.md)

For the second part of [Problem 7.4](https://arxiv.org/pdf/2108.08804v2#page=32), fix the dimension at three and vary the number of deletions. For zero through nine deletions we get four times that number plus four. [Erase a point or move an arc](https://factgraph.org/blog/forty-points/) to see why the last case comes down to one missing hit.

## [How many points suffice after two deletions?](two-deletions/)

15 December 2026 UTC · Preprint 1 · [PDF](two-deletions/paper.pdf) · [LaTeX](two-deletions/paper.tex) · [Lean](two-deletions/lean/) · [Prior work](two-deletions/prior-art.md)

A point stays in the convex hull when you delete any two points from a finite set. How many do you have to keep before the deletions? We answer the first part of [Bárány and Kalai’s Problem 7.4](https://arxiv.org/pdf/2108.08804v2#page=32) in every positive dimension. [Try the sixteen points](https://factgraph.org/blog/take-away-any-two/) needed in four dimensions.

## [The ground set of intersecting set pairs](set-pairs/)

15 December 2026 UTC · Preprint 1 · [PDF](set-pairs/paper.pdf) · [LaTeX](set-pairs/paper.tex) · [Lean](set-pairs/lean/) · [Prior work](set-pairs/prior-art.md)

How many different elements can a list of pairs use? We determine the exact maximum when one size is fixed and the other is sufficiently large. The same formula answers a [question about convex hulls](set-pairs/paper.pdf#page=12) in high dimensions. With a larger cutoff it gives the exact count of arrows in the problem below.

## [How large can a positive $k$-basis be?](positive-k-bases/)

15 December 2026 UTC · Preprint 3 · [PDF](positive-k-bases/paper.pdf) · [LaTeX](positive-k-bases/paper.tex) · [Lean](positive-k-bases/lean/) · [Prior work](positive-k-bases/prior-art.md)

In nine dimensions we can choose 92 vectors so every direction has at least three positive dot products. Deleting any one spoils that guarantee. The paper determines the leading term of the largest possible size as dimension grows for each fixed number of required hits. Page 2 works through the 92-vector example by hand. Page 10 corrects our account of earlier work by Bárány and Perles. A [later count](two-deletions/three-hits.md) narrows the range in nine dimensions to 92 through 119.
