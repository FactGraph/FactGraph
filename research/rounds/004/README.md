# What did the passing build leave out?

15 December 2026. We just spent [355.5 seconds](../../costs/#five-forecasts-on-the-second-machine) verifying [one revision](https://github.com/FactGraph/FactGraph/commit/8a84bfd80e33596adab0e5a25eeddfde1c82c62a). We have the build log and have read the commands. Suppose a colleague trusts the files and the run but wants fresh evidence in place of our earlier checks. What else would we ask them to do?

## Our four questions

1. Did the [dot on page 91](https://factgraph.org/check/) pass the path from a proof about numbers to the four labels visible in the browser?
2. Do we have at least one checked way to recover the [split of 218 analyses](../../../experiments/029-retractions/) from the published data?
3. Can we connect the [calculator's maximum of 65](https://factgraph.org/overlap/#calculator) to both the paper and a proof?
4. Do all counts from zero through 65 fit the 17 rows in [our CSV](../../../experiments/030-overlap/counts.csv)?

Keep our reading of the published procedure for question 2 and the common cohort assumption for question 3. Dropping either should change the recommendation. We won't buy a judgement by running more tests.

## Before running the comparison

My pencil answer is that only question 4 is covered by the build. The spreadsheet tests use synthetic examples and check the blank file. The regular check reads the CSV but leaves the [study PDF](../../../experiments/030-overlap/#check-it) out. Rendering both pages is a separate operation.

My choices are to run both browser checks, compare the PDF with the CSV and use Python on the two study files. I would skip recalculating the worksheet for these four questions. I expect that route to need the Python calculation anyway because we compare the flags with Python. Ask separately what a person without Python could establish by inspecting the spreadsheet.

With the public inputs and software already here, I expect the extra work to take under a minute of sequential machine time. The two browser checks should cost more than the other two jobs combined. Measure the actual times including startup. Report failures and retries separately. The estimate excludes installing dependencies, finding sources and the time we spend deciding what to check.

## When to stop

Allow 15 investigator minutes for the comparison. Reuse the [project graph](../../project/). Ask it which observations are missing. Compare the union of individual recommendations with choosing a set for all four questions together. Include a way of checking the answer independently. A failed test stops the affected route for investigation. An assumption or an unexplained failure must never become a task labelled “run again until green”.

If the answer matches the pencil calculation and choosing jointly saves nothing, keep the small calculation. Don't build a scheduler for this example. A different recommendation has to earn its keep in saved work, a missed dependency or a better account of what a test established.

The alternative is to spend this time improving how someone finds and shares a result. We don't yet know whether a new reader can confirm that result with the instructions we give them. This check comes first.

[What happened](results.md). The plan took 22.9 seconds of machine time. We also found three ways to make a copy of the worksheet give a wrong answer and pass our checks.
