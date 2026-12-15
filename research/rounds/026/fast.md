# A chain where an uneven split works

[Round 26](README.md) · [The vertical coordinates](priority.md)

The videos reader found a family quite different from a regular polygon. Take $n=m-1$ finite vertices $P_i=(i,3^i)$ for $0\le i<n$, with the remaining vertex at vertical infinity. This is a genuine convex polygon in another chart. For instance divide the homogeneous coordinates by $1+y$.

Put one marker at $(i,3^{i+1})$ for each $1\le i\le n-3$. There are $m-4$ markers. Every chord ending at $i+1$ lies strictly below the marker at $i$. The shortest chord spanning $i$ in its interior and ending at $i+2$ has height

$$
\frac{2\cdot3^{i-1}+3^{i+2}}{3}>3^{i+1}
$$

there. Extending either end only raises the chord, by strict convexity. Hence chord $ab$ with $b-a\ge2$ has exactly $b-a-2$ markers below. Move each marker slightly right to put it in gap $i$. All finite chord signs persist, since even chords ending or starting at $i$ have height below the marker there. This also gives precisely the required vertical counts. The result is a strict placement.

## Why giving every vertex the same job fails

One tempting rule puts a unit of mass vertically above each internal vertex. Ignore a bounded number of end vertices. For a chord of span $d$ the $d-1$ units above its interior indices would put at most $d-2$ below the chord if each missed with probability at least $1/(d-1)$.

Suppose the rule imposes this probability on every retained interior index. Use a chain with $n\ge2b+1$ and chord $0b$. At $i=b-r$ for $1\le r<b$, compare the chord from $i-1$ to $i+2r$. Its height at $i$ exceeds $3^b$ because $3^r\ge2r+1$. So any mass missing its lower cap is strictly above chord $0b$. The rule forces at least $1/(2r)$ of the unit there to spill above $0b$.

The sum over retained indices grows without bound. But every retained index to the right of $b$ is already on the upper side within the polygon. This leaves only a bounded allowance there. Thus equal sharing fails even on this exactly solvable family. No independence assumption enters that calculation.
