# Problems you can work through on paper

These are invented examples. Try giving each one to somebody who hasn't seen your answer.

## Did the reminder work?

Ten offices owe you a report. You're told that five would reply if you sent a reminder and five would reply if you didn't. How many offices would the reminder persuade to reply?

<details>
<summary>Compare two possibilities</summary>

Number the offices from 1 to 10.

| If you… | First possible world | Second possible world |
| --- | --- | --- |
| Send nothing | Offices 1 to 5 reply | Offices 1 to 5 reply |
| Send a reminder | Offices 1 to 5 reply | Offices 6 to 10 reply |

In the first world, the reminder changes nobody's behaviour. In the second it persuades five offices to reply and puts the other five off. The total is the same either way.

If you believe a reminder could never put anyone off, the first answer follows. You could get the totals exactly right and still miss it.

</details>

## How many things have to go wrong?

A committee approves an application if any two of three reviewers agree. All three have approved it. How many completely separate pairs support the decision? How many approvals would have to be withdrawn to undo it?

<details>
<summary>Draw the three pairs</summary>

The pairs are AB, BC and AC. Pick any pair and there's only one person left. You can form **one** pair that shares nobody with any other pair you've picked.

Withdraw A and BC still stands. The same goes for B or C. It takes **two** withdrawals to undo the decision. Having only one disjoint route to a conclusion doesn't tell you that one failure can bring it down.

[Check the case in Rust](../tests/witness.rs)

</details>

## Did every astronomer see a planet?

Alice saw Mars. Ben saw Venus. Neither saw anything else. The newspaper reports that every astronomer saw a planet. Is the report true?

<details>
<summary>Ask the editor two questions</summary>

Did each astronomer see at least one planet? Yes. Was there one planet they both saw? No.

Now suppose Ben's record goes missing and all we have is Alice's list. Both questions are open. But if Alice's complete record shows she saw **nothing**, we can answer both questions without finding Ben's notebook.

The word “complete” matters. An empty page can also mean nobody filled it in.

[Try the two readings](../tests/readings.rs)

</details>

## Can an extra bus ride cost you a point?

A travel contest classifies each ride by power (diesel or electric) and surface (road or rail). The rule says “Award a point if both the power source and the surface are new. Compare each ride only with rides that have earned a point.”

You submit two tickets, first for a diesel bus and then for an electric train. Later you find a third ticket. That morning you took an electric bus to the diesel bus stop.

Both judges accept all three rides. One gives you a point. The other gives you two. How?

<details>
<summary>Give the judges the tickets in a different order</summary>

One judge sorts the tickets by departure time. The electric bus scores. The diesel bus uses the same surface. The train uses the same power source. **One point.**

The other judge reads the tickets in the order you submitted them. The diesel bus and the electric train both score. The extra ticket adds nothing. **Two points.**

Suppose the organisers want a score that can never go down when you find another ticket. They could let you choose the largest set of rides that share neither a surface nor a power source. You can always keep your old set. That rule gives two points in all six orders.

</details>

## How often will the program finish?

A loop flips a fair coin until it gets heads. Each flip is independent. Is the loop guaranteed to finish?

<details>
<summary>Try putting a limit on it</summary>

The chance of still waiting after ten flips is 1 in 1,024. After a hundred flips it's 1 in 2¹⁰⁰. For every finite limit there is a sequence of flips that goes past it.

The chance of waiting forever is zero in this model. Yet an infinite sequence of tails would keep the loop running forever. “Finishes with probability one” and “finishes for every possible input stream” are different promises.

If the program has to send an answer by a deadline, you might add a fallback. What happens to the distribution of answers when it uses that fallback?

</details>

## Which island are you on?

Six people are stranded on two islands. Five are on the large island and one is on the small island. A boat can reach either island before dark and take everyone there home. The others will spend the night outside.

You're playing one of the six in a game. You have to tell the boat where to go before you find out which person you play. What's your chance of getting home if you send it to the large island?

<details>
<summary>Try two ways of putting yourself in the story</summary>

If the computer draws one of six names uniformly, you're on the large island with probability **5/6**. If it flips a fair coin to choose an island first and then picks somebody there, your chance is **1/2**.

Both games have the same six people on the same islands. The missing fact is how you got your part.

If all you want is to get as many people home as possible, choose the large island in either game. Now suppose all six players get to vote on how the computer assigns the parts. What would make a rule fair?

</details>

## Did cheaper computing save the lab any money?

A lab ran 100 simulations at $10 each. It improved the software. The same run now costs $6. The next month it ran 200 simulations.

Did the change save money?

<details>
<summary>Try three comparisons</summary>

The bill rose from $1,000 to $1,200. Running the new workload at the old price would have cost $2,000. That's a $200 increase on last month's bill and an $800 saving on the new workload.

To tell whether the change caused spending to rise, we need a third number. How many runs would the lab have ordered that month at $10? If the answer is 100, the change cost $200. If it's 150, the change saved $300.

Which records could help? A queue of jobs waiting before the change might tell us more than either invoice.

</details>

## Midnight or dawn?

You have one night left at the telescope. At midnight two theories put a bright object on opposite sides of the sky. At dawn they put it in exactly the same place. The telescope can make one observation. When do you look?

<details>
<summary>Decide what you want to learn</summary>

If you trust that one theory is right and your instrument can tell the predictions apart, midnight is the obvious choice.

At dawn the observation can't favour one theory over the other if they predict the same distribution of readings. But if the object is somewhere else entirely, you have a problem with **both** theories, the observation or an assumption they share.

Now suppose a third theory predicts the midnight result just as well as the first theory, but puts the object somewhere else at dawn. The value of the dawn observation has changed.

</details>

[Back to the ideas](README.md) · [How it might work](design.md)
