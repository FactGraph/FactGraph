# When some of the 27 are the same people

[Build a fictional group](https://factgraph.org/blog/the-same-27/#try) or [open the case with 27 in both groups and 19 repeats](https://factgraph.org/blog/the-same-27/#example/27/19).

Take the [eight counts](repeat.md) for the replication group of 73 people. The two groups of 27 are the people with a deactivation in the superior frontal gyrus for faces and those with a deactivation there for false fonts. Let $t$ be the number in both groups. A **pair** means the person also has an activation in the occipital pole for the same category. Let $m$ be the number of people with pairs in at least two categories.

All integer overlaps $0 ≤ t ≤ 27$ are possible. Given one of them, the exact range is

$$
\max(6, 8-\lfloor t/2\rfloor, t-8) \le m \le \min(53,77-t).
$$

| People in both groups of 27 | Fewest with repeated pairs | Most with repeated pairs |
| ---: | ---: | ---: |
| 0 | 8 | 53 |
| 2 | 7 | 53 |
| 4 | 6 | 53 |
| 14 | 6 | 53 |
| 15 | 7 | 53 |
| 24 | 16 | 53 |
| 27 | 19 | 50 |

## Why the ends move

There are at least 89 and at most 107 pairs. [This already gives 6 and 53](repeat.md#five-people-would-leave-us-one-short). Three further limits depend on $t$.

* **Near zero.** Give each person room for one pair. Give the $m$ who repeat room for two more each. Only people in both groups of 27 can have all four. Hence $73+2m+t ≥ 89$. With no overlap, at least eight people have to repeat.
* **Near 27.** At most four people miss the activation for faces, and at most four miss it for false fonts. At least $t-8$ people have both pairs.
* **The upper end.** The two groups together contain $54-t$ different people. Anyone else who repeats needs both an objects pair and a letters pair. There are only 23 deactivations for letters. That gives $m ≤ 77-t$.

## How to make each arrangement

Fix the two groups in advance. For example, start the first at person 1 and the other at person $28-t$. Each runs for 27 consecutive people. Keep these groups in exactly the same positions throughout.

The recipe below assigns **pairs** first. We can always fill the remaining responses. For faces and false fonts, leave the deactivations in place and add activations outside the 27 until their count reaches 69. There are 46 people outside each group. We need at most 46 more activations. For objects and letters first add any missing deactivations outside their pairs. Fill up the activations outside those deactivations. These two categories have at least 26 and 17 pairs respectively, so there is room.

### Make the fewest

Keep 23 pairs in each group of 27. Aim to have $x$ people with both pairs, where $x$ is as close to six as possible between $\max(0,t-8)$ and $t$.

We need four misses for faces and four for false fonts. Put $t-x$ of the eight misses on distinct people in the intersection. Use up to four faces misses there first. Put the remaining misses for each category in the part of its group outside the intersection. If $t ≤ 23$, each group has at least four such places. If $t > 23$, all eight misses were used inside.

Now $x$ people have two pairs, $46-2x$ have one and $27+x$ have none. Supply 26 objects pairs and 17 letters pairs.

* If $x ≥ 6$, put as many as possible of each on the $x$ people with both pairs. We still need $26-x$ objects pairs and at most $\max(0,17-x)$ letters pairs. These fit on different people among the $27+x$ with no pairs. Only the original $x$ repeat.
* If $x < 6$, we have $x=t$. Take the $x$ people with two pairs and add enough people with one pair to reach $m=\max(6,8-\lfloor x/2\rfloor)$. Give everyone in this group both an objects and a letters pair. The $43-2m$ pairs left fit on separate people among the $27+x$ with none because $2m+x ≥ 16$.

### Make the most

Turn every deactivation into a pair. That starts us with $t$ people already repeating, $54-2t$ with one pair and $19+t$ with none. We have 30 objects pairs and 23 letters pairs left.

* If $t=0$, give one pair each to 53 of the 54 people with one.
* For $1 ≤ t ≤ 24$, give both new pairs to $t-1$ of the people with none. That leaves $55-2t$ pairs, one more than the number of people with a single pair. Give one each to those people and put the spare pair on someone in the original intersection. We have $t+(t-1)+(54-2t)=53$ people repeating.
* For $25 ≤ t ≤ 27$, give both new pairs to 23 people with none. Give one objects pair to everyone with a single pair. Put the remaining objects pairs in the original intersection. The count is $t+23+(54-2t)=77-t$.

### Visit every number in between

Both endpoints have the same column totals and the same two groups of 27. In any other column, move a 1 from someone who needs to lose it to someone who needs to gain it. Repeat until the second arrangement is reached. The donor can only lose a pair and the recipient can only gain one. So the number who repeat changes by at most one per move. The path has to visit every integer between its ends. It needn't climb at every step.

## Checks

[The generator](../../docs/blog/the-same-27/pairs.js) makes the endpoints and walks that path. [A separate test](linked.test.js) checks the inequalities for all 256 possible eight-bit records of one person. It tests all 28 overlaps against all 74 possible headcounts and reads back 1,241 allowed combinations from the generated CSV files. It checks the two fixed groups, the headcount and the eight counts against [the extract](counts.csv).

Run `node --test experiments/030-overlap/linked.test.js` from the repository root. The [Lean proof](../../proof/Headcounts.lean) covers the bounds **before** we specify the overlap. It doesn't prove this conditional calculation.

To test the controls with Playwright, Chromium and WebKit installed, run `node experiments/030-overlap/check_linked.cjs`. Supply `https://factgraph.org/blog/the-same-27/` as the last argument to check the public page. It reads the on-screen records, both rings and the downloaded totals separately from the generator. It also checks the static view without JavaScript.

We [wrote down the five limits](https://github.com/FactGraph/FactGraph/blob/7db7147/research/rounds/003/repeat.md#a-question-from-the-display) before building the controls. The questions came after we read the table. The assignments show what fits those counts alone. Nothing in this calculation tells us which overlap or headcount the researchers saw.

## What would establish the actual counts?

A person who has the research team's outputs can answer both questions without releasing scans or individual records. The [table program](https://github.com/Cogitate-consortium/cogitate-msp1/blob/e60764df21ab63d39ffa726a0dd38c2b6f1e3e9a/coglib/fmri/putative_ncc_tables/02_putative_ncc_subject_level_tables.py#L155-L195) writes two kinds of file. A filename containing `_sub_` might sound like the one to use. It contains the percentage. The `_voxels_` files have a column for each person.

1. Establish that the files came from one run on the replication group, with the same people **in the same order**. The program fixes the order before it loops over categories. It writes the files without column headers. A permutation of one file could change the overlap and leave every published percentage intact.
2. Read row `Pole_occipital` from the activation files and `G_front_sup` from the deactivation files. The [names](https://github.com/Cogitate-consortium/cogitate-msp1/blob/e60764df21ab63d39ffa726a0dd38c2b6f1e3e9a/coglib/fmri/putative_ncc_tables/02_putative_ncc_subject_level_tables.py#L93-L100) include `Face`, `Object`, `Letter` and `FalseFont`. For example, one [output name](https://github.com/Cogitate-consortium/cogitate-msp1/blob/e60764df21ab63d39ffa726a0dd38c2b6f1e3e9a/coglib/fmri/putative_ncc_tables/02_putative_ncc_subject_level_tables.py#L20-L26) is `C_Face_Deactivation_voxels_not_A_or_B.csv`.
3. Turn a positive count into 1 and zero into 0. Check all eight totals against [the table](repeat.md). Count positions with two ones in the deactivation rows for faces and false fonts. That gives $t$. In each position, count categories with both an activation and a deactivation in the chosen regions. The number of positions with at least two such categories gives $m$.

We checked the [code tree](https://github.com/Cogitate-consortium/cogitate-msp1/tree/e60764df21ab63d39ffa726a0dd38c2b6f1e3e9a) on 15 December 2026. We found the program but no matching output CSVs there. The [data descriptor](https://pmc.ncbi.nlm.nih.gov/articles/PMC13213011/#Sec14) describes raw and BIDS bundles. The [demo](https://github.com/Cogitate-consortium/cogitate-msp1/blob/e60764df21ab63d39ffa726a0dd38c2b6f1e3e9a/coglib/fmri/readme.md#L31-L36) covers four people. We didn't inspect the full scan bundles. These checks leave open whether someone has already shared the eight outputs elsewhere.
