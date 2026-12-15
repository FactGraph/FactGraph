# What counts as halfway?

[Open the November report in FactGraph](https://factgraph.org/try/?case=recovery). Try counting approvals alongside completions. Switch off the revised target and try the earlier one. The four percentages come from the same report.

| Northern Rivers, 30 November 2026 | Against 420 | Against 600 |
| --- | ---: | ---: |
| 415 grants approved | 98.8% | 69.2% |
| 229 works completed | 54.5% | 38.2% |

These are counts of grants and works. We can't infer how many distinct homes received work.

A reader who counts only completed works against 600 gets **below half**. All three other choices give **at least half**. We chose these tests. They answer questions about recorded outputs. No comparison establishes how many households are safer.

## The record

[Eleven counts](record.csv) are enough for this example and the [March comparison](../../research/rounds/017/results.md). We copied them from two public sources on 15 December 2026. We have kept the units separate.

* [NSW Auditor-General, 20 May 2026, printed p. 20](https://www.audit.nsw.gov.au/sites/default/files/documents/Tabling%20report%20-%20The%20Resilient%20Homes%20and%20Resilient%20Lands%20Programs_0.pdf#page=23). Use the paired targets of 1,345 buybacks and 420 resilient measures, then 1,000 and 600 in August 2025. The summary on p. 3 also mentions an original funded target of 1,300 buybacks. The predictions used the specific pair described after the $880 million budget increase.
* [Same report, pp. 7–8](https://www.audit.nsw.gov.au/sites/default/files/documents/Tabling%20report%20-%20The%20Resilient%20Homes%20and%20Resilient%20Lands%20Programs_0.pdf#page=10). By 31 March 2026, 793 properties had settled and 54 activities were complete. Page 8 still gives an expectation of about **420**. Pages 1, 3 and 20 give **600** as the revised number. An expectation could differ from a target. We can't tell from those pages why the two figures coexist.
* [NSW Reconstruction Authority, Our progress](https://www.nsw.gov.au/departments-and-agencies/nsw-reconstruction-authority/northern-region/northern-rivers/our-progress). The table for the Resilient Homes Program bore the date 30 November 2026. It shows 1,008 offers made and 912 accepted. Settlements total 888. We used the rows for approved grants and completed works in Resilient Measures. This page changes. A later update can replace the figures we used.

Why show two readings of the revised target? A [February 2026 announcement](https://www.nsw.gov.au/ministerial-releases/all-hands-on-deck-construction-industry-called-to-lead-northern-rivers-final-rebuild-push) refers to roughly 600 homes. An [answer to Parliament, question 124, PDF p. 32](https://files.parliament.nsw.gov.au/fileapi/ParlFiles/GetArtifact/4.%20ASQs%20-%20Hon%20Janelle%20Saffin%20MP%20-%20Received%2026%20March%202026.pdf?serverRelativeUrl=%2Flcdocs%2Fother%2F23315%2F4.+ASQs+-+Hon+Janelle+Saffin+MP+-+Received+26+March+2026.pdf#page=32) names a target of 600 **grants**. It distinguishes approval from completion and acquittal. Neither source makes our halfway test official. For each reading we count one recorded approval or one recorded work as one unit against the target. A target for distinct homes would need a link from each count to homes.

## Reading the charts

The first eight pages of the audit didn't give us a dated pair of approval counts in print. Here is how we read the two charts on [printed p. 8, PDF p. 11](https://www.audit.nsw.gov.au/sites/default/files/documents/Tabling%20report%20-%20The%20Resilient%20Homes%20and%20Resilient%20Lands%20Programs_0.pdf#page=11). The PDF we read has SHA-256 `db37920d60d0cc69e03399be0c004abb1c2a12ac63300504f551c89310b9ff12`.

Open that PDF with a tool that shows drawing commands. We used `qpdf --show-pages audit.pdf` to identify the content stream and `qpdf --show-object=19 --filtered-stream-data audit.pdf` to read it. Both charts draw in upward units. Add the vertical translation in `cm` to the final height in `l` on the relevant line or top contour. Subtract the vertical origin of the axis and multiply by the top label divided by the axis height.

| Figure and series | Translation | Final height | Axis origin | Axis height | Top | Estimate |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| 1 · Offers approved | 683.1 | 6.526 | 531.5908 | 196.52 | 1,200 | 965.002 |
| 1 · Finalised | 643.2597 | 18.198 | 531.5908 | 196.52 | 1,200 | 793.000 |
| 2 · Measures approved | 143.332 | 153.032 | 142.8168 | 180.34 | 350 | 298.001 |
| 2 · Measures completed | 142.8167 | 27.824 | 142.8168 | 180.34 | 350 | 54.000 |

The extra decimals check the scale. They carry no information about fractions of a property. The last labelled date on each axis is 1 April 2026. On Figure 2 the last point sits at x ≈ 513.31 and the last tick at x ≈ 506.23. The line segments span long periods between points. Reading the last height cannot certify an approval count for 31 March, even though the completion heights reproduce both reported counts. We keep both estimates out of the dated table.

## Who finished?

A household facing a large contribution could care more about access than about either threshold. The [agency described a waiver](https://www.nsw.gov.au/ministerial-releases/northern-rivers-resilient-homes-program-boosted-to-880-million) for hardship. Imagine, just for this check, that the 415 approvals cover 415 different households and that 229 of those households finished. Suppose 100 of the 415 needed a waiver.

* All 100 could be among the 229 who finished. That leaves 129 completions among the other 315.
* All 100 could be among the 186 who hadn't finished. That leaves 229 completions among the other 315.

For any proposed group of size `h` among the 415, at least `max(0, h − 186)` and at most `min(229, h)` finished. Both extremes fit by filling one group first. With a nonempty group we'd need `h ≥ 372` before the totals alone force at least half to have finished. A count for the intersection would settle the question inside the 415. For **all** households who needed a waiver we'd also have to account for those who never got as far as an approval. Nobody supplied the hypothetical 100.

## What FactGraph adds

A pencil gives the four percentages. We wrote each comparison as a [rule](../../docs/try/recovery.graph). The reader shows exactly which premises still support a verdict when a reader sets aside a count or accepts more than one test. “Contested” here means different tests support opposite verdicts. The published counts can all be true. Editing a number in a premise only changes the label. Change the corresponding rules if the arithmetic changes.

The third claim stays open because there is no rule for inferring it from these totals. The two allocations above explain our choice to leave that rule out. Someone can challenge that choice with a public aggregate that links need to completion. Please keep individual histories private.

To check the arithmetic from the repository root, use Python's standard library. The portion that checks the graph also needs the Rust example.

```sh
python3 -B experiments/036-recovery/replay.py
cargo build --locked --release --example rehearsal_graph
FACTGRAPH_REHEARSAL_GRAPH="${CARGO_TARGET_DIR:-target}/release/examples/rehearsal_graph" \
  python3 -B -m unittest discover -s experiments/036-recovery
```

[The test](test_recovery.py) derives the supports from integer comparisons on all 64 settings. It checks the three claims and the original settings. It trusts our transcription. [The browser check](browser.cjs) tries the same settings at two widths and rejects a wrong percentage, a missing highlight and a missing premise. It also rejects a verdict without the note on distinct homes. FactGraph Chat spotted that someone could repeat the original verdict as a claim about homes. We moved the caveat beside the verdict and tried hiding it. With Playwright available, serve `docs/` over HTTP and run the following commands.

```sh
BROWSER=chromium node experiments/036-recovery/browser.cjs http://127.0.0.1:8000/try/
BROWSER=webkit node experiments/036-recovery/browser.cjs http://127.0.0.1:8000/try/
```
