# Two bookings give away the whole calendar

Your team has two free days out of four. Two groups each want a meeting between Monday and Wednesday. You want to keep your availability on Thursday private. What can the groups work out by comparing your replies?

Suppose one group hears **Monday**. You might be free on Monday and Tuesday, or on Monday and Thursday. The second group hears **Monday** too. Now they know you’re free on Thursday.

Here are the booking rules that make this happen. Call the four days A, B, C and D. Each group knows both rules. Each asks once about the same week before anyone books a meeting.

| Free days | First group hears | Second group hears |
| --- | --- | --- |
| AB | A | B |
| AC | C | A |
| AD | A | A |
| BC | B | C |
| BD | B | B |
| CD | C | C |

Read down either answer column. Every letter occurs twice. Once the team has Thursday free and once it doesn’t. If the six calendars are equally likely, either answer leaves the chance of a free Thursday at one half.

**Every pair of answers occurs just once.** Even if the groups hear different days, they can reconstruct your week.

## Could you pick a better rule?

On AD you have to say A. To leave Thursday in doubt, you have to say A on AB or AC too. The same goes for B and C. That accounts for all three pairs without D. Try either answer on AB and the other two follow.

Those are the only two deterministic rules that work. A team that always chooses the earliest free day gives Thursday away whenever it says Wednesday. Any fixed ranking has the same problem on the last day in the ranking.

Repeating the first rule on an unchanged calendar gives the first answer again. Using the other rule tells the groups everything. Tossing a fresh coin each time gives you a different risk. As soon as the answers differ, both free days are known.

## What if the group asks about one day at a time?

“Can you do Monday?” If you say no, the group still has to find a day. A second no tells them the only two days left are Wednesday and Thursday. Starting with a different day has the same problem. Asking about Thursday gives the answer away immediately.

Now tell them only that you have **at most** two days free and at least one works for a meeting. There are nine calendars. Ask about Monday. Stop on a yes. Otherwise ask about Tuesday. After two noes book Wednesday. Those noes fit both Wednesday alone and Wednesday with Thursday.

Choosing the questions in advance fails. One question can leave the group without a day to book. Two yeses on different days rule out Thursday. In the nine-calendar case, stopping early keeps both answers about Thursday possible. The odds can still change.

## What does a colleague know?

Go back to exactly two days. Toss a fair coin whenever you have two usable days. If a colleague already knows Monday is busy, the calendars left are BC, BD and CD. Hearing B fits BD every time and BC half the time. Hearing C works the same way. Thursday stays free with probability two thirds.

Now suppose the colleague knows **Monday is free**. Hearing B settles the whole calendar. You have Monday and Tuesday free.

There’s no lottery that protects everyone. On AB the team has to name one of the two days. A colleague who already knows about the other day can then deduce both.

[What can a single announcement protect?](methods.md) gives the sharp bound for seven observers. It also shows how a negotiator can name a draft without changing the odds that a second draft would work.

[What if you already think Thursday is busy?](../024-odds/) Two booking rules that tie at even odds can come apart.

## Check it

From the repository root, run the independent enumeration and the two graph examples.

```sh
python3 -B experiments/023-calendar/days.py
cargo run --locked --release --example calendar
cargo run --locked --release --example chair -- --announcements
python3 -B -m unittest discover -s experiments/023-calendar
make proof-announcement
```

[days.py](days.py) tries all eight booking rules and searches both fixed and adaptive questions. It calls a rule private if either answer about Thursday remains possible. The [graph example](../../examples/calendar.rs) can list the cycles in either order. It checks which calendars each group can still consider after one reply and after both. The [mathematical checks](methods.md#what-the-proofs-cover) concern one announcement at a time.
