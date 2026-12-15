# Can an interviewer tell when a priority is absolute?

Ask someone to compare relief for one person with a moment of pleasure each for a thousand people. If they prefer relief, ask about a million. Keep raising the number until they switch.

If relief has any finite value in units of pleasure, that interview ends. If relief has absolute priority, it lasts forever.

Could you do better by jumping to a random number? Pick any distribution you like, even one with infinite mean. You can also invent new questions as you go. Suppose you want to finish with probability one and promise the following.

> For every finite weight, the chance that I mistakenly announce absolute priority is at most 5%.

Then **when priority really is absolute, you can announce it at most 5% of the time**. The promise has to hold for every finite weight, however large. This is the part that matters.

## Why a huge random question doesn't help

Consider two kinds of benefit H and L. Under absolute priority, compare counts of H first. If those tie, compare counts of L. Under a finite rule, H is worth $t$ times as much as L. Assume exact answers and a common rule throughout.

Run the interview under absolute priority. On a particular run that ends, look at the largest number $M$ of Ls on either side of any question. Zero is fine if the interviewer skipped the questions.

Now run the interview again with **the same random choices** and a finite value $t>M$. A difference of even one H outweighs any difference in Ls on this run. When the H counts tie, both rules compare Ls. So the replies agree. The next question depends only on what the interviewer has seen and the random choices. They ask the same questions and reach the same verdict.

A sceptic could point out that we picked $t$ after seeing how the run went. To get a statement about one fixed value, group the runs. Take all the runs that declare absolute priority and never ask about more than 1,000 Ls on either side. On every one, the single finite value 1,001 would get the same verdict. So this whole group has probability at most 5%.

Raise the cutoff. Each larger group still has probability at most 5%. Every run that declares absolute priority after finitely many questions eventually belongs to one of the groups. Their union therefore has probability at most 5%.

This is the same idea as [coupling two experiments](https://people.math.wisc.edu/~roch/mdp/roch-mdp-chap4.pdf) in a [test between distributions](https://www.stat.yale.edu/~yw562/teaching/598/lec04.pdf). The argument about groups of runs works even if some interviews never stop.

## How much time would certainty cost?

Let $\alpha$ bound the chance of saying “finite” under absolute priority. Let $\beta$ bound the chance of saying “absolute” under **any** finite rule. Let $\delta$ bound the probability of failing to finish under absolute priority. The three possible outcomes on a run under absolute priority give

$$
\alpha+\beta+\delta\ge 1.
$$

Demand at most 5% error in each direction and the procedure must leave at least 90% of interviews unfinished when priority is absolute. Insist on finishing almost surely and the larger worst-case error has to be at least half. Flipping a fair coin already achieves half.

The trade-off is exact. For $\alpha+\beta\le1$, say “finite” immediately with probability $\alpha$ and “absolute” immediately with probability $\beta$. On the remaining runs ask about one L, two Ls, four Ls and so on until H loses or ties. Then say “finite”. Every finite weight eventually loses or ties. Under absolute priority the remaining runs last forever. This is a way to see the limit. It would make a terrible interview.

## What could change the answer?

* If we know that any finite value is below a trillion, we can ask about a trillion. A researcher needs evidence for that bound.
* A prior on finite values may give very little weight to large numbers. The average error under that prior can be small while the worst-case error is large.
* A person can state a principle, explain a choice or challenge the description of the outcomes. Those are additional kinds of evidence. Our experiment sees only comparisons. It also assumes exact replies. It gives no estimate of how often people change their minds.

## What Lean checks

[Interview.lean](../../proof/Interview.lean) treats a random seed as fixing a policy from reply histories to the next question or a verdict. `Ends` requires a finite record. `Ends.eventually` checks that if the alternative rules eventually agree on each separate question, they eventually reproduce the verdict on any given finite run. `power` checks the probability bound for the growing groups of runs. `errors` proves the inequality above.

`approximate` and `tradeoff` cover a generalisation. A question can be any vector of differences in real quantities over finitely many types. Compare totals using a nonnegative first list $v$. Break ties with a positive second list $w$. For each fixed question the finite lists $w+t v$ eventually give exactly the same reply. Taking $v_H>0$ and $v_L=0$ gives the absolute priority case. The formal result bounds errors for this comparison model. The coin example and the doubling procedure are on paper.

The [small comparison result](argument.md) fits here too. If an initial record admits a fit beyond the ceiling, the $v$ and $w$ in that proof keep every $w+t v$ compatible with the initial replies. Even if the interview starts with that record, it faces the same difficulty.

## Check the two claims separately

Run `make proof-interview` at the repository root. [The first check](../../proof/InterviewCounts.lean) lets the interviewer compare whole numbers of H and L. The 5% implication holds even if the promise covers only positive integer weights for H. [The second check](../../proof/InterviewAmounts.lean) covers the general error bound. Both [count a verdict](../../proof/InterviewRun.lean) if it occurs in some finite number of steps on that run. To read these as probabilities we assume the events can be measured. Lean uses the outer measure associated with the probability measure when evaluating a set of runs.

In [round eleven](../../research/rounds/011/results.md) we changed the definition of a tie on a copy. The original proof still passed. The two new checks gave different answers.
