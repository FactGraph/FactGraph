# What have we checked about FactGraph?

A browser can display the wrong answer to a question we proved in Lean. We tried it. In a disposable copy of [page 91](https://factgraph.org/check/) we changed the displayed answer from 8085 to 8086. The mathematics stayed the same. The browser check failed at setting 23 with one error allowed.

We also looked for evidence that anyone had done something differently because of our work. A reader changed our reading list in 2020. We don't yet know whether anyone outside the project has used the 2026 results to make a decision.

Both questions ask how far a piece of evidence goes. We put them in [one graph](project.graph) and used FactGraph to see what survives a challenge.

## Try a change

From the repository root, build the existing [graph reader](../../examples/rehearsal_graph.rs) and run the check with Python 3.10 or later.

```sh
cargo build --locked --release --example rehearsal_graph
python3 -B research/project/check_project.py
python3 -B research/project/check_project.py --edit docs/check/rules.css
python3 -B research/project/check_project.py --without 'We accept the transcription of the VITALITY rule and the released inputs'
```

The [reader](check_project.py) compares the files on disk with [six lists of SHA-256 hashes](files.json). A missing or changed file withdraws every match that depended on it. `--edit` simulates the same thing without writing a file. `--without` sets aside a named observation or assumption. Repeat either option to combine changes. Use `--json` to see the supports. If you set `CARGO_TARGET_DIR`, set `FACTGRAPH_REHEARSAL_GRAPH` to the path of the built example.

An open result means we lack support in this record. “Would suffice” lists a way to restore support among the premises we just set aside. The graph file alone assumes all the recorded matches. Run the reader to check them.

| Change | Which check loses support? | What can we still say? |
| --- | --- | --- |
| Edit the HTML answer | The comparison in two browsers | Lean checked the calculation. The CSS rules still match the Rust output. |
| Edit `docs/check/rules.css` | Both the Rust comparison and the browser comparison | The Lean result still applies to the recorded calculation. |
| Replace the [blank worksheet](../../docs/blog/when-no-studies-remain/worksheet.xlsx) | The run in LibreOffice Calc | The Python recount still gives the same split of 218. |
| Question the transcription of the study rule | Neither historical run disappears | We lose both routes from those runs to the interpretation of 218. |

## What the runs covered

* **Page 91.** [Lean](../../proof/Page91.lean) checked the supports and cuts for the supplied readings under the specified model. The [Rust test](../../tests/page91.rs) compared all 384 settings with a direct count and checked the generated CSS. [A browser test](browser.cjs) compared four displayed answers at each setting against a separate calculation in Chromium and WebKit. These tests share the interpretation of the marks. A different reading of the scan could challenge it.
* **When no studies remain.** [Python](../../experiments/029-retractions/) reproduced four counts from the study's two public data files. We filled the distributed worksheet from the spreadsheet and compared 31,216 flags from Calc against the Python results. Both calculations encode our reading of the same published procedure. [One ambiguous entry](../rounds/002/results.md) led us to earlier papers.

The [hashes](files.json) refer to specific commits. We chose which files count. They don't cover a change of compiler, a remote dataset, an unlisted dependency or an error in the graph. A harmless edit can make a check stale. Keep the old record and add evidence from the new run before relying on changed files. An edited hash alone provides no evidence that a test ran.

[Git diff](https://git-scm.com/docs/git-diff) is enough to see the edits. [DVC](https://dvc.org/doc/command-reference/status) can track changed dependencies in a pipeline. Here we wanted to ask which reasons still stand when someone doubts an interpretation even though no file has changed.

Run `make proof-tables` and `cargo test --locked --release --test page91` to repeat the page checks. If Node can load Playwright and both browsers are installed, run `node research/project/browser.cjs` locally or `node research/project/browser.cjs https://factgraph.org/check/` against the public page. The [worksheet instructions](../../experiments/029-retractions/#run-the-recount) include the two source downloads.

## What changed because someone helped?

![The three stars visible at the snapshot predate our first research note. A suggestion in 2020 preceded a wiki edit. The lower chart shows five commits on 14 December.](history.svg)

[Dates and links](history.csv) are in UTC. At 21:45 on 14 December 2026 the repository had three stars and one fork. The star dates are for the stars still visible then. We cannot reconstruct earlier totals or visits from them. The lower chart uses commit times. We have no record of when a reader first saw the work.

In [issue 2](https://github.com/FactGraph/FactGraph/issues/2) a reader suggested four projects. We first thought the wiki added four entries. [The previous version](https://github.com/FactGraph/FactGraph/wiki/Related-Projects/aa8b0c14e65386017504bdbfb1999c1363d9e6e0) already mentioned Compendium. [The March edit](https://github.com/FactGraph/FactGraph/wiki/Related-Projects/45af5f7c5461c3e954b8723db3cae2da0b8b6b6d) expanded it and added Cohere, Evidence Hub and LiteMap. The [reply](https://github.com/FactGraph/FactGraph/issues/2#issuecomment-606345866) 50 seconds later is why we connect the change to the suggestion. We've brought the four projects into the [current reading list](../../ideas/prior-art.md#what-happens-to-a-discussion-after-the-meeting).

To question that link, run the following command.

```sh
python3 -B research/project/check_project.py --without 'The reply credits this suggestion for the wiki edit'
```

The graph still records the suggestion and the edit. It leaves their connection open.

## What to watch next

A reader can [try a calculation](https://factgraph.org/check/) or [recount the cases in a spreadsheet](https://factgraph.org/blog/when-no-studies-remain/). A report that someone tried it would tell us something new. To claim it changed a decision, ask what the reader would have done otherwise and why we accept the account. To claim that change helped, look for evidence from people affected.

One [test](test_project.py) supplies a fictional report of a changed decision. It works even if we remove the star count and the old suggestion. The benefit to anyone else stays open. A failed reproduction that saves a reader time would matter even if nobody starred the repository.
