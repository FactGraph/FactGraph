# When one household meets several policies

[Choices](guide.md) · [Income screens](targeting.md) · [Equations](joint) · [Full replay](replay.tsv)

The calculations below are constraints on the case arguments. In the replay their names start with `joint.`. They do not cast extra votes. That would reward the same gain twice. The household examples are possible combinations of policies. I have no linked record suggesting that one real family has all the average attributes used here.

## A shift at work, a benefit payment and a visit home

Start with one adult who is eligible for [Jobseeker Support](traces/081.md), single and without children. Suppose the person can take ten hours at the [adult minimum wage](traces/058.md). Under the [16 June 2026 deduction table](https://www.workandincome.govt.nz/on-a-benefit/tell-us/income/deduction-tables/jobseeker-support-single), gross weekly earnings over $160 reduce this main payment by 70 cents per additional dollar.

| Weekly amount | Today | Two percent higher hourly pay |
|---|---:|---:|
| Gross pay at ten hours | $239.50 | $244.29 |
| Reduction in the payment | $55.65 | $59.003 |
| Pay less this reduction | $183.85 | $185.287 |

I used a continuous formula, so a third decimal place records arithmetic only. The worker keeps $1.437 of a $4.79 increase before income tax and other credit changes. Raising the exemption to $250 or removing the deduction gives the full $4.79 in the respective reruns. A forty-hour worker outside the deduction range gains $19.16 gross if all hours remain. A loss of roughly 47 minutes a week is enough to offset that gain. This is why [workplace voice](traces/055.md) about rotas belongs in the wage discussion.

Compare a separate $10 extra weekly payment. If recipients keep 90% after rent, $9 remains. I extrapolate from the [Accommodation Supplement study](traces/081.md). Pass-through for this change remains unknown. A forty-hour worker losing 53.03% of the gross increase to tax, withdrawal and other losses would have the same gain. In the ten-hour example the assistance and pay changes together leave $10.437 under the explicit zero-interaction assumption. Do not promise the sum as take-home pay.

A [minimum income guarantee](traces/083.md) would need to interact with that schedule. Half the corrected equivalised median is $530.22 a week for a single adult. The base rate alone falls $157.67 short. Adding the part-time gross earnings after the benefit reduction leaves $26.18 of apparent headroom before income tax. Net income and housing supplements are missing. A person can cross a nominal screen without gaining the means to visit a parent. Under the modified OECD factors, one adult with two children under 14 would instead have a reference line of $848.35. Who inside that household can spend the money is invisible to equivalisation.

## A shared observation with three consequences

The [Stats NZ correction on 29 September](https://www.stats.govt.nz/reports/error-notification-for-household-income-and-living-survey-hils-data-for-year-ended-june-2025/) was available before the survey. The `hilsFeb` test replaces all three corrected observations together. The median is a single shared datum, as is the low-income share.

| Quantity | Original February release | Corrected September release |
|---|---:|---:|
| Median equivalised disposable household income | $55,257 | $55,143 |
| Child low income before housing, measure a | 12.6% | 13.0% |
| Child material hardship, measure c | 14.3% | 14.4% |
| Parent and two children, reference per week | $850.11 | $848.35 |
| Shortfall relative to the single main rate | $158.77 | $157.67 |
| At least in hardship outside the low-income group, points | 1.7 | 1.4 |

The final row follows from the largest possible intersection of two sets. The positive bound depends on the point estimates. Vary the two estimates to opposite ends of their published errors and that lower bound can vanish. Thus even a payment closing all measured low-income gaps might leave children with unmet needs. No observation here shows which of them would eat [a school lunch](traces/019.md). The three letters stay D across the release change.

Removing the HILS records altogether disables arguments on the floor, meals and welfare. All three grades still hold. In run seven I had made the carer argument depend on the child equivalence factor. Removing the whole family of reports then changed the floor from D to B. Yet the factor specifies the size of an illustrative payment. It gives no evidence about a carer’s ability to refuse an unsuitable job. In the final run the argument for predictable income depends on the [income trial and a separate judgement](traces/083.md). Changing the factor from 0.3 to 0.5 moves the parent line to $1,060.44. It no longer has any say in whether that care argument survives.

## A rent shock and the cost of moving

The [year to June 2025 housing release](https://www.stats.govt.nz/information-releases/household-income-and-housing-cost-statistics-year-ended-june-2025/) gives the reference rent among households with these payments. Table 9 identifies row M001 E003. The interval concerns the estimated mean. It gives no range of individual rent increases. I propagated the same recorded rent through both [assistance](traces/081.md) and [rent regulation](traces/048.md).

| Input | Weekly rent | Excess over one main payment | Annual dollars from preventing a one-point increase | With $468 annual retained assistance |
|---|---:|---:|---:|---:|
| Previous year | $463.80 | $91.25 | $241.18 | $709.18 |
| Lower 95% limit | $497.30 | $124.75 | $258.60 | $726.60 |
| Published mean | $505.50 | $132.95 | $262.86 | $730.86 |
| Upper 95% limit | $513.60 | $141.05 | $267.07 | $735.07 |

No letter moves. The mean combines shared households and different places. A whole rent paid from one adult's main rate is a stress test. The $730.86 is measured against a trajectory with the extra increase. If the cap instead causes termination, the protected rise can be irrelevant. [Section 51](https://www.legislation.govt.nz/act/public/1986/0120/latest/DLM95514.html) allows ordinary termination of periodic tenancies on at least 90 days’ notice. The 60-day notice for a rent increase differs by only 30 days. Those intervals cannot estimate exit behaviour. A move can cost a household the person who picks up a child after school. The next tenant also needs somewhere to live.

I checked scale against the [household living-costs series](prices.md). Holding the beneficiary basket fixed, the annualised change from June 2025 to June 2026 for food, rent, household energy, outpatient services and passenger transport comes to $664.90. The $468 leaves $196.90 uncovered. Under the strong assumption of both gains the sign changes to $65.96 more than this basket change. The groups, consumption patterns and dates differ. This is neither a matched estimate of purchasing power nor an entitlement calculation. The general rule is to check the same expense once across policies.

## Housing, migration and who can stay near a school

The [July noncitizen flow](traces/051.md) implies about 5,445 extra residents per 10,000 additional long-stay arrivals if departures scale proportionally. With no extra departures the initial figure is 10,000. These flows cannot tell us an individual’s chance of remaining. [MBIE's visa report](https://www.mbie.govt.nz/about/who-we-are/corporate-publications/annual-reports/annual-report-2023-24/delivering-services-to-people-and-business) separately counts applications and people. Some permissions change the status of people already present.

A tranche of [1,500 additional homes](traces/046.md) at a hypothetical three residents per dwelling provides space for 4,500 people. Even the first scenario needs about 315 more dwellings across the whole market. With fixed exits the difference is 5,500 people. Three is a scenario assumption. Future household sizes remain unknown. I neither allocate the state homes to entrants nor assume that migrants cannot build, finance or staff new services. An existing queue of 19,002 eligible applicants is a separate claim on resources. Treating the same house as available to both groups would erase the constraint. Under perfect matching the tranche alone could cover just over 3% of overcrowded households in the bottom two income bands. The bands contain people outside the register.

[Foreign investment](traces/034.md) can raise demand for an existing dwelling or supply a new one. [Council rates](traces/090.md) can finance services without which a subdivision cannot open. [Rough sleeping](traces/059.md) can disappear from a street without a single additional person housed. This makes occupied, adequate homes and stable locations more informative than approvals or street counts.

## The same dollar cannot do three jobs

The [2026 Budget at a Glance](https://www.treasury.govt.nz/sites/default/files/2026-05/b26-at-a-glance.pdf#page=3) shows net operating changes averaging $2,146m a year. That money already has competing uses. The $880m four-year [defence addition](traces/009.md) gives a $220m annual scale, about 10.25% of that average. Neither amount is interchangeable with a capital budget. The appropriation for the whole Vote Defence Force is much larger and has different coverage. Do not add the increment to it again.

| Illustrative use | Arithmetic at a common annual scale |
|---|---|
| One percent of the $372.55 rate for 100,000 full years | $19.373m before behavioural and eligibility changes |
| The $220m scale devoted entirely to that rise | About 1.136 million full-year equivalents. No assertion that so many qualify. |
| $1,000 of [fees](traces/014.md) for 64,685 learners | $64.685m, equivalent to about 334,000 of those annual benefit rises |
| The $220m scale across the June register | About $11,578 annually per household. Rent assistance does not create a dwelling. |

The [lunch extension](traces/019.md) of $212.4m includes early childhood food. The [fare dashboard](traces/095.md) covers a different reporting window. I did not combine them into an annual bill. Nor did I treat hypothetical public service cuts, uncollected wealth taxes or reduced emergency visits as available financing. The medicine, housing, teaching and income proposals are marginal judgements against separate alternatives. A costed package would require reconciling capacity, implementation timing and taxes. It could favour fewer simultaneous increases.

## Care, culture and belonging

The [disability survey](https://www.stats.govt.nz/information-releases/disability-statistics-2023/) reports inadequate contact with family outside the home for 27% of disabled adults and 21% of other adults. Age, distance and support needs differ. The [NZTA account of missed trips](https://www.nzta.govt.nz/assets/resources/research/reports/690/690-Transport-experiences-of-disabled-people-in-Aotearoa-New-Zealand.pdf#page=70) gives a reason to ask about social visits as well as commutes. It does not identify the fare elasticity of these visits. Dental debt, a clinic wait, unreliable buses and rent pressure can consume the same afternoon of care. Counting that afternoon as four separate productivity losses would overstate the result.

The ability to speak [te reo](traces/072.md) with a grandparent and the ability to name a family accurately in a [primary classroom](traces/012.md) each matter even without a measurable test-score gain. The [Māori roll](traces/073.md) concerns who can hold a representative accountable. [Te Tiriti](traces/067.md) concerns how a decision can be challenged after the vote. Land conservation may protect a long relationship with place and also constrain local economic choices. Administrative consultation alone cannot tell me how to resolve that conflict.

A [test for citizenship](traces/053.md), a [test for work](traces/054.md), a [test in school](traces/017.md) and a [sport eligibility rule](traces/010.md) all risk using an observable trait as a substitute for the purpose of the rule. My answers differ because learning feedback can trigger help, while a gate can withhold membership. A high-stakes school placement decision would face the same objection. [Youth sanctions](traces/064.md) put future victims and long-term schooling in the same accounting period. The [tobacco case](traces/061.md) tests whether I am willing to restrict a future adult for benefits expected mostly after 2040. My answer there is especially dependent on the priority I give prevention.

## Removing shared assumptions

These are simultaneous withdrawals of specified bridges in [experiments](experiments). They test a vulnerability. They do not simulate a funded policy package.

| Removed support | Changed answers |
|---|---|
| Housing capacity | 046 D→B, 051 X→B, 048 D→B |
| Time to adapt teaching, meals and assessments | 072 D→B, 017 D→B |
| Access benefits needing adequate clinical staff | 041 D→B |
| Selected international findings carrying over | 058 D→C, 048 D→B |
| Gains from household or collective control | 072 D→B, 055 D→X, 048 D→B |
| Selected claims of protection under fiscal slack | None. Other care and access arguments survive. This is a limitation of withdrawing one pathway per case. |

Removing the entire care criterion changes ten letters, including the strength of two objections. This is why leaving out relationships matters. The count cannot tell us what weight care deserves. In a counterexample where a tenancy protects a comfortable incumbent by excluding a family facing homelessness, immediate deprivation should come first. In another, a small retained payment can preserve an indispensable caring arrangement. The same monetary gain need not mean the same change in someone's life.
