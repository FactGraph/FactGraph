# How it might work

The guard remembers a van arriving before an alarm sounded. Three newspapers report the story. The gate log says 21:04. The alarm rang at 21:30.

Did the van arrive before the alarm?

[Try a version with a closing bell](https://factgraph.org/try/). Change the argument so the log relies on the same guard. Then set aside his identification of the van.

## Keep the parts someone else might dispute

A reporter may have an excellent recording of a mistaken witness. Someone should be able to rely on the recording while doubting the witness.

| What someone can inspect | What else they have to accept | What they can conclude |
| --- | --- | --- |
| An interview recording | The recording is authentic and the speaker is the guard | The guard said the van arrived first |
| What the guard said | The guard noticed the order and remembers it correctly | The van arrived first |
| A log entry at 21:04 | It records this van and the clock kept local time correctly | The van arrived 26 minutes before the alarm |
| The same log entry | It records this van and the clock kept UTC correctly. Local time was one hour ahead | The van arrived 34 minutes after the alarm |

We've assumed that we can rely on the alarm time. If someone challenges that too, we need to ask how it was recorded.

A graph lets the same interview appear in many arguments. Correct the transcript once and we should be able to find every conclusion that used the old wording. We should also be able to revisit yesterday's argument exactly as it stood.

## Let a disagreement stay visible

Two readers can share the log and disagree about the clock. Give each reading a name. Follow both through the graph. One agrees with the guard. The other leaves us with a conflict.

Now the guard says, “I wasn't watching.” The newspapers can still be right about what the guard said. Under the local reading the log still supports an early arrival. Under the UTC reading the evidence we have left points the other way.

What if the guard had simply read the gate display? Then the agreement between two accounts could tell us a lot about the display and very little about whether it was right.

Our [witness example](../examples/witness.rs) implements part of this story. The graph can track the dependencies someone gives it. A missing connection, such as the guard having read the display, can still fool us.

How much could learning the clock setting change your confidence in the guard? [Some answers rule out a forecast before anyone checks the clock.](../experiments/017-forecasts/)

## Give a calculation a precise job

A proof might settle the arithmetic. To estimate which clock setting is more likely, we'd need a model of how the readings and reports arose. To decide whether to retrieve an old backup, we'd need to know the cost and what we'd do with the answer.

We'd like a program to be able to contribute a result alongside its inputs, its method and the conditions under which other people can use it. A second program could replay the calculation or try to find a counterexample. A historian could challenge the transcription without reading the code. A reader could ask which conclusions survive either way.

Some checks are easier than others. We can compare two files byte for byte. We can sometimes prove a property of a mathematical model. Establishing that a line in a log describes **this van** takes a different kind of work.

## Give the next person a place to start

If the same device recorded both the arrival and the alarm, look for the alarm entry. When the two readings have the same offset from UTC, we can subtract them without knowing that offset.

Does using one clock guarantee the same offset? [On the night the clocks go back](../experiments/015-clocks/), the very same device can record 02:30 and then 02:04.

That is the kind of suggestion we'd like FactGraph to make. The current [question planner](../src/questions.rs) can compare checks someone has already listed. Discovering a better question is still a [research problem](research.md).

[Back to the ideas](README.md) · [Related work](prior-art.md)
