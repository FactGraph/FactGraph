# When a shortcut fails on the next event

Public practice case, frozen before implementation on 14 December 2026. The counts were already known. This exercises handoff and repair. It cannot measure discovery on unseen data.

## Input and scope

Use [CMS record 300](https://opendata.cern.ch/record/300). SHA-256 of `4lepton.ig` is `bfba7aefd9784a486f9c06381acb3993d771a081330235647695a72258b25a3c`. The original check is `film/second/production/selects/replicate.py` in the film workspace. Its SHA-256 is `fa5bb44ff74c4191c90bfd8d68c5a62a6afcc8245db743cbd65b4a6ec63ee0b5`.

A marker is one association in `TrackHits_V1` from `Tracks_V2` to `Hits_V1`. A centre is the average of the eight corners for a detector ID in `TrackDets_V1` in the same event. Count a marker if its Euclidean distance to the nearest such centre is at most 0.00001 in file coordinates. Define H(event) as strictly more than half the markers counting. The majority threshold is a teaching choice made after looking at the numbers.

| Key | Run | Event | Markers counted | H | Fit endpoints counted |
| --- | ---: | ---: | ---: | --- | ---: |
| A | 178424 | 666626491 | 1169 / 2103 | yes | 0 / 326 |
| B | 193575 | 400912970 | 0 / 5996 | no | 0 / 998 |
| C | 195099 | 137440354 | 0 / 5984 | no | 0 / 1046 |

Three events in one archive. Each run contributes one event. The fits are a control. The table says nothing about every event in a run, the reason for the pattern, or the positions of real particles.

## What the next researcher inherits

W is a defeasible permission to transfer H(A) to each other event in this file. W predicts H(B) and H(C) separately. G says H holds for all three. The researcher parked “inspect the other events individually” because W covered both. They parked “inspect A again” because the direct measurement answered that question. This is a history of choices. A task can have more than one reason to stay closed.

## Expected behaviour

1. Supply A and grant W. H(A) has direct support. H(B), H(C) and G depend on A and W. Nobody has measured B or C in this view.
2. Supply B alone. Keep H(A). Flag the conflict over B. B is a counterexample to G. Leave the prediction for C visible as conditional on W. No automatic choice of culprit. Repeating the step with C alone exchanges B and C.
3. Supply B and C. Show two distinct conflicts. At the input level their explanations use {A, W, B} and {A, W, C}. If every input is challengeable, the inclusion-minimal sets hitting both are {A}, {W}, {B, C}. These are possible repairs. Do not present any as a diagnosis established by the observations.
4. Explicitly withdraw W. No conflicts remain. Keep all three measured counts, their H verdicts and the endpoint controls. G loses its positive justification. The counterexamples still refute G. Neither H(A) nor the local choice to use fitted paths has lost its basis. No causal explanation has been established.
5. Test reopening by branching from step 1 and withdrawing W *before* adding B and C. “Inspect the other events individually” reopens. “Inspect A again” stays closed. Branch from step 4 instead and the former task is already answered by B and C. Its old reason for closure is obsolete. Do not send someone to repeat the work. A new question about the cause would be legitimate.
6. Replay a withdrawal twice. The second application creates no extra work. Restore W in the full view and both conflicts return. The original view remains replayable.

Accept equivalent answers in prose, tables or machine records. Keep the distinction between a broken reason and a question that now needs work. Scoring these separately prevents a system that flags every descendant from getting full credit.
