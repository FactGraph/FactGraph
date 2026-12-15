# How an interview picks a repair

In [round fourteen](../../research/rounds/014/results.md) we filled in answers to questions the interviewer skipped. Every guess follows from all the prices still possible. How could a different interviewer get the opposite answer from the very same person?

## Try six questions

Would you pay an extra franc to spend a minute less on the train? Try the same question for two, three, four, five and six francs. Assume an extra minute and an extra franc each have a fixed positive cost. In a tie either answer is fine.

Here are replies we made up. The person declines at one franc and says yes at every higher price. Perhaps the more expensive trips are on days when they have a connection to catch. Our model doesn't include a connection.

* Ask about one franc first. You hear no. You fill in no for the other five. **Five guesses wrong.**
* Ask about six francs first. You hear yes. You fill in yes for the other five. **One guess wrong.**

Neither interviewer heard a contradiction. The first question settled all the others under the model. These are the only two possible endings, even if we can ask about any price first.

The [example in our test](test_audits.py) gives FactGraph six observations, one per reply. Reply 1 conflicts with each of 2 through 6. That makes five conflicting pairs. To remove every conflict we could set aside 1, or set aside all of 2 through 6. Each option is minimal. Neither permits us to keep any more of the replies we set aside. Only the first has the smallest number of changes.

## Why it works in general

Fix any nonempty family $F$ of binary sheets on finitely many questions. A sheet in $F$ specifies a reply at every position. The person's recorded answers $r$ may fall outside $F$. We can ask a question when two surviving sheets differ on it. Keep only sheets that agree with the reply. Stop at the last sheet $p$. At least one always survives, because a split makes both binary replies possible. We may always finish, because different sheets disagree somewhere.

Write $D(p)$ for the positions where $p$ and $r$ differ. A **repair** is a set of positions we can cover so some sheet in $F$ agrees with all the replies we can still see.

**Every ending gives a minimal repair.** $D(p)$ works. If a proper subset worked, a second sheet would agree with everything we asked and with at least one more answer. We couldn't have stopped.

**Every minimal repair gives an ending.** Choose a sheet $p$ that fits outside the repair. It has to differ on every position in the repair, by minimality. Try each question outside the repair. Ask when the remaining sheets disagree. Otherwise skip it. We keep $p$ throughout, so even on the skipped positions outside the repair all survivors match $r$. At the end every survivor agrees with all those replies. Each must differ on the entire repair. With two choices per question that determines $p$ uniquely.

[Hidden.lean](../../proof/Hidden.lean) proves both directions in `ending_iff`. `Reached` records which questions were asked and checks that there was a split at each step. `still_possible` proves that hearing a reply at a split cannot exhaust the model. The proof allows any order and holds the person's replies fixed. If a question can have three replies, a split between two of them could leave the third impossible.

## Earlier work

