# How long will the next verification run take?

We have enough history to forecast it. The best simple rule missed by a median of 8 seconds on runs that took two to three and a half minutes.

Round 001 asked for at least ten comparable completed runs with start and end times, and at least five forecasts scored in order using only earlier runs. [The table](runs.csv) has 26 logged runs of the full check on public revisions. Nineteen of them completed on one machine without waiting in a queue. Fourteen of those were held out.

## What counts as a start and an end

The logs carry no clock times. We took the moment each log file was created as the start and the last write to the file as the end. That is the whole run as a person waiting would experience it.

Three weaknesses come with that choice.

* Overwriting a log keeps the original creation time. We have one log per revision and no sign of a second run in any of them, but the file system would hide one.
* A run that waits for a build slot counts the wait. We excluded the three logs that mention a queue.
* The timers printed inside a log add up to 14 to 27 seconds on the first machine. About 85% of each run is unaccounted for by any printed timer, so we can't say which step grew.

## What we found

| Rule, using earlier runs only | Median error | Mean | Worst |
| --- | ---: | ---: | ---: |
| Median of all earlier runs | 40.3 s | 41.8 s | 67.3 s |
| Same as the last run | 9.8 s | 10.4 s | 28.8 s |
| Median seconds per test, times the new test count | 16.5 s | 18.5 s | 31.5 s |
| Last run's seconds per test, times the new test count | 7.8 s | 9.0 s | 25.0 s |

The expanding median is the worst rule here. The suite grew from 217 tests to 401 over these 19 runs and the time grew from 80 to 206 seconds. A median of the past always trails a rising series.

Copying the last run does almost as well as scaling by size. Size helps by about two seconds. The test count is only known after the run, so the size rule needs a guess at the new count first.

Seconds per test also rose, from about 0.37 to 0.51. The newer checks cost more each than the older ones. A rule that assumes a fixed cost per test will fall behind for the same reason the median does.

## The next forecast

We froze these numbers before the next delivery run.

| If the run is | Forecast | Range we'd be surprised to leave |
| --- | ---: | --- |
| On the second machine with a warm build | 303 s | 270 to 370 s |
| On the second machine with a cold build | 430 s | 380 to 520 s |
| On the first machine with a warm build | 220 s | 195 to 260 s |

The second machine has three runs, one of them cold. The first two rows copy its last warm and its only cold run. The ranges there are judgement. The first machine's last clean run was at 401 tests, seven revisions ago. Its row scales that run to about 430 tests.

Score the forecast by the absolute error in seconds against the row that matches the run. A queued run doesn't count.

## What this doesn't show

Nineteen runs came from one day on one machine. We haven't tested the rule across a change of toolchain, a cold cache or a busy machine. Two extra lines at the start and end of the check, each printing the time, would replace the file times and remove the first weakness above. A line per step would tell us where the time goes.

Run `python3 -B research/costs/forecast.py` for the table and `python3 -B -m unittest research/costs/forecast.py` for the checks.
