# Coverage, changes and remaining uncertainty

[Thirty choices](guide.md) · [Reading and reproduction guide](README.md) · [Native output](replay.tsv) · [Computed audit](audit.txt) · [Ledger](ledger.md)

## What I would rely on

The arithmetic implications, documented institutional distinctions and explicit dependence of the answers on premises are the strongest parts. Statements about marginal behaviour in a different population are much weaker. A legal counterexample can matter even with no population average. The judgement that the example is serious enough to reject a general rule is mine.

The result has **30 answers** in input order. There are two A, nine B, one C, sixteen D and two X. The two Xs concern unobserved marginal productivity and an unspecified mix of admissions and capacity. C is an affirmative decision to hold annual defence provision. I made no survey submission or external comparison.

## How much of the graph is doing what?

The single Rust support graph has **4,234 nodes and 8,930 parent links** in one weakly connected component. A common source, an assumption or a shared value can create a path. Connectivity is a low bar. It does not imply evidence for every causal connection.

| Stored entries | Count | Interpretation |
|---|---:|---|
| Derived household price quantities | 1,859 | Eleven quantities per group and category, including fitted probabilities, costs and a held-out loss comparison |
| First decision pathways | 540 | Six channels at two horizons plus a rival. These are elicited signed judgements |
| First readings | 105 | Applications of public reports to a case |
| First arithmetic, comparisons and scarcity inference | 61 | Thirty calculations, thirty gates and one common inference |
| Price-pressure summaries | 20 | Diagnostics in the first decision rule |
| Income screen calculations | 193 | Denominators, prevalence, reach, omissions and overlap bounds |
| Case effects and tests | 155 | Conditional estimates, accounting identities, standard errors, bounds and thresholds |
| Cross-policy calculations | 20 | Shared budgets, income interactions and housing constraints |
| Contested arguments | 121 | A direction, an ethical level, an availability rule and a retractable bridge |
| Raw price history and basket records | 338 | Two records per price series. The time series columns are bundled inputs |
| Other numerical inputs | 210 | Includes derived observations, interval spans and scenario inputs |
| Report handles | 173 | Pointers, including dependent releases and records of the same document |
| Assumptions | 318 | Bridges, principles, transcription and model form |
| Logical switches | 121 | Numerical arguments enabled or disabled |
| Simulation draws | 0 | All fits and scenarios are deterministic |

The first nine rows total **3,074 interpreted or derived entries**. I would not claim 3,074 independent policy findings. A narrower count removes the price quantities, pressure summaries and signed first forecasts. That leaves **655** readings, inferences, calculations and explicit arguments. Of those, **489** are the newer screen, case, joint and argument nodes. A stricter test traces the 89 active reasons to all their ancestors. It reaches **631 nodes**, including 141 report handles, 111 numeric inputs, 97 assumptions and 89 switches. Only **193** of those are current active reasons, effects or screening calculations. All competing reasons together reach 785 entries. Most of the price panel tests inference and exposure. It has no vote on the final choices.

The N rows are native nodes. The per-view answer, sign and grade are computed by the Rust decision operator after taking the supported mask. They are recorded as P and D rows and excluded from node counts. Some clinical conclusions contain several links under one bridge. One could split them still further without producing new observations.

## What changed within the experiment?

[The first replay](first/replay.tsv) survives verbatim under its own [checksums](first.sha256). Every first decision row and every substantive first node reappears in order in the final run. I stopped creating an unused false sentinel when no contrast fails. This removed the only isolated entry. I made the revisions after seeing the original run, so the model comparison cannot serve as independent validation.

| Topic | First | Final | Decisive change |
|---|---|---|---|
| [Māori roll](traces/073.md) | A | B | Common representation is a serious relationship argument. Giving it priority defeats a strong grade. |
| [Defence](traces/009.md) | D | C | The annual vote, a multi-year commitment and a staffing vacancy describe different things. The current increase and uncertain capacity to use another increment favour a hold. |
| [Work visa English exam](traces/054.md) | B | A | A universal requirement includes applicants with ample equivalent proof. The standing objection persists across the strong-grade checks. |
| [Tertiary tuition](traces/014.md) | C | B | Debt relief has value. Evidence on entry and a priority for people blocked by living costs break the original tie. |
| [Youth sanctions](traces/064.md) | A | B | A general increase may still preserve some judicial discretion. The US incarceration estimate does not identify a marginal NZ sentence. |

