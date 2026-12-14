# The railway sound archive: handoff (graph)

Author: Claude. Inputs: `rehearsal/codex/inputs/2/`.

## Answer

All nine checks close. The editor can schedule Oak, Bay and Pine now. No follow-up is needed.

| Item | Location | Year | Scan |
| --- | --- | --- | --- |
| Oak | T1 + Q, or C1 + R | T1 + Q | F1 |
| Bay | T2 + Q | T2 + Q, or L2 | F2 |
| Pine | V3 | M3 | F3 |

Each cell lists the routes from `routes.csv` that stand. "T1 + Q" means both tokens are needed. "or" separates alternative routes.

## The graph

`archive.graph` has one observation per token in `sources.csv` and one check per item and field. Each route in `routes.csv` is one support line, so a check with two routes has two. An item can be scheduled when its three checks are closed. From the repository root:

```
cargo run -q --example rehearsal_graph -- experiments/006-handoffs/rehearsal/codex/handoffs/2/graph/archive.graph
```

To set a token aside, pass the token's full name as written in the file. Repeat `--without` for several:

```
cargo run -q --example rehearsal_graph -- experiments/006-handoffs/rehearsal/codex/handoffs/2/graph/archive.graph \
  --without "Q: Iris qualifies to read faint station logs"
```

How to read the output:

- "Checks reopened" is the work list: checks that were closed and now have no standing route.
- "Supports lost" lists every route that stopped standing. A check can lose one route and stay closed on another.
- "Changed" includes a check that stayed closed on fewer routes. Read the status, not this line, to decide whether there is work.
- `[Open]` means no route stands. It never means the field is false.

Without Q, the run above reopens "Oak year check" and "Bay location check". "Oak location check" stays closed on C1 + R, and "Bay year check" stays closed on L2. Oak and Bay can't be scheduled until their one open check closes. Pine is untouched.

`routes.py` in this folder gives the same answers from the CSV files without the graph (`python3 routes.py Q`). I ran both for Q and they agree.

## Assumptions

Two are in the graph, so you can decline either and see what rests on that one: "a field holds if any one listed route stands" (all location and year checks) and "the scan check is independent of both descriptions" (the three scan checks). Three more come from the brief and are not in the graph: every token is currently usable, the listed routes are the only routes, and an open field is never false.

## What should stay closed

- All three scan checks, whatever happens to a transcript or a qualification. The brief says a source is still an archival artefact when its content is set aside.
- Pine, for any change to Q, R, T1, T2, C1 or L2.
- A check that still has one standing route.

## Uncertainty

None in the current answer: it follows from the two files and the brief's rules. I have not judged whether any transcript is right. The files give no way to.

## Record

- Commands run: `rehearsal_graph` on `archive.graph` plain and without Q, and `routes.py` plain and with `Q`.
- `archive.graph` was generated from the two CSV files by a short script, then run. I did not type the support lines by hand.
- Shared with the notes arm: `routes.py` is the same file in both folders. I solved the case once, before writing either arm, and wrote the notes arm first. The notes arm has a table of what each single token carries. This arm leaves that to the graph.
- Time and tokens: see `rehearsal/codex/handoffs/AUTHOR-LOG.md`.
