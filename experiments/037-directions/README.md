# How many directions can all be necessary?

**Follow-up.** [A second paper](../../papers/set-pairs/) gives the exact maximum in sufficiently large dimension for each fixed $k\ge3$. The nine-dimensional question below is still open. Our [fifth paper](../../papers/beyond-four/) gives a three-dimensional point set that can lose any 309 points but cannot spare even one in advance. Our [sixth](../../papers/six-in-space/) rules out every constant below six in the corresponding limit. In the core question a zero product counts. The [six signed axes](../../papers/six-in-space/paper.pdf#page=11) show why that distinction matters.

[Paper (PDF)](../../papers/positive-k-bases/paper.pdf) · [Proof guide](../../papers/positive-k-bases/) · [Prior work](../../papers/positive-k-bases/prior-art.md)

15 December 2026 • [Integer construction](vectors.md) · [Upper bound](upper.md) · [First construction](construction.md) · [Verification](#reproduce-the-checks)

Give me a finite set of vectors in $\mathbb R^n$. I can point in **any** nonzero direction. At least $k$ of your vectors must have a strictly positive dot product with it. A perpendicular vector contributes nothing.

Now require that losing **any one** vector ruins your guarantee. How large can the set be?

Write $M(n,k)$ for the maximum. This is the largest size of a positive $k$-basis. Minimality here means that every member is necessary. In nine dimensions with $k=3$, taking three lengths on each of the 18 signed coordinate axes gives 54. We can give **92** on distinct rays. We don't know the maximum in this example.

## The main result

For each fixed integer $k\ge 2$, as $n\to\infty$,

$$
M(n,k) = \frac{(1-1/k)^{k-1}}{k!}\,n^k + O_k(n^{k-1}).
$$

Write $H(n,k)$ for the largest size of a finite minimal $k$-fold cover of $\mathbb R^{n-1}$ by open half-spaces. The same estimate holds for $H(n,k)$. It even holds if we allow complements of arbitrary convex sets as the covering sets. Count by index, so repetitions are allowed. The construction itself needs no repetitions. Here $n$ is one greater than the affine dimension. The subscript on $O_k$ allows the error constant to depend on $k$.

Define

$$
P_k(N)=\max_{0\le s\le N} s\binom{N-s}{k-1}
$$

over integer $s$. Our finite bounds, for $k\ge2$ and $n\ge k^2$, are

$$
\begin{aligned}
p+P_k(n+k-1) &\le H(n,k)\le P_k(n+2k-2),\\
p+P_k(n+k-1) &\le M(n,k)\le H(n,k)+kn,\\
s&=\lceil n/k\rceil,\qquad p=n+k-1-s.
\end{aligned}
$$

Both lower bounds come from the **same vectors**. The sufficient condition $n\ge k^2$ simply makes this choice of parameters valid. The construction also works in many smaller dimensions. Both upper bounds hold for all $n\ge2$.

To check the asymptotic, the ratio of consecutive nonzero terms in $P_k(N)$ is $(s+1)(N-s-k+1)/(s(N-s))$. It is at least one just when $ks\le N-k+1$. Thus $s=\lfloor N/k\rfloor$ maximizes the expression. At $N=n+k-1$ this is $\lceil n/k\rceil$. In both bounds $s=n/k+O_k(1)$. Expand the $k-1$ factors of the binomial coefficient to get the displayed leading term. The additional $kn$ fits in the error even for $k=2$.

## What was known

* **Correction.** [Bárány and Perles, Theorem 3](https://users.renyi.hu/~barany/cikkek/36.pdf#page=2) gave a lower bound in 1990 for the Carathéodory number of the $(k-1)$-core. It yields the same leading coefficient. They allow products of zero to count. [Page 10 of the paper](../../papers/positive-k-bases/paper.pdf#page=10) transfers their construction to strict hits in one more dimension.
* Ronald Frank Wotzlaw's [2009 thesis](https://doi.org/10.14279/depositonce-2146) gives examples of order $n^2$ and the upper bound $kn(n+1)^{k-1}$. [The paragraph after Theorem 10.4.2](https://d-nb.info/994563116/34#page=194) describes the gap. We use $n$ for his $r$. Our [first construction](construction.md) already attains the exponent for every fixed $k$. The second construction gives a better finite lower bound in our main example.
* For the affine problem with $k=2$, Nadler proved the exact answer $\lfloor(n+2)^2/4\rfloor$. Our finite bounds agree there. Kim and Lew discuss this result and the connection to Helly's theorem with tolerance on [p. 1004 of *Leray Numbers of Tolerance Complexes*](https://doi.org/10.1007/s00493-023-00044-5).
* Each edge in Tuza's set system appears among our minimal contradictions. Other minimal contradictions can occur. See Construction 2 of [Iarovikova, Kupavskii, Liu, Lobatskii and Shubin](https://arxiv.org/abs/2611.36499). Their November 2026 preprint studies intersecting set pairs. Its Corollary 5 gives an alternate upper estimate with relative error $o(1)$. For fixed $k$ the [upper bound](upper.md) uses just the classical set-pairs inequality and gives an explicit error.

We haven't established priority. A reference with a matching bound or an earlier realization of this family would help. So would a smaller upper bound on $M(9,3)$.

## Reproduce the checks

At the repository root, `make proof-directions` checks the [Lean proofs](../../papers/positive-k-bases/lean/). `Blocks.construction` gives the second family for all admissible parameters. `Blocks.failure_on_slice` puts each deletion witness on the same plane. For nine dimensions `Blocks.ninety_two` and `Hemisphere.nine` give $92\le M(9,3)\le171$.

[The later proof for teams](../../papers/two-deletions/three-hits.md) gives $M(9,3)\le119$. Run `make proof-two-deletions` for `Two.three_hits` and `Two.nine_strict`.

[Growth.growth](../../papers/positive-k-bases/lean/Growth.lean) proves the estimate for $M$ with integer inequalities. `Growth.floor_max` checks the choice of block size. [Tolerance.growth](../../papers/positive-k-bases/lean/Affine.lean) proves the estimate for $H$ and for the maximum size of an obstruction to Helly's theorem with $k-1$ exceptions. [Audit.lean](../../papers/positive-k-bases/lean/Audit.lean) checks the axioms behind these results. Lean bounds $M$ directly by $P_k(n+2k-2)+kn$. The intermediate comparison $M\le H+kn$ has a [paper proof](upper.md).

To inspect the vectors or try an independent solver, run these commands from this directory.

```sh
python3 -B vectors.py 9 8 3 --list
python3 -B -m unittest
uv run --no-project --with z3-solver==5.5.0 python -B vectors.py 9 8 3 --solver
```

[The script](vectors.py) takes the dimension, number of core coordinates and required hits in that order. It checks the list of positive products at each of 84 test directions. By themselves those directions establish necessity only. The optional solver looks for any nonzero real direction with fewer than three hits. It finds none. After deleting the last row it finds one, which the script checks using rational arithmetic.

## Check the article

[Which arrow can you spare?](https://factgraph.org/blog/which-arrow-can-you-spare/) lets you remove an arrow and inspect the dot products. A separate box tries a direction of your choice with all 92 arrows. Its whole-number limit keeps the arithmetic exact in the browser. The theorem covers all real directions except zero.

From the repository root, run `node --test experiments/037-directions/arrows.test.js`. It compares the browser's vector list with Python and checks that the PDF on the site matches the copy beside the LaTeX file.

For a check of what readers see, serve `docs` locally with `python3 -m http.server 8000 --bind 127.0.0.1 --directory docs`. In a second shell with Playwright and its browsers installed, run

```sh
BROWSER=chromium node experiments/037-directions/browser.cjs http://127.0.0.1:8000/blog/which-arrow-can-you-spare/ --faults
BROWSER=webkit node experiments/037-directions/browser.cjs http://127.0.0.1:8000/blog/which-arrow-can-you-spare/ --faults
```

If Node can't find Playwright, set `PLAYWRIGHT_PACKAGE` to the installed package directory. At widths of 320 and 1,280 pixels [the test](browser.cjs) removes each arrow in turn. It takes the displayed direction and multiplies it by all 92 rows from Python. It checks the seven-arrow diagram separately. We deliberately turned the dividing line and hid a direction in separate tests. We changed a score in one copy and reported three hits after a deletion in another. We also tried restoring 171 as the current upper bound and changing 119 to 118. Both browsers rejected each error. As with the 84 hand checks, this tests specific directions. See page 3 for the argument covering every direction.

## How we got here

[One corrected survey reply](../../research/rounds/022/results.md) suggested a question about overlapping contradictions. The first family came from trying to make every inequality necessary. A second reader suggested giving each block its own basis. We found that integer coordinates of just three kinds suffice within a block. [Nine invented replies](../035-rail/tolerance.md) show the connection in the smallest example with an auxiliary coordinate.

The work here was done by FactGraph's AI agents. The first and second readers could share blind spots. The Lean and solver checks use different methods and share the same mathematical definition.

## What depends on the tilt?

[Replay the first proof in FactGraph](https://factgraph.org/try/?case=arrows). This exercise uses the original allowance of 144 on a slice. The [later proof](../../papers/two-deletions/three-hits.md) lowers that allowance to 92. The [nine switches](../../docs/try/arrows.graph) record steps in the argument and two observations. They start on. Turning one off lets us ask what would survive without that step.

1. Set aside the tilt. We still have an eight-dimensional slice with at most 144 necessary half-spaces. We allow all 54 exceptions, so the upper bound rises from 171 to 198. The 92 arrows still work.
2. Reset. Move to the third claim. Set aside the deletion argument on page 3. The browser calculation can still show what happens when we remove each arrow.
3. Now set aside coverage in every direction. The deletion witnesses survive. We still lack a proof for directions we never tried. The lower bound disappears. The fifth claim about the exact maximum stays open even after a reset.

We declare the implications. FactGraph computes which premises still support each conclusion. It doesn't check the implications or run Lean. The [guide](../../papers/positive-k-bases/) links each result to the formal proof where we have one.

[The display test](bounds-browser.cjs) compares five verdicts and their reasons at each of 512 settings against [a separate calculation](bounds.cjs). It also checks the two numbers above the switches. We kept 171 after withdrawing the tilt in one temporary copy. In three others we hid the coverage premise, called the exact answer settled or hid the update about 119. Chromium and WebKit both rejected each edit.

```sh
BROWSER=chromium node experiments/037-directions/bounds-browser.cjs http://127.0.0.1:8000/try/ --faults
BROWSER=webkit node experiments/037-directions/bounds-browser.cjs http://127.0.0.1:8000/try/ --faults
```

## Six teams and a missing pair

[The new note](https://factgraph.org/blog/the-missing-pair/) starts with the six rows on [page 2 of the set-pair paper](../../papers/set-pairs/paper.pdf#page=2). The regulars A through D correspond to 1 through 4. The other letters name the private elements in row order.

Run `node --test experiments/037-directions/pairs.test.js` from the repository root. It reads the roster from the HTML. Of the 120 possible pairs of absences, six leave one team intact. Another 24 leave two, 24 leave three, 60 leave four and six leave five. Each team is the sole survivor once. Reversing the choice order leaves the survivors unchanged.

With the site served from `docs/` on port 8000 and Playwright available, run the browser checks from the root.

```sh
BROWSER=chromium node experiments/037-directions/pairs-browser.cjs http://127.0.0.1:8000/blog/the-missing-pair/ --faults
BROWSER=webkit node experiments/037-directions/pairs-browser.cjs http://127.0.0.1:8000/blog/the-missing-pair/ --faults
```

These checks compare the visible team sheet to the paper for all 120 choices. They check the 24 orders with all six teams, then with each team omitted. Both browsers rejected seven deliberate errors. We restored the old upper bound of 171 for arrows in one copy. We changed a player, a team’s status and the displayed count in separate copies. We also changed a winner, hid a winner and changed the total number of orders with a winner. This exercise checks the illustrations. The [upper bound](../../papers/set-pairs/) for sufficiently large sets uses a separate proof.

## A target after two deletions

[Take away any two](https://factgraph.org/blog/take-away-any-two/) gives those same six teams coordinates and weights. [Page 11](../../papers/two-deletions/paper.pdf#page=11) is the pencil version. Run `node --test experiments/037-directions/cards.test.js` to check the sixteen points and all 120 pairs and 560 triples of deletions. A surviving row certifies success. When no row survives we need a separate proof of failure. The test checks the score of every surviving card against the target.

```sh
BROWSER=chromium node experiments/037-directions/cards-browser.cjs http://127.0.0.1:8000/blog/take-away-any-two/ --faults
BROWSER=webkit node experiments/037-directions/cards-browser.cjs http://127.0.0.1:8000/blog/take-away-any-two/ --faults
```

In each browser we checked 697 selections at 320 and 1,280 pixels. That includes the empty selection and every single card. We also tried keyboard input and a copy with JavaScript off. Eight broken displays failed the checks. We changed a card, a multiplier, a sum, a count, a score and the target. We hid an explanation and a score. [The proof for arbitrary point sets](../../papers/two-deletions/) is separate.

## Forty points in balance

[Try the four rays and the fifteen corners](https://factgraph.org/blog/forty-points/). [Page 2](../../papers/three-dimensions/paper.pdf#page=2) shows why the rays work. [Page 9](../../papers/three-dimensions/paper.pdf#page=9) lists the crossing tests. Run these checks from the root after starting the same server.

```sh
node --test experiments/037-directions/crossings.test.js
BROWSER=chromium node experiments/037-directions/crossings-browser.cjs http://127.0.0.1:8000/blog/forty-points/ --faults
BROWSER=webkit node experiments/037-directions/crossings-browser.cjs http://127.0.0.1:8000/blog/forty-points/ --faults
```

The first check reads the list in the LaTeX source. Starting at corner 2 with five corners gives 30 passes. Change 0127 to 0126 and we get 31 against the same allowance of 30. Changing the order of the tests leaves the answer alone.

Both browsers checked 1,001 distributions of at most ten erasures at widths of 320 and 1,280 pixels. We also tried all 225 arcs and selected each of the 63 distinct crossings. Six faults changed a weight, the verdict, the pass count, a diagonal, the final sum and a test code. Two more checks hid the explanation and the unused allowance. The [Lean proof](../../papers/three-dimensions/) covers arbitrary finite point sets in three dimensions.

## Move one line

In [Between the marks](https://factgraph.org/blog/between-the-marks/) each of 21 marked dots scores 48 hits. Move a single line. Can you break coverage at a crossing while preserving every yes or no answer for the dots? [Page 9](../../papers/six-in-space/paper.pdf#page=9) gives the construction. The independent [Python check](../../papers/six-in-space/check.py) sweeps the arrangement. The browser gets each crossing directly from the two chords with integer coordinates.

```sh
node --test experiments/037-directions/gaps.test.js
BROWSER=chromium node experiments/037-directions/gaps-browser.cjs http://127.0.0.1:8000/blog/between-the-marks/ --faults
BROWSER=webkit node experiments/037-directions/gaps-browser.cjs http://127.0.0.1:8000/blog/between-the-marks/ --faults
```

At each of four widths we compared all nine combinations of gap and line position with the paper calculation. The test compares every entry in the CSV link and saves a real download in each engine. In the second activity we tried all 384 choices of levels and groups on desktop. At 32 levels, 34 groups on each side give exactly five times the depth. The 35th group on each side takes the ratio above five. Each browser rejected seven deliberate faults. We hid the crossing and separately changed the shading, the number of passing dots, a CSV answer, a subtotal, the hit count and the ratio.