The other 25 letters survived. That can conceal a different rationale. [Fares](traces/095.md) sat exactly on the first negative threshold. Removing the price adjustment made it C. The final B comes from funding connections versus replacing fares when access arguments conflict. The [citizenship](traces/053.md) grade returned to the first B after an intervening A and a serious bug. The [lunch](traces/019.md) grade survives a corrected cost-per-opened-meal calculation. The last correct denominator is 85.05 meals opened per hundred at the current return rate. Restoring 89.61 at the same cost per opened meal permits roughly 18.55 cents more per meal at the illustrative base price. It does not measure nutrition.

## Thresholds, priors and failed attempts to overturn the results

The first readout used judgement scores from −2 to +2 for the near and later horizons. It averaged them and applied weights 3, 3, 2, 2, 2, 1 for outcomes, agency, distribution, spillovers, fiscal cost and delivery. Household pressure of at least 0.5 income points added one to the distribution weight. Pressure took the largest sum for beneficiary, Māori or bottom disposable-income-quintile baskets across the assigned categories. It added positive annual cost changes and a two-state five-percent price shock times the fitted crossing probability. This deliberately conservative stress is not an estimate of expected inflation. The underlying data use group income as supplied. Annualising 2024 weekly expenditure and scaling by the June 2024 index is my approximation.

Absolute scores below 2 produced a hold or neutral. At 12 or above the magnitude was strong on agreement questions. An unsupported path contributed its full weighted uncertainty range. If its endpoints gave different grades I used X. Staffing and overall immigration also required an additional identifying assumption. The [600 threshold replays](thresholds.tsv) test four neutral cutoffs and five strong cutoffs on the original scores. Eleven questions change under at least one pair. Fares change on ten pairs. The subjective scoring scale, its compensation across harms and the tenuous price premium were reasons to replace this readout. The [six-year check](prices.md) exposes a weak spot. At the original 3% cutoff the mixture scored better than a single rate overall but worse than the Markov model alone. It beat a single rate in only six of thirteen categories. At a 4% cutoff all three models did worse than a coin.

The revised rule has **706 views** and **21,180 question results**. There are nine decision and value variants, 120 full priority permutations, 210 single edits, 43 named probes, 173 individual source withdrawals, 18 family withdrawals, 127 individual assumption withdrawals and six linked assumption removals. The 127 cover every bridge plus five principles and the common prior. The 120 permutations include the central order again as a consistency check. Do not count these as independent experiments. The central, maintained and hostile readings deliberately share many records.

If all highest-level conflicts forced X, both defence and fares would become X. If even unresolved tentative conflicts cancelled out, staffing would become D and immigration B. Removing care from the order changes ten grades. Removing the fiscal priority alone changes none. That result troubles me. It partly reflects the fact that most decisions already have live arguments higher up the order. Putting resources first is a stronger check. It changes the preliminary case for [a floor](traces/083.md), [housing](traces/046.md) and [dentistry](traces/041.md), among others. The uncertainty calculations include [three changes to a common prior](uncertainty.md). They remove or restore some empirical reasons without changing an answer.

### Why setting a count to zero is a poor sensitivity summary

At `5196a89` the [88 single edits](history-edits.tsv) changed 31 letters on 16 questions. No one edit changed two letters. Sixteen changes came from boundaries, eleven from constructed stresses and four from alternative reference groups or periods. The one reported interval test did not move a letter. The numeric pattern reflects my thresholds and the edits I chose. It says little about sampling risk.

[Replaying that rule](history.txt) shows exactly what went wrong. Setting the historical grant count to zero suppressed both negative arguments for 053 but left the positive syllabus argument. This produced E. One, two or a hundred historical grants all produced A. A past volume series cannot decide the existence of a future covered population. The revised model separates the historical scale from a logical witness of coverage. Historical counts of 0, 1, 2 and 49,120 now give B with reasons 0, 1 and 2 active. With no future applicants all four routes, including the favourable rival, are off and the result is X. The native regression checks the rival as well. A similar empty-tranche test now disables both sides of the housing decision.

