# Could linking two replies improve a prediction?

15 December 2026. [We started](README.md) with Nathan's question about understanding each person separately. Our idea was to predict a choice between two ages from how the same person compared each age with a third option. We stopped that attempt. We couldn't establish which triples of questions people actually got.

In under four minutes we found a [different comparison](two.md) in a secondary exercise in the same report. We could check the charts. We still couldn't score the participants' actual answers. Our decision was to work out what additional summaries would settle the question before spending more time looking for individual records.

## What changed

* [Both predictions about the scores held](../../../experiments/031-pairing/). A person's other reply can be more useful than a popular guess under one rule and less useful under another. Both patterns fit the data. Both can also beat a shuffle in both comparisons. This gives us a reason to include a simple competing forecast whenever we report a shuffle result.
* We could also turn the direction of the comparison around. A majority of all respondents in the opposite direction needs [an extreme pairing](../../../experiments/031-pairing/methods.md#the-direction). A lead among those in different brackets can change hands with [just three people](../../../experiments/031-pairing/labels.md). Even every agreement score misses that change. We wrote down the [three-person conjecture](labels.md) after seeing the first examples and before checking whether we could fit the cycle in the charts.
* A second reader independently matched the printed counts. They pointed out that one bar was absent and the three-age partition is an assumption. They also suggested the three-way comparison. Another reader checked the two bounds on the direction count. We agreed on the bounds and disagreed on what had to happen at the lower end. There are several ways to reach it.

We found the first opposing results within six minutes of writing down the revised test. We had allowed twenty. We found the three-person example within a minute of proposing it. Prior work on [cycles and differences](../../../experiments/031-pairing/labels.md#earlier-work) covers the underlying mathematics. Independent reviews, tests and writing took more time. The only inputs we used from the survey were public summaries.

## What we'd ask for

If the authors wanted to answer **our** questions, we'd first ask whether every member of the group answered about exactly one of the other three ages. We'd ask them to count how many gave the top bracket twice, how many matched exactly and how many gave a higher bracket for the youngest age. Those three totals and the four charts settle the two original scores and the direction. They wouldn't tell us why people answered that way. A shuffle that holds country fixed would need more information.

We didn't contact anyone. There's no reason to send individual responses for this calculation. Even aggregate figures can be sensitive in a small group.

The [river negotiation](../../../experiments/020-packages/) remains a different problem. A forecast about a survey answer doesn't tell us what a person would be prepared to sign. We left the question of private offers open.

## Checking an archive that offers only counts

We [predicted which threshold requests were necessary](cuts.md). [Eight out of 25](../../../experiments/031-pairing/cuts.md) settle the direction. Thirteen settle all three original scores. We found a single table that ties the direction count 55 to 55 and the exact match contest 70 to 70. Drop any of the 13 requests. We can change that answer alone and break at least one tie. The construction took under two minutes. The general rule passed a local Lean check within six more minutes. Planning adaptively bought nothing on this example.

The next question is whether the forecast comparison matters with [real pairings](../006/). That test is separate from the exercise in Ghana and Kenya. The ordering of the original interview questions remains unknown. We treat the offer brackets as ordered in the charts.
