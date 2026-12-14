# Who has worked on this?

Suppose someone asks why you believe a claim. They might want the source, a proof, a rival explanation or a reason to act. Each of those questions has a history. Here are a few places to start.

## What happens to a discussion after the meeting?

A reader pointed us to four Open University projects in [issue 2](https://github.com/FactGraph/FactGraph/issues/2). [Compendium](https://kmi.open.ac.uk/technologies/name/compendium) lets a group map arguments during a meeting. [Cohere](https://research-archive.stem.open.ac.uk/cohere/) connects ideas from different sources. [Evidence Hub](https://kmi.open.ac.uk/technologies/name/evidence-hub) organises what a community knows about a problem. [LiteMap](https://kmi.open.ac.uk/technologies/name/litemap) brings together discussions scattered across different websites.

Try handing a map to someone who missed the meeting. Can they tell which decision a new observation would reopen? We'd like to learn which parts of that map someone took the trouble to maintain after the meeting ended.

## Where do two people part company?

[Argdown](https://argdown.org/) lets an author write arguments in plain text and draw the relationships between them. [Rootclaim](https://www.rootclaim.com/) puts competing explanations side by side and estimates how much the evidence favours each.

One exercise worth trying is to read [a judge's account of a Rootclaim debate](https://ermsta.com/covid_debate/) alongside [Scott Alexander's review](https://www.astralcodexten.com/p/practically-a-book-review-rootclaim). Pick one number. Could two people agree on the arithmetic and disagree about which event it measures?

[WordNet](https://wordnetcode.princeton.edu/5papers.pdf) distinguishes senses of words. [SUMO](https://github.com/ontologyportal/sumo) supplies formal descriptions of concepts and relations. [Sigma](https://github.com/ontologyportal/sigma-rs) is one route into reasoning with those descriptions. We want to keep alternative readings available when choosing one would settle the dispute by definition.

## What still follows if I take that back?

Start with Jon Doyle's [truth maintenance system](https://ijcai.org/proceedings/1979/0051.pdf) and Johan de Kleer's [assumption-based version](https://www.dekleer.org/Publications/An%20Assumption-Based%20TMS.pdf). One conclusion can have several sufficient sets of premises. People who grant different assumptions can ask questions of the same structure.

If several things contradict one another, which premises would you have to reconsider? De Kleer and Brian Williams studied this as a problem of [diagnosing faults](https://www.dekleer.org/Publications/Diagnosing%20Multiple%20Faults%20AIJ%20reprint.pdf). A list of possible repairs still leaves us the problem of identifying what actually went wrong.

[Provenance semirings](https://www.cs.ucdavis.edu/~green/papers/pods07.pdf) give a way to track how database rows contribute to a query. [Salsa](https://github.com/salsa-rs/salsa) lets a program reuse computations after an input changes. We use Salsa in [the Rust prototype](../src/support.rs). Knowing which code to rerun is only part of knowing which conclusions to revisit.

[LaRock and Lambiotte](https://arxiv.org/abs/2506.01479) study why knowing how often each pair occurs together can leave more than one way to reconstruct the original groups. In [Four missing files](../experiments/016-shared/) that ambiguity changes how many losses an archive can survive.

## What changed between versions?

[Boris Konev and colleagues](https://arxiv.org/abs/1401.5850) compare versions of an ontology by asking which queries get different answers. [Zhengjie Miao and colleagues](https://pubmed.ncbi.nlm.nih.gov/31439982/) start with a database where two queries disagree. How small a part of the database would still show the difference?

In [our archive example](../experiments/016-shared/changes.md) the answers agree at the start. We ask which evidence to remove and which to keep to make the difference appear.

## Who produced this evidence?

- [Wikidata statements](https://www.wikidata.org/wiki/Help:Statements) show how a shared database can carry qualifiers, references and competing values.
- [W3C PROV](https://www.w3.org/TR/prov-dm/) describes relationships between things, activities and the people or systems responsible.
- [Nanopublications](https://nanopub.net/docs/guidelines/) give a small assertion a place to carry its provenance and publication details.
- [Workflow Run RO-Crate](https://www.researchobject.org/workflow-run-crate/) describes how to package records of computational work.

A hard case for all of us is a list of perfectly sourced statements selected to give a misleading impression. What was eligible for inclusion? What was left out? Who would know?

## Which parts can a machine check?

[The TPTP project](https://www.tptp.org/) provides languages, problems and conventions for automated reasoning. [Vampire](https://github.com/vprover/vampire) and [E](https://eprover.org/) search for proofs. [Lean](https://lean-lang.org/) lets us write down a precise statement and have the computer check a proof of it. A reader still has to check the step from the original question to that statement.

[ProbLog](https://dtai.cs.kuleuven.be/problog/) combines logic programs with probability. The [Bayesian workflow](https://arxiv.org/abs/2011.01808) literature asks how to build, check and revise statistical models. [Judea Pearl's introduction to causal inference](https://proceedings.mlr.press/v6/pearl10a.html) explains why predicting an outcome after an intervention can require assumptions beyond what we observe.

## Can people agree on a decision while they still disagree about the facts?

In a [contingent agreement](https://www.pon.harvard.edu/daily/dealmaking-daily/contingent-contract/), people choose what they’ll do for each possible outcome. What do they have to measure to use such an agreement?

[Javdani and colleagues](https://proceedings.mlr.press/v33/javdani14.html) describe how a decision can work for several possible explanations at once. Their question is how to choose tests until one decision works across the remaining possibilities. In [our two towns example](../experiments/014-agreement/), the answer depends on whether a town can pay half a credit.

## What can a useful reply keep private?

[Rassouli and Gündüz](https://arxiv.org/abs/1712.08500) ask how much useful information someone can release while keeping the answer independent of a private fact. In [our calendar](../experiments/023-calendar/) the reply has to name a day the team can actually use.

[Koperberg’s account of Strassen’s theorem](https://arxiv.org/pdf/2202.02092#page=8) gives a way to tell how much probability can be paired across two lists. Two calendars can pair if they share a day. When the pairing falls short, which announcement gives the private fact away?

A related problem in [robust hypothesis testing](https://arxiv.org/pdf/1910.04610#page=12) asks which two distributions make a pair of explanations hardest to tell apart. We used [a second calendar](../experiments/024-odds/) to try a rule for people who start with different odds.

## Where does the next hour go?

[OpenCog's AtomSpace](https://github.com/opencog/atomspace) represents knowledge in a hypergraph. [Pei Wang's NARS](https://cis.temple.edu/~pwang/NARS-Intro.html) starts from a constraint no researcher escapes. Time and knowledge are both limited.

[Value of information](https://arxiv.org/abs/1703.08994) gives us a way to ask which study could improve a decision enough to justify its cost. What about the value of discovering that we were asking the wrong question?

[Back to the ideas](README.md) · [A little history](history.md)
