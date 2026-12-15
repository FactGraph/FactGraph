# A promise with two proofs

An interviewer compares baskets of H and L. Each basket gives whole counts of the two benefits. Every answer is a win, a loss or a tie. The interviewer can randomise and ask a new question after each reply.

Two rules could be answering. One gives priority to the number of Hs and breaks ties using Ls. The other values one H at some fixed positive real number of Ls. Compare the total value of each basket. The interviewer sees the replies and gets no further information about the rule.

Can the interviewer promise all three?

1. Under absolute priority the interview ends with probability one.
2. Under absolute priority the chance of declaring a finite value is at most 5%.
3. For **every** positive finite value the chance of declaring absolute priority is at most 5%.

**No.** Here are two ways to use our checks. The [finite run](../../../proof/InterviewRun.lean) is common to both. A verdict on a given random seed occurs if some finite number of steps suffices. We assume the events we assign probabilities to are measurable.

## From counts

The third promise covers all positive integer values in particular. [The counts result](../../../proof/InterviewCounts.lean) therefore bounds the probability of declaring absolute priority when priority is absolute by 5%. The second promise caps the other verdict at 5%. Thus the chance of **any** verdict under absolute priority is at most 10%. That contradicts the first promise.

## From amounts

Use [the amounts result](../../../proof/InterviewAmounts.lean) with two types. Give the interviewer the same random seed. Whenever they would ask about two baskets, pass the differences in H and L counts as real numbers. A reply has the same meaning.

* Use weights $(1,0)$ first and $(1,1)$ for ties. The first comparison is of H counts. When those counts are equal, only L matters in the second.
* For any strictly positive list $(h,l)$, dividing both values by $l$ gives $(h/l,1)$ without changing any reply. The third promise applies to $h/l$.

Thus the two versions agree after each finite history. The bounds on the two errors and the risk of failing to finish under absolute priority would sum to $0.05+0.05+0=0.10$. The theorem requires at least one.

## Which conclusion needs which assumptions?

Only the first argument still works if the third promise covers integer values alone. Only the second proof here covers arbitrary fractional quantities of more than two types. If someone can explain their rule in words, neither argument limits what we can learn from that explanation.

The links above are to the formal results. The two deductions on **this page** are on paper. The project graph lets a reader set either one aside. We have no observation of people following either rule.
