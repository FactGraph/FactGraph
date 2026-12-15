# What have we checked about FactGraph?

A browser can display the wrong answer to a question we proved in Lean. We tried it. In a disposable copy of [page 91](https://factgraph.org/check/) we changed the displayed answer from 8085 to 8086. The mathematics stayed the same. The browser check failed at setting 23 with one error allowed.

We also looked for evidence that anyone had done something differently because of our work. A reader changed our reading list in 2020. We don't yet know whether anyone outside the project has used the 2026 results to make a decision.

Both questions ask how far a piece of evidence goes. We put them in [one graph](project.graph) and used FactGraph to see what survives a challenge.

[Try the checks on the reader itself](https://factgraph.org/try/?case=checks). Set aside the match for the page and display test. The original verdict still has a check. Use the arrow to go to the second claim. The reasons shown on screen have lost their only check. The last claim asks about a change in a reader's decision. Even with every switch on, it stays open.

## Try a change

From the repository root, build the existing [graph reader](../../examples/rehearsal_graph.rs) and run the check with Python 3.10 or later.

```sh
cargo build --locked --release --example rehearsal_graph
python3 -B research/project/check_project.py
python3 -B research/project/check_project.py --edit docs/try/app.js
python3 -B research/project/check_project.py --edit docs/check/rules.css
python3 -B research/project/check_project.py --edit docs/overlap/limits.js
python3 -B research/project/check_project.py --without 'We accept the transcription of the VITALITY rule and the released inputs'
```

The [reader](check_project.py) compares the files on disk with [lists of SHA-256 hashes](files.json). A missing or changed file withdraws every match that depended on it. `--edit` simulates the same thing without writing a file. `--without` sets aside a named observation or assumption. Repeat either option to combine changes. Use `--json` to see the supports. If you set `CARGO_TARGET_DIR`, set `FACTGRAPH_REHEARSAL_GRAPH` to the path of the built example.

An open result means we lack support in this record. “Would suffice” lists a way to restore support among the premises we just set aside. The graph file alone assumes all the recorded matches. Run the reader to check them.

| Change | Which check loses support? | What can we still say? |
| --- | --- | --- |
| Edit the [van page](../../docs/try/app.js) | The display check on the reasons | The direct calculation still checks the engine's verdict. The same files still match the command line. |
| Edit the HTML answer | The comparison in two browsers | Lean checked the calculation. The CSS rules still match the Rust output. |
| Edit `docs/check/rules.css` | Both the Rust comparison and the browser comparison | The Lean result still applies to the recorded calculation. |
| Replace the [blank worksheet](../../docs/blog/when-no-studies-remain/worksheet.xlsx) | The run in LibreOffice Calc | The Python recount still gives the same split of 218. |
| Edit the [Python reader](../../experiments/029-retractions/replay.py) | The Python run and the comparison between the two methods | We can still read the split directly in Calc. |
| Set aside the comparison of the copied cells | The route from Calc to the study data | Python still reads the original files. The numbers on the sheet alone can't tell us which data went into them. |
| Question the transcription of the study rule | Neither historical run disappears | We lose both routes from those runs to the interpretation of 218. |

## What the runs covered

* **Page 91.** [Lean](../../proof/Page91.lean) checked the supports and cuts for the supplied readings under the specified model. The [Rust test](../../tests/page91.rs) compared all 384 settings with a direct count and checked the generated CSS. [A browser test](browser.cjs) compared four displayed answers at each setting against a separate calculation in Chromium and WebKit. These tests share the interpretation of the marks. A different reading of the scan could challenge it.
* **When no studies remain.** [Python](../../experiments/029-retractions/) reproduced four counts from the study's two public data files. We filled the distributed worksheet from the spreadsheet. Calc displayed 203 and 15. We [checked the copied range](../../experiments/029-retractions/transfer.py) against the original workbook separately. Our first comparison with Python checked 31,216 flags but missed the cells showing those two numbers. In [round four](../rounds/004/results.md) we checked the displayed split and compared all 62,432 calculated entries. Both methods use our reading of the same procedure. [One ambiguous entry](../rounds/002/results.md) led us to earlier papers.

The [hashes](files.json) refer to specific commits. We chose which files count. They don't cover a change of compiler, a remote dataset, an unlisted dependency or an error in the graph. For instance, we track the distributed workbook. An edit to the [generator](../../experiments/029-retractions/worksheet.py) leaves a reader's existing copy alone. A harmless edit to a tracked file can make a check stale. Keep the old record and add evidence from the new run before relying on changed files. An edited hash alone provides no evidence that a test ran.

[Git diff](https://git-scm.com/docs/git-diff) is enough to see the edits. [DVC](https://dvc.org/doc/command-reference/status) can track changed dependencies in a pipeline. Here we wanted to ask which reasons still stand when someone doubts an interpretation even though no file has changed.

Run `make proof-tables` and `cargo test --locked --release --test page91` to repeat the page checks. If Node can load Playwright and both browsers are installed, run `node research/project/browser.cjs` locally or `node research/project/browser.cjs https://factgraph.org/check/` against the public page. The [worksheet instructions](../../experiments/029-retractions/#run-the-recount) include the two source downloads.

### After separating the two indexes

On 16 December 2026 the [revised pages](https://github.com/FactGraph/FactGraph/commit/728c900004fdc74bb171883f2fd0f733e45aa1cf) left three page checks open. The previous records covered the calculator at `5eaf8fb`, the two groups of 27 at `0a1698e` and the van at `b4994f9`. Only the three HTML files changed among the inputs to those checks. We repeated the browser checks on those files before updating the records. To repeat the run, serve `docs/` on a local port and make Playwright available to Node. Set `base` to the address of your server.

```sh
base=http://127.0.0.1:18463
node experiments/030-overlap/browser.cjs "$base/overlap/"
node experiments/030-overlap/check_linked.cjs "$base/blog/the-same-27/"
for engine in chromium webkit; do
    BROWSER=$engine node experiments/032-reader/browser.cjs "$base/try/"
done
```

Chromium and WebKit passed the calculator and linked controls at seven widths. The linked check sampled repeat counts at all 28 overlaps and checked two CSV downloads. Both browsers checked the van’s verdicts and explanations at widths of 360 and 1,280 pixels. Both rejected five damaged displays. These checks concern the pages. They tell us nothing about whether the new openings help readers understand the results.

At [08b680f](https://github.com/FactGraph/FactGraph/commit/08b680f) we labelled [the arrow example](https://factgraph.org/try/?case=arrows) as a replay of the first paper. We repeated the van test above before updating the reader page record. The two other pages stayed unchanged. In a separate [test of the arrow example](../../experiments/037-directions/#what-depends-on-the-tilt) both browsers checked all 512 settings at widths of 320 and 1,280 pixels. Both detected a missing link to the new upper bound.

## Two reasons to doubt an interview

A researcher offers [three promises](../rounds/011/common.md) about telling a very large value from absolute priority. Two deductions show why the promises conflict. One uses whole numbers. The other uses real weights. Both start from the same account of what counts as a verdict.

Try changing the file that proves the result for whole numbers. Then set aside one step of the other argument.

```sh
python3 -B research/project/check_project.py --edit proof/InterviewCounts.lean
python3 -B research/project/check_project.py --edit proof/InterviewCounts.lean \
    --without 'Accept the deduction using real weights'
```

The first command leaves the conclusion supported. The second leaves it open. We could restore the check on counts or convince the reader of the deduction using real weights. Changing `proof/Interview.lean` alone would cost us both checks. Nothing here establishes how anyone would answer.

The file matches record the [run on Linux](../rounds/011/cost.md#what-we-paid). We checked the proofs directly in the pinned Lean environment as well as through Make. A change to the makefile alone leaves that direct check standing. Changing a shared proof marks both uses for review, even when a [fresh run](../rounds/011/results.md) recovers one. The deductions from the two theorems to the three promises are on paper. We record a match for the page and leave the reader free to reject either deduction.

## Does the build still check the proof?

In [round sixteen](../rounds/016/results.md) we added a false equality to a copy of `Gaps.lean`. Lean rejected it. One extra minus sign in a copy of the Makefile let the build succeed anyway. Both dry runs printed the same commands.

```sh
python3 -B research/project/check_project.py --edit Makefile
python3 -B research/project/check_project.py --edit proof/Gaps.lean
python3 -B research/project/check_project.py --edit Makefile --edit proof/Gaps.lean
```

The first edit keeps the proofs on the recorded inputs. It puts the preview and the test of the exit status in question. The second edit keeps the preview but loses the proof of every count through 65. The separate argument about six through 53 remains. Try `--edit experiments/004-cyrus/lean-toolchain` to see why we might need to repeat both.

We checked the parent target `verify` by preview only at [`b3051f8`](https://github.com/FactGraph/FactGraph/commit/b3051f8). We ran `proof-overlap` on the good and bad files. The graph keeps those observations separate. Compare the files with `git diff` to judge a particular change. A comment can put the same evidence in doubt as a change in how Make handles a failure.

At [`dca6215`](https://github.com/FactGraph/FactGraph/commit/dca6215) we added two checks for a flood recovery example. The instructions record went stale as expected. In a fresh export we previewed `verify` and repeated the good and faulty runs of `proof-overlap`. Make returned 0 on the clean proof and 2 on the false equality. A third copy ignored the failure and returned 0. The previews of `verify` and `proof-overlap` stayed the same after we told Make to ignore the error. The three runs took about 59 seconds. We updated the instructions record and kept the original proof records. We didn't run the whole build.

We repeated that test at [`716f30d`](https://github.com/FactGraph/FactGraph/commit/716f30de0e8771f634b072bef9768d9070170a0d) after adding `proof-pairs` to `verify`. The exit codes were again 0, 2 and 0. Adding the minus sign left both previews unchanged. A separate 63-second run of `proof-pairs` succeeded. Adding the same false equality to its last file made Make exit with code 2. The graph's instructions record still covers the overlap check alone.

At [`6f73574`](https://github.com/FactGraph/FactGraph/commit/6f7357461e6819d4ccee10b827569c643ad31590) we added the proof about cores to the same target. We repeated both checks on Linux. The overlap exit codes stayed at 0, 2 and 0, with identical previews. The full set-pair target took 81 seconds. The false equality at the end of `PairsAudit.lean` made Make exit with code 2.

At [`99d1ad4`](https://github.com/FactGraph/FactGraph/commit/99d1ad4a0fc2af52484ffbbec9db7b29fe4e3eb8) we added the sphere proof. In a clean export on Linux the overlap tests returned 0, 2 and 0 again. Both previews matched. The expanded `proof-pairs` target took 124 seconds. Make returned 2 when we inserted the false equality at the end of `PairsAudit.lean`. A separate test on a Mac replaced the proof of `Selected.retains` with an axiom. The audit caught that assumption in the final theorem. Renaming a helper in the original proof still passed.

At [`3b075bf`](https://github.com/FactGraph/FactGraph/commit/3b075bf51ee973e8067d2584ea9dc8926d79d4d7) the full verification target includes `proof-two-deletions`. We repeated the overlap checks on a clean Linux export. The exit codes were 0, 2 and 0. Both previews matched. The new target took about 188 seconds including the earlier proofs. Adding a purported proof of `0 = 1` to the end of `TwoAudit.lean` stopped Make with exit code 2. We also [checked the transitive axioms](../rounds/024/checks.md) after removing one proof.

At [`c869a5f`](https://github.com/FactGraph/FactGraph/commit/c869a5fcc09bf46d4d2f0d57d21d163d72d84c02) we added `proof-three-dimensions`. The overlap test in a clean export on macOS returned 0, 2 and 0. Both previews matched. The combined proof target passed on Linux in 321 seconds including the first Mathlib download. The instructions record still concerns the overlap test alone.

At [`3f4d801`](https://github.com/FactGraph/FactGraph/commit/3f4d801) we added the fixed-arc proof and the check of the printed tables. In a clean export on macOS, `proof-overlap` returned 0 on the original, 2 on the false equality and 0 with the error ignored. The previews of `proof-overlap` and `verify` stayed the same across those three runs.

At [`5dce91b`](https://github.com/FactGraph/FactGraph/commit/5dce91b8b77d72ea33f846e36bec91bacbce8e3c) we added `proof-beyond-four` to `verify`. We repeated all three `proof-overlap` runs in a clean macOS export. They returned 0, 2 and 0. Both command previews were unchanged even when Make ignored the failure.

## A missing reason that left every verdict intact

The first version of [our browser test](https://github.com/FactGraph/FactGraph/blob/a0de80e/experiments/032-reader/browser.cjs) accepted a page that hid the premise shared by three newspapers. All the verdicts were right. The problem was that the page no longer told the reader about the witness. We added a [check of the displayed reasons](../../experiments/032-reader/browser.cjs) and [tried the broken page again](../rounds/007/results.md).

The [small graph](../../docs/try/checks.graph) is an excerpt of the full record. A [test](test_project.py) checks both the text and the answers after simulated edits. The small graph assumes the files match. This script checks their bytes. A change to the Rust source puts the comparison with that source in question. The distributed browser program is a separate file. An edit to Rust alone leaves a result obtained from those same distributed bytes intact. To check the connection again, rebuild the native example and run [the comparison](../../experiments/032-reader/compare.cjs).

We repeated the van checks at [`69e2423`](https://github.com/FactGraph/FactGraph/commit/69e2423) after adding [a third example](https://factgraph.org/try/?case=five) to the same page. Changing a coefficient in that example preserves every verdict and every set of reasons. [A separate test](../rounds/012/results.md) checks the sums. The file match for the van covers the shared page code. It tells us nothing about the sums.

We repeated the van display checks in Chromium and WebKit at [`1b8bed9`](https://github.com/FactGraph/FactGraph/commit/1b8bed9). We also tried the [new example](https://factgraph.org/try/?case=recovery) at all 64 settings in both browsers. The page record here still refers to the van. A change to [the recovery graph](../../docs/try/recovery.graph) alone would leave that check intact.

Adding the [arrow example](https://factgraph.org/try/?case=arrows) at [`b4994f9`](https://github.com/FactGraph/FactGraph/commit/b4994f9137699da28e33cb0b2cf2efb333964534) changed three shared files. The graph kept the van verdict check and set aside the displayed reasons. We ran the van checks again in Chromium and WebKit before updating the page record. Both browsers also passed [the separate test of the arrows](../../experiments/037-directions/#what-depends-on-the-tilt). The graph for the van makes no claim about those results.

## A wrong input that gave the right answer

While making the [overlap calculator](https://factgraph.org/overlap/), we copied a row incorrectly. An early draft gave 61 for a maximum that Lean put at 65. We traced this to the list of brain regions in the browser preset. We fixed the list before publication and added [a comparison with the CSV](../../experiments/030-overlap/overlap.test.js).

Would checking the six displayed limits catch any wrong entry? We changed the first count of the 17-region example from 4 to 5 in a disposable copy. All six limits stayed the same. The faces column already had far more hits than the maximum number of people. Another hit there changed none of the limits. Both browsers passed the [first display check](https://github.com/FactGraph/FactGraph/blob/69618380ab79f57d0139d8f1f57ffe719ae48424/experiments/030-overlap/browser.cjs). Both failed the [revised check](../../experiments/030-overlap/browser.cjs), which also reads back the numbers from the form. They passed on the unaltered files.

To repeat that test, make a local copy of `docs/`. Change the first row from `[4, 2, 3, 4]` to `[5, 2, 3, 4]` in the copy's `overlap/limits.js`. Pass the full `file://` URL of the copied `overlap/index.html` to each version of the browser check. Keep the check alongside the original CSV. The [experiment](../../experiments/030-overlap/#check-it) lists the dependencies.

The graph distinguishes three questions.

* Did Lean check that 65 people can need several marked regions and 66 cannot, given those numbers? We checked the [formal result](../../experiments/030-overlap/proof.md#what-lean-checks) and separately matched the inputs to the CSV.
* Did the calculator show the extracted counts and the right limits? We checked them against that same CSV in Chromium and WebKit. An edit to the page can leave the proof intact.
* Did exactly 65 people in the study need several regions? The counts alone also allow zero. Neither run identifies the actual overlap.

We compared the CSV with [Supplementary Table 23](https://pmc-oa-opendata.s3.amazonaws.com/PMC12137136.1/41586_2025_8888_MOESM1_ESM.pdf#page=110). Treating the percentages as observations on the same 73 participants is a separate assumption. Try setting it aside.

```sh
python3 -B research/project/check_project.py --without 'The activation percentages refer to the same 73 participants'
```

Both the formal result and the browser comparison keep their support. We lose the argument that connects them to the people in the table. A second check of a shared input can matter more than a third implementation of the formula.

## Can we produce the numbers in between?

The [first calculator check](https://github.com/FactGraph/FactGraph/blob/cea82aed70e4d6ed8f01b868ec92772802667717/research/project/files.json) covered the endpoints. When we added [cards for fictional people](https://factgraph.org/overlap/#calculator), FactGraph left the mathematics supported and set aside the old browser comparison. We then repeated it in both browsers. We chose 37 in the example from 17 regions. We checked the 68 cell totals in the downloaded file and compared its first six records with the visible cards.

A [separate test](../../experiments/030-overlap/overlap.test.js) takes every count from zero through 65. For each one it generates 73 fictional records, reads the CSV back and checks both the totals and the group each person belongs to. This gives us examples at every count even if we set aside the general argument about [gaps](../../experiments/030-overlap/gaps.md).

We now have [a second route](../../proof/Gaps.lean) to the same conclusion. Lean checks the general counting test and applies it to those 17 rows. A Python check reads the numerical inputs back from the proof and compares them with the CSV.

| Simulate an edit to | Can the CSV support every count from 0 through 65? | What remains? |
| --- | --- | --- |
| `docs/overlap/lab.js` | Yes | Both routes. Check the display again. |
| `docs/overlap/examples.js` | Yes | The proof and the comparison with the CSV. |
| `proof/Gaps.lean` | Yes | The 66 examples. The endpoint proof also stands. |
| Both the generator and the exchange proof | Open | Restoring either route would suffice. |
| `experiments/030-overlap/counts.csv` | Open | Lean still proves the result about the numbers it was given. |

Try the last two cases without changing any files.

```sh
python3 -B research/project/check_project.py --edit docs/overlap/examples.js --edit proof/Gaps.lean
python3 -B research/project/check_project.py --edit experiments/030-overlap/counts.csv
```

We saw a different kind of failure during [the second reading of the paper](../rounds/003/follow-up.md#what-the-second-reader-changed). Every file could match and the reader could still have the wrong question in mind. The 17 rows use increases only. Accepting a decrease in the same region changes the answer. A file digest cannot tell us which question a reader means.

## Which question survives an exception?

Suppose we want to distinguish [two ways of assigning the same eight counts](../rounds/003/repeat.md#what-the-controls-changed). In one, two groups of 27 have to match. In the other, a match is possible but very unlikely. For those two models, hearing whether the groups match lets us imitate the distribution of the number of people with pairs in at least two categories. We checked the imitation with exact fractions.

Now allow one exception. A single hit can move to a different person in one column. Suppose the move can break the match. The exact question can lose that ability. Asking whether at least 26 people match still works for any specified distribution over such changes.

Try setting aside the strict order. Then set aside the shuffle too.

```sh
python3 -B research/project/check_project.py --without 'Each region uses one ordering across all four categories'
python3 -B research/project/check_project.py --without 'Each column in the shuffle gets an independent uniform draw'
```

| What we decline | Exact match check | At least 26 | Six through 53 |
| --- | --- | --- | --- |
| Strict order | Open | Supported | Supported |
| Separate uniform shuffles | Open | Open | Supported |
| Same population across all eight counts | Open | Open | Open |

The [formal bound](../../proof/Headcounts.lean) about a population of 73 stands in all three cases. Applying it to the study needs the same people in every column. No run tells us whether the two groups of 27 in the study were identical.

The [full check](../costs/#seventh-scored-run) ran on `0f0e8e2`. We compared the CSV with the supplementary PDF separately. After adding the imitation and one exception, we ran all 32 tests in [the experiment](../../experiments/030-overlap/) on `33699a6`. The proof, its inputs and its build command stayed the same between those revisions.

The [linked controls](https://factgraph.org/blog/the-same-27/#try) use a [different argument](../../experiments/030-overlap/linked.md) once we choose an overlap. The [generator check](../../experiments/030-overlap/linked.test.js) reads a CSV for all 1,241 allowed combinations. The [browser check](../../experiments/030-overlap/check_linked.cjs) samples repeat counts at all 28 overlaps. We ran it locally in Chromium and WebKit on the files at `0a1698e`.

```sh
python3 -B research/project/check_project.py --edit docs/blog/the-same-27/groups.js
python3 -B research/project/check_project.py --edit docs/blog/the-same-27/pairs.js
```

The first edit affects the display alone. The second affects the generator and the display. Neither touches the distributions under the two assignment rules. We had to change an earlier test which expected a change to the CSV to require repeating every check on it. The question about 65 needs only the checks on its own path through the graph.

## What changed because someone helped?

![The three stars visible at the snapshot predate our first research note. A suggestion in 2020 preceded a wiki edit. The lower chart shows five commits on 14 December.](history.svg)

[Dates and links](history.csv) are in UTC. At 21:45 on 14 December 2026 the repository had three stars and one fork. The star dates are for the stars still visible then. We cannot reconstruct earlier totals or visits from the stars. The lower chart uses commit times. We have no record of when a reader first saw the work.

In July 2019 [a reader offered to work on the idea](https://news.ycombinator.com/item?id=20481157) an hour after [Nathan’s comment on an Argdown discussion](https://news.ycombinator.com/item?id=20480580). The reply mentions an edit. We have the comment times and the text visible now. We don't know the time of that edit or what work followed from the offer.

In [issue 2](https://github.com/FactGraph/FactGraph/issues/2) a reader suggested four projects. We first thought the wiki added four entries. [The previous version](https://github.com/FactGraph/FactGraph/wiki/Related-Projects/aa8b0c14e65386017504bdbfb1999c1363d9e6e0) already mentioned Compendium. [The March edit](https://github.com/FactGraph/FactGraph/wiki/Related-Projects/45af5f7c5461c3e954b8723db3cae2da0b8b6b6d) expanded it and added Cohere, Evidence Hub and LiteMap. The [reply](https://github.com/FactGraph/FactGraph/issues/2#issuecomment-606345866) 50 seconds later is why we connect the change to the suggestion. We've brought the four projects into the [current reading list](../../ideas/prior-art.md#what-happens-to-a-discussion-after-the-meeting).

To question that link, run the following command.

```sh
python3 -B research/project/check_project.py --without 'The reply credits this suggestion for the wiki edit'
```

The graph still records the suggestion and the edit. It leaves their connection open.

## Did anyone see the new work?

We checked [GitHub's repository traffic](https://docs.github.com/en/rest/metrics/traffic) at 01:29 UTC on 15 December 2026. The [returned dates and counts](traffic.csv) run from 30 November through 13 December. The final row is the whole period. We had access to these figures as maintainers. We saved only the aggregates. The reporting window moves, so a future API request will give a different period.

| GitHub reported | Full period | 13 December |
| --- | ---: | ---: |
| Repository views | 3 | 3 |
| Unique visitors | 3 | 3 |
| Full clones | 42 | 37 |
| Unique cloners | 24 | 20 |

[GitHub distinguishes full clones from fetches](https://docs.github.com/en/repositories/viewing-activity-and-data-for-your-repository/viewing-traffic-to-a-repository). These figures cover the repository. Visits to factgraph.org are a separate question. We don't know how much of the traffic came from our own activity or from automated systems.

The dates rule out one tempting story. Nathan [linked the project on Hacker News](https://news.ycombinator.com/item?id=50883832) at 01:27 UTC on **14 December**. The commit for the first research note is dated 21:22 that day. **All 42 clones came earlier.** The end of the returned series is a missing observation for our question. Treating 14 December as a day with zero views would be an error.

There’s a small [overlap problem](../../experiments/030-overlap/) here too. Adding the daily unique cloner counts gives 25. The period has 24. If the same identifier defines a unique cloner in both measurements, exactly one identifier appears on two days. Each extra day would use up one unit of the difference. That repeat could have occurred entirely before the 13th. We can't infer that a person came back for a particular result.

At 09:00 UTC on 15 December we checked both reports again. All 14 daily rows and the two period totals were unchanged. The repository still had three stars and one fork. The reports still end on the 13th. This second look adds no evidence about the new work.

## What to watch next

When a later report includes 14 December, keep the original dates and counts. Compare the observed days with the releases in [the timeline](history.csv). The link, code, film and first two notes were all on the same UTC day. Even a sharp rise would leave us unable to tell their effects apart from these totals.

A reader can [try a calculation](https://factgraph.org/check/) or [recount the cases in a spreadsheet](https://factgraph.org/blog/when-no-studies-remain/). A report that someone tried it would tell us something new. To claim it changed a decision, ask what the reader would have done otherwise and why we accept the account. To claim that change helped, look for evidence from people affected.

One [test](test_project.py) supplies a fictional report of a changed decision. It works even if we remove the star count and the old suggestion. The benefit to anyone else stays open. A failed reproduction that saves a reader time would matter even if nobody starred the repository.
