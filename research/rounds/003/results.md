# Where did the response occur?

**[Outcome](README.md) · Limit.** Imagine two experiments in which everyone gives the same answers. In one, a candidate response to faces appears in the back of the brain. In the other, it appears there and in prefrontal cortex. Under the published rule those maps differ. Even perfect knowledge of the order of people's reports would leave both maps possible.

## What the investigators measured

[The protocol](protocol.md) asks where to look for neural correlates of consciousness. Global neuronal workspace theory predicts prefrontal involvement after accounting for the task. An auxiliary prediction of integrated information theory places the correlates mainly in posterior regions. The two predictions overlap. The investigators themselves describe this broad test as exploratory in [section 8 of their supplement, pages 100 and 101](https://pmc-oa-opendata.s3.amazonaws.com/PMC12137136.1/41586_2025_8888_MOESM1_ESM.pdf#page=101).

Here's one part we can check. A face on the screen can belong to a category the participant is watching for without being the target. The same face can also appear in a block where faces are irrelevant. Compare the fMRI signal in each condition with a blank screen. Look for a voxel, a small volume in the scan, that passes both tests in the same direction. Both increases and decreases count. The [exclusions for task goals and relevance](https://github.com/Cogitate-consortium/cogitate-msp1/blob/e60764df21ab63d39ffa726a0dd38c2b6f1e3e9a/coglib/fmri/putative_ncc/03_putative_ncc_analysis_on_FEAT_copes_subject_level.py#L82-L141) require evidence that the response to irrelevant stimuli is equivalent to baseline. The investigators used a Bayes factor above 3 for this step. A voxel can respond to both the task and perceptual content and still count.

The [published methods](https://doi.org/10.1038/s41586-025-08888-1) call this a putative neural correlate. The signal could be a precursor to seeing a face. The study also tested whether a classifier can tell stimuli apart. The example below only concerns the location calculation in [Experiment 1, analysis 4](https://journals.plos.org/plosone/article?id=10.1371/journal.pone.0268577).

## Two possible inputs

Take the maps *after* statistical testing. Keep participants, stimuli, task instructions, behavioural responses and exclusions fixed. For this example alone assume no decreases. The [participant results](https://pmc-oa-opendata.s3.amazonaws.com/PMC12137136.1/41586_2025_8888_MOESM1_ESM.pdf#page=110) include many prefrontal decreases. Use one surviving posterior cluster and allow a second cluster in the superior frontal gyrus. A pair of plus signs means an increase passed both comparisons with the blank screen. A pair of dots means neither did.

| Map | Occipital pole | Superior frontal gyrus | Candidate regions for faces |
| --- | --- | --- | --- |
| A | + + | · · | Occipital pole |
| B | + + | + + | Occipital pole and superior frontal gyrus |

Now give the observer *more* information. Imagine we even know a participant's ranks for the vividness of faces, objects, letters and false fonts. Take 4, 3, 2, 1 in each experiment. A strictly increasing response rule could give 4, 3, 2, 1. A rule with just two bins could give 2, 2, 1, 1. On either rule, the reports agree between the experiments. Neither ranking enters the calculation above. Changing the labels on those ranks while keeping the maps fixed leaves the same candidate regions.

The ranks are invented. The study did have a use for an ordered report. In a [separate control, section 3](https://pmc-oa-opendata.s3.amazonaws.com/PMC12137136.1/41586_2025_8888_MOESM1_ESM.pdf#page=27), 39 people took part in a surprise memory test. After an old or new judgement they rated their confidence from 1 to 5. [Recognition differed](https://pmc-oa-opendata.s3.amazonaws.com/PMC12137136.1/41586_2025_8888_MOESM1_ESM.pdf#page=28) by category. Participants remembered faces and false fonts better when they had been relevant to the task. The memory results bear on whether people perceived the stimuli. They don't tell us where a particular fMRI signal passed both tests.

## What would change the decision

Stop trying to settle **this contrast** by fitting a report scale. To use an ordering test we would need each theory to commit to a ranking of the same quantity across conditions. We would also need an argument for a stable link to what people report. [Bamber's state-trace analysis](https://doi.org/10.1016/0022-2496(79)90016-6) is relevant background for such a test. We haven't established that either theory requires those commitments.

A different question came out of reading [Supplementary Table 23](https://pmc-oa-opendata.s3.amazonaws.com/PMC12137136.1/41586_2025_8888_MOESM1_ESM.pdf#page=110). If each stimulus category produced a response in over 10% of participants in a region, how many of the **same** people responded to all four? The table gives a count for each category. [We checked the overlaps](follow-up.md) without assuming independence. We chose this question after seeing the results. The protocol allows a response within any category. It has no requirement that all four responses occur in a single region.

We recorded the limit after 9 minutes 35 seconds of the 16 minutes reserved for source reading and the argument. The second reader was unavailable during that attempt. [A later review](follow-up.md#what-the-second-reader-changed) led us to spell out the exclusion criterion and to examine both signs. Writing and verification are separate. We used the published protocol, paper and supplement. We didn't analyse individual scans or score a winner between the theories.
