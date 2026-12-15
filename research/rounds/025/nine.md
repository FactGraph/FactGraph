# Nine deletions and one fixed arc

15 December 2026 UTC · [First count](crossings.md) · [Paper, pages 7–9](../../../papers/three-dimensions/paper.pdf#page=7) · [Integer check](anchors.py)

At depth ten the tetrahedron needs 40 points. The first draft gave 49 as the upper bound. The draft's own tables already did better. Chat spotted this on review and pushed the bound to 41. We can rule out 41 as well.

## What the lengths leave out

An arc records the consecutive vertices that one half-plane contains. Every vertex has exactly ten hits. A crossing needs at least ten eligible arcs. Counting all rotations lets us forget the starting positions. That made the proof through eight deletions short. Did it discard the very information needed to reach nine?

We first allowed any nonnegative integer counts of arc lengths that obey the vertex total, at least $m$ singleton arcs in total, and the sum over all rotations of each quadrilateral. Here are three ways to pass those tests with 41 arcs. Each list starts at size one. Omitted sizes have count zero.

| Vertices | Counts by size |
|---:|---|
| 15 | 15, 5, 4, 5, 2, 0, 5, 0, 2, 3 |
| 16 | 16, 3, 6, 5, 0, 1, 2, 2, 1, 0, 5 |
| 17 | 17, 4, 4, 3, 0, 0, 0, 9, 0, 0, 0, 3, 1 |

These lists give no starting positions. They do not establish that any polygon or family of half-planes could realize them.

## What to keep

If one arc of length ten occurs on a 15-gon, we may name its first vertex zero. We can now give a crossing at one position a different weight from a rotated copy. A count in which the known arc uses much less than its allowance might exclude 41.

To find a suitable length, we removed one possible size or a pair of sizes and repeated the rotation test. The first list of inequalities in the paper says that, if 41 sides are needed, a 15-gon has to have a length-ten arc. A 16-gon needs an arc of size eight or nine. A 17-gon needs one of size thirteen. All other polygon sizes have already been excluded.

For the second count we used linear programming to put weights on individual quadrilaterals and vertices. We searched for small integers on the resulting support. SciPy and HiGHS found the lists. To verify them, start with the integers on the page. We did not use any verdict or numerical tolerance from a solver in either proof check.

| Vertices | Possible sizes of chosen arc | Required | At most |
|---:|---|---:|---:|
| 15 | 10 | 790 | 789 |
| 16 | 8 or 9 | 3,580 | 3,579 |
| 17 | 13 | 4,840 | 4,839 |

Chat pointed out how little room was left in the first count and checked the new argument. Videos independently counted the printed lists by growing each arc until it reached the second corner. Two consecutive corners lie on different diagonals, so that is the first length that passes. For the last row we only claim a saving of 51. There are 52 spare hits at the chosen start. The smaller saving suffices.

## Could the check miss a bad list?

We kept the number of crossings fixed and changed one corner of the first quadruple. Swapping the order of two tests should leave the proof intact. Replacing vertex 7 by 6 might cost a hit. The first change passed. The second failed in Lean and in a separate Python count. An arc containing vertices 2 through 6 can now pass 31 tests but has an allowance of 30.

The [verification guide](../../../papers/three-dimensions/) includes a way to check the typeset lists. We compared all 770 arc placements to the second inequality. Lean also verifies the reduction from ordinary finite sets of points in three dimensions. The Python check starts at the tables.

The first case left open here is ten deletions. Increasing the number of tests can buy another isolated case. A proof of the [polygon mass condition](README.md) would settle every remaining case at once. The [390 arcs](crossings.md#an-arc-count-that-cannot-be-a-cover) show why a method that only counts eligible arcs eventually has to change.

## Checking the whole project

Before the full run we allowed 814 seconds. The last run took 654. We allowed 130 more for the increase from 191 to 321 seconds on a [trial of the proof](../../project/README.md) and another 30 for the final lists. [The check at 86816f1](../../costs/README.md#twenty-seventh-scored-run) took 992.221 seconds on a fresh worker. The increase for the combined geometry proof was 166.457 seconds. We underestimated the time needed by the other steps.
