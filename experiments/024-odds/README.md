# Who can guess whether Thursday is free?

Two teams use different booking rules. You want to guess whether each team is free on Thursday. You get to hear one suggestion for a meeting earlier in the week.

If you start at fifty-fifty, you can get **75% right** against either team. Do you care which rule they use?

Try starting at one chance in five. With no reply, always guess busy and you’ll be right 80% of the time. One team lets you raise that to **88%**. Against the other team you can’t improve on 80%.

## What the teams can say

Here are the new calendars. The [previous puzzle](../023-calendar/) gave everyone exactly two days free. This time some people have just Wednesday. The weights below tell you how common each calendar is **given** that Thursday is free or busy.

| Thursday | Days free | Share within that group | Meeting suggestion |
| --- | --- | --- | --- |
| Free | Monday and Thursday | 1/2 | Monday |
| Free | Tuesday and Thursday | 1/4 | Tuesday |
| Free | Wednesday and Thursday | 1/4 | Wednesday |
| Busy | Monday and Tuesday | 1/4 | The team chooses |
| Busy | Wednesday only | 3/4 | Wednesday |

Only the fourth row has a choice. The first team in our example picks Monday **one time in ten** on that row. The second picks Monday **two times in three**. You know the team’s rule. The team draws in private.

## Count 200 weeks

Take 40 weeks with Thursday free and 160 with Thursday busy. These are expected counts under the first rule.

| You hear | Free Thursdays | Busy Thursdays | Your best guess |
| --- | ---: | ---: | --- |
| Monday | 20 | 4 | Free |
| Tuesday | 10 | 36 | Busy |
| Wednesday | 10 | 120 | Busy |

Hearing Monday makes you switch. You go from 160 correct guesses to 20 + 36 + 120 = 176.

Under the second rule, the 40 busy Thursdays split between Monday and Tuesday in the ratio 2 to 1. Both days now have more busy Thursdays than free ones. You always guess busy. **You still learn something.** Hearing Monday raises the chance of a free Thursday from 1/5 to 3/7. It just doesn’t change your guess.

## Why two in three?

Think of Monday and Tuesday as one answer. If Thursday is free, the chance of hearing one of them is 3/4. If Thursday is busy, it’s 1/4. The team cannot change either number. Wednesday is fixed too.

Within that first answer, the free Thursdays already split two to one. If the team copies the split on busy Thursdays, learning which of the two days it picked tells you nothing further. **This works for every starting probability.** You could always ignore the distinction, so no other rule can make you worse at guessing.

The first rule still does as well at fifty-fifty. On either Monday or Tuesday you guess free. On Wednesday you guess busy. That’s the best you could already do with the days grouped.

| Chance you give a free Thursday | No reply | Monday 1/10 of the time on the choice row | Monday 1/4 | Monday 2/3 |
| --- | ---: | ---: | ---: | ---: |
| 1/5 | 80% | 88% | 85% | 80% |
| 1/2 | 50% | 75% | 75% | 75% |
| 4/5 | 80% | 80% | 80% | 80% |

## When there are more choices

The same calculation can give a rule for a negotiator who wants to name an acceptable draft. The observer may disagree with you about the chance of a concession. They still have to agree on how likely the different positions are **within** each side of that question.

[How to check a rule](method.md) gives a test that uses the possible answers in each state. It works even when a state has many choices. The [proof](../../proof/Odds.lean) compares the proposed rule with every competing lottery at every starting probability.

If someone knows the result of the draw, that’s more than one announcement. If the team says it tosses a coin, a single booking can’t tell you whether it did. And if a colleague knows which days you can work, they may see a different problem entirely.

## Try it

Run from the repository root. The first command needs only Python.

```sh
python3 -B experiments/024-odds/guess.py
cargo run --locked --release --example calendar -- --odds
cargo run --locked --release --example chair -- --odds
python3 -B -m unittest discover -s experiments/024-odds
make proof-odds
```

[guess.py](guess.py) counts the correct guesses for the five calendars. The [calendar](../../examples/calendar.rs) and [chair](../../examples/chair.rs) examples also report the offers and the lottery on each row.
