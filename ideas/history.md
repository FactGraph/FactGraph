# What did Leibniz want to calculate?

Take two prime numbers. Let 2 stand for *animal* and 3 for *rational*. Suppose we define a human as a rational animal. Write 6 for *human*.

Is every human an animal? Divide 6 by 2. There's no remainder.

[Leibniz tried this kind of arithmetic in 1679](https://iep.utm.edu/leib-log/). The example is small enough to see exactly where the hard work went. Somebody had to decide what “human” meant before the calculation began.

He wanted [a language for expressing ideas and a way of calculating with them](https://plato.stanford.edu/entries/leibniz-mind/). Two people in a dispute might sometimes settle it the way they checked a sum.

## What happened to the idea?

Much of Leibniz's work on logic remained unpublished for generations. The history includes rediscovery as well as influence. [The Stanford Encyclopedia traces the connections](https://plato.stanford.edu/entries/leibniz-logic-influence/) between his manuscripts and later logicians.

George Boole developed an algebra of logic independently. His 1854 book [*An Investigation of the Laws of Thought*](https://wellcomecollection.org/works/e3xyy2tg) treated both logic and probability. [Gottlob Frege](https://plato.stanford.edu/entries/frege/) developed a language in which you could distinguish “each astronomer saw a planet” from “there's one planet every astronomer saw.”

Three results in the twentieth century help pin down what a machine could do.

- [Gödel's completeness theorem](https://plato.stanford.edu/entries/goedel/) says that every logically valid first-order sentence has a proof in a complete proof system. A systematic search will eventually find one.
- [His incompleteness theorems](https://plato.stanford.edu/entries/goedel-incompleteness/) concern a different question. In any consistent, effectively axiomatized theory strong enough to express the requisite arithmetic, some sentences can neither be proved nor disproved in that theory.
- [Church and Turing](https://plato.stanford.edu/entries/church-turing/decision-problem.html) showed that no algorithm can always finish and correctly decide the validity of every first-order sentence. If our proof search is still running, we can't in general tell whether to give it another minute.

## A machine reads Gödel

Gödel also wrote down an argument for the existence of God. One version of his definition of an *essence* left out a condition. Dana Scott's version required that the individual actually possess the property in question.

Why would those few words matter? Consider an impossible property. Anything follows from a contradiction. Without that extra condition, a property that nothing could possess could pass the test for being an essence.

[Researchers using automated reasoning found a contradiction](https://ijcai.org/proceedings/2016/0137.pdf) in a formalization of Gödel's version. They could show exactly where the two versions came apart. The theological question remains open to the reader.

That's one reason the old idea still interests us. Even when a calculation can't settle an argument, it can show us where to look.

[Back to the ideas](README.md) · [Related work](prior-art.md)
