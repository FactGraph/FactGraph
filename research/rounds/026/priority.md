# Six points that no single ranking finds

[Round 26](README.md) · [Exact check](priority.py)

The regular decagon passes the [triangle test](triangles.md). Here is a placement with six points of weight one. An appealing rule for finding them fails on all 720 possible rankings.

## Turn the decagon into a chain

Send one vertex of the regular decagon to vertical infinity by a projective change of coordinates. The other nine become $P_i=(t_i,t_i^2)$, in increasing order, with

$$
(t_0,t_1,t_2,t_3,t_4)=(-5,-\sqrt5,10-5\sqrt5,-5+2\sqrt5,0),
\qquad t_{8-i}=-t_i.
$$

For example put the chosen vertex at $(0,1)$ on the unit circle. Write $a=5\tan(\pi/10)$. Send $(X,Y)$ to $(aX/(1-Y),a^2(1+Y)/(1-Y))$. This gives $x=-a\cot(j\pi/10)$ on the other nine vertices in order, $1\le j\le9$. The transformation preserves sides of chords inside the polygon because its denominator is positive there.

For a placement off all diagonals, the vertical lines through the nine points force one marker in each of gaps $1,\ldots,6$. Gap $i$ lies between $t_i$ and $t_{i+1}$. The two outer gaps must stay empty. This follows by counting the markers left of $t_i$, which must number $i-1$ for $1\le i\le7$.

The chord $P_iP_j$ has height $(t_i+t_j)x-t_i t_j$. A diagonal spanning $j-i$ steps needs $j-i-2$ markers below it. The other markers must lie above. These checks and the vertical cuts account for every diagonal.

## A solution

| Gap | $4x$ | $4y$ |
|---:|---:|---:|
| 1 | −5 | 19 |
| 2 | −3 | 4 |
| 3 | −1 | 74 |
| 4 | 1 | 3 |
| 5 | 3 | 6 |
| 6 | 5 | 28 |

A search on a grid suggested the coordinates. The check uses integer pairs $A,B$ to compare numbers $A+B\sqrt5$ exactly. In particular all six markers lie strictly above every bottom edge and strictly off every diagonal.

## A shortcut that misses it

Every interval of $L\ge2$ consecutive gaps must have exactly two gaps that contribute no marker below its chord. Could we simply give the eight gaps a fixed priority order and require the two highest in every interval to be the misses?

The full interval forces the two empty gaps to come first, in either order. Only $6!$ rankings remain. In each ranking consider a marker in gap $i$. Every interval containing that gap tells us which side of one line to use. To place the marker strictly above some lines and strictly below others, every lower line must be below every upper line at the chosen $x$. Each pair of lines therefore gives a strict upper or lower bound on $x$, or a constant test. Intersect these with the open gap. This test considers the whole gap, without restricting the search to a grid.

Run `python3 research/rounds/026/priority.py` from the repository root. Every ranking fails for at least one gap. As a control the same procedure finds a ranking on every six-point subchain of the nine finite points. This failure leaves open the possibility of a general construction with one marker per interior gap.
