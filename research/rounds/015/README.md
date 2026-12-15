# How often does the simple check cost as little as possible?

15 December 2026, 07:58 UTC. [Last time](../014/checks.md) we found an interview where changing the first question at random saved work. It involved three copies of one question. Before looking for the best lottery, check if the same idea has any room to help in the [Swiss train example](../013/).

## A promise to each person

Use each of the 388 menus of nine questions. We know the results of two replays. This time set aside the actual replies. Take **any** fixed answer sheet to this menu, chosen before our random draw. Let $F$ contain all sheets compatible with some set of positive prices. Either answer to a tie is allowed.

* Always identify a compatible sheet exactly.
* On each incompatible sheet, hear a contradiction at least half the time. We may only flag a sheet once the answers we've heard rule out every member of $F$.
* Pay the largest expected number of questions on any one compatible sheet. Check whether the argument still works if we include incompatible sheets in the bill.

The promise protects people whose replies depart from the model in just one place. It doesn't account for the burden of an interruption or for a change of mind. There's a separate question of whether anyone should fill in answers on someone else's behalf.

## A quick way to rule out a saving

Take a compatible sheet $x$. In $d(x)$ positions we can flip just one reply and still have a compatible sheet. We must ask every one of those questions on $x$ every time. For each other position flip just that reply. We can't detect the new sheet until we ask that question. We must therefore also ask it with probability at least one half on $x$.

Let $D$ be the largest $d(x)$. Even with randomisation we need at least $(9+D)/2$ questions in the worst case. Let $H$ be the best worst depth of a deterministic interview that only has to identify compatible sheets. Ask everything on heads. On tails run that interview. Its price is at most $(9+H)/2$. We can stop as soon as a prefix is impossible.

When $D=H$, these prices agree. This settles every detection probability by changing the bias of the coin. If they differ, some of the gap might be a saving from randomising identification alone. To claim a saving on checks we have to beat the coin even when its identification interview is allowed to randomise.

## What would justify a harder calculation?

Count menus by $(D,H)$. For comparison, find the largest depth of the even split from the last replay. Keep every menu, including repeats. Give this first pass ten minutes. I expect equality on at least half the menus. If the average gap $(H-D)/2$ is under a quarter of a question, skip a full optimisation over 388 menus. If any menus remain open, try to settle one case. The alternative is to check how readily a published verdict on the site could outlive the evidence behind it.

A failure in one place should matter to the calculation. Try two constant sheets and a menu where each reply is free. Check that changing which side of the train comparison we call yes leaves the prices alone.

[What happened](results.md) · [Counting shared mistakes](boundary.md) · [Try six prices](prices.md)
