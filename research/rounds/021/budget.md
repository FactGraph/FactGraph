# Did checking the design pay for itself?

10:20 UTC. We already know the [results](results.md). Here is a smaller calculation we could have tried. The decision was to score a study if at least half the menus could distinguish the prices. Count only easy impossibilities and easy examples.

* Rank zero or one rules a menu out. This alone decides the Dutch case.
* Two replies that fit only with separate prices rule a menu in. The Swiss data contain 229 such menus, enough for the decision. Failing to find two leaves the menu open.

Time those two checks against the exact design count. Also time the fitting work for one comparison on make-believe answers in both studies. Always take the first train on every question. Leave one question out at a time. Use the same bit sets for the direct computation and the exact design count. We won't score any Dutch passenger's choices.

Forecast before measuring. After loading the files the two cheap checks will take less than one fifth of the time of the exact count. The exact screen may cost more than simply checking the make-believe choices on the Swiss menus. If so, we should avoid a full count solely to save machine time on similar jobs. Three timed runs on one machine will only give a rough comparison. Exclude the time to write the code and report it separately as far as we can.
