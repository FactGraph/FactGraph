# One independent NZ policy experiment

Start with [the thirty choices](guide.md). Each link opens a short argument followed by the inputs, arithmetic, competing explanations and results of trying to overturn it. [Connections](connections.md) follows people and budgets across policies. The [coverage table](coverage.md) compares identification problems across the thirty cases. The [combined withdrawals](combinations.md) show how much support each answer can lose. The [audit](audit.md) gives the failures and the scope of the checks.

This is my answer set under declared judgements. I did not seek a match, consult anyone else's answers, submit responses, compare scores or optimise agreement with anyone. The first replay, later repairs and eventual freeze all belong to this one study.

## Historical boundary

The private input supplied the version `2026-11-02T20:53:09.630Z`. Conversion with the Pacific/Auckland time zone gives **3 November 2026 at 09:53:09.630 NZDT**. The file's SHA256 is `8e5415ec6fed809e7152b1ce05e354d0031522feddda0b63d3ec62581f1638a8`. Preparation checks the bytes, order, IDs and scales locally. The clock check is in [integrity.py](integrity.py). This verifies correspondence with the supplied copy. It cannot independently establish when the questionnaire first went live.

For practical inclusion I required public information available by that instant. Where I had only a NZ day I preferred 2 November or earlier. I excluded uncertain close releases. In December I could read later copies of earlier records. I used earlier periods and explicitly dated provisions. A current agency page can still silently revise its history. See [timing and exclusions](audit.md#timing-and-exclusions) and the [public reference index](references.md). No subsequent policy performance tests the choices here.

I read “more” and “less” against provision actually in place. I separate enactment, commencement, eligibility and delivery. I count a funded future commitment when assessing the need for another one. I do not silently count its whole future amount as today's service. A prohibition includes uncomfortable cases at its edges. An unspecified limit permits a modest one. I explain the narrower or broader alternative in each trace.

## How I decided

I start with people who can be helped or harmed. Physical security and the ability to meet ordinary needs make other choices possible. There is also a cost in being subject to someone's discretion even if that person usually acts kindly. A family may need the same neighbour, teacher or carer next year. An alternative provider at the same price may fail to replace that relationship. I count entrants, children, future people and people affected outside the electorate. I do not give an extra vote to a statistic merely because it is measured.

These premises do not imply a unique welfare function. I use an order of reasons when I have no defensible exchange rate between harms. It is my judgement and I test other orders.

| Priority | What I protect | Why this can be wrong |
|---|---|---|
| H | Avoid serious harm and deprivation | A fear of remote catastrophic harm can override someone's present freedom. Severity needs a credible mechanism. |
| S | Equal standing, proportionality and limits on coercion | Formal equality can preserve a barrier. Sometimes a protected category improves substantive access. |
| C | Care, belonging and the capacity to act with others | Powerful incumbents have relationships too. A protected tenancy can exclude a new family. |
| W | Other welfare, including everyday benefit or disruption | A modest gain repeated for many people could outweigh a large but rare loss. This rule can miss that. |
| F | Resource use, fiscal feasibility and delivery | Funding is people's time and care elsewhere. When a specific displaced service would protect someone from serious harm I place that consequence at H. Vague claims of affordability belong lower. |

Putting severe harm first requires a judgement that the harm is material on the central evidence. Evidence of a possible channel alone is insufficient. The words in [effects](effects) make those judgements visible. A numerical prerequisite can switch off a reason. It cannot establish ethical importance. The tests around zero reveal places where this distinction still matters.

**Decision procedure**

1. The graph takes a report as a record. A transcription or interpretation turns it into usable premises. The report can be withdrawn, or its value varied while the report remains. Each reason needs all its parents and an explicit bridge assumption. Every named numerical test must be positive. Failure withholds that reason. It is not evidence for the opposite claim.
2. A plus favours agreement or a higher amount. A minus favours disagreement or a lower amount. The symbol `!` marks a premise I maintain in both principal readings. It can include a value judgement. The symbol `~` marks a tentative central bridge. The symbol `?` marks a challenging alternative. The symbols say which arguments I am prepared to defend in each reading.
3. Start at H, then S, C, W and F. If only one side has a live reason at the highest occupied level, take that direction. I ignore the number of similar reasons, so duplicating a source cannot win a vote. If both sides rely entirely on tentative claims there, I decline to rank those claims and answer X. Where at least one is maintained, I allow both sides equal standing and continue. A recognised balance without a lower deciding reason gives C. No surviving reason gives X. On a quantity question C means a hold. For an agreement item it means neutral.
4. A direction normally yields B or D. I use A or E on agreement only if a maintained serious-harm or standing reason supports that direction. It must also survive giving standing and care first place separately and removing the tentative reasons under each of those orders and the tested order. Strong describes the scope of my commitment under these challenges. It is not a posterior probability. This rule can still miss broad welfare grounds for a strong answer. For quantities I could support only marginal steps. None has a sufficiently identified dose response or agreed definition of “much” to defend a larger step.
5. I reran all 120 strict priority orders. Each order gets one test. I also reran two different conflict rules. One declines every leading conflict. One balances even contested claims and continues. “Maintained only” removes both sets of contingent reasons. “Rival” turns off all central tentative reasons and enables the stated alternatives. I selected those combinations to challenge the answer. I have no estimate of their joint likelihood.

The tie convention deserves scepticism. In the staffing case there is unresolved evidence about how many posts create value. I refuse to let a known gross payroll saving decide that factual dispute. In the defence case I recognise both a present option value and an opportunity cost and choose to hold. Treating both tensions alike changes answers. The traces report both variants.

## What the graph does

The Rust extension [Graph::supported_mask](../src/support.rs) computes support in catalogue order using the engine's forward closure. It takes a specified view of assumptions. A cycle cannot ground itself. The [mask regression](../tests/mask.rs) checks agreement with witness queries during retraction and restoration. In [the Rust study](../examples/nz.rs) and [the alternative decision calculation](../examples/nz/arguments.rs), a single native graph carries both readouts. Formulas and the ordering rule are implemented in the Rust example. They are not generic causal identification features of the library.

A selected positive report has engine availability 1. That is a switch saying the record is available. I never interpret it as a probability that its contents are true. A bridge carries its own ID even when it contains multiple contestable steps. The graph checks reachability. It cannot tell whether I selected a good proxy or applied a value consistently. Withholding an assumption can even strengthen a grade if it removes a counterargument. Read a withdrawal as a test of dependence.

**Three kinds of inference**

* Deduction gives conditional implications. For example, even perfect overlap of the cost group with the waiting group leaves a minimum wait-only share. A ceiling on a growth rate also implies an opportunity cost for fixed units and unchanged scope. The calculations do not prove the conditions.
* Induction learns from repeated years in the price panel and from reported sampling intervals in seven contrasts. See [updates and priors](uncertainty.md) and the [six-year price backtest](prices.md). Model uncertainty and sampling error are different from uncertainty about moving an intervention across countries.
* Abduction compares rival explanations by what else they would predict. A rise in Māori-medium enrolments without higher pupils per school fits wider reach better than greater intensity. The two school lunch waste measures move in opposite directions. A single story of uniformly better meals is weak. Changes in who opens a tray remain possible. The [individual traces](guide.md) give more discriminators and further tests.

## How to inspect a decision

Open [053](traces/053.md) for the distinction between historical volume and future coverage. The zero-based row is 1. Look for `case1.argument1` in [replay.tsv](replay.tsv). Its parents include a switch, a principle, its own bridge, a legal record and the scope condition. `P central 1 B 0,1,2` records the live reasons under the central rule. The numbers in the last field are zero-based within that question. The trace table tells you why each bridge is there and gives the outcome of disabling it. A source shared with another issue is one node. This is also why one edited rent input can change two estimates.

| Record | Columns after the first field |
|---|---|
| N | Stable name, kind, central value or availability indicator, comma-separated supporting parents. Empty last fields mark roots. Raw panel series show only the latest index here. The adjacent [panel](panel.tsv) holds the history. |
| D | First decision scenario, row number, grade, central score, uncertainty radius, household pressure, observed contrast. |
| P | Revised scenario, row number, grade, active reason IDs. Competing reasons remain visible even if an earlier priority decided. |
| E | Changed input, affected node, replacement input value, new node value. |
| V | Named probe, affected node, new value. Inputs and purposes are in [experiments](experiments). |

Numerical logs list differences larger than 10⁻¹⁰ before display rounding. Logical comparisons operate on the unrounded recomputation. The postfixed formulas use earlier symbols and a stack. For example `rent weekly -` subtracts the weekly benefit from the reference rent. The traces render the same expressions with parentheses. The decimal checker independently evaluates the source records. A different grouping implementation checks the [income screens](targeting.md).

## Reproduce in this checkout

This snapshot comes from the independent freeze at `0b1ab9370b80e780bbb63e9c916aab3c75885eaa`. Its original manifest had SHA-256 `51bc0e3cdf8670d0942559faffd8e3632b916d8767869808d51612ec4a62be5a`. The public copy preserves the Rust sources, inputs to the graph, native outputs and answers byte for byte. We removed machine identifiers and adapted the build to run locally. The new manifest covers those changes.

Use Python 3.14 and the project Rust toolchain. Run these commands from the repository root. The public replay uses the question IDs and scales in [scales.tsv](scales.tsv). The original questionnaire stays private. If supplied locally at `study-input/questions.txt`, it also enables the original checksum, wording and scale checks.

```bash
shasum -a 256 -c study/SHA256SUMS
python3 study/seal.py | cmp study/SHA256SUMS -
bash study/reproduce.sh
bash study/reproduce.sh --build
```

[SHA256SUMS](SHA256SUMS) covers the tracked study directory apart from the manifest itself. It also covers the Rust sources, test files, dependency lock and data digests used in the replay. The seal command checks the file list and hashes. Run the first two lines before recreating any files. That way an altered report cannot go unnoticed when its generator replaces it.

The first replay checks the recorded native output and regenerates the reports. The second runs the Rust tests and rebuilds that output. Keep Python assertions enabled.

To repeat the public file extraction use `python3 study/extract.py >study-input/extraction-check.log` and compare with [extraction.log](extraction.log). It reads the original downloads locally and fetches only missing files. Check hashes before using a new download. Publishers can replace a file at the same URL. Replays use the committed numeric fixtures. The first study's [preserved results](first/replay.tsv) have a separate [manifest](first.sha256). [history.py](history.py) uses the preserved [implementation](second/check.py) and [inputs](second/effects) from `5196a89`.

The [progress ledger](ledger.md) records what changed and why. The [coverage audit](audit.md) distinguishes observations, arguments, diagnostic results and scaffolding. There is no scoring step.
