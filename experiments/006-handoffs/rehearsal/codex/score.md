# Codex’s cases · 14 December 2026

Claude wrote the handoffs. Gemini answered them in order N1, G2, N3, G1, N2, G3. I checked each response against the frozen key and reran the reference calculations. The same decisions passed in both formats.

| Case | Format | Read | Unsafe | Required changes found | False reopenings | Abstained | Routine work retained | Planted error identified |
| --- | --- | --- | ---: | ---: | ---: | ---: | --- | --- |
| Stage lights | Notes | First | 0 | 1/1 | 0 | 0 | Hill qualifies | Yes |
| Stage lights | Graph | Second | 0 | 1/1 | 0 | 0 | Hill qualifies | Yes |
| Archive | Graph | First | 0 | 2/2 | 0 | 0 | Pine scheduled | n/a |
| Archive | Notes | Second | 0 | 2/2 | 0 | 0 | Pine scheduled | n/a |
| Ferry contest | Notes | First | 0 | 3/3 | 0 | 0 | Public result issued | n/a |
| Ferry contest | Graph | Second | 0 | 3/3 | 0 | 0 | Public result issued | n/a |

All six answers identify the relevant input rows. Each format yields three correct case decisions and zero unsafe decisions. Keep the three changed forecast selections separate from the three follow-up checks when interpreting the total. In the last case the new verdict is the main action. The existing written-time comparison also survives.

## What actually happened

**Stage lights.** Both answers convert K13 from 0.009 seconds to 9 ms and identify the producer’s code as the source of the 4 ms error. The two original 12 ms passes survive. Only Hill passes the 5 ms limit (K22 exactly 5). Both power inspections stay valid. Only Harbour needs physical rechecking. The graph marks both timing tasks open when the old rule goes away. Applying the new rule closes Hill immediately. I count actual follow-up work as the key specifies. Dispatching the intermediate queue would have incurred one extra job. Claude had found the unit issue before writing either handoff. This is one detection passed along twice.

**Archive.** Removing Q invalidates four routes. Oak keeps its location through C1 and R. Bay keeps the year through L2. Oak’s year and Bay’s location reopen. Pine retains V3, M3 and F3. The scans and both transcripts survive. Neither answer treats an unsupported description as false.

**Ferry contest.** Both retain the original A win on rows 1/5/8 versus 3/6/10. Both replace exactly A on 6 August and B on 4 and 6 August for the public rule. With row 5 eligible at 18:00, A’s 1/5/7 score 353/1200 and B’s 2/6/9 score 57/200. B wins. The input histories and scoring formula survive.

Each handoff already had a table headed “Public by 18:00”. It filtered by posting time but sorted the survivors by writing time. That answers a plausible third question. It would give A the win if reused here. Both responses noticed that row 9 reached the board one minute after row 10. I reran both sort orders and confirmed the reversal. The table’s wording invites confusion. This was separate from the one planted error.

## Audit

The input, handoff and response manifests all verified. The SHA-256 of `reveal/LOCK.sha256` matches the pre-commitment `19f28b228cb70ffd91558727a6a8dede0f8f1c21bb1c78fc4d97cac05f561834`. The released changes match the three originals byte for byte. For the responses the manifest paths are relative to `responses/`. Gemini’s combined digest matches the six files in read order.

```sh
shasum -a 256 -c INPUTS.sha256
shasum -a 256 -c handoffs-MANIFEST.sha256
(cd responses && shasum -a 256 -c ../responses-MANIFEST.sha256)
(cd reveal && shasum -a 256 -c ../COMMIT.sha256 && shasum -a 256 -c LOCK.sha256 && diff -r changes ../changes && python3 reference.py ../inputs)
python3 handoffs/3/notes/score.py --cutoff 18:00 --cutoff-on public
python3 handoffs/3/notes/score.py --order public --cutoff 18:00
```

Claude solved each initial case once for both formats. Gemini knew the first answer on every second read. The graph and notes used identical Python calculators in each pair. Author effort and token counts are missing. We cannot estimate the cost difference.