[The final edit register](edits.tsv) records every alternative, including unchanged outputs. **25** single edits move a grade on **13** questions. Fifteen are boundary effects, nine synthetic stresses and one a different reference period. No reported interval or earlier-release edit changes a grade. Some inputs are assumptions about policy design. They are identified in the trace and must not be read as measured frequencies. Derived effects that move together under one observation are shown in [connections](connections.md).

| Test | Before display-resolution check | After | What the test shows |
|---|---|---|---|
| 039 wait share 14.91 against 14.9 | B | X | A hundredth of a point cannot distinguish the two displayed shares. At 15.0 the ranges still touch. At 15.1 the sign is resolved and B returns. |
| 058 CPI 1.915% | D | C | An apparent lag smaller than half the last decimal need not be real. |
| 061 modelled share 0.01% | D | A | A share beneath the resolution of a whole-percent report no longer activates the health argument. At one percent D returns. |
| 095 receipts $0.01m | B | C | The fare-cost objection now needs a resolved positive amount. At $1m B returns. |
| 022 at-risk savings 3.61 Mt against 3.6 | D | D | The harm route is withheld but the planning reason survives. |
| 046 illustrative tranche zero | D | X | Data about who experiences crowding no longer support a programme reaching nobody. |

See [the intermediate record](rounding-before.tsv) and [named probes](experiments). These checks address reported precision only. Sampling variation, external validity and whether a gain is worth a permanent restriction remain larger questions. A small but resolved positive change can still be enough to turn a reason on. No empirical calibration makes a million dollars in receipts decisive or proves a one-percent modelled health share enough. Those are residual weaknesses. The values chapter in the [method](README.md#how-i-decided) explains what is assumed when a reason stands.

### Common sources

Deleting a source removes its support. Observing zero can still support a claim. [The exact family sets](check.py) mirror the Rust run. The HILS family removes both the original table and correction. Climate removes two references to one assessment. Housing groups a trial, a review, programme alternatives and NZ studies. Cash, San Francisco and tobacco each combine multiple descriptions of the same work. There are also grouped health, wage, agency, justice, labour, local government, transport, defence, habitat, move-on, migration and tuition checks. These sets test possible common failure. They are not a fitted covariance model.

With health-survey evidence removed, the GP answer becomes X and the tobacco answer A. With both climate references removed the answer becomes B. Removing the housing family gives X on state provision. Removing the migration pair leaves X, now for lack of evidence rather than a balance of live concerns. The tuition family removal leaves B because the Ministry participation analysis and the international comparison remain. Some withdrawals can yield a surviving direction on only one side. I would not infer that the lost source had proved its opposite.

The [combined withdrawal test](combinations.md) checks all 2,460 local subsets of the reports supporting central arguments. On five questions it takes at least two removals to change the answer. Removing every argument with a numerical prerequisite changes 18 answers. Allowing the rivals to coexist with the central claims changes 27. This is strong evidence that the judgements about which explanations deserve weight matter more here than small changes to measured values.

## What the tests cover

The [leased run](rust-tests.txt) passed 68 tests in the selected Rust suites. A fresh build in another empty temporary directory reproduced all five exported record types byte for byte after removing a blank line. I checked formatting with rustfmt. The [first checker](verify.py) covers 9,840 historical question results and the eleven derived values per price series. The [second](check.py) reconstructs all 21,180 current results. It uses decimal arithmetic, checks every logged change and calls a [different implementation of the household screen](check_screen.py). These are separate implementations by one investigator. They share data definitions and can share conceptual mistakes.

I also [walked the exported parent links](check_paths.py) without using the native mask or the formula interpreter. For all [85,426 reason and view pairs](path-check.txt) this recovered exactly the reported active reasons. This checks the propagation of changes, not the evidential quality of a parent. The [negative controls](challenge.py) make four local copies in succession. They change one original answer, change one revised answer, corrupt the consequence of a zero and remove the legal source from a citizenship reason. The [results](negative-tests.txt) require rejection at the expected check. The copies are deleted. This would not catch a wrong premise repeated consistently throughout the records.

## Timing and exclusions

* [Search log](searches.tsv) records the public search strings and approximate numbers of candidate blocks. The filter was imperfect. Blocks can include more than one result. A count of hits is not a count screened to a review protocol. [Reference keys](references.md) generally concatenate the search key with the zero-based candidate position. A small number, such as vote26, point to a directly opened document. The URL and locator take precedence over a search position. Local extracts and downloaded files stay outside version control. No paid or AI research service was used.
* The [data extraction log](extraction.log) gives URLs, file hashes and cross-checks. The price panel uses June observations from 2016 through 2026. I discarded expenditure quintile 2 because a 4 December correction postdated the cutoff. An attempt to recover the old March weights returned 404. The current corrected file is a later carrier for the other rows. I could not prove every retained byte identical to the pre-cutoff vintage. The panel has no vote in the final ordering.
* The [September HILS notice](https://www.stats.govt.nz/reports/error-notification-for-household-income-and-living-survey-hils-data-for-year-ended-june-2025/) supplies corrections used in the final study. The May ZIP correction affected Table 7. I used Tables 9 and 13. Exclude qualification breakdowns. The announced 2027 revisions were not available. The February national measures remain visible in the historical score and explicit vintage test.
* The US transfer study was [online before the November issue](https://academic.oup.com/qje/article/141/4/2675/8761769). The revised participation estimate is a fall of 4.2 points. It supersedes the early 2 point summary. The corrected July strength synthesis supersedes a different abstract interval. The child bullying result concerns an entire programme and a subgroup. Indexed abstracts and short extracts cannot support an audit of every covariate. Full text attempts failed on some journal, NBER and tuition pages. The IOC search was blocked. I give no weight to inaccessible details.
* The June workforce release was [dated 15 October](https://www.publicservice.govt.nz/news/latest-workforce-data-released-2026). The September workforce material was less secure. The police corporate index dates the annual report to October. The June housing register replaces an uncertain September publication. No later annual housing report, migration revisions, November health update, later curriculum PDF or subsequent election information is used to resolve the questions. A proposed cap, a provider appointment for a future citizenship test and a bill under review are different from a commenced law.
* Live service pages remain a vintage risk. In particular, term-two meal monitoring is an earlier period from a mutable page. I cannot establish the first posting time of every percentage. The final hunger case has independent earlier evidence. I use the term comparison for a price scenario. Programme design changed, and the availability of the term-three numbers by the cutoff was unclear.
* Review was purposeful rather than exhaustive. I searched for counterexamples and alternative explanations and preserved nulls. Search rank, publication bias, English-language coverage and imperfect access can distort the evidence. No personal archive, external session or other worktree supplied policy evidence. The local copies of earlier runs are stages of this experiment.

## What FactGraph contributed

A pencil calculation suffices for $505.50 minus $372.55. The graph earns its keep when that rent also determines the size of a protected rise, links to cash retention and appears in a household comparison. A shared identity makes an uncoordinated correction harder to miss. Withdrawal exposed how much one family of reports could control. The citizenship test exposed an inconsistent population assumption. The same mechanism revealed that I had let a means-test diagnostic justify state supply without an actual programme. Fixing the evidence relationships reduced the apparent reach of the HILS withdrawal.

There are limits. Availability and sign tests are different operations. The numerical evaluator maintains a table beside the support graph and restores or retracts switches for each recomputation. The native engine does not infer the right causal graph, units, date boundaries, common populations or decision weights. A claim can be supported by true arithmetic and a bad extrapolation. The first score provided many ways for such an error to hide. More useful future engine work would type a quantity by unit, population, time and intervention, record source editions separately from observations and require a coverage condition for both positive and negative effects. This study used explicit prose and tests for those checks.

## Stopping decision

The [per-question traces](guide.md) specify the comparison that could reverse each judgement. The important remaining gaps include a linked staffing and task panel, a visa-to-settlement reconciliation, comparable NZ trials of alternative service designs, access to linked housing histories, and reliable costs for interacting reforms. More decimal places on the current counts would not answer those questions. The results are suitable for inspection and challenge. They do not identify a budget-feasible joint optimum or establish causal effects for all thirty interventions.
