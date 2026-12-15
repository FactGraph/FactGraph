# How many people need more than one row?

You have a nonempty rectangular table. Cell $(i,j)$ gives the number $a_{ij}$ of people who meet condition $(i,j)$. All cells refer to the same $N$ people. Each person either hits or misses each cell. The counts are integers from 0 to $N$. We impose no other restrictions.

Imagine a separate copy of the table for each person. Mark the cells that person hits.

* **Same** means the person has a full row.
* **Varying** means every column has a hit.
* **Extra** means every column has a hit **and** every row has a miss.

Every full row covers the columns. So at any particular assignment of people, the extra count is the varying count minus the same count. Maximising that difference takes more care than maximising the two counts separately.

## Formula

For row $i$, consider someone counted as extra. The person misses some cell in that row. Another row must cover that column for the same person. In column $j$ there are $N-a_{ij}$ misses available in row $i$ and at most $\sum_{h\ne i}a_{hj}$ people with a hit elsewhere. Count up to the smaller of these two numbers, then sum over columns.

$$
R_i=\sum_j\min\left(N-a_{ij},\ \sum_{h\ne i}a_{hj}\right).
$$

For column $j$ the same person hits some cell. That row needs a miss in another column.

$$
C_j=\sum_i\min\left(a_{ij},\ \sum_{\ell\ne j}(N-a_{i\ell})\right).
$$

**The largest possible extra count** is the smallest of $N$, all $R_i$ and all $C_j$. The row and column arguments prove the upper bound. Computing row and column sums once gives a number of arithmetic operations linear in the size of the table. Constructing an assignment can take longer.

**The smallest possible extra count** is

$$
\max\left(0,\ N-\sum_i\min_j a_{ij}-\sum_j\min_i(N-a_{ij})\right).
$$

Both endpoints are attainable. [Only one number can be missing in between](gaps.md). If two people have one hit between them in every cell of a two-by-two table, they have complementary patterns. A person qualifies as extra exactly when their two hits occupy opposite corners. Either both qualify or neither does.

## A shortcut when a table loses its entries

Suppose we have $N$, the row sums $s_i$ and the column sums $t_j$. We know they come from a valid table with $c$ columns. **Every table with those sums has the same maximum extra count.** So if this maximum is all we need, we can stop looking for the missing cells.

Consider the row formula. Add $a_{ij}$ to the smaller of the two numbers in each term. We get $\min(N,t_j)$. This gives

$$
R_i + s_i = \sum_j \min(N,t_j).
$$

For the columns, row $i$ needs at least $f_i=\max(0,s_i-(c-1)N)$ people who hit every cell in that row. In any one column those people use up hits that can't count towards extra. The term in $C_j$ for row $i$ is exactly $a_{ij}-f_i$, since the other columns have $(c-1)N-s_i+a_{ij}$ misses in that row. Hence

$$
C_j + \sum_i f_i = t_j.
$$

It suffices to check the row with the largest sum and the column with the smallest sum. Taking the smaller of these two bounds and $N$ gives the maximum.

The **minimum** can change. Take two people and these tables.

| Table | Row 1 | Row 2 | Fewest extra | Most extra |
| --- | --- | --- | ---: | ---: |
| A | 1, 1 | 1, 1 | 0 | 2 |
| B | 2, 0 | 0, 2 | 2 | 2 |

Every row and column in either table adds up to two. In A we could give the first person all four hits. In B both people have exactly the two diagonal hits and both must count as extra.

