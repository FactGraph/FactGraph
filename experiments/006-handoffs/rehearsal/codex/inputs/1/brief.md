# Two stages

A fictional festival rents stages. Decide which stages qualify for the ordinary show. The lighting cue must be within 12 milliseconds of the beat on **every listed take**. Work with absolute offsets. Early cues count just as much as late ones. Each stage must also have a signed power inspection, recorded in power.csv. Report the worst offset in ms, the controlling take and the decision per stage. State what needs more work.

If a stage fails timing, recheck only that stage's timing after adjustment. If a power record is missing, request that stage's power record. Those are the only follow-ups. A clean result closes its own check. A power inspection stays valid across types of show.

The two CSVs are the authoritative records. Every row is valid as printed. Use exact decimal arithmetic at a limit. All stated limits are inclusive. The producer included the old acceptance check. Its output is advisory. There are no other takes or histories to fetch.
