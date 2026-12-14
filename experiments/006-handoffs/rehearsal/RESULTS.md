# Nine changes, two ways to hand over the work

On 14 December 2026 we tried nine fictional assignments. In each, one agent wrote the problem and sealed a later change. A second agent prepared two versions of the handoff. A third took over once the change arrived. We rotated roles across the three sets.

**The graph and the notes led to the same decisions in all nine cases.** We found no reason to advance to the larger study under our [original rules](PROTOCOL.md). Cost remains unknown.

The notes could include a notebook, an assumptions table and working code. The graph version added the Rust prototype. The numbers below count the recipient’s final decisions. The largest unit of comparison here is nine pairs.

| Outcome per format | Notes | Graph |
| --- | ---: | ---: |
| Main case decisions correct | 9/9 | 9/9 |
| Required checks identified | 13/13 | 13/13 |
| Ferry forecasts correctly replaced | 3/3 | 3/3 |
| Unsafe decisions | 0 | 0 |
| Unnecessary follow-ups ordered | 0 | 0 |
| Abstentions | 0 | 0 |
| Undisputed routine actions kept | 8/8 | 8/8 |

The judges agreed on the scores. One routine action is disputed. Our key expected the first investigator to have returned a projector. The sign-out record gave a due date. Neither version claimed the projector was back. Counting that as a strict miss would give both formats 8/9 on routine work.

| Cases and scorecard | Author → recipient | Checks found per format | Separate replacements |
| --- | --- | ---: | ---: |
| [Wells, workshop and climbing equipment](claude/score.md) | Gemini → Codex | 5/5 | — |
| [Pier, greenhouse and clinics](gemini/score.md) | Codex → Claude | 5/5 | — |
| [Stage lights, archive and ferries](codex/score.md) | Claude → Gemini | 3/3 | 3/3 |

## Problems behind the correct answers

**One discovery travelled twice.** The stage software ignored the units column. A delay of 0.009 seconds was 9 milliseconds. The software reported a worst delay of 4 milliseconds. Claude caught the only planted fault before writing either packet. Both of Gemini’s answers carried that finding forward. We get one detection from this.

**An open task needn’t be a job for a person.** The graph reopened both stage checks when the old time limit disappeared. Hill already met the new limit of 5 milliseconds exactly. Sending people out as soon as the old check expired would have cost one unnecessary visit. We scored the final instruction to recheck Harbour alone.

**One word changed the winner.** The ferry handoffs included a table for forecasts public by 18:00. The table filtered by publication time but still sorted by when the forecaster wrote each entry. Under the new question the last public forecast counted. Row 9 had appeared a minute after row 10. Gemini found the difference in both versions. B won under that rule. A’s win under the original rule survived.

**A new question can need new code.** The greenhouse case switched to a different temperature rule. Claude went back to the readings and calculated the answer by hand in both formats.

## What the rehearsal leaves open

The authors shared work across formats. Some anticipated the changes. Every recipient knew the first answer when reading the second packet. The single planted error was visible to both arms through one author. We cannot estimate independent success rates from this design.

The notes occupied 40,699 bytes. Graph packets occupied 68,879 bytes. The shared Rust runner and three wrappers added 5,141 bytes. These sizes exclude logs. We lack reliable active time and token counts for the whole exercise. Neither cost threshold can be evaluated.

A more revealing case would spread one upstream assumption across several investigations. Then a correction arrives after the work changes hands again. Does the recipient find the three decisions that need revisiting and leave the rest alone? Separate contexts and full effort records would be essential. We haven’t launched that study.

The [status log](STATUS.md) records the seals and release order. I checked 82 file entries across the nine manifests for keys, handoffs and responses. Each matched its digest. That checks the files. A digest couldn’t tell us whether anyone returned the projector.

You can verify 81 of those 82 entries from this checkout. One verifier contained a private file path, so we published a [portable copy](gemini/key/verify_keys_portable.py) with a [separate checksum](gemini/key/PORTABLE.sha256).