We found the shortcut while writing a calculator. [The Python code](overlap.py) uses the original cell formulas. The [calculator](https://factgraph.org/overlap/#calculator) uses only the sums for the maximum.

## Minimum

Anyone outside the extra group has a full row or an empty column. The row minima bound how many people can have each full row. The column minima of the misses bound how many can have each empty column. Subtracting these allowances gives the lower bound.

Assign different people to each full row up to its allowance, then to each empty column, stopping when everyone has a place. No cell has more required hits or misses than its totals allow. No person has been promised both a hit and a miss in any cell. Complete each cell to its published size using anyone still free there. If some people had no place, we have used every allowance. Those people must all qualify as extra.

## Maximum

Let $k$ be the claimed maximum. For $k=0$ any arrangement works. Otherwise reserve one miss per row and one hit per column for each of $k$ people. The first step reserves the right *numbers*. The second step makes each reservation belong to a particular person.

### 1. Reserve the counts

Build a flow network. There is one requirement for every row and one for every column.

| From | To | Capacity |
| --- | --- | ---: |
| Source | Each requirement | $k$ |
| Row $i$ | Cell $(i,j)$ | $N-a_{ij}$ |
| Column $j$ | Cell $(i,j)$ | $a_{ij}$ |
| Each cell | Sink | $k$ |

A unit from a row requests a miss. A unit from a column requests a hit. Each cell has only $k$ places for the selected people.

We show that every requirement can send $k$ units. By [integral max-flow and min-cut](https://courses.csail.mit.edu/6.854/17/Scribe/s9-maxflow.html), it suffices to check each cut. Let $I$ and $J$ be the rows and columns on the source side. The other requirements already cost $k$ each in the cut. We need a further $k(|I|+|J|)$.

For a given cell, a cut pays either $k$ for the edge to the sink or the sum of the incoming capacities from the selected requirements. When both endpoints are selected this sum is $N$, so the cut pays at least $k$. When only one is selected the charge is at least that incoming capacity capped at $k$.

* **Only rows or only columns.** Each selected row has at least $R_i\ge k$ misses in total. Capping each summand at $k$ still gives at least $k$. The selected rows use disjoint cells. For columns use $C_j$ and hits.
* **At least two rows and two columns.** Cells between them already cost $k|I||J|\ge k(|I|+|J|)$.
* **One row $i$ and one or more columns.** The $|J|$ shared cells pay $k|J|$. In each unselected column there is a charge for misses in row $i$. In each selected column there are charges for hits outside row $i$. Before capping, the sum of these charges is at least $R_i$. Even after capping, they pay at least the remaining $k$.
* **One column and several rows.** Exchange hits with misses and transpose. The last argument applies with $C_j$.

These cases exhaust the cuts, including the empty choice. We can therefore make the reservations with integer counts.

### 2. Give the reservations to people

Make a bipartite multigraph. On the left are the requirements, on the right the cells. Join them by one edge for each reserved unit. A requirement has degree $k$ and a cell has degree at most $k$. By [König's edge-colouring theorem](https://uwaterloo.ca/combinatorics-and-optimization/sites/default/files/uploads/documents/co_wdowinski_ronen_masters_research_paper.pdf#page=12), we can colour the edges with $k$ colours so that incident edges have different colours.

Here is the construction. Add one edge at a time. Choose colour $a$ missing at the left endpoint and $b$ missing at the right. If $b$ is already free on the left, use it. Otherwise follow the alternating path starting on the left with colour $b$, then $a$, and so on. It cannot reach the right endpoint. Such a path would have odd length and arrive on a $b$ edge where $b$ is missing. Exchange the two colours along the path and use $b$ for the new edge.

Each colour represents one person. Every colour now has a reservation at each requirement. No colour has two reservations at the same cell. Finally, fill every cell to its published total. There is enough room because the reserved hits and misses fit their respective capacities. All $k$ people qualify, which meets the upper bound.

## The separate rules

For a full row, the most people possible is the smallest cell count in it. The fewest is $N$ minus the sum of its misses, floored at zero. These are the usual [Fréchet bounds](https://dberleant.github.io/papers/Sandia04.pdf#page=21). Within a row, nest the hit sets to reach the upper endpoint. Spread the misses around a circle of $N$ people to reach the lower one.

For **same**, place the full-row groups as disjointly as possible to maximise their union. To minimise it, nest the smallest possible groups. If there are $c$ columns, the two endpoints are

$$
\max\left(0,\max_i\left(\sum_j a_{ij}-(c-1)N\right)\right)
\quad\text{and}\quad
\min\left(N,\sum_i\min_j a_{ij}\right).
$$

For **varying**, an empty column disqualifies a person. Apply the previous result to the transposed table of misses, then subtract from $N$ and reverse the endpoints.

The code in [overlap.py](overlap.py) uses all three constructions. The [checks](test_overlap.py) also count outcomes by enumerating the possible individual patterns on small tables. We use standard results from probability bounds and graph theory. We haven't established priority for the formula.

## What Lean checks

[Overlap.lean](../../proof/Overlap.lean) takes finite row and column types and integer counts. `Attain n a k` asks for a group of size $k$ inside the people who meet the extra rule. Other people may meet the rule too.

* `attainable_iff` proves that such a group exists exactly when $k$ is at most the population size and passes every row and column bound.
* `margins_iff` gives the test using the sums. `same_margins` proves that any two valid tables with the same row and column sums admit the same upper bounds on the extra count.
* `outside_iff` gives the corresponding criterion for $k$ people outside that group. Use the complement to get the minimum.
* `endpoints` checks the 17 marked rows. It proves that 65 can meet the extra rule, 66 cannot, and all 73 can be outside.
* `at_least_five` and `five_attained` compare those regions with the occipital pole. At least five people with activations for all four categories in the pole have no one marked region with activations for all four. Exactly five is possible. The [choice of signs and regions](README.md#a-result-that-depends-on-the-choice-of-regions) matters.
* `varying_covers_all` constructs a case where all the people with four pole responses have coverage if the region can change. The 65 construction leaves eight people out. Make four miss faces in the pole and the other four miss objects there.

The proof uses [Hall's marriage theorem in Mathlib](https://github.com/leanprover-community/mathlib4/blob/v4.25.2/Mathlib/Combinatorics/Hall/Finite.lean). Give each requirement $k$ copies. A cell offers the first tickets to row copies and the last to column copies. The union contains all $k$ tickets whenever both requirements apply. The same cut inequalities prove Hall's condition. For colouring, the proof completes the graph to a regular bipartite multigraph and removes one perfect matching at a time. Python uses augmenting paths and colour exchanges instead.

[Gaps.lean](../../proof/Gaps.lean) imports this result. It checks the [exact counts](gaps.md#checks-and-scope), including every number from zero through 65 for the 17 activation rows.

Run `make proof-overlap` from the root. The target checks the Lean input definitions against the extracted counts. Lean checks the theorems on those numbers using the standard axioms it prints. A [separate test](test_study.py) checks the synthetic assignments. The interpretation of the paper, the PDF extraction and the Python implementations remain outside the formal proof.
