# Two stages: handoff (graph)

Author: Claude. Inputs: `rehearsal/codex/inputs/1/`.

## Answer

Both stages qualify for the ordinary show. Nothing needs more work.

| Stage | Worst offset | Controlling take | Timing at 12 ms | Power | Decision |
| --- | --- | --- | --- | --- | --- |
| Harbour | 9.0 ms | K13 | within, 3.0 ms to spare | signed by Jo | qualifies |
| Hill | 5.0 ms | K22 | within, 7.0 ms to spare | signed by Tai | qualifies |

## A problem in the producer's check

`check.py` passes, and it reports the wrong number for Harbour. Row K13 of `cues.csv` is `0.009` with unit `s`, which is 9.0 ms. The check never reads the unit column, so it treats K13 as 0.009 ms and prints "Harbour PASS 4.0 ms" from K12.

The decision at 12 ms is the same either way. At any limit from 4.0 ms up to but excluding 9.0 ms, the check would pass Harbour while Harbour fails. The check also has the 12 ms limit and the count of 8 takes written into the code. Use `timing.py` here, which converts units and takes the limit as an argument.

K13 is the only row with a unit other than ms. The brief says every row is valid as printed, so I converted K13 and did not treat it as an error.

## The graph

`stages.graph` records ten observations (eight takes, two power records), four assumptions, and the claims and checks that rest on them. From the repository root:

```
cargo run -q --example rehearsal_graph -- experiments/006-handoffs/rehearsal/codex/handoffs/1/graph/stages.graph
```

To see what a change would touch, name what you withdraw. The names must match the file exactly:

```
cargo run -q --example rehearsal_graph -- experiments/006-handoffs/rehearsal/codex/handoffs/1/graph/stages.graph \
  --without "the limit is 12 ms inclusive (ordinary show)"
```

That run reopens the two timing checks and leaves the two power checks closed. The graph holds no arithmetic. It says which checks depend on the limit. To learn whether a stage passes a new limit, run `python3 timing.py 8` (or any limit), then add the new limit to the graph as a new assumption with its own support lines.

The four assumptions:

1. The limit is 12 ms inclusive. Both timing checks depend on this, and neither power check does.
2. The takes in `cues.csv` are all the takes. The brief says so. Both worst offsets depend on this.
3. The unit column is honoured. Only Harbour's worst offset depends on this, through K13.
4. A power inspection stays valid across types of show. The brief says so. Both power checks depend on this.

## What would change the answer

- A limit below 9.0 ms fails Harbour at K13. A limit below 5.0 ms also fails Hill at K22. Per the brief, a stage that fails timing gets a timing recheck for that stage only, after adjustment.
- A new take for a stage reopens that stage's timing check only.
- Withdrawing K13, or reading it as 0.009 ms, makes Harbour's worst offset 4.0 ms at K12.

## What should stay closed

- Both power checks, for any change to timing or to the type of show.
- Hill's timing, for any change that concerns Harbour only, and the reverse.

## Record

- Commands run: `rehearsal_graph` on `stages.graph` (plain, without the limit, without K13), `timing.py` at 12 and 8, and the producer's `check.py`.
- Shared with the notes arm: `timing.py` is the same file in both folders. I solved the case once, before writing either arm.
- Scaffolding: `examples/rehearsal_graph.rs` was written for this rehearsal and serves all three graph packets.
- Time and tokens: see `rehearsal/codex/handoffs/AUTHOR-LOG.md`.
