# Had work reached halfway?

On 30 November 2026 the NSW Reconstruction Authority [reported](https://www.nsw.gov.au/departments-and-agencies/nsw-reconstruction-authority/northern-region/northern-rivers/our-progress) **415 grants approved** and **229 works completed** under Resilient Measures in the Northern Rivers. The authority had raised the target from 420 to 600. We count approvals or completed works. These totals don't establish how many distinct homes received work. Two changes to the question can each reverse the answer.

**Did _completions_ reach half the _revised_ target?** No. We set the mark at 300 and the agency reported 229. Change “completions” to “approvals” and the answer is yes. Keep “completions” but go back to the earlier target and it is also yes. [Try all four readings in FactGraph](https://factgraph.org/try/?case=recovery).

We chose both the halfway test and the way to compare those units **after** reading the figures. Our [advance prediction](choice.md) concerned a different date and the full targets. It didn't go nearly as well.

## What we predicted

The first common date for completions we found in the [audit, printed pp. 7–8](https://www.audit.nsw.gov.au/sites/default/files/documents/Tabling%20report%20-%20The%20Resilient%20Homes%20and%20Resilient%20Lands%20Programs_0.pdf#page=10) is **31 March 2026**. The agency had settled 793 buybacks and completed 54 activities to make homes more resilient. The earlier and revised figures below are the pairs the [auditor describes on p. 20](https://www.audit.nsw.gov.au/sites/default/files/documents/Tabling%20report%20-%20The%20Resilient%20Homes%20and%20Resilient%20Lands%20Programs_0.pdf#page=23).

| Work by 31 March | Earlier target | Revised target | Share of earlier | Share of revised |
| --- | ---: | ---: | ---: | ---: |
| 793 settlements | 1,345 | 1,000 | 59.0% | 79.3% |
| 54 activities completed | 420 | 600 | 12.9% | 9.0% |

* **Completions.** As expected, both counts fell short of both targets. Resilient measures were further behind under either pair. The gap between the shares grew from 46.1 to 70.3 percentage points when we changed just the targets. The agency had already changed its targets before March. This comparison holds one day's record still.
* **Approvals.** I expected at least one count between its two targets. We lack exact figures for both approvals on that date. The [two charts on p. 8](https://www.audit.nsw.gov.au/sites/default/files/documents/Tabling%20report%20-%20The%20Resilient%20Homes%20and%20Resilient%20Lands%20Programs_0.pdf#page=11) point against the prediction. Their final heights imply about 965 offers approved and 298 measures approved. Both miss even the lower targets. Leave the precise dated prediction unscored. The chart comparison failed.
* **Order at approval.** At those chart estimates resilient measures again trail under both pairs. The earlier comparison is close. With 965 offers, 301 measures would still trail and 302 would lead. [Check the coordinates and dates](../../../experiments/036-recovery/#reading-the-charts).

The November page lists 1,008 offers **made**. That figure would put buybacks between 1,000 and 1,345. Substituting it for approvals would change both the date and the event.

## Three ways to count the same work

Here is a second comparison we thought of after seeing the March totals.

1. Require both streams to get halfway. Neither pair of targets passes.
2. Average the two percentages. The result moves from 35.9% to 44.15%. Neither reaches half.
3. Give one point per settlement and one per completed activity. The sum is 847. Against 1,345 + 420 it is 48.0%. Against 1,000 + 600 it is 52.9%. Only this rule changes the verdict.

Those 847 points needn't correspond to 847 households. We know of no agency target for that sum. The last rule lets a surplus in one stream offset a shortfall in the other. A person waiting for work on their home might reject that exchange.

How much does that choice matter? Suppose a completed activity counts for `w` points and one buyback counts for one. Use the same prices in the work and in each target. Reaching half requires

```text
2 × (793 + 54w) ≥ buyback target + w × measures target
```

For the earlier pair that means `312w ≤ 241`. For the revised pair it means `492w ≤ 586`. Only `241/312 < w ≤ 293/246` gives a change from below to at least half. Even a weight of 1.2 puts both below.

One guard against changing values mid-argument works on **any** progress date. The revised target costs 345 fewer points for buybacks and 180w more for measures. If `w < 23/12`, the revised total is smaller. It can only raise the fraction reached. Above that price the reverse holds. At equality both targets give identical fractions for every delivery record. If the ordering reversed across dates, we’d check which weights and units had changed before looking for an arithmetic error.

## What a household might ask instead

The [local requests](search.md) included help for more households and more ways to give it. They give us no exchange rate. The auditor says the remaining money couldn't buy 1,345 properties. A request for more funding tells us little about the compromise people would have made under that constraint.

Consider a test of our own. Did at least half the households who needed a waiver of their share of the costs get the work done? Even the number granted a waiver would leave out people who never applied. The November figures don't tell us how many needed one or how the work was distributed. The [third claim in the reader](https://factgraph.org/try/?case=recovery) therefore stays open. [Two possible allocations](../../../experiments/036-recovery/#who-finished) show why that matters.

The [audit on p. 18](https://www.audit.nsw.gov.au/sites/default/files/documents/Tabling%20report%20-%20The%20Resilient%20Homes%20and%20Resilient%20Lands%20Programs_0.pdf#page=21) describes the gap between delivery and outcomes. The authority had introduced outcome indicators in May 2025. The auditor found no evidence that it tracked whether the program achieved those outcomes. For example, it lacked housing outcomes after buybacks. The separate output figures on p. 20 don't supply that evidence.

For our institute the useful question to retain is who still couldn't take part. Record the request in the terms the affected group used. Keep a separate question for the agency's response and another for what happened to the people it meant to help. No amount of attention or success at delivering a grant should close that last question on its own.
