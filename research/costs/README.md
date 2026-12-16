# How long will the next verification run take?

We have enough history to forecast it. Copying the time of the last run missed by a median of 9.8 seconds on runs that took two to three and a half minutes.

Round 001 asked for at least ten comparable completed runs with start and end times, and at least five forecasts scored in order using only earlier runs. [The table](runs.csv) has 26 logged runs of the full check on public revisions. Nineteen of them completed on one machine without waiting in a queue. Fourteen of those were held out.

## What counts as a start and an end

The logs carry no clock times. We took the moment each log file was created as the start and the last write to the file as the end. That is the whole run as a person waiting would experience it.

Three weaknesses come with that choice.

* Overwriting a log keeps the original creation time. We have one log per revision and no sign of a second run in any of them, but the file system would hide one.
* A run that waits for a build slot counts the wait. We excluded the three logs that mention a queue.
* The timers printed inside a log add up to 14 to 27 seconds on the first machine. About 85% of each run is unaccounted for by any printed timer, so we can't say which step grew.

## What we found

A forecast here uses earlier runs and nothing else. [A test](forecast.py) replaces the run being predicted with nonsense and checks that the forecast stays the same.

| Forecast | Median error | Mean | Worst |
| --- | ---: | ---: | ---: |
| Median of all earlier runs | 40.3 s | 41.8 s | 67.3 s |
| Same as the last run | 9.8 s | 10.4 s | 28.8 s |

The median of earlier runs does badly. The suite grew from 250 tests to 433 over these 19 runs and the time grew from 80 to 206 seconds. A median of the past always trails a rising series.

### Would knowing the size help?

The next two rules multiply a cost per test by the test count of the run being predicted. We read that count from the finished log, so these are illustrations of what a size estimate could buy. They are not forecasts.

| Using the new test count | Median error | Mean | Worst |
| --- | ---: | ---: | ---: |
| Median seconds per test so far | 19.7 s | 20.4 s | 34.2 s |
| Last run's seconds per test | 7.0 s | 9.1 s | 25.3 s |

Even with the true size, the better rule gains under three seconds on copying the last run. Estimating the size beforehand isn't worth much yet.

Seconds per test rose from about 0.32 to 0.48. The newer checks cost more each than the older ones. A fixed cost per test falls behind for the same reason the median does.

The test count is the number of Rust tests reported as passed, plus the Python tests reported as run, plus the 32 JavaScript tests reported by every complete log. Count "Ran 1 test" as well as "Ran N tests". One log has a result line split in two by interleaved output, on the run at 8089540. We counted that one test by hand.

### Which machine?

The file names suggest two machines and the logs only partly confirm it. Each of the three runs we call B names its host and a Linux toolchain in the log. None of the logs we call A names a host or a platform. Three of them, all excluded, mention a queue for a laptop build slot. We treat A as one machine on that evidence and on the steady timings. The table marks which rows have a host named in the log.

## The next forecast

We froze these numbers before the next delivery run.

| If the run is | Forecast | Range we'd be surprised to leave |
| --- | ---: | --- |
| On the second machine with a warm build | 303 s | 270 to 370 s |
| On the second machine with a cold build | 430 s | 380 to 520 s |
| On the first machine with a warm build | 220 s | 195 to 260 s |

The second machine has three runs, one of them cold. The first two rows copy its last warm and its only cold run. The ranges there are judgement. The first machine's last clean run was at 433 tests, seven revisions ago. Its row scales that run to the 462 tests of the latest revision.

Score the forecast by the absolute error in seconds against the row that matches the run. A queued run doesn't count.

## The first delivery after the forecast

