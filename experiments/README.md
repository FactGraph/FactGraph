# Working with the research code

These experiments explore individual questions. The code and interfaces will change.

## Run a first example

[Try FactGraph in your browser](https://factgraph.org/try/). Turn a premise off or [write your own argument](032-reader/). Save the file and you can check it again with Rust.

From the repository root, run the [witness example](../examples/witness.rs) with Rust and Cargo. It needs no data download.

```sh
cargo run --example witness
```

Three reports repeat one guard’s statement. A gate log agrees or disagrees depending on how you read the clock. The [support engine](../src/support.rs) shows which claims survive when you set the guard’s account aside.

The [question planner](../src/questions.rs) compares a list of views. Given possible answers and costs, it finds the cheapest set of questions that can distinguish views with different conclusions. It can also tell you when none of the questions will do.

A door opens if exactly one of two switches is on. We once sorted the four settings by whether the door was open. We left the predicted answers in the old order. FactGraph now claimed it could tell whether the door was open by checking just one switch.

[The regression test](../tests/questions.rs) tries all 24 orders. The planner now rejects old answers after a reorder. Rebuild questions derived from the graph after changing evidence or rules. To supply your own replies, use `Question::stated` in the comparison’s view order. You’re responsible for the initial match. You can inspect the rows with `views()` and `replies()`.

What if we only need to agree on what to do? The [decision checker](014-agreement/decisions.md) asks whether we can choose an action after hearing the replies. In one example we can always agree on a deal even though the instrument can't reliably tell any two forecasts apart.

[Which question should come first?](028-adaptive/) compares a form with a conversation. The only question that can settle the choice in one reply can also make the longest conversation longer.

## Explore the sky

The [sky explorer](../web/) compares two explanations for the same supernova observations. Both predict identical brightnesses by construction. Switch DESI distance measurements on and off to see which ones distinguish the models. Open **Audit** to compare the same fit before and after a [calibration update](025-calibration/).

```sh
make fetch
make serve
```

Open <http://127.0.0.1:48318/>. The [1795 observation](001-lalande/), [missing rule](002-missing-rule/) and [orbits](003-orbits/) experiments each have an `index.html` you can open from the checkout. They share [inference code](core/).

## Other experiments

- [A fitting problem](004-cyrus/) uses Lean to rule out a target on a mathematical grid.
- [Nine handoffs](006-handoffs/rehearsal/RESULTS.md) compared plain notes with notes and a graph. Both led to the same decisions. Recipients saw both versions, so the trial tells us little about whether the graph helps a new reader.
- [Three reports](007-reports/) asks how much matching accounts tell us when they trace back to one witness.
- [Two judges](010-judges/) asks which number in a forecast can settle how often a proposal loses. Try it with `cargo run --release --example judges_bounds`.
- [One sentence, nine cases](011-readings/) asks what changes when two readers agree on the facts and disagree about a word.
- [A pair of digits](012-logarithms/) checks a seventeenth-century table by addition. Can the numbers tell us what happened at the printing press? On [page 91](012-logarithms/page91.md) we check the program’s reasons against the arithmetic, including the ones it could have missed.
- [Which sentence needs changing?](013-revisions/) follows a claim about five books as the list grows to ten.
- [Can the towns agree?](014-agreement/) asks whether a meter can settle how to pay for a project when it can’t tell us which town benefits more.
- [The hour that happened twice](015-clocks/) asks whether a van arrived before a bell. You can settle the order even when three reports contradict one another.
- [Four missing files](016-shared/) asks what we can learn about an archive if we know how many files each pair of checks shares. [Which outages changed?](016-shared/changes.md) compares two versions when even the failure totals match.
- [Would the clock change your mind about the guard?](017-forecasts/) asks whether six confidence estimates can fit into one forecast.
- [Which ten paragraphs?](018-antalya/) traces an ocean proposal through COP31. Two drafts from the same day have the same word counts. Can we tell which passages the negotiators wanted to save?
- [How did you vote on paragraph 8?](019-paragraph/) follows three UN votes and ten names that disappeared from a list, then came back.
- [How many objections explain the deadlock?](020-packages/) The chair rules out a blank draft. Now three delegations can explain a deadlock that took four to explain before.
- [Which draft should the chair ask about first?](021-counts/) Either question settles what the chair can offer. One risks exposing every draft a delegation would accept.
- [What can a count give away?](022-disclosure/) Ask how many drafts a delegation accepts with peer review and eight lists are still possible. Ask about drafts without it and 179,640 remain.
- [Two bookings give away the whole calendar](023-calendar/) Neither answer alone changes the odds that Thursday is free. Together they reveal both free days.
- [Who can guess whether Thursday is free?](024-odds/) Two rules tie at even odds. One gives a better clue to somebody who starts at one chance in five.
- [Eleven rows before, eleven after](025-calibration/) follows a published correction into the sky explorer. A supernova whose brightness stayed the same comes off a list of observations to recheck.
- [One more row to check](026-recheck/) asks how much of a partial import someone needs to see. [Seven line numbers](026-recheck/questions.md) settle one choice. Asking one by one takes at most six answers.
- [What happened to row 232?](027-ash/) compares two sets of rock ages. Matching entries by row number suggests 652 pairs changed order. Matching the source records gives zero. [Two places in Alberta](027-ash/beds.md) show why the name of a rock layer can also mislead us.
- [When no studies remain](029-retractions/) reproduces four counts from a study in The BMJ. One row tells us how much the joint count depends on rounding P values to two decimals.
- [Were they the same people?](030-overlap/) How many participants showed a response in one region for every category? What changes if each category can use a different region?
- [Two entrances to the L platform](033-entrances/) How much does having another route help when we can't see when lifts failed together?
- [Small choices and a billion people](034-priority/) How large a trade-off can follow from a few choices about small groups?
- [When eight answers point the wrong way](035-rail/) How well do eight choices between trains predict a ninth?
- [What counts as halfway?](036-recovery/) Does the answer change when a grant is approved but work remains? [Try both tests](https://factgraph.org/try/?case=recovery).
- [How many directions can all be necessary?](037-directions/) At least 92 in nine dimensions when every direction has to give three strictly positive dot products.
- [Would knowing one answer help you guess another?](031-pairing/) A prediction can beat a shuffle and still lose to a guess that ignores the person's reply.

## Check the code

Run `make fetch` first if you haven’t downloaded the data. If you have the original files already, run `make fetch-hoyt` for the calibration files. Run `make fetch-redshifts` for the [three stars in one galaxy](025-calibration/galaxy.md). The checks use GNU Make, Rust with Clippy and rustfmt, Node.js, Python 3.10 or later and shasum. The download uses curl.

```sh
make check
```

Run `make research` for the checks in 010 through 024, the offline part of 026, the age extract in 027, the adaptive planner in 028 and the offline tests in 029 through 031 and 033 through 036. These checks skip the sky data. Use `make check-recheck` to compare the short handoff in 026 with the full fit. The clocks example uses the [IANA time zone database](https://docs.python.org/3/library/zoneinfo.html#data-sources) from the operating system or the Python `tzdata` package.

| Lean check | Command |
| --- | --- |
| Fitting problem | `make proof` |
| Two judges | `make proof-judges` |
| Logarithms | `make proof-tables` |
| Two towns | `make proof-agreement` |
| Choices for the towns, the clocks and the chair | `make proof-decisions` |
| Minimal sets of missing files | `make proof-cuts` |
| The clock and the guard | `make proof-forecasts` |
| The river monitoring drafts | `make proof-packages` |
| All eleven possible lists for the chair | `make proof-counts` |
| How many decisions a count reveals | `make proof-disclosure` |
| How much one announcement can hide | `make proof-announcement` |
| One rule for every starting probability | `make proof-odds` |
| How many changes can move a row across a threshold | `make proof-influence` |
| Why the order of rock ages survives a change of scale | `make proof-ages` |
| Which overlap counts are possible between the bounds | `make proof-overlap` |
| Which cutoff counts determine a score for two answers | `make proof-pairing` |
| Least time gained by a choice of routes | `make proof-entrances` |
| How big a trade-off can small comparisons imply? | `make proof-priority` |
| Both constructions of large minimal positive spanning sets | `make proof-directions` |

The [page 91 experiment](https://factgraph.org/check/) runs from the same [files](../docs/check/) online and offline. The Rust test compares the published rules with a new export.