* Asking only when the remaining hypotheses disagree is familiar in active learning. [Hanneke's account of CAL, section 5.1](https://web.ics.purdue.edu/~hanneke/docs/active-survey/active-survey.pdf#page=46) works under the assumption that a correct hypothesis is available. Our even split is [generalized binary search](https://nowak.ece.wisc.edu/GBS_arxiv_v3.pdf).
* To restore consistency we must remove at least one answer from every minimal conflict. Conversely, any inconsistency left would contain a minimal conflict, so this suffices. See [Reiter, Corollary 4.5](https://www.cs.ru.nl/~peterl/teaching/KeR/reiter.pdf#page=11) for the link between diagnoses and minimal hitting sets.
* [Staworko, Chomicki and Marcinkowski, Algorithm 4 and Theorem 4](https://www.pure.ed.ac.uk/ws/portalfiles/portal/19319398/Staworko_Chomicki_ET_AL_2012_Prioritized_repairing_and_consistent_query_answering_in_relational_databases.pdf#page=33) study building consistent databases by taking facts in priority order whenever they still fit. Here we allow any priority order. Trying the replies in that order and keeping the ones that fit gives the same ending as the interview. At a split we keep the person's reply. Without a split, the reply is already forced or can't fit. Neither case changes the surviving sheets.

## Check the counts

[audits.py](audits.py) gives each interviewer access to a function that returns one real reply at a time. Keep the file order within each person. When several questions split equally well, take the first. Count skipped positions $m$ and wrong guesses $h$. A uniform sample of $k$ of those positions misses all the errors with probability

$$
\frac{\binom{m-h}{k}}{\binom{m}{k}}.
$$

For the half sample, average the answers for rounding up and down. Independent coins miss with probability $2^{-h}$. The single coin per sheet misses with probability one half if there are errors. With no errors every check misses them all. Multiplying the probability of a miss by $h$ gives the expected number of errors on sheets that escape a flag. Setting $h=m$ in the probability formula gives the chance that the person has no follow-up question.

[orders.py](orders.py) tries every legal next question and follows the fixed reply. It reuses the result when two paths leave the same set of sheets. Separately, it finds all the minimal conflicting sets of positions. It passes those sets to [FactGraph](../../src/support.rs) through a temporary graph file without names, journey details or answer values. We check that the reader sees every conflict and returns precisely the possible sets of mistakes. For each one we also run the order constructed in the proof.

From the repository root, build the reader and check the small examples without downloading any survey responses.

```sh
cargo build --locked --release --example rehearsal_graph
FACTGRAPH_REHEARSAL_GRAPH="${CARGO_TARGET_DIR:-target}/release/examples/rehearsal_graph" \
  python3 -B -m unittest discover -s experiments/035-rail
make proof-hidden
```

To repeat the survey calculation, keep the reader available and run the following. Both comparisons should be silent.

```sh
set -eu
reader="${CARGO_TARGET_DIR:-target}/release/examples/rehearsal_graph"
tmp=$(mktemp -d)
curl -fsSL 'https://raw.githubusercontent.com/cran/apollo/82ef716d8b0467efb2a87e24df119456ab8518a5/data/apollo_swissRouteChoiceData.RData' -o "$tmp/rail.RData"
uv run --no-project --python 3.14 --with rdata==1.1.0 \
  python -B experiments/035-rail/audits.py "$tmp/rail.RData" > "$tmp/audits.json"
uv run --no-project --python 3.14 --with rdata==1.1.0 \
  python -B experiments/035-rail/orders.py "$tmp/rail.RData" "$reader" > "$tmp/orders.json"
diff -u experiments/035-rail/audits.json "$tmp/audits.json"
diff -u experiments/035-rail/orders.json "$tmp/orders.json"
```

The normal build runs the proof and the tests on small models. Those tests include every nonempty family of three binary answers and every possible reply sheet. They check that taking out a conflict changes the answer in the six-fare example and reordering the conflicts leaves the answer alone.

## Check the page readers see

[Try six invented fares](https://factgraph.org/blog/the-question-we-skipped/). The last section lets you make up your own answers. FactGraph runs in your browser and checks every minimal way to set aside answers. We test this against all seven patterns that have a single cutoff price.

With Playwright installed, serve `docs` locally and run the [browser check](browser.cjs) in another terminal from the repository root.

```sh
node experiments/035-rail/browser.cjs http://127.0.0.1:8000/blog/the-question-we-skipped/ --faults
```

Use `python3 -m http.server 8000 --bind 127.0.0.1 --directory docs` for the server. The check tries both first questions and all five follow-ups. It edits all six replies to cover 64 patterns. The `--faults` option tries seven deliberate errors in disposable browser tabs. The first version missed two of the original six. Both 1,328 guesses and 91 mistakes passed in place of 1,329 and 92. The check now compares those sentences and the table with the [saved totals](audits.json). It also checks for a lost answer, a missing list of repairs and missing marks on wrong guesses. A seventh test adds the edited answers to the link for suggesting an example. The link should send just the page address to the public form.