The [delivery run](https://github.com/FactGraph/FactGraph/commit/f6c9925bdb0435c9ffa7552869bfb36be9727991) on B took 379 seconds from the request at 22:59:00 UTC on 14 December 2026 to completion at 23:05:19. The warm build ran 190 Rust, 274 Python and 32 JavaScript tests, plus the proof checks. The job had to wait for a worker. We excluded it from scoring as planned and left the 26-run sample alone. We hadn't recorded when the worker picked it up, so we can't tell how long the check alone took.

An earlier request at 22:52:10 never started. We withdrew it after a dry run caught a Makefile mistake. Make had expanded the path to the adaptive test executable before the shell could supply the build directory. That delay matters to someone waiting for the result too. From the first request through the fix to the passing run took 789 seconds.

Keep the 303-second prediction for the next comparable warm run on B. Record a separate timestamp at worker pickup. Report the cost of waiting even for runs that miss the scoring rule.

## First scored run

The next [warm run on B](https://github.com/FactGraph/FactGraph/commit/178fd2911cad515128b3ee12d50eb45c3fe4c0d2) took **334.5 seconds** by the same file times as the original sample. The frozen prediction of 303 seconds was 31.5 seconds short. The result fell in our stated range of 270 to 370. One observation tells us little about how often that will happen.

The log opened at 23:41:37.864 UTC on 14 December 2026. The worker picked up the job at 23:41:40 without a queue notice. Fetching inputs began at 23:41:51. The verification command ran from 23:41:56 to 23:47:12. The last log write was at 23:47:12.333. The run passed 190 Rust, 294 Python and 32 JavaScript tests as well as the proof checks. We recorded these times separately from the original 26 logs.

For planning a delivery, the 18 seconds before verification matter too. For diagnosing a slow proof, the total is too coarse. For a future warm run on B, copying the last comparable time now gives 335 seconds.

## Second scored run

The [next warm run on B](https://github.com/FactGraph/FactGraph/commit/79b1e22ea2eb5c5ed468dcc03d988289fb1b1679) took **350.3 seconds** on 15 December 2026. The forecast of 335 seconds was 15.3 seconds short.

| Stage | UTC |
| --- | --- |
| Log opened | 00:22:10.699 |
| Worker pickup, no queue notice | 00:22:11 |
| Fetch started | 00:22:22 |
| Verification started | 00:22:27 |
| Verification finished | 00:28:00 |
| Last log write | 00:28:01.023 |

We counted 190 Rust, 307 Python and 32 JavaScript test runs. One Python check of the study inputs runs twice. The Lean proofs take time but contribute nothing to that test count. This run included [six new theorems](../../experiments/030-overlap/proof.md#what-lean-checks). We can't tell how much of the increase they explain. The next comparable forecast is 350 seconds.

## Third scored run

The [calculator release](https://github.com/FactGraph/FactGraph/commit/cea82aed70e4d6ed8f01b868ec92772802667717) took **351.8 seconds** on B on 15 December. The prediction of 350 seconds was 1.8 seconds short. The earlier misses were 31.5 and 15.3 seconds short. All three underestimates came while we were adding work to the check. We need more runs before changing the rule.

The log opened at 00:42:06.762 UTC. The worker took it at 00:42:07 without a queue. Fetching began at 00:42:20. Verification ran from 00:42:23 to 00:47:58. The last log write was at 00:47:58.584. The run passed 190 Rust, 308 Python and 37 JavaScript test invocations as well as the proofs. The browser checks ran separately. Copying the latest comparable time gives **352 seconds** for the next warm run on B.

## Fourth scored run

[Adding the gap checks and downloadable examples](https://github.com/FactGraph/FactGraph/commit/74c1fd0a7a08eaee18892672eabbb1003e626cee) took the warm run on B to **352.5 seconds**. The forecast missed by half a second. With 352.503 seconds before rounding, the next comparable forecast is **353 seconds**.

On 15 December the log opened at 01:03:19.145 UTC. Pickup was in the same second. Fetching began at 01:03:31. Verification ran from 01:03:35 to 01:09:11. The final log write was at 01:09:11.648. We counted 190 Rust, 310 Python and 41 JavaScript test invocations. The proofs passed. We ran the interactive checks separately in Chromium and WebKit.

## Five forecasts on the second machine

The [exchange proof and updated study checks](https://github.com/FactGraph/FactGraph/commit/8a84bfd80e33596adab0e5a25eeddfde1c82c62a) passed. On 15 December the log opened at 01:27:37.354 UTC. Pickup was in the same second. Fetching began at 01:27:51. Verification ran from 01:27:54 to 01:33:32. The last log write was at 01:33:32.882. We counted 190 Rust, 315 Python and 41 JavaScript test invocations.

| Run on B | Forecast (s) | Elapsed (s) | Under by (s) |
| --- | ---: | ---: | ---: |
| 1 | 303 | 334.5 | 31.5 |
| 2 | 335 | 350.3 | 15.3 |
| 3 | 350 | 351.8 | 1.8 |
| 4 | 352 | 352.5 | 0.5 |
| 5 | 353 | 355.5 | 2.5 |

The median miss is 2.5 seconds. All five forecasts were low as the suite grew. Copying the last time gives **356 seconds** for the next comparable run. A job with only 356 seconds to spare would have little protection against an overrun. We'll keep the forecast separate from the time we reserve.

## Sixth scored run

The [revised worksheet checks](https://github.com/FactGraph/FactGraph/commit/72791586b26af2c4f13b541f47945fc74b9986a1) passed. On 15 December the log opened at 01:46:58.595 UTC. Pickup was in the same second. Fetching began at 01:47:10. Verification ran from 01:47:15 to 01:53:11. The last log write was at 01:53:11.178. We counted 190 Rust, 319 Python and 41 JavaScript test invocations. [Round four](../rounds/004/results.md) lists checks outside this build.

The forecast of 356 seconds was close to the time inside `make verify`. It missed the measure we chose. The elapsed time including setup was **372.583 seconds**, an underestimate of 16.583. The suite gained only four test invocations. We didn't time individual steps, so we can't say what caused the increase. The next comparable forecast by the same rule is **373 seconds**.

## Seventh scored run

[The nested threshold proof](https://github.com/FactGraph/FactGraph/commit/0f0e8e277ac692df46f5e16622179b27d0395a97) passed. On 15 December the log opened at 02:11:23.677 UTC. Pickup followed at 02:11:24. Fetching began at 02:11:32. Verification ran from 02:11:35 to 02:17:22. The last write was at 02:17:22.245. This run counted 190 Rust, 331 Python and 41 JavaScript test invocations.

The forecast of 373 seconds overshot by 14.432 seconds. The previous six forecasts all came in too low. This time the suite grew by twelve invocations and **finished sooner**. The next forecast by the same rule is **359 seconds**. Checks added after this run don't enter the timing.

## Eighth scored run

[The 27-person examples](https://github.com/FactGraph/FactGraph/commit/05bb0cca42abecf0b8095110dd4ccff089e3d204) passed on 15 December. The log opened at 02:31:13.933 UTC. Pickup followed at 02:31:14. Fetching began at 02:31:23. Verification ran from 02:31:27 to 02:37:10. The last write was at 02:37:10.774. This run counted 190 Rust, 336 Python and 44 JavaScript test invocations. We ran the browser checks separately.

The forecast of 359 seconds overshot the elapsed **356.841 seconds** by 2.159. The next comparable forecast is **357 seconds**.

## Ninth scored run

[The proof about pairs](https://github.com/FactGraph/FactGraph/commit/ea081378138f1f13eb96ba8f8807df69e8e6704a) passed on 15 December. The log opened at 03:04:12.328 UTC. Pickup was in the same second. Fetching began at 03:04:22. Verification ran from 03:04:25 to 03:10:26. The last write was at 03:10:26.301. We counted 190 Rust, 350 Python and 44 JavaScript test invocations.

The forecast of 357 seconds fell short of the elapsed **373.973 seconds** by 16.973. The next comparable forecast is **374 seconds**.

## Tenth scored run

[The editable graph reader](https://github.com/FactGraph/FactGraph/commit/a0de80ee12b7318c6fe75a82b663d8fb9e684b86) passed on 15 December. The log opened at 03:47:23.836 UTC. Pickup was at 03:47:26 with no queue notice. Fetching began at 03:47:37. Verification ran from 03:47:38 to 03:53:37. The last write was at 03:53:37.770. We counted 196 Rust, 354 Python and 48 JavaScript test invocations. We checked the [later changes to the page](../rounds/007/results.md) and the project graph separately.

The forecast of 374 seconds overshot the elapsed **373.934 seconds** by 0.066. That's a lucky match. The previous error exceeded 16 seconds. The same rule gives **374 seconds** for the next comparable run.

A [failed attempt](https://github.com/FactGraph/FactGraph/commit/efb2d0d2583c364f09aca003df5e38e22e6092cd) had already taken 52.421 seconds before the fix. Together the two attempts cost 426.355 seconds on this measure. Scoring only completed runs misses what it takes to deliver a working change, including the time someone spends fixing it.

## Eleventh scored run

The [review history replay](https://github.com/FactGraph/FactGraph/commit/2d2540f2292c3d08a42d7aed298514baecd6492b) passed on 15 December. The log opened at 04:17:53.016 UTC. Pickup came at 04:18:01 with no queue notice. Fetching began at 04:18:10. Verification ran from 04:18:13 to 04:24:20. The last write was at 04:24:21.113. We counted 196 Rust, 365 Python and 48 JavaScript test invocations.

The forecast of 374 seconds fell short of **388.097 seconds** by 14.097. The same rule gives **388 seconds** for the next comparable run. This run covered the two offline tables. The [comparison with the live source](../rounds/008/sources.md) was separate.

## Twelfth scored run

The [entrance calculation and proof](https://github.com/FactGraph/FactGraph/commit/823df025ff4ae2725bd3d4adba6cf644da595c2f) passed on 15 December. The log opened at 05:02:46.633 UTC. Pickup came in the same second. Fetching began at 05:02:56. Verification ran from 05:03:00 to 05:09:13. The last write was at 05:09:13.646. We counted 196 Rust, 375 Python and 48 JavaScript test invocations. The check used the saved elevator totals. We [compared them with the source](../../experiments/033-entrances/) separately.

The forecast of 388 seconds exceeded the elapsed **387.013 seconds** by 0.987. The same rule gives **387 seconds** for the next comparable run.

## Thirteenth scored run

The [two-minute delay](https://github.com/FactGraph/FactGraph/commit/7b6affcbc5d6669e9544239331a39e01ab68c2d4) passed on 15 December. The log opened at 05:29:26.674 UTC. Pickup came at 05:29:27 and fetching began at 05:29:39. Verification ran from 05:29:42 to 05:35:51. The last write was at 05:35:51.516. We counted 196 Rust, 380 Python and 51 JavaScript test invocations. The [live page](https://factgraph.org/blog/the-third-entrance/) and the agency records had separate checks.

The forecast of 387 seconds exceeded **384.842 seconds** by 2.158. That gives **385 seconds** for the next comparable run.

## Fourteenth scored run

[The choice calculations and two Lean proofs](https://github.com/FactGraph/FactGraph/commit/49fb622f6928361891d86b82f46a9be92ca8a42d) passed on 15 December. The log opened at 06:02:12.810 UTC. Pickup came at 06:02:13 and fetching began at 06:02:24. Verification ran from 06:02:29 to 06:08:53. The last write was at 06:08:53.172. We counted 196 Rust, 384 Python and 51 JavaScript test invocations. The [random sample](../rounds/010/sample.py) and two browsers opening the comparison file were separate checks.

The forecast of 385 seconds fell short of **400.363 seconds** by 15.363. Our next forecast is **400 seconds** for a comparable run.

## Fifteenth scored run

[The proof of the short sums](https://github.com/FactGraph/FactGraph/commit/f6448bfff76a9cadd906c9bc3e4c4e41b2a40109) passed on 15 December. The log opened at 06:22:45.699 UTC. Pickup came at 06:22:46 and fetching began at 06:22:58. Verification ran from 06:23:01 to 06:29:30. The last write was at 06:29:30.440. We counted 196 Rust, 384 Python and 51 JavaScript test invocations. The new Lean file changed none of those counts.

The forecast was 400 seconds. The run took **404.742 seconds**, a miss of 4.742 seconds. The next forecast is **405 seconds** for a comparable run.

## A shorter run with a different question

In [round eleven](../rounds/011/cost.md) we forecast under 100 seconds for two proof targets on a warm machine. We measured 51.897 seconds. The run took 112.477 seconds from pickup including the other checks and deliberate errors. We left most of the suite out. The forecast for the next complete run stays at **405 seconds**.

## Sixteenth scored run

[The rail calculation and proof](https://github.com/FactGraph/FactGraph/commit/94c90e44aa0982a6a8c6aa161b9e8bf862461af7) passed on 15 December. The log opened at 07:15:52.167 UTC. Pickup came at 07:15:52 and fetching began at 07:16:03. Verification ran from 07:16:08 to 07:23:38. The last write was at 07:23:39.151. We counted 196 Rust, 396 Python and 51 JavaScript test invocations. The [survey replay](../../experiments/035-rail/method.md) ran separately.

We forecast 405 seconds. The run took **466.984 seconds**, a miss of 61.984 seconds. The build now includes both the interview and hidden answer proofs. We can't tell from this log how much time each added. The next forecast is **467 seconds** for a comparable run.

## Seventeenth scored run

I missed a dollar sign in [the Make recipe](https://github.com/FactGraph/FactGraph/commit/af02b0d). That attempt failed after 78.024 seconds. My direct test set the path to the reader itself, so it missed the broken instruction. I checked the repaired recipe with the default directory and a custom path containing a space.

[The next run](https://github.com/FactGraph/FactGraph/commit/e6ab9bab12c0c3cad56619a54f80903e9a6a312d) passed on 15 December. The log opened at 07:41:54.298 UTC. Pickup came at 07:41:54 and fetching began at 07:42:08. Verification ran from 07:42:10 to 07:49:11. The last write was at 07:49:12.138. We counted 196 Rust, 402 Python and 51 JavaScript test invocations. The two survey replays and the browser checks ran separately.

The forecast of 467 seconds was high by 29.160. The comparable run took **437.840 seconds**. Including the failed attempt brings the time spent running checks to 515.864 seconds. Our next forecast for a complete run is **438 seconds**.

We turned on GNU Make’s `--trace` for both attempts. [Start times](steps.csv) come from a monotonic clock on the build machine when each target appeared in the trace. Subtract adjacent entries for the intervals in this serial build. The interview proof took about 17.6 seconds. The rail proof took 2.0. The three longest intervals were the tables, disclosure and cuts proofs. Together they took 130.8 seconds out of 421.4 from the start of the trace to its end. These intervals include setup. We can't infer the time for an individual theorem from them.

## Eighteenth scored run

[The panel checks](https://github.com/FactGraph/FactGraph/commit/4ccd394693adf2c53779be8929f3bec1c55fa41c) passed on 15 December. The log opened at 09:59:25.608 UTC. Pickup came at 09:59:25 and fetching began at 09:59:35. Verification ran from 09:59:40 to 10:07:03. The last write was at 10:07:04.064. We counted 196 Rust, 433 Python and 51 JavaScript test invocations.

The run took **458.455 seconds**. Our forecast of 438 was low by 20.455. The Make trace alone took 443.379 seconds. Our next forecast for a complete run is **458 seconds**.

## Nineteenth scored run

[The two constructions](https://github.com/FactGraph/FactGraph/commit/487bad48a34e7c9815ddf3090cb2cab66fb7a56f) passed on 15 December. The log opened at 11:08:13.927 UTC. Pickup came at 11:08:14 and fetching began at 11:08:24. Verification ran from 11:08:29 to 11:15:44. The last write was at 11:15:45.059. We counted 196 Rust, 453 Python and 51 JavaScript test invocations.

We forecast 458 seconds. The run took **451.131 seconds**, a miss of 6.869 seconds. The next forecast is **451 seconds** for a comparable run.

## Twentieth scored run

[The growth and tolerance proofs](https://github.com/FactGraph/FactGraph/commit/2e798c04787c033f4a59bfd4d0f727d3f366084f) passed on 15 December. The log opened at 11:36:46.250 UTC. Pickup came at 11:37:00 and fetching began at 11:37:12. Verification ran from 11:37:16 to 11:44:48. The last write was at 11:44:48.990. We counted 196 Rust, 453 Python and 51 JavaScript test invocations.

The forecast of 451 seconds was low by 31.740 seconds. The run took **482.740 seconds**. Pickup alone took about 14 seconds. The next forecast for a comparable run is **483 seconds**.

## Twenty-first scored run

[The paper and its eight Lean files](https://github.com/FactGraph/FactGraph/commit/27d6ea35c0dab1f7da0e53c257644e3dbb4d3b05) passed on 15 December. The log opened at 11:55:48.478 UTC. Pickup came in the same second. Fetching began at 11:56:02. Verification ran from 11:56:06 to 12:03:38. The last write was at 12:03:38.851. We counted 196 Rust, 453 Python and 51 JavaScript test invocations.

The run took **470.372 seconds**. Our forecast of 483 was high by 12.628. The Make trace took 452.109 seconds. The next forecast for a comparable run is **470 seconds**.

## Twenty-second scored run

[The first build with the interactive article](https://github.com/FactGraph/FactGraph/commit/4c0ba6a72cb625ac0f7bb3c7d2a6098b7fe2df97) passed on 15 December. The log opened at 12:08:40.225 UTC. Pickup came in the same second. Fetching began at 12:08:54. Verification ran from 12:08:57 to 12:16:30. The last write was at 12:16:30.860. We counted 196 Rust, 453 Python and 56 JavaScript test invocations.

The run took **470.635 seconds**. Our forecast of 470 was low by 0.635. The Make trace took 452.903 seconds. The next forecast for a comparable run is **471 seconds**.

## Twenty-third scored run

[Version 2 of the paper](https://github.com/FactGraph/FactGraph/commit/da037a68be21a7f8a30ca9d61b8cf0583a4b5496) passed on 15 December. The log opened at 12:19:09.709 UTC. Pickup came at 12:19:10. Fetching began at 12:19:21. Verification ran from 12:19:25 to 12:27:05. The last write was at 12:27:05.817. We counted 196 Rust, 453 Python and 57 JavaScript test invocations.

The run took **476.108 seconds**. Our forecast of 471 was low by 5.108. The Make trace took 460.294 seconds. The next forecast for a comparable run is **476 seconds**.

## Twenty-fourth scored run

[The proof in the graph reader](https://github.com/FactGraph/FactGraph/commit/6f632b59d292eabe31a2d2af26985e161c6fb724) passed on 15 December. The log opened at 12:29:16.556 UTC. Pickup came in the same second. Fetching began at 12:29:27. Verification ran from 12:29:30 to 12:37:21. The last write was at 12:37:21.422. We counted 196 Rust, 453 Python and 58 JavaScript test invocations.

The run took **484.867 seconds**. Our forecast of 476 was low by 8.867. The Make trace took 471.061 seconds. The next forecast for a comparable run is **485 seconds**.

## Twenty-fifth scored run

[The set-pair paper and its interactive example](https://github.com/FactGraph/FactGraph/commit/5244d7f567d4a97170ff77d75b061a1ff9c825b9) passed on 15 December. The log opened at 14:41:02.574 UTC. Pickup came at 14:41:03 and fetching began at 14:41:16. Verification ran from 14:41:20 to 14:50:02. The last write was at 14:50:02.161. We counted 196 Rust, 453 Python and 64 JavaScript test invocations.

The run took **539.587 seconds**. Carrying forward 485 seconds would have missed by 54.587. We allowed another minute for the new proof before starting the run. That forecast of 545 seconds was high by 5.413. The Make trace took 521.096 seconds and spent 104.234 on the combined proof target. The next forecast for a comparable run is **540 seconds**.

## Twenty-sixth scored run

[The two-deletion proof and card table](https://github.com/FactGraph/FactGraph/commit/0672ba1f2b69a1ae1b696d8adde50a933f297349) passed on 15 December. The log opened at 16:14:30.746 UTC. Pickup came at 16:14:31 and fetching began at 16:14:44. Verification ran from 16:14:49 to 16:25:24. The last write was at 16:25:24.342. We counted 196 Rust, 453 Python and 68 JavaScript test invocations.

The run took **653.596 seconds**. Carrying forward 540 seconds would have missed by 113.596. Allowing for the new proof brought the forecast to 604 seconds, still low by 49.596. The Make trace took 634.229 seconds. It spent 190.542 seconds on the new proof target, close to the 188 we allowed for that step. The next forecast for a comparable run is **654 seconds**.

## Twenty-seventh scored run

[The proof through nine deletions](https://github.com/FactGraph/FactGraph/commit/86816f109b1b25d424b864810f0d9fd1349d21ad) passed on 15 December. The log opened at 18:22:51.004 UTC with immediate pickup. Fetching began at 18:23:11. Verification ran from 18:23:15 to 18:39:23. The last write was at 18:39:23.225. We counted 196 Rust, 453 Python and 71 JavaScript test invocations.

The run took **992.221 seconds**. We used a fresh Linux worker. The log records a Lean download and 104 Rust compilations. Copying the last time of 654 seconds would have missed by 338.221 seconds. We allowed another 160 seconds for the new proof. That forecast of 814 seconds missed by 178.221. There was no queue, so we kept the miss.

The Make trace took 967.198 seconds. Its combined geometry proof took 356.999 seconds. That is 166.457 more than the last run. A further 160.255 seconds of the increase came **before** that step. We cannot isolate the effect of the cold cache from the change of worker. Copying the last total gives **992 seconds** for the next run. As a second forecast on a warm worker, keep the earlier setup and substitute only the observed new proof time. That gives **820 seconds**.

## Twenty-eighth run, before pickup

We keep **992 seconds** from the last delivery and the **820-second** estimate for the same job on a warm worker. This time the geometry proof has thirty new Lean files. The last sixteen added about 166 seconds. Using ten seconds per file and allowing ten seconds for the Python checks gives a separate forecast of **1,130 seconds**. We will use the first available build slot and keep the outcome even if the cache is cold.

## Twenty-eighth run, after delivery

[The five papers](https://github.com/FactGraph/FactGraph/commit/5418f9693ed294eea901af53c1662d66eac40258) passed the full Linux check. The log opened at 21:17:42.631 UTC on 15 December. Pickup was at 21:17:43 and fetching began at 21:17:58. Verification ran from 21:18:02 to 21:37:36. The last write came at 21:37:36.378. We counted 196 Rust, 453 Python and 74 JavaScript test invocations.

The run took **1,193.746 seconds**. The forecast of 992 seconds missed by 201.746. Allowing for the new proof gave 1,130 seconds and missed by 63.746. The 820-second comparison assumed a warm worker and the earlier job. The log records a fresh clone of Mathlib and 104 Rust compilations. We didn't hold the setup or the work fixed.

The Make trace took 1,173.374 seconds. The geometry step rose from 356.999 to 491.258 seconds. The work before it took another 76.468 seconds compared with the previous run. The extra time in geometry was less than half the 300 seconds we allowed for thirty new files. Dividing that difference by thirty would mix changes in the older checks with the cost of the new ones. Copying this total gives **1,194 seconds** next time. A separate check of the new 119 bound runs only part of the suite, so it won’t count as the next full run.

## Twenty-ninth run

The [published fifth paper and both updated indexes](https://github.com/FactGraph/FactGraph/commit/0376b49a6154c85e543c1889d54d65cdbeb8714b) passed the full Linux check. The log opened at 21:43:57.937 UTC on 15 December. Fetching began at 21:44:15 and verification ran from 21:44:19 to 22:00:56. The last write came at 22:00:57.074. We counted 196 Rust, 453 Python and 74 JavaScript test invocations.

The run took **1,019.137 seconds**. Copying the previous duration to the nearest second gave 1,194 seconds, high by 174.863. The Make trace took 997.564 seconds. The geometry step took 365.231 seconds, down 126.027 despite the extra proof. The worker changed. There were three Rust compilations and a fresh clone of Mathlib. A shorter proof check ran alongside part of the geometry step in another slot on the same worker. We cannot tell how much each change mattered. Copying the latest time gives **1,019 seconds** for the next comparable run.

## Thirtieth run

The [71-vertex example](https://github.com/FactGraph/FactGraph/commit/ee8089fb5ceb0d037e2269abeb713a46207d15e2) passed the full Linux check. The log ran from 22:17:14.495 to 22:36:55.074 UTC on 15 December. Fetching began at 22:17:27. Verification ran from 22:17:30 to 22:36:54. We counted 196 Rust, 453 Python and 74 JavaScript test invocations again. The diagonal check is a separate script.

The run took **1,180.579 seconds**. The previous estimate of 1,019 was low by 161.579 seconds. The trace took 1,164.004 seconds. The geometry step alone took 514.323 seconds, up 149.092. That step checked the same proofs as before. A fresh clone of Mathlib appears in this log too. We don't have evidence that the extra check explains the change. Copying the latest time gives **1,181 seconds** for the next comparable run.

## Thirty-first run

The [Lean proof of the limiting lower bound of six](https://github.com/FactGraph/FactGraph/commit/e5055ec59aca139d6b98743d129c34cb62d08fe2) passed the full Linux check. The log ran from 22:56:53.426 to 23:14:31.626 UTC on 15 December. Fetching began at 22:57:10. Verification ran from 22:57:15 to 23:14:31. We counted 196 Rust, 453 Python and 74 JavaScript test invocations. This revision predates the Python example in the paper.

The run took **1,058.200 seconds**. The forecast of 1,181 was high by 122.800. Make traced 1,035.659 seconds. Geometry took 510.899 seconds despite the 19 extra files. Variation in the work before geometry accounts for most of the drop. Copying this time gives **1,058 seconds** for the next comparable run.

## Thirty-second run

The [sixth paper and both activities](https://github.com/FactGraph/FactGraph/commit/7e40758afd57a827b64921a71271e7df89fe0d10) passed the full Linux check. The log ran from 23:24:09.410 to 23:44:49.043 UTC on 15 December. Fetching began at 23:24:31. Verification ran from 23:24:35 to 23:44:48. We counted 196 Rust, 453 Python and 78 JavaScript test invocations. The browser and line arrangement checks ran separately.

The run took **1,239.634 seconds**. The forecast of 1,058 was low by 181.634. Make traced 1,213.277 seconds. Geometry took 588.001 seconds. The first 601.256 seconds before geometry were also slower than on the previous run. The four extra JavaScript tests alone cannot explain the change in geometry time. Copying this time gives **1,240 seconds** for the next comparable run.

## Thirty-third run

The [first Lean proof for a chosen gap](https://github.com/FactGraph/FactGraph/commit/e564761f42fb499cfd36f778e53b05e7bc865d45) passed the full Linux check. The log ran from 00:02:40.071 to 00:20:13.648 UTC on 16 December. Fetching began at 00:02:53. Verification ran from 00:02:58 to 00:20:13. We counted 196 Rust, 453 Python and 78 JavaScript test invocations. The reviewer’s question about choosing the gap after the list led to a stronger result during this run.

The run took **1,053.577 seconds**. The forecast of 1,240 was high by 186.423. Make traced 1,035.191 seconds. Geometry took 524.071 seconds. Both that step and the steps before it took less time despite the added proofs. Copying the duration gives **1,054 seconds** for the next comparable run.

## Thirty-fourth run

The [proof with one list for every choice of gap](https://github.com/FactGraph/FactGraph/commit/39e0218bf1e3c13762421af8e4a939c721df65fb) passed the full Linux check. The log ran from 00:20:32.238 to 00:37:51.170 UTC on 16 December. Fetching began at 00:20:58. Verification ran from 00:21:01 to 00:37:51. We counted 196 Rust, 453 Python and 78 JavaScript test invocations. We tested the two positions of the moved line separately with exact fractions and in both browsers.

The run took **1,038.932 seconds**. The forecast of 1,054 was high by 15.068. Make traced 1,009.586 seconds. Geometry took 502.711 seconds. The rest of the trace fell by 4.245 seconds. The two runs alone cannot tell us the cost of the stronger statement. Copying this duration gives **1,039 seconds** for the next comparable run.

## Thirty-fifth run

The [first proof for joined groups](https://github.com/FactGraph/FactGraph/commit/8b20077daa611efac62f59f34f2464742cd5515c) passed the full Linux check. The log opened at 01:12:34.170 UTC on 16 December. Fetching began at 01:12:49 and verification ran from 01:12:52 to 01:27:33. The last write came at 01:27:33.309. We counted 196 Rust, 453 Python and 78 JavaScript test invocations.

The run took **899.140 seconds**. The forecast of 1,039 seconds was high by 139.860. Make traced 880.233 seconds. Geometry took 484.573 seconds. The rest of the trace fell by 111.215 seconds. Even with fourteen more Lean files the geometry step took less time. To measure the cost of the new files we would need to time both revisions under comparable conditions. Copying the duration gives **899 seconds** for the next full run.

## Thirty-sixth run

The [three-level proof](https://github.com/FactGraph/FactGraph/commit/be2c79ce4401c13ab59d4b011db10dff615f33e4) passed the full Linux check. The log opened at 01:30:36.435 UTC on 16 December. Fetching started at 01:30:56 and verification at 01:30:59. The log closed at 01:45:32.400.

The run took **895.965 seconds**. The forecast of 899 was high by 3.035. Make traced 872.644 seconds. Geometry took 477.666 seconds. The rest took 394.978, just 0.682 less than before. Copying the duration gives **896 seconds** for the next comparable run.

## Thirty-seventh run

The [proof with batches](https://github.com/FactGraph/FactGraph/commit/70b3c881948ca4cf15ef743040c5f62506f3fc51) passed the full Linux check. The log opened at 02:02:14.493 UTC on 16 December. Fetching started at 02:02:34 and verification at 02:02:37. The log closed at 02:21:00.651. We counted 196 Rust, 453 Python and 78 JavaScript test invocations.

The run took **1,126.158 seconds**. The forecast of 896 was low by 230.158. Make traced 1,102.485 seconds. Geometry took 594.796 seconds. That step grew by 117.130 seconds while the rest grew by 112.711. The additional Lean proofs alone cannot account for the slower steps outside geometry. Copying the duration gives **1,126 seconds** for the next comparable run.

## Thirty-eighth run

The [proof with corner groups](https://github.com/FactGraph/FactGraph/commit/ef2bf37592ef9e57f7ddcc85ade430fe656b7ed4) passed the full Linux check. The log opened at 03:11:45.365 UTC on 16 December. Fetching started at 03:12:02 and verification at 03:12:06. The log closed at 03:37:20.567. We counted 196 Rust, 453 Python and 78 JavaScript test invocations.

The run took **1,535.202 seconds**. The forecast of 1,126 was low by 409.202. Make traced 1,514.326 seconds. Geometry took 890.301 seconds. It grew by 295.505 while the rest took 624.025 and grew by 116.336. Copying the duration gives **1,535 seconds** for the next comparable run.

## Thirty-ninth run

The [paper with the numerical limit](https://github.com/FactGraph/FactGraph/commit/b0511f347e3fce95fe822d170c338efc5b2ae43c) passed the full Linux check. The log opened at 03:37:50.456 UTC on 16 December. Fetching started at 03:38:03 and verification at 03:38:06. The log closed at 03:54:38.611. We counted 196 Rust, 453 Python and 78 JavaScript test invocations.

The run took **1,008.155 seconds**. The forecast of 1,535 was high by 526.845. Make traced 991.985 seconds. Geometry took 588.530 and the rest took 403.455. The preceding run took 890.301 and 624.025 respectively on a different worker. Copying the duration gives **1,008 seconds** for the next comparable run.

## Fortieth run

The [proof of the exact cutoff for the two scores](https://github.com/FactGraph/FactGraph/commit/57c95ec2691f2bc7a9a55d2d19603ff30e2542ae) passed the full Linux check. The log opened at 04:04:42.593 UTC on 16 December. Fetching began at 04:04:57 and verification ran from 04:05:02 to 04:22:04. The last write came at 04:22:04.949. We counted 196 Rust, 453 Python and 78 JavaScript test invocations.

The run took **1,042.357 seconds**. The forecast of 1,008 was low by 34.357. Make traced 1,022.103 seconds. Geometry took 619.387 and the rest took 402.716. The geometry step grew by 30.857 seconds while the rest of the trace fell by 0.739. Copying the duration gives **1,042 seconds** for the next comparable run.

## Forty-first run

The [proof that removes three cuts](https://github.com/FactGraph/FactGraph/commit/7f0b9966ff2c9421645262e34d9433ccbffb3781) passed the full Linux check. The log opened at 04:22:49.512 UTC on 16 December. Fetching began at 04:23:07 and verification ran from 04:23:09 to 04:40:28. The last write came at 04:40:28.928. We counted 196 Rust, 453 Python and 78 JavaScript test invocations.

The run took **1,059.416 seconds**. The forecast of 1,042 was low by 17.416. Make traced 1,039.249 seconds. Geometry took 634.207 and the rest took 405.042. Geometry accounted for 14.820 of the 17.146 extra seconds in Make. Copying the duration gives **1,059 seconds** for the next comparable run.

## What this doesn't show

Nineteen runs came from one day on one machine. We haven't tested the rule across a change of toolchain, a cold cache or a busy machine. Two extra lines at the start and end of the check, each printing the time, would replace the file times and remove the first weakness above. A line per step would tell us where the time goes.

Run `python3 -B research/costs/forecast.py` for the table and `python3 -B -m unittest research/costs/forecast.py` for the checks.
