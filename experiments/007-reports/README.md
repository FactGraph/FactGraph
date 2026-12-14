# Three reports, one witness?

A fictional van passes a gate either before or after an alarm. Three written reports say “before”. The exercise asks how often that record would occur under each timeline.

## Run the example

In a checkout of FactGraph, start at the repository root. You need Rust and Python 3.10 or later. No survey data is required.

```sh
cargo build --locked --example rehearsal_graph
python3 experiments/007-reports/build.py target/three-reports
```

Open `target/three-reports/index.html` in a browser. The build also creates `three-reports.zip`. The CSV files and the `records` folder described below are inside that archive.

If you downloaded the archive, start with `python3 model.py` in its `three-reports` folder. The arithmetic works without Rust.

## Read the numbers

At the invented accuracy of 80%, one comparison copied three times gives 800 matches per 1,000 early arrivals and 200 per 1,000 late arrivals. Divide the first by the second to get 4. Three genuinely independent comparisons give 512 and 8. The ratio is 64.

In both examples we know the reports agree. We have made different assumptions about why. The clock example also gives 4 because all three readers copy the same clock exactly. None of these figures tells you the probability of an early arrival or who drove the van.

`answers.csv` gives expected counts out of 1,000 for each timeline. The low and high columns coincide when the model gives a single answer. A blank cell means the assumptions leave that quantity unspecified. The rates in the table are hypothetical.

The file `reversal.csv` gives a counterexample at 60%. Count how often all three say “before” in each group of ten. The witnesses make different mistakes when the van arrives early and share the same mistakes when it arrives late. Each witness is correct six times in each group. In this example the three reports are four times as likely under the late timeline. This requires different patterns of shared errors in the two groups.

## Check the arithmetic offline

Run `python3 model.py` with Python 3.10 or later. It uses exact fractions and needs only the standard library. The checks construct distributions at both ends of the range for every whole percentage from zero through 100.

The model rules out ties. It assumes an accurate transcription of every report. It also assumes we kept every report whatever the answer. We use the same error rate on each side of the alarm. In the independent example the errors are mutually independent given either timeline.

If a single report says “before” with probability p, the three can all say it at most p of the time. Together their misses cover at most 3(1 − p). This puts the lower bound at max(0, 3p − 2). We can reach both limits. The functions in `model.py` show how.

## Check the dependencies

`reports.graph` is the template for four separate records in `records/`. The file `checks.txt` gives the results of the prototype run. The known rates all enable the same arithmetic rule. Python handles the actual values. With no rate the graph leaves the numerical question open.

The Rust graph has no rule for inferring the actual arrival time or a verdict. The tests check that the conditional calculation never supplies one by accident. This exercise cannot establish that a judgment is accurate or that the diagram would improve deliberation.

To repeat the graph checks, run `cargo build --example rehearsal_graph` from the FactGraph research checkout. Then run `python3 replay.py /path/to/target/debug/examples/rehearsal_graph` from this folder. This optional check requires the research checkout. The download includes the four input records and the resulting statuses so you can inspect them without compiling Rust.
