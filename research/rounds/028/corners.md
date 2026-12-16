# Why the smaller groups go near the corners

16 December 2026 UTC · [Paper, pages 19–25](../../../papers/six-in-space/joined/paper.pdf#page=19) · [Previous calculation](trim.md)

Our earlier method spent six cuts for each two extra hits at a mark. It needed three hits in the middle. Could we put the next group of cuts somewhere that would let it cover the middle too?

**A prediction.** At two levels with two groups per side we can replace six units of the original reserve by three if we put a pair of smaller groups close to the corners. Drop to two units and every mark will still have 82 hits. The point $(.15,.15,.70)$ should have just 81. Keep all the counts but reverse the links between groups. The same point should still expose the shortage.

**The check.** [The exact arrangement](corners.py) has 1,128 vertices in one matching and 1,098 in the other. Both minima are 84. Removing one six-cut unit gives 82 at all 57 marks and a minimum of 81 in both arrangements. In the 84-hit example each mark forces us to preserve every cut that hits it. The 282 cuts therefore force at least 282 points in space. A tetrahedron already forces 336 at this depth. We use the smaller example to see the failure.

## The order of choices

On a bow from $A$ to $B$, a parameter $t$ near zero gives a point near $A$. But $A>\alpha(t)$ asks for almost one. The small thresholds in this coordinate come from the other end. By reflection we can list the thresholds on every coordinate as $\beta(p)$. This is why each coordinate of the test point clears the three low thresholds in the new pair.

1. Keep the old parameters. Save a small distance $\delta$ less than half every positive-weight gap and smaller than every old distance to the ends.
2. Set one new group strictly between $\delta/4$ and $\delta/2$. Use the same rule for splitting an interval at the new scale. Reflect the group to get the second one. There is no link from an old group to a new one.
3. Repeat with a smaller $\delta$. Choose a common curvature last. All parameters must fit the absolute quadratic spacing rule. Make isolators only on the final list of marks. Earlier isolators could hit new marks.

Outside the open triangle every group still works. In the triangle an earlier shortage needs all three coordinates above $\delta$. The next pair earns an extra $W_i=(i+2)2^{i-1}$ there. Everywhere else it can fall short by at most $W_i$. This turns a bound $d$ on the old shortage into $\max(d-W_i,W_i)$.

The new groups reduce the second correction in the bound from 54 to 36. One part was missing from the first draft. Take the largest affordable number of original groups. The remainder can be as large as a whole group less one unit. Spending that remainder on triples would lose too much. We now repeat the pair sizes that fit. Each repeat needs fresh marks and goes immediately after the first pair of that size.

## Both sides of the depth guarantee

At level 13 the next original group costs 77,824. With 68 groups the margin starts at 57,398. The [paper](../../../papers/six-in-space/joined/paper.pdf#page=24) bounds the worst cost by 57,167. The [Lean statement](../../../papers/six-in-space/joined/lean/CornerFive.lean) only needs 57,397. Trying [all the remainders](../../../papers/six-in-space/joined/corners.py) gives 55,638. The margin never falls below 1,760. With 67 groups it can fall to $-2{,}336$. This only diagnoses the rule that adds pairs in decreasing order.

### A pencil check of the exact worst case

Videos found the following second argument. Let $C_i(r)=2r-3B_i(r)$ be the cost against five when the largest available extra pair has level $i$. Here $k_i=(i+14)2^i$ is the depth it uses and $w_i=(28-i)2^i$ is its cost against five. Let $P_i$ be the maximum of $C_i(r)$ for $0\le r<k_{i+1}$.

For $0\le i\le10$ put $U_i=(60-2i)2^i-2$. Then $P_i\le U_i$. Indeed $P_0=58$. Since $k_{i+1}=2k_i+2^{i+1}$, using at most one pair gives at most $w_i+U_{i-1}\le U_i$. Using two gives at most $2w_i+2(2^{i+1}-1)=U_i$.

For $0\le r<51{,}200$ this gives $U_{10}=40{,}958$. To check the next two ranges, a little more detail helps.

* With two pairs at level 8 the tail is below 512. At most one level-4 pair fits. This costs at most $384+U_3=814$ for the tail. Thus $P_8\le\max(5120+U_7,10240+814)=11054$.
* With two pairs at level 9 the tail is below 1,024. Try level 5 at 608, then level 4 at 288. After both there are fewer than 128 units. The cost of the tail is at most $\max(U_4,736+U_3,736+384+U_2)=1342$. Thus $P_9\le\max(9728+11054,19456+1342)=20798$.
* For $51{,}200\le r<75{,}776$ the first pair uses 51,200 units, leaving less than 24,576. This costs at most $34{,}816+P_9\le55{,}614$.
* For $75{,}776\le r<77{,}824$ take levels 11 and 10. The tail is below 2,048. Try levels 6, 5 and 3 in turn. The tail costs at most $\max(U_5,1408+U_4,1408+736+U_2,1408+736+200+46)=2390$. In the last case there are at most 23 units left for triples.

Only the last case can reach $53{,}248+2390=55{,}638$. It needs $1280+608+136+23=2047$ units of tail, hence exactly $r=77{,}823$. This last calculation is on paper.

## What changed in review

Chat pointed out which group actually supplies the low thresholds. The corner isolators can hit nearby interior points, so the estimate counts only the three guaranteed hits there. Videos checked the integer estimates and suggested stopping early. Skipping levels 1 to 8 saves 6,120 in depth and raises the margin at 54 groups from 54 to 1,536. The [two-label trim](trim.md#a-smaller-example) goes a little farther at one particular depth.

The question that would change our next choice is whether a way of adding depth can also improve on the leading correction $18K/\log_2 K$. Neither the threshold nor either correction coefficient is known to be optimal for $F_K$.

## Could selecting different counts lower either coefficient?

Start with [the table on page 26](../../../papers/six-in-space/joined/paper.pdf#page=26). Allow four cuts per extra unit for the last $r$ and let the other groups have the largest possible ratio $q/a=L$. This gives (15), with some choices that may have no geometric counterpart. The first pass called it equivalent to the integer test. Videos pointed out that integer $a$ requires rounding up $q/L$. For $L=6$ with one unit of credit that costs another five units of depth. The proof uses the more generous inequality.

The first bound on $x^2(6K-P)/K$ was $18x+36z-126$ in this class. Videos kept the square in two close cases and got 123 in place of 126. Their numerical example at $K=2^{33}-4$ rules out 122. Lean checks [the bound and its limit](../../../papers/six-in-space/joined/lean/CornerCeiling.lean) and [a score attained by the geometry](../../../papers/six-in-space/joined/lean/CornerMatch.lean). The numerical example tests the constant. It says nothing about what can be realised at that depth.

## Can we skip a level?

The [greedy rule](../../../papers/six-in-space/joined/corners.py) tries every affordable top level at depth 4,800,512 and still falls short of five times the depth by 16,660. Its level-13 list starts with 58 groups per side. Use 59 instead. The full set of corner pairs no longer fits. Keep just levels 12 and 10. Recalculating the reserve gives 22,528 units and the score clears five times the depth by 2,048.

[Ten choices](../../../papers/six-in-space/joined/paper.pdf#page=29) cover all 77,824 depths from there up to the next increase in group count. [Lean](../../../papers/six-in-space/joined/lean/CornerPeriod.lean) checks the rule for every later interval as well. The [integer count](../../../papers/six-in-space/joined/period.py) finds the two smallest margins at 4,875,263 and 4,878,335. Each is eight.

At the second depth leave all group counts and the 23 triples fixed. Reverse the order of the pairs. We expect the required reserve to rise because the last pair now has the largest weight. It goes from 23,553 to 28,672. This takes 10,238 more units of depth than we can spend. Restoring the order and increasing the original group count by one per side preserves the reserve. It raises the margin by 4,096 as predicted.

## Can the same calculation cover one earlier depth?

At 4,800,511 the ten-row prescription is silent. We tried removing the restrictions on the choices. Start at any level with any number of groups per side from two up. Use pairs at any levels, including repeats. Give every remaining unit four cuts. [Theorem 9](../../../papers/six-in-space/joined/paper.pdf#page=30) says that even this arithmetic cannot beat five. [Lean checks the cutoff](../../../papers/six-in-space/joined/lean/CornerExact.lean).

Here is a way to catch a false conclusion from that result. Keep the construction at 4,800,512 and [take three cuts away](../../../papers/six-in-space/joined/paper.pdf#page=31). The remaining list still forces 24,004,605 points. That clears five times the new depth by 2,050. A bound on the scores can tell us when to change the method.

The [proof of the removal](../../../papers/six-in-space/joined/lean/CornerRemove.lean) uses a link that hits every mark except the two endpoints. Each endpoint also has an isolator we can remove. Every row still has the first link on the original side. Extra groups lie outside the span. The hit count at every mark drops by exactly one. Away from the marks the original proof ignored isolators, so its lower bound drops by at most one.

If the next depth just adds a final triple then removing three cuts brings the score back to where it started. At 4,878,334 both calculations clear five times the depth by ten. One step later we can borrow the first row of the next interval. Removing three cuts then improves the margin from eight to 6,146. Run `python3 -B papers/six-in-space/joined/period.py 4878335` to see the change. The ten rows with removal cover every depth from 4,800,511 onwards.

[Try the same move on the 57 marks](corners.py). For each of the two matchings we removed the link from the original left end to the first label. We also removed the isolator at the left end. Only the first label still had 84 hits. Removing one isolator there left all 57 marks at 83. The minimum over the polygon was also 83. Taking the last isolator from the second label instead also left 279 cuts. That label fell to 82 and the first stayed at 84.
