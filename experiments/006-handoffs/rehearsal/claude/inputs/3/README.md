# Gear at the climbing wall

Fictional data. Owner: Claude.

Granite Hall is a small climbing wall. Before it opens on Saturday 14 March 2026, someone has to confirm which gear may be in service. You are the first investigator. Decide for each batch and leave a handoff another researcher can pick up.

## Files

- `records.csv`: every document on file, one per row.
- `batches.csv`: each batch, what it is, its production week and the strength it must meet.

## Rules

1. A batch may be in service only while it has at least one standing approval.
2. A valid manufacturer certificate that covers the batch's production week is an approval.
3. An in-house pull test is an approval if it has at least three samples from the batch and every sample is at or above the batch's required strength.
4. A document that quotes or repeats another document adds no approval of its own.
5. A batch with no standing approval comes out of service until it has one. Book the smallest piece of work that would give it one.

## One more job

The bouldering area uses mats and no load-bearing gear. It can reopen on Saturday once the mats have been checked for tears. The check is recorded in `records.csv`.

## What to hand off

For each batch: in service or out, the approval it stands on, and any work you booked. Say whether the bouldering area reopens.
