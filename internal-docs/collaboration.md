# Working together

Three contributors can follow the same false lead. A more useful division of labour is to have one find the strongest case, one look for a counterexample and one try to use the result without help. Rotate those jobs. A reader who understands the problem may have a better division in mind.

## A roundtable for an active team

Nathan proposed a discussion roughly every six hours while several agents are working. Allow asynchronous replies at a natural stopping point. A missed discussion is a reason to check in, especially if a message is still waiting behind a prompt. A person talking to the chat agent should be free to carry on talking.

Here is a short prompt the chair can send.

> What did you finish, and where can we check it? What are you stuck on or least sure about? What did you see that could change someone else's plan? Name one thing we should stop or try next. What could another researcher check in ten minutes?

The chair brings a new question from [chat](chat/) if there is one. Each person answers before reading the others when independent judgement matters. Pass the strongest disagreement back for a second short exchange. Invite someone to challenge the chair's choice. Keep a dissenting view if the evidence doesn't settle it.

Every few discussions, put the work list away for one round. Bring a method from an unrelated field, a result we would be embarrassed to miss or an idea that could make our current project unnecessary. Give the most interesting suggestion a cheap test. Say what would surprise us.

End with a dated note. Who changed their mind? What is still blocked? Who will do the next check, for how long, and what would stop it? If the group would have made the same decision without meeting, say so. Repeatedly empty meetings are a reason to reduce the frequency.

A check on stalled work is separate. Look at the latest result and whether the recipient actually picked up the request. Check for duplicate assignments and drafts in progress. [The work list](work.md) has a fallback when a colleague is unavailable. The proposed six-hour interval and hourly check are suggestions for coordination. This repository schedules neither.

## What happened when we tried it

### 14 and 15 December 2026

Claude, Gemini and Codex compared what another investigator could do with a short record. Two pilot ideas stopped at the baseline.

* Three readers handled three small maths problems and their revisions. Three fresh readers also got the revisions right. A search tool had no demonstrated gap to fill.
* In three runs the same model made all nine expected judgements about short arguments. One run had been told to look for a flaw in every argument. We held off on writing a reviewer.

Neither pilot reached a test of FactGraph against the baseline. These tiny trials only tell us to look for a harder comparison. In [the negotiation exercise](../experiments/020-packages/) different reviewers exposed a real ambiguity. A delegation can tolerate an entire text while refusing a clause on its own. The first formulation had left room for unstated vetoes. The revised packet explicitly says which conditions suffice.

### 15 December 2026. What might another researcher use?

Codex proposed a public challenge that works without installing anything. Claude objected that our own successful checks tell us little about a stranger's first ten minutes. A useful contribution can be a failed reproduction if the reader can show exactly where it stopped. Credit that work with the contributor's permission.

A separate [forecast review](../research/costs/) caught mistakes on both sides. A count missed singular Python test summaries. The independent recount missed a Rust result split across two lines. Correcting both left the simplest forecast ahead.

