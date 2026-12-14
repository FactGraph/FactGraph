# Two readings, one sentence

Public practice case. Freeze the result before implementing a comparison across views.

> Every astronomer saw a planet.

Compare exactly two readings of this occurrence. **Each** means each astronomer saw at least one planet. **Shared** means some one planet was seen by every astronomer. Each permits a shared planet. It never requires different ones.

## Fix the world before changing the reading

The only astronomers are Alice and Ben. The only planets in play are Mars and Venus. Cells in the table state complete lists, except for the question mark. “Unknown” leaves the entire list open. The truth of the sentence is the query. Listening to the sentence supplies no evidence that it is true.

| World | Alice saw | Ben saw | Each | Shared | Supported in |
| --- | --- | --- | --- | --- | --- |
| Together | Mars | Mars | supported | supported | all |
| Apart | Mars | Venus | supported | refuted | some |
| Overlap | Mars and Venus | Venus | supported | supported | all |
| Missing | Mars | no planets | refuted | refuted | none |
| Unrecorded | Mars | unknown | open | open | none |

1. For Apart, return the two reading IDs and the different verdicts. Swapping readings alone changes the answer. Return the same per-reading verdicts if the caller changes the order. One of two readings carries no probability weight.
2. The control Overlap catches an accidental “identical lists” interpretation. Missing and Unrecorded give the same support count. A consumer must be able to tell them apart without rerunning the graph. Preserve every per-view status, including contested where both sides have support. Report the scope as the listed views.
3. Ensure the empty list has no verdict or is rejected. A view granting both mutually exclusive scope options is outside this comparison. Do not turn a second copy of a view into a vote. Preserve the original snapshots. Adding a further reading later cannot edit an earlier result.
4. Optional audit. Exhaust the 16 complete two-by-two sighting tables. Each wins 9, Shared wins 7. Both win 7. Each alone wins 2. Shared alone wins 0. Neither wins 7.

## Keep a pun intact

> I used to be a banker, but I lost interest.

Keep the words and mark the two senses of “interest” as financial interest and enthusiasm. A reader initially notices both. Leave “the speaker intended both” open. Supply the speaker's line “I meant both readings.” Now the attribution “the speaker reports intending both” has direct support. The reader's earlier observation survives withdrawal of this attribution.

Both readings can operate in the same utterance. Neither an actual financial loss nor a change in career has been verified. Preserve intentional plurality in the record. Do not split it into exclusive worlds or pick a winner. A small fixture record is enough. There is no need for a new language parser.
