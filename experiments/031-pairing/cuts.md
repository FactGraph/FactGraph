# Eight questions about two replies

Suppose an archive gives us the [four histograms](README.md). We can ask for counts of the following kind.

> How many people were above bracket 2 for the child under five and above bracket 3 for the other age?

There are 25 ways to choose the two cutoffs. We call the reply to this one $H(2,3)$. The cutoffs can be different. Each count covers the full set of 180 paired replies. We assume exact answers. We invented this rule for asking questions.

| What we'd like to know | Fewest counts in the worst case |
| --- | ---: |
| How often did both answers agree on being in the last bracket or outside it? | 1 |
| How many more people gave a higher bracket to the child than to the other age? | 8 |
| How many gave the same bracket twice? | 13 |
| All three totals | 13 |

We can choose a fixed set of questions in advance. Choosing the next question after hearing the last reply can't improve these worst cases.

If the archive can do the calculation, ask for the three totals directly. The 13 answers tell us more than we need. Counting requests alone doesn't measure privacy.

## Where to look

For the direction, start with 24. For each line add the count on the left and subtract the one on the right.

| Add | Subtract |
| --- | --- |
| $H(2,1)$ | $H(1,2)$ |
| $H(3,2)$ | $H(2,3)$ |
| $H(4,3)$ | $H(3,4)$ |
| $H(5,4)$ | $H(4,5)$ |

Why 24? Count the people above the first bracket for the child and subtract the corresponding number for the other age. That's $158-134$. It gives the right vote whenever one answer was in bracket 1. For two replies above bracket 1, both contributions cancel. The next line of the calculation deals with bracket 2 in the same way. Continue until only ties remain.

For exact agreement, start with −112. Subtract **all eight** counts above. Then add twice the five counts with identical cutoffs, $H(1,1)$ through $H(5,5)$. The last of those five also gives the binary score, $23+2H(5,5)$.

## Why each count matters

Start with this fictional table. It fits the published margins. As in the [other examples](methods.md), we can divide each column among the three comparison ages in the amounts the charts require. We impose no further restrictions.

| Child ↓ / other age → | 1 | 2 | 3 | 4 | 5 | 6 |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| 1 | 14 | 8 | 0 | 0 | 0 | 0 |
| 2 | 3 | 13 | 18 | 0 | 0 | 0 |
| 3 | 3 | 1 | 0 | 1 | 0 | 12 |
| 4 | 0 | 1 | 1 | 0 | 1 | 9 |
| 5 | 0 | 0 | 1 | 1 | 0 | 6 |
| 6 | 26 | 11 | 0 | 0 | 7 | 43 |

There are 55 higher answers on each side and 70 exact matches. Try changing one pair of records from (2,3) and (3,4) to (2,4) and (3,3). Each age keeps the same histogram. Of all 25 possible replies, **only $H(2,3)$ changes**. The count drops by one. The child takes the lead by one. Copying now gets 71 brackets right and beats the popular guess.

The same trick works around each cutoff we use. Look at the square in rows $i,i+1$ and columns $j,j+1$. If two opposite corners hold a record each, we can move one from each of those corners to the two others. Only the cutoff through the centre of that square can detect the move. In our example every cell immediately above or below the main diagonal is occupied. That's enough for all 13 moves.

Follow any successful strategy on this table. If it skips a count needed for its answer, the corresponding change leaves the entire conversation intact. The correct answer changes. So all the necessary questions must occur on **one path**. The direction example also settles the cost of distinguishing three outcomes. Either age could lead or the two could tie. This argument leaves open the cost of a yes or no question such as “Does the child lead?” We didn't require the [additional association condition](methods.md#the-shuffle) for this result.

## What if we already have the unordered pairs?

The [unordered pairs](labels.md) give every match score. They also give $H(i,j)+H(j,i)$ because reversing a pair doesn't change its contribution to that sum. One question per line of the direction calculation suffices.

We still need **four**. In the table above, take three consecutive brackets. Look for a cycle through those brackets. The first three triples use the arrows $i → i+1 → i+2 → i$. The last one uses $4 → 6 → 5 → 4$. Reverse one cycle. Every unordered pair survives. Only the two replies on the corresponding line of our calculation change, and the direction score moves by two. Skipping a whole line would leave us unable to tell a lead from a tie.

## Other scores and other surveys

Let $w(x,y)$ be the points earned for two answers. For each square compute the difference between the sums at opposite corners.

$$
D(i,j)=w(i,j)+w(i+1,j+1)-w(i+1,j)-w(i,j+1).
$$

1. Start each record at $w(x,1)+w(1,y)-w(1,1)$. We can add those values using the two histograms alone. For agreement this gives $22+46-180=-112$.
2. For each nonzero $D(i,j)$ ask for $H(i,j)$ and add $D(i,j)H(i,j)$.

For one person the extra terms cover the rectangle $i<x$, $j<y$. Add across each row and then down the columns. The interior terms cancel, leaving exactly what was missing from the starting value. This is summation by parts on a grid, a case of [Möbius inversion](https://math.mit.edu/~rstan/ec/ec1.pdf#page=304).

For a fixed set of questions to work across **all** possible histograms, every nonzero square is necessary. Two records on either diagonal of that square establish this. With particular histograms some squares may be unavailable. This is why we exhibited a table that fits the actual charts. The same construction with occupied neighbouring cells works for any number $k≥2$ of brackets if each end bracket has at least one person on both scales and each interior bracket has at least two. Put one in each neighbouring cell, then pair up the remaining margins arbitrarily. Direction then costs $2(k-2)$ counts. Exact agreement costs $3k-5$.

## Check the argument

[The calculator](cuts.py) takes an integer score and prints the coefficients for our three questions. [The tests](test_cuts.py) read the four histograms, check the table above and verify every change against all 25 possible questions. The program never needs survey records.

```sh
python3 -B experiments/031-pairing/cuts.py
python3 -B -m unittest discover -s experiments/031-pairing
make proof-pairing
```

[Lean](../../proof/Paired.lean) starts the scales at zero. It proves the reconstruction formula, the fixed-question criterion across all histograms and the need to ask about an available square on a sufficient path. It also checks the two coefficient patterns and the [triangle test](labels.md). The case with unordered pairs uses the separate argument above for both bounds. Python checks the table, the four cycles and the binary score. The chart transcription and the step from a path to a strategy are checks on paper.

[What we expected before the test](../../research/rounds/005/cuts.md)
