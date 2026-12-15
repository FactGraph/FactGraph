# What did Leibniz want to calculate?

Take two prime numbers. Let 2 stand for *animal* and 3 for *rational*. Suppose we define a human as a rational animal. Write 6 for *human*.

Is every human an animal? Divide 6 by 2. There's no remainder.

[Leibniz tried this kind of arithmetic in 1679](https://iep.utm.edu/leib-log/). The example is small enough to see exactly where the hard work went. Somebody had to decide what “human” meant before the calculation began.

He wanted [a language for expressing ideas and a way of calculating with them](https://plato.stanford.edu/entries/leibniz-mind/). Two people in a dispute might sometimes settle it the way they checked a sum.

## What happened to the idea?

Much of Leibniz's work on logic remained unpublished for generations. The history includes rediscovery as well as influence. [The Stanford Encyclopedia traces the connections](https://plato.stanford.edu/entries/leibniz-logic-influence/) between his manuscripts and later logicians.

George Boole developed an algebra of logic independently. His 1854 book [*An Investigation of the Laws of Thought*](https://wellcomecollection.org/works/e3xyy2tg) treated both logic and probability. [Gottlob Frege](https://plato.stanford.edu/entries/frege/) developed a language in which you could distinguish “each astronomer saw a planet” from “there's one planet every astronomer saw.”

Three results in the twentieth century help pin down what a machine could do.

- [Gödel's completeness theorem](https://plato.stanford.edu/entries/goedel/) says that every logically valid first-order sentence has a formal proof. A systematic search will eventually find one.
- [His incompleteness theorems](https://plato.stanford.edu/entries/goedel-incompleteness/) concern a different question. In any consistent, effectively axiomatized theory strong enough to express the requisite arithmetic, some sentences can neither be proved nor disproved in that theory.
- [Church and Turing](https://plato.stanford.edu/entries/church-turing/decision-problem.html) showed that no algorithm can always finish and correctly decide the validity of every first-order sentence. If our proof search is still running, we can't in general tell whether to give it another minute.

## A machine reads Gödel

In a manuscript on necessary existence, Gödel defined what it meant for a property to be an *essence*. His definition and a later one differ by just a few words. Dana Scott's version required that the individual actually possess the property in question.

Why would those few words matter? Consider an impossible property. Anything follows from a contradiction. Without that extra condition, a property that nothing could possess could pass the test for being an essence.

[Researchers using automated reasoning found a contradiction](https://ijcai.org/proceedings/2016/0137.pdf) in a formalization of Gödel's version. They traced it to the difference between the two definitions.

That's one reason the old idea still interests us. Even when a calculation can't settle an argument, it can show us where to look.

## Who gets to challenge a calculation?

Leibniz also had a test for the person writing up a dispute. Could readers tell which side the writer was on? His [*On Controversies*](https://www.leibniz-translations.com/controversies) sets out what a fair account might look like.

In 2012 the authors of [*Towards a global participatory platform*](https://link.springer.com/article/10.1140/epjst/e2012-01690-3) proposed giving the people affected by models a place to dispute the conclusions. They also wanted to apply their methods to their own project. We are [trying that second idea](../research/project/).

[Our notebook](../internal-docs/chat/2026-12-15-who-tried-the-whole-thing.md) traces other parts of the proposal to work on emotion, social models and research institutions.

[Back to the ideas](README.md) · [Related work](prior-art.md)
