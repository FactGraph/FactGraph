# Could a country still send in evidence?

Suppose a government has measured how a climate policy affected jobs and household income. At COP31 the Parties couldn't agree on a proposal that invited information of this kind. Did the government miss its chance to contribute to the next global stocktake, the review of progress under the Paris Agreement?

**The general call already covers the subject.** [Question 26, page 4](https://unfccc.int/sites/default/files/resource/GST2_ICP%20guiding%20questions_SB%20Chairs.pdf#page=4) asks for evidence on the effects of climate policies and how it has informed policy design. The chairs [published the questions on 17 July 2026](https://unfccc.int/documents/659830). They [issued a call for submissions on 20 July](https://unfccc.int/topics/global-stocktake). The [notice](https://unfccc.int/topics/global-stocktake/about-the-global-stocktake/the-second-global-stocktake) invites contributions through its portal by **28 February 2027** for consideration at the June dialogue. That date also appears in the proposal that failed.

Answering question 26 gives a country a way to offer evidence. We can't infer that the secretariat will forward a particular paper under the failed proposal or that the dialogue will use it.

## What was already in place?

In [decision 19/CMA.1, paragraph 6(b)(i)](https://documents.un.org/api/symbol/access?l=en&s=FCCC%2FPA%2FCMA%2F2018%2F3%2FAdd.2&t=pdf#page=54), the Parties allowed the stocktake to consider efforts to address the social and economic effects of climate policies where appropriate. The texts call those policies *response measures*.

[Paragraph 19](https://documents.un.org/api/symbol/access?l=en&s=FCCC%2FPA%2FCMA%2F2018%2F3%2FAdd.2&t=pdf#page=55) asks the chairs to call for inputs. [Paragraph 37(d) and (g)](https://documents.un.org/api/symbol/access?l=en&s=FCCC%2FPA%2FCMA%2F2018%2F3%2FAdd.2&t=pdf#page=58) list reports from relevant bodies and voluntary submissions from Parties. The topic list in [paragraph 36](https://documents.un.org/api/symbol/access?l=en&s=FCCC%2FPA%2FCMA%2F2018%2F3%2FAdd.2&t=pdf#page=57) doesn't give response measures their own entry. Paragraph 38 leaves room for other topics and sources. The 2018 decision alone doesn't tell us whether the chairs asked for evidence on this subject in 2026. For that we use question 26.

[Paragraph 24 and footnote 2](https://documents.un.org/api/symbol/access?l=en&s=FCCC%2FPA%2FCMA%2F2018%2F3%2FAdd.2&t=pdf#page=55) already invite relevant bodies to prepare synthesis reports. The footnote names the forum on response measures. Look for who would write each report and by when.

## What the drafts proposed

The [19 November draft, pages 3 and 4](https://docs.unfccc.int/documents/10000373/files/en/RM_DT_cop313.pdf#page=3) offers four alternatives for a passage on the stocktake. The [21 November proposal, pages 3 and 4](https://docs.unfccc.int/documents/10000405/files/en/RM_DT_cop314.pdf#page=3) has one version. The table follows the invitations to Parties and the proposed work of the Katowice Committee on Impacts (KCI). All dates are in 2027.

| Text | Party views via the portal | Secretariat's proposed task on those views | KCI synthesis report |
| --- | --- | --- | --- |
| Option 1, 12ter and 12novies | By 31 January | Prepare a synthesis | Prepare by 28 February. Cover the full work and include economic indicators. |
| Option 2, 13 and 14 | By 28 February | Submit the views to the stocktake | Submit by 28 February. Cover relevant work. |
| Option 3, 12bis | By 28 February | Submit the views to the stocktake | No request here |
| Option 4 | No text | No request here | No request here |
| 21 November, 15 and 16 | By 28 February | Forward the views to the stocktake | Prepare by 28 February. Cover relevant work. |

Did work on a report depend on this proposal? [The committee’s report of 9 November, paragraph 22](https://documents.un.org/api/symbol/access?s=FCCC/SB/2026/10&l=en&t=pdf#page=6), says it had already begun preparing a synthesis for this stocktake. It gives no 28 February deadline for that work. We don’t know whether the report would have matched the scope of paragraph 16 in the later proposal.

No request in a passage leaves open what another decision permits. Both texts make the secretariat’s work conditional on funding (paragraphs 18 and 20 respectively).

Set aside Option 4. No complete paragraph on Party views spans the other three. But the **same 16 words** describe what Parties would write about in all three options and in the later proposal. The wording echoes paragraph 6(b)(i) of the 2018 decision. We can't count this as four independent endorsements. A team could prepare one paper on that subject by 31 January and be ready for any of the four invitations. That calculation only compares dates. The separate call for lessons from case studies in paragraph 13 of the later proposal asks a different question.

Other changes survive a comparison at the level of individual words. The 21 November text drops the reference to IPCC science in paragraph 5 of the draft. In paragraph 12 the writers change *may serve* in Option 2 to *serve*. They also change the main verb from *decide* to *affirm*. We haven't ranked the effect of those two edits.

The [Earth Negotiations Bulletin, page 20](https://enb.iisd.org/sites/default/files/2026-11/enb12912e.pdf#page=20) reports objections about the process and the missing science language. It says the meeting reached no agreement and sent the matter on for further consideration. A delegation could object on either ground and still welcome evidence about jobs. We don't know how every delegation would answer that narrower question.

## Two references no single option can satisfy

Keep one option at a time in the 19 November draft. Leave the numbers as printed.

* [Paragraph 9](https://docs.unfccc.int/documents/10000373/files/en/RM_DT_cop313.pdf#page=2) points to 13 for recommendations. Only Option 2 has a paragraph 13. It invites Party views. The recommendations appear at 16.
* [Paragraph 17](https://docs.unfccc.int/documents/10000373/files/en/RM_DT_cop313.pdf#page=4) points to 12ter for the cost of the secretariat's work. Only Option 1 has a 12ter.

Even a check that ignores meaning and asks only whether both targets exist fails for every option. The [later proposal](https://docs.unfccc.int/documents/10000405/files/en/RM_DT_cop314.pdf#page=3) points from 9 to 18 for the recommendations and from 19 to 15 and 16 for the secretariat's work.

## Take away a source

From the repository root, run the following commands.

```sh
cargo build --locked --release --example rehearsal_graph
dir=experiments/018-antalya/response
python3 -B "$dir/check.py" --verify-rust
target/release/examples/rehearsal_graph "$dir/options.graph" --without 'GST2 call'
python3 -B -m unittest discover -s "$dir"
```

The [graph](options.graph) starts with all four alternatives under consideration. Inclusion and omission can both have support when they refer to different options. Use `--without 'keep Option 4 (No text)'` to set one aside. The [checker](check.py) counts a feature as common if some remaining option includes it and none omits it. It tests six features of this passage. Keeping no options gives no answer.

Withhold the general call. The topic still fits, but the graph loses the date for the June dialogue. Withhold the July questions instead. We can still show that the stocktake may consider these effects. We lose the evidence that the chairs asked about them. Withhold the closing report instead. The general call stands and adoption goes back to Open. The [tests](test_response.py) compare all 24 claims across 16 option sets and 128 combinations of six sources and one assumption. The graph starts from our readings. Withdrawing a reading leaves the underlying decision in place. The chairs wrote the questions under [paragraph 7 of that decision](https://documents.un.org/api/symbol/access?l=en&s=FCCC%2FPA%2FCMA%2F2018%2F3%2FAdd.2&t=pdf#page=54). These documents have a shared history. The graph can't tell whether the portal accepted a file.

To check the two linked draft PDFs, save them as `rm19.pdf` and `rm21.pdf`. With Poppler's `pdftotext` installed, run `python3 -B "$dir/drafts.py" /path/to/pdfs`. [The script](drafts.py) checks the file hashes, references, shared subject and proposed dates. It doesn't check the other sources. The committee’s progress report gives background and is outside the graph. We read the questions and the call on 15 December 2026 in New Zealand.
