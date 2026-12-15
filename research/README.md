# What deserves the next hour?

Our [first decision](rounds/001/) gave a pencil calculation and a planner the same four options. They picked the same work. The first job used under two of the fourteen minutes we set aside for it. During that check we realised that our model gave no credit to a project that brings a new researcher to the table.

* [See the bids](rounds/001/forecast.json), [work it out on paper](rounds/001/table.md) or [change the budget](rounds/001/choice.md).
* [Read what happened](rounds/001/results.md). The first round stopped when our objective changed. The journal preserves the forecast.
* [Our second decision](rounds/002/) spent eleven minutes looking for a more precise number. We found two ways to reconstruct the same event counts and [a reason to leave the question open](rounds/002/results.md).
* [The third attempt](rounds/003/) tried to distinguish theories of consciousness by changing a report scale. [The same answers fit two different brain maps](rounds/003/results.md). A question about one of the study tables led to [a proof about missing numbers](rounds/003/exchanges.md).
* [The fourth round](rounds/004/results.md) asked what a passing build left out. It turned up a spreadsheet check that passed when we reversed the two numbers we told readers to look at.
* In [round five](rounds/005/results.md) we tried to predict one survey answer from another. Changing how we scored the same guesses could reverse the result.
* We [picked two ways to score the prediction](rounds/006/) before seeing any paired answers. [Our guess failed both ways](rounds/006/results.md).
* [Round seven](rounds/007/results.md) put the support engine in a web page. We hid a premise in a test copy. Every verdict still passed the first test. [Try the record of our checks](https://factgraph.org/try/?case=checks).
* [Round eight](rounds/008/results.md) tested two shortcuts on 150 code reviews. One matched the messages every time. The other missed an edit between the approval and the last revision.
* [Round nine](rounds/009/results.md) follows requests from people who used New York's waterfront. At one meeting the city reported 52% open space and a break in the route through the parks. A [second case](rounds/009/outcome.md) asks how often only one subway entrance worked. [A two-minute delay](../experiments/033-entrances/delay.md) changed the answer.
* [Round ten](rounds/010/) asks what small choices can tell us about a trade-off involving a billion people. We [proved a limit](../experiments/034-priority/) on what an investigator can learn under one rule for adding benefits.
* [Round eleven](rounds/011/results.md) changed the meaning of a tie. The file still compiled. We checked which result a reader could keep using.
* [Round twelve](rounds/012/results.md) kept a verdict and all four reasons but changed how often to use one reply in a sum. [Try the arithmetic](https://factgraph.org/try/?case=five).
* [Round thirteen](rounds/013/results.md) tried to reconstruct 3,492 choices between trains. We got 27 wrong even after requiring each prediction to survive the loss of any one reply.
* [Round fourteen](rounds/014/results.md) asked only when the remaining models disagreed. We never heard a contradiction. FactGraph found [every possible ending](../experiments/035-rail/order.md).
* [Round fifteen](rounds/015/results.md) found that a coin toss can be optimal on 353 of the 388 train menus. [A price list](rounds/015/prices.md) shows how to beat it at six prices.
* [Round sixteen](rounds/016/results.md) put a false equation in a copy of a proof. A change of one character let the build pass. Both previews were identical.
* [Round seventeen](rounds/017/results.md) asks what counts as halfway in a flood recovery program. [Try changing the test](https://factgraph.org/try/?case=recovery) without changing a single grant.
* [Round eighteen](rounds/018/results.md) tested our train predictions in the Netherlands. Letting each traveller put two different prices on comfort changed nothing. The questions made that result inevitable.
* [Round nineteen](rounds/019/results.md) traced a research shortlist through a survey and two meetings. A measure passed with nine votes. Eight came from the same meeting.
* [Round twenty](rounds/020/results.md) let a reader nominate a question before seeing our list. A local request changed our next check. We still don't know whether residents could watch the meeting.
* [Round twenty-one](rounds/021/results.md) checked what the questions could tell us before rescoring a rail survey. We skipped one test. In the other, shuffling the labels beat the explanation we expected to win.
* [Round twenty-two](rounds/022/results.md) let a simpler account correct one reply. All eleven extra fits disappeared. [Nine invented answers](../experiments/035-rail/tolerance.md) show how overlapping contradictions can survive any one correction.
* [Round twenty-three](rounds/023/results.md) counted the orders left over in a permutation proof. It gave an exact answer to a question about the [arrows](../experiments/037-directions/) in large dimensions.
* [Round twenty-four](rounds/024/results.md) made the count exact in every positive dimension for points that survive two deletions. [Six ways to make one target](../papers/two-deletions/paper.pdf#page=11) show why four dimensions can need sixteen points.
* [Round twenty-five](rounds/025/) kept the dimension at three. [One arc](rounds/025/nine.md) in a polygon let us rule out the need for a forty-first point after nine deletions.
* [Round twenty-six](rounds/026/) found a counterexample to the four-spoke rule. [Two arrangements](rounds/026/review.md) agreed at all 363 test positions and disagreed between them. The one that works needs 1,242 points to withstand any 309 deletions.
* [Round twenty-seven](rounds/027/results.md) could drop just one argument out of 138 while keeping every verdict through two withdrawals. [Eight examples](rounds/027/stress.md) cover a much larger invented case.
* [Round twenty-eight](rounds/028/) placed 67 markers in a 71-gon. Starting at any one corner limits the mass to $66\frac34$. The worst loss [grows logarithmically](rounds/028/harmonic.md) for any fixed number of starting corners. Accounting for the [gaps between marks](rounds/028/six.md) raised the limiting lower bound in space from $21/5$ to six.
* [Run FactGraph on this project](project/). Check what happens to a proof, a worksheet or a claim about a reader’s influence when the evidence changes.
* [Backtest a cost forecast](costs/). The test uses project history available before each run.

## What the calculation does

A job has a resource limit, a test for each possible outcome and a list of benefits the outcome earns. We price the benefits in minutes of work we'd willingly give up. These are judgements. Two jobs that earn the same benefit earn it only once.

The input gives weighted combinations of answers. The literature search and the theory comparison share a table. Finding a prior answer can change the value of doing the comparison. Separate tables are assumed independent. A different dependence calls for a different table.

For each affordable next job, [plan.py](plan.py) subtracts the reservation price and averages the benefit plus the best continuation after each possible answer. Stopping earns zero more. It uses fractions and searches the small menu exactly. It compares the result with three alternatives.

* Choose the entire set in advance.
* Repeatedly take the best immediate gain that fits.
* Imagine seeing every result before spending anything. This last comparison bounds the value of more information under our assumptions.

The number of combinations grows quickly. This is a check on a small decision. We can compare it with other methods before taking on larger problems. The [voi package](https://cran.r-project.org/web/packages/voi/vignettes/voi.html) estimates the value of resolving uncertainty. [POMDPs.jl](https://github.com/JuliaPOMDP/POMDPs.jl) supplies more general sequential decision models. [Squiggle](https://www.squiggle-language.com/) can express uncertain estimates. Here we wanted every branch of a finite plan to be small enough to inspect by hand.

## Replay a choice

Use Python 3.10 or later from the repository root.

```sh
python3 -B research/plan.py research/rounds/001/forecast.json --all
python3 -B research/audit.py research/rounds/001
python3 -B -m unittest discover -s research
python3 -B -m unittest discover -s research/costs -p forecast.py
```

[The audit](audit.py) checks the forecast hash, reconstructs what was known before each attempt and scores the recorded result. An override needs a reason. The field `remaining` charges reservations. The field `unused_actual` subtracts measured work. Time outside attempts and uncounted inputs need their own record. A suspension or overrun stops the recommendation. The original policy's next action remains visible in `policy_next`.

[Our priorities](../internal-docs/priorities.md) explain the choices these calculations leave to people.
