# How many objections explain the deadlock?

Put a quarterly summary of the river’s flow to a separate vote and Dalen says it will vote no. **The only draft all four delegations would let pass requires that summary.** Even that depends on what the chair allows.

[Try the problem first](packet.md). The delegations are fictional. The distinction between a vote on one paragraph and letting a whole text pass came from [two votes at the UN](../019-paragraph/).

## What the chair can ask

“Can Dalen put a reservation about joint review in the record?”

If so, publish a quarterly summary, review it jointly and set up voluntary peer review. Leave the audit and the deadline out. Nobody has proposed this draft. Here’s how to find it.

- Arden rules out Day 60 and Breva rules out Day 30. That leaves no deadline.
- Breva objects to a compulsory audit and Dalen objects to a ban. Leave the matter open.
- Without a compulsory audit, Corva requires a summary and peer review. Arden then requires joint review.
- Dalen gets to record its reservation. It would still vote no on the summary alone.

Each delegation promised to let any draft pass that meets its conditions. Keep just the objections and the answer is **Open**. No recorded objection applies, but the four promises are missing. No one’s consent to a single clause follows from letting the draft pass.

## If the chair allows no reservations

There are 54 drafts. We have three choices of audit language and three choices of deadline. We can include peer review or leave it out. The summary and joint review together have three possibilities, since a joint review needs a summary to refer to.

Four objections cover all 54. Breva refuses a compulsory audit. Without one, Corva requires a summary and peer review. Peer review triggers Arden’s demand for joint review. Dalen won’t allow joint review without a reservation.

Each objection has a draft that only it stops. Leave everything else out of each row.

| Draft | Sole objection | Who raised it |
| --- | --- | --- |
| Compulsory audit | Mandate | Breva |
| Summary and peer review | Peer | Arden |
| Summary and both reviews | Note | Dalen |
| Blank | Scrutiny | Corva |

The last row is odd. Why would a chair put a blank agreement on the table?

## Require at least one clause

Now the same four objections still suffice, but there’s a second explanation. **Three delegations and the chair can account for the deadlock without using anything Corva said.**

Dalen rules out joint review. That makes Arden rule out peer review. With no peer review, Dalen rules out the quarterly summary. The two audit clauses and the two deadlines each meet a refusal. That leaves the blank, which the chair has just excluded.

| With reservations unavailable | Refusals needed | Delegations whose refusals we used | Needs the chair to exclude the blank? |
| --- | --- | --- | --- |
| First explanation | 4 | Arden, Breva, Corva, Dalen | No |
| Second explanation | 7 | Arden, Breva, Dalen | Yes |

Why all seven? The first three rows of the draft table still force three objections. Without Corva’s evidence, try four more drafts of one clause each. A ban, Day 30, Day 60 and a summary alone each force a different objection.

So the shortest list of refusals uses *more* delegations. We count the eight rows in the [packet](packet.md). Splitting Corva’s condition into two rows could change the number of refusals we count. It wouldn’t change whose evidence suffices.

The question here is whose statements we need to check. All four delegations still have a say. Restore reservations and set aside Corva’s whole record. Even with the blank excluded, we’re back to **Open** on the one remaining candidate.

## What changed when we took out the blank?

With the full record, nothing changes in the verdict under either procedure. Try withdrawing some of the evidence.

There’s exactly one selection of refusals where excluding the blank changes the answer. Keep all seven from the second explanation and set aside Corva’s. Without reservations, the verdict goes from **Open** to **Refuted**. The four promises can be present or absent in any combination. That makes 16 changes in 4,096 comparisons. With reservations allowed there’s no change for any selection.

The [graph](../../examples/packages.rs) asks whether **some** draft can pass without a vote. It records each refusal separately from the promise to pass drafts that meet the stated conditions. A promise keeps its original wording when evidence of a refusal goes missing. If we got the wording wrong, we’d need to revisit both. Two directions of a rule needn’t come from independent sources.

## Can someone file early?

On the surviving draft, a voluntary filing on Day 25 meets both sides’ timing concerns if Arden and Breva say so and the portal accepts it. A portal that opens on Day 31 rules it out. With Day 25 available and Arden satisfied, silence from Breva leaves it open. None of this changes the draft. When no draft survives, there’s no filing question to answer.

## Check it

Run these from the repository root.

```sh
python3 -B experiments/020-packages/table.py
python3 -B experiments/020-packages/table.py --nonempty
cargo run --locked --release --example packages
cargo test --locked --release --example packages
python3 -B -m unittest discover -s experiments/020-packages
make proof-packages
```

The [plain table](table.py) finds the same draft and the same minimal groups of delegations. The graph also gives the individual reasons and compares the two menus under withdrawals. The Rust test checks all 4,096 selections of eight refusals and four promises for each of the four ways to run the meeting.

[Lean](../../proof/Packages.lean) proves which draft survives and exactly which selections of refusals exclude every draft. The [check](prove.py) connects those proofs to the program’s menu, its 108 rows of objections and its explanations under both rulings. Reading the packet into rules is still a human judgment. The Day 25 calculation has [separate tests](test_table.py).

This exercise checks the answers. It doesn’t measure whether using a graph helps anyone reach agreement faster.
