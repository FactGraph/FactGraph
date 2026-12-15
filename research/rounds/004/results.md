# The check missed the two numbers we told readers to look at

15 December 2026. We asked what a passing build had left for a colleague to verify. Our [pencil answer](https://github.com/FactGraph/FactGraph/blob/7774e32c98e9a942f20eab7d42c8b528332e84fd/research/rounds/004/README.md) and FactGraph chose the same four checks. They took 22.9 seconds in all. Choosing them together saved nothing.

We were wrong about the spreadsheet. We had described a second way to check [how 218 breaks down](https://factgraph.org/blog/when-no-studies-remain/). The evidence we recorded for it was a comparison against the first way. A second reader noticed that even this comparison skipped the two cells showing the answer.

## What slipped through

We made three disposable copies of the [blank worksheet](../../../docs/blog/when-no-studies-remain/worksheet.xlsx). We ran the old template test on each copy. We then filled each from the [authors' workbook](https://osf.io/ukg3j/) and recalculated in LibreOffice Calc.

| One change per copy | What a reader saw | Old checks | Revised checks |
| --- | --- | --- | --- |
| Exchange the sums in `Readout!B16` and `B17` | 15 under the special rule and 203 numerical crossings | Passed | Failed at row 16 |
| Replace `AA-W` with `1-(AA-W)` inside the formulas for `Entries!AF2` and `AF282` | The right total of 15, with two analyses misclassified | Passed | Failed at AF2 |
| Sum column AD instead of AC in `Readout!D28` | 131 rows with a P value of 0.05 instead of 134 | Passed | Failed at row 28 |

All three still showed 392, 692, 218 and 866. Those four totals alone cannot distinguish the copies. The [old verifier](https://github.com/FactGraph/FactGraph/blob/7774e32c98e9a942f20eab7d42c8b528332e84fd/experiments/029-retractions/replay.py) also compared eight indicators per analysis. It missed column AF, the one we told readers to filter.

The published worksheet was correct on all three checks. We kept the same download. We [changed the verifier](../../../experiments/029-retractions/replay.py). The template tests now check the formulas in the split, the input diagnostics and column AF. They reject all three edits before data entry. They don't inspect every formula for correctness. The comparison after recalculation checks the breakdown, totals and input diagnostics. On each of 3,902 rows it compares 11 source fields and 16 calculated results. That still leaves room for errors in the wording or in our reading of the procedure. A stale set of saved values can also outlive an edit. Recalculate before saving.

A file hash would have caught every edit to our copy. The test here is whether we would have caught these errors **before** accepting a new version as the reference.

## Two ways to get the answer

* **Read the sheet.** Copy the [specified range](../../../experiments/029-retractions/#check-the-counts-with-a-spreadsheet) as values. Calc gave 3,902 complete rows and the four published totals. We read 203 and 15 from B16 and B17. We used openpyxl to transfer the values and read the saved cells. Calc did the arithmetic. A person can read those cells with a spreadsheet application alone. The sheet doesn't check the source file's hash or detect a repeated analysis.
* **Run the [Python recount](../../../experiments/029-retractions/#run-the-recount).** It checks the hashes of both source files. It checks the row identifiers for duplicates and compares the spreadsheet values with the Stata data at the stored precision. This route needs no spreadsheet engine.

Our second reader asked what would happen if the wrong values had been pasted. We added a [separate comparison](../../../experiments/029-retractions/transfer.py) to the Calc route. It checks the source hash and every cell in the copied range. All 74,138 matched. On a copy we changed 0.49 to 0.48 in `Entries!L2`. Both are above zero, so the direction flag for that row stays the same. The comparison stopped at L2. We also checked that it rejected a different source file.

Our recorded Calc route now needs this transfer check. It uses Python for comparing the input values but never calls the Python recount or opens the Stata data. Someone who only reads the sheet can see the arithmetic and still be unsure which inputs it used.

Both routes depend on our reading of the same published procedure. Checking that the two implementations agree requires both. The [project graph](../../project/project.graph) now gives that comparison a separate claim. Changing the Python code removes the comparison while leaving the observation about Calc intact. Withdrawing our reading of the procedure leaves the agreement test intact. We can no longer use those runs to interpret the published count.

## What does a build buy?

We took [one successful build](https://github.com/FactGraph/FactGraph/commit/8a84bfd80e33596adab0e5a25eeddfde1c82c62a) and set aside earlier runs outside `make verify`. We assigned credit by reading the log and the commands. FactGraph doesn't infer that part. The six results we credit to the build use files unchanged since that run. The build we started with used the earlier worksheet tests. We ran the [revised comparison](https://github.com/FactGraph/FactGraph/commit/54f7f1bd43b61e1587fee2904d7d6f6d8805d24a) later. Neither version of the build opens the authors' workbooks. Question numbers refer to the [original plan](README.md).

| Question | Already checked | Extra checks | First elapsed time |
| --- | --- | --- | ---: |
| 1. Values displayed on page 91 | Lean proof and Rust comparison with the CSS | [Browser comparison](../../project/browser.cjs) over 384 settings in Chromium and WebKit | 1.362 + 2.519 s |
| 2. A route to the split of 218 | Small examples and the blank template | Python on the two releases | 2.018 s |
| 3. Displayed maximum of 65 from the paper | Lean proof and agreement with our CSV | [PDF comparison](../../../experiments/030-overlap/#check-it) and [both browsers](../../../experiments/030-overlap/browser.cjs) | 0.176 + 8.354 + 8.473 s |
| 4. Every count from 0 to 65 for the CSV | Lean proof and a separate recount of all 66 synthetic examples | None | 0 s |

Only question 4 was covered. For question 3 we still have to accept that the numbers refer to the same people. Decline that premise and we can still demonstrate what is possible for a table of numbers. No browser test will recover the link to those participants.

The checks ran one at a time on local files. All six processes succeeded on the first try. We counted startup, with software and data already available. Browser time was 20.708 seconds against 2.194 for the other checks. Our forecast of under a minute held. The build ran on a different machine. We don't add those two clocks or infer a typical time from one run.

We measured the other route separately. Copying the inputs, running Calc and reading the output took 6.186 seconds. Substituting that route initially gave 27.070 seconds. The additional input check took 1.020 seconds. That brought the Calc plan to 28.090 seconds. Copying cells by hand would take a different amount of time. After the fix we repeated Python alone in 0.966 seconds and with the filled worksheet in 1.362 seconds. We kept the first timings for the comparison. The times exclude the tests on deliberately damaged copies and the time spent on the repairs.

We [wrote the plan](https://github.com/FactGraph/FactGraph/commit/7774e32c98e9a942f20eab7d42c8b528332e84fd) at 01:37 UTC. At 01:45 we finished checking the 32 combinations. The second review and the extra input test followed. We counted the lead investigator's time against the 15-minute limit. The second reader's work, publication and full build are separate.

## Check the choice

From the repository root at this revision, [build the graph reader](../../project/#try-a-change) and run the following command.

```sh
python3 -B research/rounds/004/decide.py
```

[The calculation](decide.py) starts with the file matches, six observations from the build and the two assumptions. It asks for the missing premises of each claim. It combines one route per claim and discards any set of checks that contains a smaller sufficient set. Then it tries all 32 subsets directly against all four claims. This second pass checks the choice against the graph. Both passes share our account of what a test covers.

A reader can check the minimum by hand. Only one check opens page 91 in both browsers. Only one reads the PDF. Only one opens the overlap calculator in both browsers. We need all three and either recount. The other choice is to do both recounts. It costs more and provides a useful comparison that these four questions never asked for.

We considered [CP-SAT](https://developers.google.com/optimization/cp/cp_solver) and [RC2](https://pysathq.github.io/docs/html/api/examples/rc2.html) for selecting checks. With five options the pencil calculation suffices. [Snakemake](https://snakemake.readthedocs.io/en/stable/executing/cli.html) can run a workflow. It would still need us to notice that two cells were missing from a test. We stopped at the small comparison.
