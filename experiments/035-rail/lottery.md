# Sixteen short interviews

[Round fifteen](../../research/rounds/015/) asks how much work it takes to give **each** incompatible set of replies a fair chance of being heard. This example comes from the choices on offer. We don't need to know which train anyone chose.

## Check it without a solver or the survey

```sh
python3 -B experiments/035-rail/lottery.py
python3 -B experiments/035-rail/threshold.py 13
python3 -B -m unittest discover -s experiments/035-rail -p test_lottery.py
make proof-hidden
```

The first command verifies the two lotteries below. The second checks [the price list](../../research/rounds/015/prices.md). The last runs Lean on [the earlier result about repairs](../../proof/Hidden.lean) and [the new counting argument](../../proof/Audit.lean). Lean checks neither the Python nor the survey.

## The model

Label nine binary questions `a` through `i`. Name a sheet by the questions it answers yes. The empty name means nine no replies. Here are the rules.

* A yes to `a` requires `c` and `f`. A yes to `b` requires `g` and `h`.
* A yes to `c` requires `e`. A yes to either `e` or `f` requires `i`.
* We can't have both members of any pair `di`, `eh` or `gi`.

Exactly 19 sheets fit. Three menus in the Swiss survey give this family after permuting questions and reversing which train counts as yes on some of them. To check the match, first call the less frequent side yes in each column of the 19 possible sheets. Order the columns by the frequency of yes. Try every order among columns tied for frequency. With the first column worth one, the next two and so on in powers of two, take the lexicographically first sorted list of 19 numbers. The lists match exactly when the families agree up to these choices of labels. This uses no passenger's reply frequencies.

## What a ticket says

Take one line of [tickets.txt](tickets.txt) uniformly from the chosen group. A letter asks that question. Read the interview for no first and the interview for yes second. A period returns the sole matching sheet. An exclamation mark flags a contradiction. For instance `a.!` asks `a` and stops. A no leaves one possible sheet and a yes rules out all of them. Such a fragment is legal only after previous questions have left those possibilities.

[The checker](lottery.py) splits the full set of 512 sheets at each letter. It refuses repeated questions along a path, a premature stop, a false flag, missing branches and trailing instructions. It adds up costs and flags separately on **each** sheet. The guarantees below count every person, including anyone who could give an incompatible sheet.

### The first seven tickets identify the sheet

The largest total depth on any sheet is 31. To see why no lottery can beat $31/7$, put one token each on `d` and `dg`. Put two each on the empty sheet and on `gh`, `dgh`, `ei`, `fi` and `cefi`. This gives 14 tokens. Find the cheapest deterministic tree by charging a question one unit per token that reaches it. Every sheet in the family still needs to be identified.

At a singleton pay zero. Otherwise pay the total weight and the cheapest sum of the two child costs over all separating questions. A question with a unanimous answer among the remaining sheets can only add cost here. [The recurrence](lottery.py) gives 62. So even with randomisation the maximum expected depth is at least the weighted mean $62/14$. The tickets attain it.

### The last sixteen tickets also check the answers

Each incompatible sheet gets flagged on at least eight tickets. No sheet needs more than 106 questions in total. The worst mean cost is $106/16=53/8$.

For a lower bound take just four compatible sheets. Use the empty sheet, `gh`, `ei` and `hi`. Flip each of the nine positions on each. Discard the compatible results and count each remaining sheet once. There are 19. By [the counting argument](../../research/rounds/015/boundary.md) the worst price on the compatible sheets alone must be at least $9-19/8=53/8$. That settles both ways of charging.

If we asked everything on heads and ran the very best identification lottery on tails, we'd pay $47/7$. The new lottery saves $5/56$ of a question at worst. We would keep the coin for a real interview without further evidence about the costs to people.

## How we found the tickets

We used the linear programming tools from [the earlier forecast check](../017-forecasts/independent.py). The search used SciPy 1.18.1 and HiGHS. Here is the optimisation in case someone wants different tickets. Any feasible solution at the stated cost will do.

1. Make a node for every pattern of asked positions and replies still consistent with a model sheet. The empty pattern has supply one. Each other pattern receives the sum of the incoming question weights. Multiple orders can reach the same pattern.
2. Spend this supply on unasked questions or stop. A stop is legal only with a single compatible sheet. A question of weight $w$ sends the **same** $w$ to each of its two answers. These are probabilities conditional on a fixed sheet. They are never split according to a prior on what people say. A branch leaving no possible sheet flags at once.
3. On each of the 512 sheets, add the weights of the matching stops and flag branches times their depths. Minimise the largest such total. On incompatible sheets also constrain the sum of matching stop weights to at most one half for the second lottery.
4. The second search had 3,904 patterns and 16,800 actions. A first solve hit a 20-second limit. An interior point solve gave a tentative price. We recognised the lower bound from the four sheets the solver weighted. To get small whole numbers, fix that price, minimise the sum of all action weights and keep actions with positive weight. Scale the supply and budgets by the ticket count and require integral actions. Sixteen worked. Eight failed on that restricted list. We don't know the fewest tickets.
5. Take one available action at the root and one in each branch it needs. Subtract one from the counts of those actions and repeat. Both children of an asked question have a unit available. Induction on depth gives complete tickets. Throw away the numerical search and check the tickets with integer counts.

Replacing line 11 with a second copy of line 8 retains the exact price. Every individual tree is still legal. Some sheets now get flagged on only seven tickets. [The test](test_lottery.py) checks this failure and verifies that reversing the order within each lottery does no harm.

## How often do these rules arise?

Download the [same survey file](method.md) as before. With `data` set to its path, use

```sh
uv run --no-project --python 3.14 --with rdata==1.1.0 \
  python -B experiments/035-rail/lottery.py "$data"
uv run --no-project --python 3.14 --with rdata==1.1.0 \
  python -B experiments/035-rail/depths.py "$data"
```

The first command should give 35 menus with a gap, eight with more than $2^D$ sheets among those, four with 19 sheets and three matching this family. The second should reproduce [depths.json](depths.json). The three numbers on each line give maximum degree, optimal deterministic depth and worst depth when splitting as evenly as possible. We count each of the 388 menus once. The shared loader verifies the file hash and checks the choice column, but neither replay uses the replies to choose an interview or score its cost.
