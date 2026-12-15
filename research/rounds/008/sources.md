# Check the review records

From the repository root, run the first command offline with Python 3.10 or later. The second makes two public requests to Gerrit. It compares the extracts in memory and saves no responses.

```sh
python3 -B research/rounds/008/replay.py
python3 -B research/rounds/008/replay.py --live
```

The [tests](test_replay.py) also read [one argument](439702.graph) with the native FactGraph reader. Run them after building the example.

```sh
cargo build --locked --release --example rehearsal_graph
python3 -B -m unittest discover -s research/rounds/008
```

## Which changes?

We queried the [Gerrit project’s public service](https://gerrit-review.googlesource.com/Documentation/rest-api-changes.html#list-changes) on 15 December 2026. We asked for merged changes to `gerrit`. The [before filter](https://gerrit-review.googlesource.com/Documentation/user-search.html#before_until) uses modification time. The most recently updated results come first.

| Prediction committed before query | Cutoff | Records | SHA-256 of the complete HTTP body |
| --- | --- | ---: | --- |
| [7d8039c](https://github.com/FactGraph/FactGraph/commit/7d8039c) | 2025-01-01 | 50 | `1695f3c052552f1cd12369628279b4551808e7ce5a7a3526bd359d3a175028ec` |
| [eb35c5a](https://github.com/FactGraph/FactGraph/commit/eb35c5a) | 2024-11-01 | 100 | `7fe9d9260a92f4fb0563e4c2034757365d09806795f2c65d36e3dde3ae60aa68` |

The service can change. A new comment can move a change out of the sample. A different response hash can also reflect a field we never used. The live comparison prints the hashes and requires the same selected fields in the same change order. We repeated both requests and got identical hashes and extracts. We kept the [change numbers and transitions](changes.csv) and the [matched votes](votes.csv). We left out account identifiers and message text. People who visit the original public records can see who voted.

## How to read the two files

Each row of `changes.csv` gives the submission time and final upload time in UTC. The space-separated steps start at the transition **into set 2**. Set 1 has no predecessor. We require a consecutive history up to the current patch set. All times in these samples are whole seconds.

For each `Code-Review` entry with value +2 and no `post_submit` flag we read its [list date](https://gerrit-review.googlesource.com/Documentation/rest-api-changes.html#approval-info). We matched the account to the author of a review message on the same change. We read Code-Review actions on the first line only. We took the last action through submission and required a single +2 with a patch number. The replay stops on an ambiguous match. Neither sample had one. Each row in `votes.csv` gives the two times and the matched patch number. Two identical votes by different people count twice.

This relies on the structure of these messages. It would miss an action recorded only in the body. The dates and the messages come from the same service. A match checks the consistency of those fields. It gives no independent evidence about what anyone read.

## Where the copies show up

Gerrit keeps [review metadata in Git](https://gerrit-review.googlesource.com/Documentation/note-db.html). The project [describes its labels](https://gerrit.googlesource.com/gerrit/+/2d043599e2452a65ee9d6506c5f6165cd0fc868d). In each linked JSON log, find the indicated upload by its commit prefix. Look in the message for `Copied-Label: Code-Review=+2`. These links use the history because the service returned 404 for two direct links to metadata commits.

| Sample | Upload records for votes dated exactly at upload |
| --- | --- |
| First, all eight | [446521](https://gerrit.googlesource.com/gerrit/+log/refs/changes/21/446521/meta?format=JSON) `83eaf0d31738` · [331841](https://gerrit.googlesource.com/gerrit/+log/refs/changes/41/331841/meta?format=JSON) `8962cce68aaa` · [339146](https://gerrit.googlesource.com/gerrit/+log/refs/changes/46/339146/meta?format=JSON) `f09c690f2a43` · [445361](https://gerrit.googlesource.com/gerrit/+log/refs/changes/61/445361/meta?format=JSON) `5e33c68e676c` |
| Continued | [435559](https://gerrit.googlesource.com/gerrit/+log/refs/changes/59/435559/meta?format=JSON) `9f6f638703d9` · [444382](https://gerrit.googlesource.com/gerrit/+log/refs/changes/82/444382/meta?format=JSON) `a1a2a6d3eb7c` · [445621](https://gerrit.googlesource.com/gerrit/+log/refs/changes/21/445621/meta?format=JSON) `35782e751e5e` · [444381](https://gerrit.googlesource.com/gerrit/+log/refs/changes/81/444381/meta?format=JSON) `f73fffa3b9d8` |
| Second, first three of 24 | [435061](https://gerrit.googlesource.com/gerrit/+log/refs/changes/61/435061/meta?format=JSON) `ebe58d6f9c11` · [439781](https://gerrit.googlesource.com/gerrit/+log/refs/changes/81/439781/meta?format=JSON) `b1798bdb4c25` · [439642](https://gerrit.googlesource.com/gerrit/+log/refs/changes/42/439642/meta?format=JSON) `605f0f4fbc18` |

After scoring, we also checked the two changes where the last step and whole path give different results. The [439702 log](https://gerrit.googlesource.com/gerrit/+log/refs/changes/02/439702/meta?format=JSON) has copies on sets 13 through 15. The [437257 log](https://gerrit.googlesource.com/gerrit/+log/refs/changes/57/437257/meta?format=JSON) has copies on sets 2 through 5.

The [2017 example](screen.md) has the earlier vote time and no such footer on the final upload. Gerrit’s [history parser](https://gerrit.googlesource.com/gerrit/+/refs/heads/master/java/com/google/gerrit/server/notedb/ChangeNotesParser.java) describes how it can reconstruct votes on old merged changes from submission records. A missing footer alone can't settle that history.

The offline tests check the arithmetic and the abbreviated argument. The live option checks the two REST extracts. Neither repeats the inspection of Git trees or metadata logs. We also followed the [editing instructions](results.md#try-changing-the-rule) on the live site in Chromium at 1,280 pixels and WebKit at 360. Both displayed Refuted, Open, Supported and Open in that order.
