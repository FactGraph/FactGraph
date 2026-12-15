# How to check the two votes

From the repository root, with Python 3.10 or later, run

```sh
python3 -B research/rounds/019/panels.py
python3 -B -m unittest discover -s research/rounds/019
```

## What we copied

[outcomes.csv](outcomes.csv) adapts Tables 5, 6, 9 and 10 of L. J. Convie, J. M. Clements, S. McCain, J. Campbell, S. J. Kirk and M. Clarke, [Development of a core outcome set for informed consent for therapy](https://doi.org/10.1186/s12910-022-00820-w), BMC Medical Ethics 23, 79 (2022), [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). The short labels, transcriptions and counterfactual rules are ours. We follow the table order. Printed page numbers below are one less than the page number in the [university copy](https://pureadmin.qub.ac.uk/ws/portalfiles/portal/546519346/s12910-022-00820-w.pdf).

* [p. 9](https://pureadmin.qub.ac.uk/ws/portalfiles/portal/546519346/s12910-022-00820-w.pdf#page=10). In Table 5 read green and orange for round two. Blue is round one alone. Red marks the three-group exception. The four letters are patients (P), clinicians (C), consent researchers or bioethicists (R) and lawyers (L). `pool` gives the overall result before the exception. The shared language label near the bottom spans two strips of colour. Count it once. We checked all 200 entries of the transcription against the rendered background colours at two places per cell.
* [p. 10](https://pureadmin.qub.ac.uk/ws/portalfiles/portal/546519346/s12910-022-00820-w.pdf#page=11). The two counts and percentages in Table 6 apply only to the eleven shortlisted outcomes. Blanks mean unavailable. Table 5 gives classifications for all 40, so we can replay the selection from those decisions. The group counts themselves are missing.
* [pp. 11–12](https://pureadmin.qub.ac.uk/ws/portalfiles/portal/546519346/s12910-022-00820-w.pdf#page=12). The last three columns give yes votes from Table 9 and membership in Table 10. A blank vote differs from a zero. Six outcomes were endorsed directly. The others that made the shortlist needed nine of sixteen votes. The five tests include changing the single yes on communication in the first meeting to zero. The reader must then reject the recorded final set. Swapping the two vote columns preserves every pooled result.

## Which rule?

The [protocol](https://doi.org/10.1186/s13063-018-2986-8) gives 70% high and less than 15% low. It describes further discussion for unresolved items and an opportunity to revisit the others. We didn't find the three-group exception or a numerical rule for combining the two meetings there. We apply the rules described in the published study. We make no claim about when each decision was taken.

Page 7 of the paper includes equality at both 70% high and 15% low. The caption on p. 10 excludes equality at both. The two readings give the same possible patient counts on all eleven rows under the assumptions below. We can't check unreported numerical scores from the other rows.

## What the aggregates permit

For each Table 6 entry, take the [125 complete and three partial second-round replies](https://pureadmin.qub.ac.uk/ws/portalfiles/portal/546519346/s12910-022-00820-w.pdf#page=9). Assume that each complete reply includes a score for the item and that the displayed percentages round to the precision shown. Try totals from 125 through 128. Accept a total if both percentages match. Each row has a unique solution. Three require 126 and the rest 125.

For that item, try every allocation of additional respondents to the four groups. For each group, list all pairs of counts of high and low ratings that fit its size and classification. The rest are middle scores. Add the possible pairs across the three professional groups and subtract from the overall counts. Keep the remainders that fit the patient classification. [panels.py](panels.py) does this separately for each measure. It makes no claim about who voted or whether the same people gave high ratings across items.

## Can we tell how the clinicians voted?

Condition on Tables 8 and 9 being accurate. Assume one ballot per voter, drawn from the listed participants. Of eight voters in the first meeting, six would then be clinicians. In the second that count could be five or six. With `c` clinicians and `y` yes votes among eight voters, clinician yes votes can range from `max(0, y + c − 8)` through `min(c, y)`. Both endpoints and every intermediate integer follow by allocating the remaining yes votes to the other voters. Add the two ranges.

| Measure | If 11 clinicians voted | If 12 clinicians voted |
| --- | ---: | ---: |
| More information | 4–8 | 4–8 |
| Confidence | 5–9 | 6–9 |
| Communication | 5–6 | 6–7 |
| Hospital trust | 0 | 0 |
| Enough time | 7–9 | 8–10 |

Our two [predictions](choice.md) hold in this model. A clinician majority for time follows. For communication it remains open. Neither result identifies a motive or substitutes for asking patients.
