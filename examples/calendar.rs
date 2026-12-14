//! A team knows its calendar. Can it name one day for a meeting
//! without revealing whether it can work on D? See experiments/023-calendar.

use factgraph::decisions::{Announcement, announce, check};
use factgraph::questions::Question;
use factgraph::support::{Comparison, Graph};
use serde_json::json;

const DAYS: [&str; 3] = ["A", "B", "C"];
const PAIRS: [&str; 6] = ["AB", "AC", "AD", "BC", "BD", "CD"];

fn calendar(pairs: &[&str]) -> Result<Comparison, String> {
    let mut g = Graph::new();
    for (i, &pair) in pairs.iter().enumerate() {
        g.assume(pair)?;
        for &other in &pairs[..i] {
            g.conflict(&format!("{pair} excludes {other}"), &[pair, other])?;
        }
    }
    for day in ["A", "B", "C", "D"] {
        let busy = format!("Unavailable on {day}");
        g.claim(day)?;
        g.claim(&busy)?;
        g.oppose(&format!("Availability on {day}"), day, &busy)?;
        for &pair in pairs {
            g.support(if pair.contains(day) { day } else { &busy }, &[pair])?;
        }
    }
    g.compare(&pairs.iter().map(std::slice::from_ref).collect::<Vec<_>>())
}

fn equal(pairs: &[&str]) -> Result<Announcement, String> {
    announce(&calendar(pairs)?, &DAYS, "D", |_| 1)
}

fn rule(c: &Comparison, name: &str, chosen: &[&str]) -> Question {
    Question::stated(
        c,
        name,
        None,
        chosen.iter().map(|&s| vec![s.into()]).collect(),
    )
}

fn main() -> Result<(), String> {
    let c = calendar(&PAIRS)?;
    let one = announce(&c, &DAYS, "D", |_| 1)?;
    let mut first = vec![];
    let mut second = vec![];
    // The flow for these six calendars gives one of the two cycles.
    // The other picks the other day whenever a choice is possible.
    for row in &one.rows {
        let mut options = row.tickets.iter().filter(|(_, n)| **n > 0);
        let day = options.next().ok_or("no day")?.0.as_str();
        if options.next().is_some() {
            return Err("expected a deterministic rule for six calendars".into());
        }
        first.push(day);
        second.push(
            row.tickets
                .keys()
                .map(String::as_str)
                .find(|&d| d != day)
                .unwrap_or(day),
        );
    }
    let questions = [
        rule(&c, "First choice", &first),
        rule(&c, "Other choice", &second),
    ];
    let a = check(&c, &DAYS, &questions[..1])?;
    let b = check(&c, &DAYS, &questions[1..])?;
    let both = check(&c, &DAYS, &questions)?;
    let mut inferred = vec![];
    for (&x, &y) in first.iter().zip(&second) {
        let states = |choices: Option<factgraph::decisions::Choices>| {
            choices.map(|v| v.states).ok_or("unlisted reply")
        };
        inferred.push([
            states(a.after(&[x])?)?,
            states(b.after(&[y])?)?,
            states(both.after(&[x, y])?)?,
        ]);
    }

    // With only BC, BD and CD, a deterministic choice on BC must expose
    // D on one of the other two calendars. A fair coin on BC works.
    let busy_a = equal(&["BC", "BD", "CD"])?;
    let args: Vec<_> = std::env::args().skip(1).collect();
    if args == ["--json"] {
        let skew = announce(&c, &DAYS, "D", |v| if v[0] == "AD" { 8 } else { 1 })?;
        println!(
            "{}",
            json!({
                "first":first, "second":second, "remaining":inferred, "uniform":one,
                "busy_a":busy_a, "known_a":equal(&["AB", "AC", "AD"])?,
                "weighted":skew
            })
        );
    } else if args.is_empty() {
        println!("Each pair names the days the team can work. The meeting needs A, B or C.");
        println!("Days     First   Other   Calendars left after one answer or both");
        for (i, row) in inferred.iter().enumerate() {
            println!(
                "{:8} {:7} {:7} {} or {} alone, {} together",
                PAIRS[i],
                first[i],
                second[i],
                row[0].len(),
                row[1].len(),
                row[2].len()
            );
        }
        println!(
            "Each calendar has equal weight. Either rule alone leaves the chance of D at one half."
        );
        println!("When everyone knows A is busy, use this lottery instead.");
        for row in busy_a.rows {
            println!("{}   {:?}", row.view[0], row.tickets);
        }
    } else {
        return Err("usage: calendar [--json]".into());
    }
    Ok(())
}