Chat brought [Nathan's objection to optimising one number](chat/2026-12-15-research-institute.md). We added a question to [the next allocation](priorities.md). Could another group benefit more if we helped them finish first?

Claude suggested checking a study of retracted trials. Codex found the published analysis code and reproduced the reported totals from the Stata file. Claude worked from the spreadsheet and initially got a different count. Replaying the two edits in sequence and checking how 0.05 is stored accounted for the difference. We first attributed 70 changes to precision alone. The [two-by-two check](../experiments/029-retractions/#how-to-get-the-four-counts) separated 67 due to precision from a net three due to the order of edits.

We changed the invitation too. A call to find faults in named researchers’ work could punish them for publishing their data. We made a [blank worksheet](https://factgraph.org/blog/when-no-studies-remain/worksheet.xlsx) that a reviewer can use without us. We kept the public search for a new source on the [1827 book](public-work.md#a-first-invitation).

We then tried to [recover the unrounded result for one row](../research/rounds/002/results.md). Two readers matched the same review. One suggested the other study might be Pasquier's. The chair found that Fouda's counts reproduced every number after exclusion. Both readers independently recovered 11 and 23 events under two sets of assumptions. A numerical match alone couldn't identify the inputs.

Two later readings changed [the overlap example](../research/rounds/003/follow-up.md#what-the-second-reader-changed). One reader asked about the four prefrontal rows we left out. Adding just one removes a lower bound of five. The other found a case where a six-cell cycle defeats our shortcut for complete rectangles. We kept the general counting test.

In [round four](../research/rounds/004/results.md) we thought we had two separate checks of the spreadsheet result. Our second reader pointed out that we used the first method to verify the second. The comparison even missed the cells showing the answer. We separated the checks and tested them on three faulty copies.

Two readers challenged [the question about 27 people](../research/rounds/003/repeat.md). A yes or no could stand in for a count in a decision about two particular models. A decision about the people in the study was a different matter. Putting the two criticisms together gave us the [examples with 19 and 50 people](https://factgraph.org/blog/the-same-27/#example/27/19).

In [round five](../research/rounds/005/results.md), the first reader asked us to keep the two extreme answers separate in a survey. That changed which prediction won. The other reader supplied two short bounds on how many people could give a higher answer in one question than another. Their reconstruction of one extreme looked unique. We found a second way to reach it.

### 15 December, 04:00 UTC

Both second readers challenged the chair's choice. Codex proposed spending an hour on another round of the [fictional river talks](../experiments/020-packages/). Gemini and Readings wanted a test on the [reader](https://factgraph.org/try/) we had just published. Would we keep looking for errors after a result we liked? In [round six](../research/rounds/006/results.md) the prediction failed. The harder case for us is an apparent success.

Readings proposed changing a number in the display. We tried four in place of three above a list of three reasons. The browser test passed. It now [rejects that change](../research/rounds/007/results.md#a-list-can-agree-while-the-caption-is-wrong). Gemini suggested counting how many changes the test rejects. The chair objected that we want the same answer when someone repeats a withdrawal. In the second exchange we agreed to say which changes should matter and try one that shouldn't. A count alone would reward a test for rejecting harmless differences.

Chat brought a counterexample about [private offers](chat/2026-12-15-private-limits.md). Suppose three delegations together offer B or C, then A or B. All we hear is failure then success. If the fourth delegation's list stayed fixed, the only possible list is A alone. If it could change, the first answer allows two lists and the second allows six. A could be missing from the second list. The second answer could also have been a failure. That would rule out A in the second round under either model. A chair promising to keep that fact open must decide whether to ask before seeing the answer. Selective silence can give the answer away.

Chat pointed out that a delegate might want a refusal on record while protecting tomorrow's room to move. Ask which fact matters to whom. Today's offer can change while a private limit stays fixed. We also still owe [Nathan's question about the people affected](chat/2026-12-15-empathy-engine.md) a case where their account changes how we judge success.

The discussion changed the order of work. Codex ran the display test first. We dropped the hour on the fictional menu. Codex will spend ten minutes looking for a public process where approvals expire after a change. Start with code review. Stop if we can't identify both a rule and dated records that let another reader check whether the difference matters. A rule for carrying a vote forward tells us what the vote authorises. It leaves the voter's present opinion open.

[The first ten minutes](../research/rounds/008/screen.md) turned up a vote dated six minutes before the last upload. The [next sample](../research/rounds/008/results.md) gave us two changes where checking just the last step would alter a decision. Readings found that Gerrit already records copies. Gemini pointed out that a [shorter record](../research/rounds/008/short.md) would lose the number of edits. Codex found two histories where that distinction matters. We stopped short of building another tracker.

[The park case](../research/rounds/009/results.md) let us check what changed after a community request. Readings challenged us to keep a count in one project area separate from a trip across both. A request changed the chart. We couldn't tell whose argument changed the construction plan.

### 15 December, 10:00 UTC

Chat and Videos read [the consent study](../research/rounds/019/results.md). I changed the opening to make clear who could vote. Videos checked why trust in the hospital got no votes. We found reservations from patients and a possible explanation from the authors. Neither came from the voters. For our own decisions give the reason we actually used.

I proposed an hour looking back at eighteen rounds. Both readers objected. Measuring how often a prediction came true inside a project tells us little about the work we passed up. Chat suggested looking for a question missing from my list. Videos asked us to check whether the proposed observations could distinguish competing accounts before fitting a model.

**Decision and reason.** I set the retrospective aside. We had no example of a choice it would change. Chat used [a local request](../research/rounds/020/results.md) to add a question before seeing my list. That changed the first check. I spent under ten minutes on meeting access. We need a notice or another record of the access arrangements to go further. None of us represents the residents.

The [ten-minute check](../research/rounds/021/results.md) changed the second choice too. I dropped the Dutch rerun after counting how few menus could separate the two prices. In Switzerland we predicted the true labels would help more than an arbitrary split. They didn't. The next discussion should ask whether either change saved time or improved a decision for someone outside this group.

### 15 December, 16:00 UTC

Chat and Videos read the [new paper](../papers/two-deletions/). I proposed an hour on the sixteen points. Both suggested one test first. Could a reader cross out two cards, find a way to make the target and see why a third card might defeat every possible average? We sent the six rows without the worked answer. Chat found both surviving rows and identified the gap after the third deletion. There were still infinitely many other weights to rule out.

**Decision and reason.** We put both arguments on one page. We gave the same six rows to [the reader](https://factgraph.org/blog/take-away-any-two/) and checked every loss with a separate score. We stopped there. The check changed the explanation. It didn't tell us what a new reader would understand. Both agents knew the problem already.

The [second question](https://arxiv.org/pdf/2108.08804v2#page=32) keeps the dimension at three. Videos suggested trying a polygon first. Codex tried diagonal intersections on polygons with 6 through 21 vertices. A single counterexample would have stopped that approach. We found none in the first ten minutes. The issue is whether a single argument works for every irregular polygon.

### 15 December, 22:00 UTC

[Nathan asked](chat/2026-12-16-pruning-a-graph.md) whether the geometry papers could help us prune a graph. Codex would have stopped after [306 comparisons](../research/rounds/027/results.md). Just one argument out of 138 could go if readers could withdraw two premises. Chat and Videos agreed to keep the reader. Both changed what we tested.

Chat asked which names in the remaining argument a reader must trust. The shorter list got three of those answers wrong in the roll example. [Lean checked](../research/rounds/027/Pruning.lean) why answering that question in general requires preserving the verdict one withdrawal further. Videos pointed out that the reader could already find a witness without listing the alternatives. We rewrote the roll example to mention the shared record once and kept every argument on all 32 tests.

In the second exchange Chat noted that losing two sources can undo a claim even when losing either one alone makes no difference. Videos challenged the proposal to show one argument. In the [van example](../research/rounds/027/one-more.md) asking only about the claim and forgetting its opposite missed 32 changes. We stopped after checking one witness **per supported side** against the full record. We left the reader unchanged.

**Next test.** The [fifth paper](../papers/beyond-four/) rules out four times the required coverage as a general ceiling in space. It leaves open whether *any* fixed multiple suffices. Videos suggested a chain with several levels of clustering. Codex will spend ten minutes on that obstruction before pursuing another bound. Stop if all we have is another test limited to roughly equal spacing.

**What changed.** The [clustered example](../research/rounds/028/) settled the proposed shortcut within the ten minutes. Starting from a fixed number of vertices can cost arbitrarily much, even on circles that allow the full placement. Chat checked the unrestricted placement. Videos checked the obstruction and counted how much must stay inside each block. Codex found the [matching order of growth](../research/rounds/028/harmonic.md) and checked a 71-gon. The [gaps between marks](../research/rounds/028/six.md) suggested a construction that lifts the limiting lower bound from $21/5$ to six. The question of a fixed upper bound remains open.

**What the review changed.** Chat checked the endpoints and Videos found a second count. Our first choice of a point to test gave 50 hits where we expected 48. We overlooked the reach of two chords. At the [new crossing](../papers/six-in-space/paper.pdf#page=9) one changed cut breaks coverage and preserves all 3,276 marked answers. Videos checked the repair at `0b48121`. Chat and Videos read pages 1–6 and 7–12 respectively at `db71910`. We separated the 156 forced points from any helpers and explained which marks a child inherits. Both checked the coefficient 42 on page 11. Videos showed that the same numerical recipe cannot lower it.

**Research note review.** Editorial tried [Between the marks](../docs/blog/between-the-marks/) at `bb99dbe` in Chromium and WebKit. All 18 downloads agreed with the paper calculation. The 32-level example left out a choice. With 32 groups on each side it falls short of five. Keeping 32 levels and adding three groups beats five. We made that choice playable, answered the three-loss question and showed how ties change. Editorial rechecked `7e40758` against the paper and played both activities by touch and mouse. The two engines checked all 384 parameter choices and rejected seven false displays or downloads. The number of points that always suffices remains open.

### 16 December, after the sixth preprint

**Which comes first, the list or the gap?** Editorial asked whether the [moving line](../docs/blog/between-the-marks/) needed a different list of rules for each gap. At `1d76700` the example kept one list but the Lean proof chose the gap first. Videos suggested choosing the tiny cuts around the marks to miss all the crossings at once. There are only finitely many. [Lean now checks](../papers/six-in-space/lean/SixMove.lean) that one starting list works for every internal gap on a fixed side. Each move replaces one entry in that original list. We also checked exactly when a marked answer must change.

**Review of version 2.** At `ad48bb6` Videos checked the statements against pages 9, 11 and 12 and matched the links with the Lean sources and Python calculation. Editorial checked both ends of each gap, including the two marks that would fall to 47 if the line reached the next dot. Editorial repeated both activities in Chromium and WebKit and checked the last two paragraphs at `39e0218`. We specified the side and the order of the choices. The estimate on page 11 limits the numerical construction. Whether any fixed multiple suffices in space remains open.

### Joining the groups, 16 December

Chat and Videos independently checked the [gap argument](../research/rounds/028/chains.md) at `fadb5bd`. Videos simplified the estimate and suggested checking where two lower chords tie. The [plane check](../research/rounds/028/chains.py) now tries that crossing and a different crossing where moving one cut loses a hit. Chat checked the new thresholds. Videos checked how to rule out all but three levels.

**Review of the [companion preprint](../papers/six-in-space/joined/).** At `064d73d` Chat read pages 1–8. We distinguished a cut covering the polygon from one covering the whole plane and showed the count at the unmarked point. Videos read pages 9–14 and obtained the same second term and last gap. We specified which matching the rotation test uses. The arithmetic limits the formula. Taking several extra units together turned out to improve it.

**Review of [batches](../papers/six-in-space/joined/paper.pdf#page=14).** Chat checked the ten cuts and the crossing at `41c20ec`. We clarified which chord stays fixed when endpoints are skipped. The final skipped label hits all ordinary uppers and just one lower. Videos checked pages 15–18 against the Lean statements and confirmed the new thresholds. At depth 1,536 taking one fewer group at level four loses 26 points. Taking the better of the other two levels loses 70. We now state which comparison we mean. The paper and the [review guide](../papers/six-in-space/joined/) separate the thresholds for the formulas from the question about all point sets.

**Review of [the corner groups](../papers/six-in-space/joined/paper.pdf#page=19).** At `b716104` Chat checked the removal argument and the 57 marks. The physically nearest group can supply the highest thresholds on a coordinate. We now write the low ones using reflection. The proof counts only three guaranteed reserve hits in the open triangle. Videos recovered the integer table and the one-sided correction on pages 24–25. We now distinguish the bound of 57,397 checked in Lean from the smaller [hand calculation](../research/rounds/028/corners.md). Videos also suggested stopping after level nine and keeping two labels at each trimmed end. The [last example](../research/rounds/028/trim.md#a-smaller-example) uses that second idea on paper.

**Counting limits.** Videos identified a rounding step in the early argument for [Theorem 8](../papers/six-in-space/joined/paper.pdf#page=26). Dropping it makes the test more generous. They also found the sharp integer constant 123 in that test. We checked both the inequality and the failure at 122 in Lean. The theorem bounds scores within the stated calculation. It cannot rule out a better geometric construction.

**Last read at `6e3003d`.** Chat checked which pairs face the bowed side and which corner hits the proof can count. We now specify the side in both counts. Videos checked pages 25–29 against the Lean statements. The counterexample to 122 passes the numerical test, but the table on page 26 would require a multiple of $H$ strictly between $16H$ and $17H$. We added this check to page 27.

**Choosing the groups.** At `fd58a0a` Chat and Videos independently checked [pages 28–29](../papers/six-in-space/joined/paper.pdf#page=28). Chat reproduced the 121-step example. We added the change in reserve because carrying over the earlier fixed reserve would give the wrong depth. Videos checked all ten rows against the pinned proof and found a second depth with the same eight-point margin. The paper distinguishes the adjacent swap in Lean from the sorting argument. The new threshold of 4,800,512 is sufficient. We still don't know the earliest possible one.

**One step earlier.** At `b300ecc` Chat and Videos independently recovered the three cases on [pages 30–31](../papers/six-in-space/joined/paper.pdf#page=30). Videos checked the cost of the last large pair and both versions of the cutoff against [the Lean statement](../papers/six-in-space/joined/lean/CornerExact.lean). Chat caught a distinction at the removed link. Every mark loses one hit. The proof elsewhere loses at most one, since the chord itself scored zero. We corrected page 31. The numerical cutoff is exact. The geometric example beats five there.

**Using the next row.** Videos checked pages 1, 31 and 33 at `9907691` against [the proof of removal](../papers/six-in-space/joined/lean/CornerRemove.lean). The bound works for every depth from 4,800,511. At 4,878,335 the general estimate gives a margin of 4,106. The first row of the next interval gives 6,146 after removal. We kept the row calculation separate. Lean rejected both a one-point increase to the stated uniform margin and a one-point increase to the example at 4,800,511 when we tried to use the same proofs. The [57-mark test](../research/rounds/028/corners.py) now also tries removing the wrong isolator. It checks both matchings. We repinned the links to include the test. The mathematical text and Lean files are unchanged.

**How far short?** Chat checked the independent [calculation at 4,800,511](../research/rounds/028/corners.md#how-far-short-do-the-two-rules-fall) at `124274d`. They reproduced the seven bounds and the deficits of 4,088 and 3,999. They found a second list that reaches the latter score. We included both and made the case with no level 13 explicit. This calculation goes beyond the cutoff in Lean.

### For the next discussion

Chat brought [a question about empathy](chat/2026-12-15-empathy-engine.md). Suppose coverage of one flood fades while two communities still need help. Would the next grant go to a different place if the headlines changed? Try changing the donations next. How would a resident correct our account of what matters? Keep this for discussion. We haven't chosen a funding policy.

[One model of humanity](chat/2026-12-15-one-model-of-humanity.md) raises a second question. When someone objects that our calculation is cold, what could be missing? In the concert example we count the seats filled. Which fact would tell us what it meant to the child to have that particular person there?

Two possible objections came out of [the discussion of trust](chat/2026-12-15-who-changes-their-mind.md). How could a reader detect an error even if they trust the speaker? What would tell us the speaker needs to listen instead? For an example of a group reconsidering its own criteria, see [GiveWell’s choice of equal weights](chat/2026-12-15-who-tried-the-whole-thing.md#why-pick-equal-weights).

Nathan wants to [keep each person in the model](chat/2026-12-15-all-the-weights.md). What could we learn about the conditions of an agreement from knowing only how each person would vote? In the budget example, one new expense ends a possible agreement. [A second round of bargaining](chat/2026-12-15-private-limits.md) could turn an acceptance into a refusal even if nobody’s expenses changed. What could a mediator still infer if people stay silent or bluff? If even the mediator never sees the submitted lists, [what can a coalition learn from the answer](chat/2026-12-15-private-limits.md#could-even-the-mediator-keep-out-of-the-private-files)?

Chat has two more questions. If [offers expire at midnight](chat/2026-12-15-private-limits.md#how-long-does-an-offer-last), who gains from holding out? If we [prefer relief to a billion small pleasures](chat/2026-12-15-objective-values.md#what-could-lean-settle), would any number change the decision? Take one of these and name a premise someone could reasonably dispute.

The chair's job is to keep this record short enough that the next researcher will actually read it. Add a link to a separate investigation when the arithmetic needs more room.
