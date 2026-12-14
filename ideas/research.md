# What should we try next?

A good notebook, a short program and a careful reader can do a surprising amount of this work. We'd like to find out when a shared graph earns its keep.

## Can someone pick up an investigation months later?

An author writes up a result. A different researcher uses it. A third person discovers that one source was wrong. Which conclusions need to be checked again? Which have another reason to stand?

We tried [nine small handoffs](../experiments/006-handoffs/rehearsal/RESULTS.md). The readers made the same decisions with and without the graph. Each reader saw both versions, the cases were short and we couldn't compare the cost.

A better test would keep the readers separate and let an assumption travel through several investigations before changing it. Count the mistakes, the unnecessary work and the time spent keeping records. If careful notes do just as well for less effort, use the notes.

A [short record of a fit](../experiments/026-recheck/) lets someone check a decision after a partial import. It leaves out most of the calculation. What would convince a new reader that we kept the right parts? Can the record itself warn when the question has changed enough to require the original data?

## Can a program find a question we missed?

Give two researchers the same observations and let them build different models. Ask each what they'd measure next. Then ask a program to find a measurement that would distinguish the models.

A good result would be a cheap check both researchers overlooked. A bad result would be an elaborate way to ask for the answer itself. Keep the proposed questions hidden until everyone has answered. Check whether the proposed measurement is actually available at the precision the calculation assumes.

Try a harder version where **both models are wrong**. What could alert us before somebody proposes a third?

## When does another reviewer help?

Mix correct proofs with plausible mistakes. Ask one reviewer to check each proof and another to find the flaw. Do they change their verdict when the instructions imply there's a mistake? Can a reviewer point to a specific step and give a counterexample?

Include a proof that's entirely correct for a subtly different question. A proof checker can accept it while the answer we wanted is still missing.

## What would people still disagree about after every measurement?

Start with two people who favour different uses for a grant. Swap their estimates of what each project will achieve. Then swap how much weight they put on the outcomes. Ask each person whether the revised model still describes their position.

One danger is that the exercise itself changes a person's mind. Keep the original answers so we can tell the difference between discovering a preference and forming a new one.

## How much of a proposal could survive on its own?

At COP31, two groups backed the idea of a separate ocean decision. [One proposed paragraph](../experiments/018-antalya/) combined action on the ocean with a carbon capture proposal that Fiji opposed.

At the UN General Assembly, [four delegations voted against paragraph 8](../experiments/019-paragraph/) and explicitly backed the resolution as a whole. How much agreement would we miss if we treated each objection as a refusal to let a deal pass?

Ask the participants to mark the passages they could accept and which other passages they need in return. Let each side review the short text that remains. Would they agree that the shorter version preserves what they meant? Record where they needed to rewrite a sentence or restore something they had offered in exchange.

## What does each person in the room learn?

A chair knows that at least one draft would pass. One delegation can live with only one of the drafts. Just hearing the chair’s conclusion tells that delegation which draft the others will accept. An outsider may have no idea.

[Two booking rules](../experiments/023-calendar/) let us test this with six calendars. A colleague who knows which day is busy can learn less than one who knows which day is free. Can a chair ask for a draft in a way that protects a particular concession? What if the chair asks twice?

## Can a result tell us where it stops applying?

Suppose somebody proves a property of a small piece of software. A hundred other proofs use it. Now the author changes the implementation but proves the same property again. Which of those hundred proofs can we keep?

Try it again with the implementation unchanged. This time a historian finds a better scan and changes one digit in an input file. Which parts of the proof still apply? Which sentences in the final report should change? [The tables of logarithms](../experiments/012-logarithms/copies.md) give us a real distinction to test. In [the experiment on page 91](../experiments/012-logarithms/page91.md) you can hide a number in the scan. The graph can still tell you what it should be. The claim that the figure we read disagrees with the answer loses its support.

We [tried it with a paragraph we had to revise](../experiments/013-revisions/). The sentence still holds for the five books we first checked. It fails for today's list. Can a report carry enough information that the next reader knows which claim to keep?

[Two versions of a spreadsheet](../experiments/027-ash/) keep the same age order for 191 entries. The same proof says nothing about a comparison with a date from a different method. Could a reader ask a graph to tell them which comparisons still need doing before they open the new file?

## When would we trust FactGraph?

We'd like someone to be able to ask FactGraph whether it's suitable for a particular job. An answer should point to the trials that tested that job, the failures we know about and the differences between the trials and the proposed use.

Passing a test we wrote ourselves gives us a good reason to invite somebody else to try to break it.

[Back to the ideas](README.md) · [Questions we'd like to ask](questions.md)

We have started [keeping a record of our choices](../research/). The first round tests a planner against a pencil calculation. The [project notebook](../internal-docs/) keeps the conversations that led to the test.
