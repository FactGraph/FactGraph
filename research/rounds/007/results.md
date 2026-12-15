# Every verdict was right. The witness was missing.

15 December 2026. [Try the van example](https://factgraph.org/try/) or [question the checks below](https://factgraph.org/try/?case=checks).

We hid one assumption in a test copy of the explanation. A visitor could see the three newspaper reports that supported an early arrival. The page no longer said that all three reasons would fail together if the guard had identified the wrong van. Every verdict still passed our browser test.

A second copy gave the UTC switch the label “The log uses local time”. Both clock switches now said the same thing. That copy passed too.

## How could those pass?

Our [first test](https://github.com/FactGraph/FactGraph/blob/a0de80e/experiments/032-reader/browser.cjs) worked out which conclusions should hold from the positions of seven switches. It checked all 128 settings. It found each switch by an identifier that a reader never sees. It counted three routes in the opening argument. The common premise sat above that list.

We tried both changes separately in Chromium. The [revised check](../../../experiments/032-reader/browser.cjs) rejected each at the initial setting. It reads back the switch labels. For each side of the first claim, it combines any shared text with each list item. It checks those sets of premises against the reasons we expect. It does this again for a second argument where the clerk depends on the guard too.

To repeat either change in a disposable copy of [the page](../../../docs/try/app.js), set `head.hidden = true` just after `head.append` inside `routes`, or change the label text for `leaf.id === "a2"` in `drawSwitches`. Keep the identifier and behaviour of the switch. Run [the interface test](../../../experiments/032-reader/#check-the-reader) on that copy. The test can detect missing text this way. It doesn't prove that text is legible or that another person will understand it.

## A list can agree while the caption is wrong

At the roundtable, another reader suggested changing a count. We made a copy of [the published page](https://github.com/FactGraph/FactGraph/tree/aa74292/docs/try) that said four routes above the three papers. The test accepted it. The test had already rejected two other changes, hiding the shared reason and flipping the UTC switch without updating the result.

The [new test](../../../experiments/032-reader/browser.cjs) tries five changes to a private copy of the opening display in each browser tab. It hides the common reason, flips the UTC switch, changes its label, alters the route count and replaces the claim with its opposite. Each change has to fail for the predicted reason. The test restores the original after each attempt. We ran the test in Chromium and WebKit against the public page. Both rejected the five changes. All nine files we downloaded for the reader and the notes index matched [the release](https://github.com/FactGraph/FactGraph/commit/aa74292).

## What a reader can change

The [first test we proposed](README.md) took about five minutes of the ten we allowed. We wrote down the question at 03:20 UTC. By 03:25 we could run the existing Rust support engine on the case in a WebAssembly module. The published module occupies 343,288 bytes, or 116,959 with Node's default gzip settings. The size comparison concerns the engine alone. The [software notices](../../../docs/try/notices.zip) are a separate download.

For the fixed story, a table of answers would do. The editor earns its place when someone disagrees with the model. Consider the following settings. Accept all four records and take the log to use UTC. Set aside the guard's identification.

| What do we have a reason to say? | The clerk identified the van | The clerk relied on the guard |
| --- | --- | --- |
| The guard said it was early | Supported | Supported |
| The van arrived early | Refuted | Open |
| The van arrived late | Supported | Open |

The dependency is an addition to the second argument. In the first, the gate log's connection to this van is implicit. The same records and switches can give different answers because the rule for using a record changed. A reader can [save and compare the two arguments](../../../experiments/032-reader/#compare-the-files).

## Three checks and their limits

* [Direct calculation](../../../experiments/032-reader/reader.test.js). The log supports a late arrival exactly when the record is active and UTC is granted. For an early arrival we need either the local reading of an active log or at least one paper and the guard's identification. We checked the original argument under all 128 assignments. This tests our translation of the story. You can still dispute our assumptions.
* [Two builds](../../../experiments/032-reader/compare.cjs). We compared all the returned data from WebAssembly with the native executable for each setting of each argument. A citation loop with a source gave a 257th case. Both builds share code, so they can agree on a mistake.
* [Two browsers](../../../experiments/032-reader/browser.cjs). Chromium and WebKit passed the revised check on the two arguments at widths of 360 and 1,280 pixels. We checked a saved file on reopening, an invalid edit and recovery from a simulated stall in the worker. We also tried [the excerpt from the project graph](../../../docs/try/checks.graph). The page takes the file matches on trust. The [repository check](../../project/) compares local files with the recorded hashes.

Review caught a risk in the story. Our starting view assumes UTC. A reader might take that as a discovery from the log. We now say it before the first switch. We also changed how the command line shows premises already set aside in a file. The first Linux run caught a conflict with an older experiment that expects `--json` alone to fail. We kept the guard and gave the complete reading a separate `--reading-json` option.

The [full Linux check](../../costs/#tenth-scored-run) ran on `a0de80e`. We checked the later display changes in Chromium and WebKit at [fea3234](https://github.com/FactGraph/FactGraph/commit/fea32348c2f2b29d7f7719d0d9cd8b05897327b1) and reran the project tests separately. The browser tests run on local copies of the files. A future deployment could serve different bytes.

The next question needs a different kind of evidence. Could someone who disagrees with one of our examples express a better explanation here? A saved argument with a new dependency and a case that distinguishes the two versions would help us answer it. We have no such report from outside the project yet.
