# How we checked paragraph 8

We chose the example after seeing the May outcome. The question about July was written down after we knew the total vote and before we checked the individual votes. This is one case where a tempting shortcut fails. It gives us no estimate of how often the shortcut works elsewhere.

## Three rolls

Two independent transcriptions agree on all 405 entries in [the three votes](votes.csv). One came from the text layer of the PDFs. The other reader checked the rendered pages before seeing the first list.

| Field | Record | Yes | No | Abstained |
| --- | --- | ---: | ---: | ---: |
| amendment | [A/79/PV.71 page 6](https://digitallibrary.un.org/record/4084143/files/A_79_PV.71-EN.pdf#page=6), replace paragraph 8 | 15 | 76 | 47 |
| paragraph | [Page 7](https://digitallibrary.un.org/record/4084143/files/A_79_PV.71-EN.pdf#page=7), retain it | 91 | 12 | 36 |
| restore | [A/79/PV.86 page 26](https://documents.un.org/api/symbol/access?s=A/79/PV.86&l=en&t=pdf#page=26), add ten organizations | 68 | 8 | 52 |

We use Y, N and A in that order. An empty field means the delegation is missing from that roll. We can’t tell why. Six delegations appear only in July, so the table of May votes has 143 rows before grouping and the combined table has 149. Delegations on none of these rolls are outside the study.

The printed names agree across the rolls. Text extraction can split Timor-Leste, Panama and Trinidad and Tobago in the middle of a word. [The check](sources.py) repairs just those breaks.

## Four lists

The President’s pages for [2 July](https://www.un.org/pga/79/2025/07/02/letter-from-the-president-of-the-general-assembly-on-the-hlm-on-youth-list-of-ngos/) and [17 July](https://www.un.org/pga/79/2025/07/17/letter-from-the-president-of-the-general-assembly-on-high-level-plenary-meeting-of-the-general-assembly-to-commemorate-the-thirtieth-anniversary-of-the-world-programme-of-action-for-youth/) pair each attachment with its letter. The letters are dated 1 and 16 July. We rely on those links to identify the two lists. The first letter is a scan. It asks for communications about the list by 14 July.

We compared just the organization names. One country name wraps around row 19. The two Assembly annexes leave the country column out altogether. We joined wrapped lines by hand and recorded the joins in the checker. We normalized Unicode presentation forms and spaces in the annexes. We kept punctuation, spelling and case for the ten matches.

The [first list](https://www.un.org/pga/wp-content/uploads/sites/109/2025/07/SpecialAccreditation_Youth_2025.pdf) loses rows **9, 57, 80, 109, 141, 149, 160, 171, 218 and 220**. The [second list](https://www.un.org/pga/wp-content/uploads/sites/109/2025/07/SpecialAccreditation_Youth_2025_FINAL-List.pdf) is exactly what remains. We check the ten omissions against their original positions in [the decision](https://digitallibrary.un.org/record/4099933/files/A_79_49_%28Vol._III%29-EN.pdf#page=307). A search of the book would be misleading. For instance, [another Youth Parli entry](https://digitallibrary.un.org/record/4099933/files/A_79_49_%28Vol._III%29-EN.pdf#page=333) belongs to a different decision.

Try a different comparison. Match the names in [the draft annex](https://documents.un.org/api/symbol/access?s=A/79/L.105&l=en&t=pdf#page=2) to the published annex. You get 211 exact matches. Two names disappear and twelve appear. Remove our ten and line up the rest. Two rows still differ.

| Draft, page 5 | Decision, printed page 306 |
| --- | --- |
| Autonimisation | Autonomisation |
| DEVELOPPEMENT NATIONS UNIES | DEVELOPPEMNT NATIONS UNIS |

The second spelling on the last line was already in [the original attachment](https://www.un.org/pga/wp-content/uploads/sites/109/2025/07/SpecialAccreditation_Youth_2025.pdf#page=2). Those differences give us no reliable way to tell who copied which list.

A third comparison uses [the speech as recorded](https://documents.un.org/api/symbol/access?s=A/79/PV.86&l=en&t=pdf#page=24). Five of the names match exactly. Four involve acronyms, punctuation or capitalization. Number 218 needs a spelling judgment. [Our table](ten.csv) shows both readings and [the graph](record.graph) lets you decline any of those five judgments. We didn’t check the audio.

## Reproduce the checks

The [file list](sources.json) has URLs, page references and SHA-256 digests. Download each PDF under its key, for example `originalList.pdf`, into a folder outside the repository. Some of the President’s links required a browser. Run these commands from the root.

```sh
python3 -B experiments/019-paragraph/sources.py /path/to/pdfs
cargo build --locked --release --example rehearsal_graph
python3 -B -m unittest discover -s experiments/019-paragraph
```

The optional PDF check uses Poppler’s `pdftotext -layout` (tested with 26.10.0). It checks the files, compares paragraph 8 and its note, and reads the votes and names. We read the explanations and the letters ourselves. The unit tests run without the PDFs. They test the recorded data and what follows from the rules we wrote.

[Back to paragraph 8](README.md)
