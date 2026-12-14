//! Four possible histories of two local times in Auckland's repeated hour.
//! The events are fictional. See experiments/015-clocks for the time rule.
use factgraph::questions::{Plan, Question, plan};
use factgraph::support::{Graph, Status};
use serde::Serialize;

const VAN: &str = "The entry log reads 02:04 on 5 April 2026";
const BELL: &str = "The bell log reads 02:30 on 5 April 2026";
const CLOCKS: &str = "These entries faithfully time the two events on the same local date";
const ZONE: &str = "Both clocks followed Auckland civil time that day (+13 or +12)";
const FIRST: &str = "The van arrived before the bell";
const LAST: &str = "The bell rang before the van";

// Each assumption describes the actual offset or relation. A report can be wrong.
// Index 0 means first occurrence or same offset, 1 means second or different.
const FIELDS: [[&str; 2]; 3] = [
    ["Van +13", "Van +12"],
    ["Bell +13", "Bell +12"],
    ["Same offsets", "Different offsets"],
];

fn view(replies: &[Option<usize>; 3]) -> Vec<&'static str> {
    let mut v = vec![CLOCKS, ZONE];
    for (names, &reading) in FIELDS.iter().zip(replies) {
        if let Some(i) = reading {
            v.push(names[i]);
        }
    }
    v
}

fn graph() -> Result<Graph, String> {
    let mut g = Graph::new();
    g.observe(VAN, 1.)?;
    g.observe(BELL, 1.)?;
    g.assume(CLOCKS)?;
    g.assume(ZONE)?;
    let [[v13, v12], [b13, b12], [same, different]] = FIELDS;
    for names in FIELDS {
        for name in names {
            g.assume(name)?;
        }
        g.conflict(&format!("Incompatible answers to {}", names[0]), &names)?;
    }
    for (a, van) in [v13, v12].into_iter().enumerate() {
        for (b, bell) in [b13, b12].into_iter().enumerate() {
            let impossible = if a == b { different } else { same };
            g.conflict(
                &format!("{van} and {bell} rule out {impossible}"),
                &[van, bell, impossible],
            )?;
        }
    }
    g.claim(FIRST)?;
    g.claim(LAST)?;
    // If the offsets match, subtraction works regardless of their value.
    g.support(FIRST, &[VAN, BELL, CLOCKS, same])?;
    // Two explicit offsets also suffice if the zone rule is in doubt.
    for (v, b) in [(v13, b13), (v13, b12), (v12, b12)] {
        g.support(FIRST, &[VAN, BELL, CLOCKS, v, b])?;
    }
    g.support(LAST, &[VAN, BELL, CLOCKS, v12, b13])?;
    // These shorter arguments need to know the two possible offsets.
    for answer in [v13, b12] {
        g.support(FIRST, &[VAN, BELL, CLOCKS, ZONE, answer])?;
    }
    for answer in [v12, b13] {
        g.support(LAST, &[VAN, BELL, CLOCKS, ZONE, answer, different])?;
    }
    g.oppose("Opposite orders", FIRST, LAST)?;
    Ok(g)
}

#[derive(Debug, Serialize)]
struct History {
    offsets: [i16; 2],
    same: bool,
    /// Signed minutes from the bell to the van, using UTC.
    minutes: i16,
    answers: [usize; 3],
    order: Status,
}

fn histories(g: &Graph) -> Result<Vec<History>, String> {
    let mut out = vec![];
    for v in 0..=1 {
        for b in 0..=1 {
            let offsets = [13 - v as i16, 13 - b as i16];
            let answers = [v, b, usize::from(offsets[0] != offsets[1])];
            let minutes = (4 - 60 * offsets[0]) - (30 - 60 * offsets[1]);
            let order = g.check(&view(&answers.map(Some)), FIRST)?.status;
            if minutes == 0
                || order
                    != if minutes < 0 {
                        Status::Supported
                    } else {
                        Status::Refuted
                    }
            {
                return Err(format!("graph and elapsed time disagree: {answers:?}"));
            }
            out.push(History {
                offsets,
                same: v == b,
                minutes,
                answers,
                order,
            });
        }
    }
    Ok(out)
}

#[derive(Debug, PartialEq, Serialize)]
#[serde(rename_all = "snake_case")]
enum Order {
    NoFit,
    VanFirst,
    BellFirst,
    Unsettled,
}

#[derive(Debug, Serialize)]
struct Case {
    reports: [Option<usize>; 3],
    max_errors: usize,
    /// Index into histories. Missing fields never incur a mismatch.
    possible: Vec<usize>,
    order: Order,
}

/// Count disagreements with the reports, never votes for a conclusion.
/// This is an extra model of reporting errors, outside Graph::repairs.
fn assess(histories: &[History], reports: [Option<usize>; 3], max_errors: usize) -> Case {
    let mut possible = vec![];
    let (mut early, mut late) = (false, false);
    for (i, h) in histories.iter().enumerate() {
        let errors = reports
            .iter()
            .zip(h.answers)
            .filter(|(r, answer)| r.is_some_and(|r| r != *answer))
            .count();
        if errors <= max_errors {
            possible.push(i);
            early |= h.order == Status::Supported;
            late |= h.order == Status::Refuted;
        }
    }
    let order = match (early, late) {
        (false, false) => Order::NoFit,
        (true, false) => Order::VanFirst,
        (false, true) => Order::BellFirst,
        (true, true) => Order::Unsettled,
    };
    Case {
        reports,
        max_errors,
        possible,
        order,
    }
}

const QUESTIONS: [&str; 3] = ["Read van offset", "Read bell offset", "Check equality"];

// Each failure pattern is one additional assumption. The pattern is unknown
// to the reader. A missing reply is visible, and all other replies are true.
fn price(histories: &[History], losses: &[[bool; 3]]) -> Result<Plan, String> {
    let mut g = graph()?;
    let mut views = vec![];
    let mut replies: [Vec<Vec<String>>; 3] = std::array::from_fn(|_| vec![]);
    let mut masks: Vec<String> = vec![];
    for &mask in losses {
        let name = format!("Unavailable fields {mask:?}");
        g.assume(&name)?;
        for other in &masks {
            g.conflict(&format!("{other} excludes {name}"), &[other, &name])?;
        }
        masks.push(name);
    }
    for h in histories {
        for (mask, name) in losses.iter().zip(&masks) {
            let mut row = view(&h.answers.map(Some));
            row.push(name.as_str());
            views.push(row);
            for (k, table) in replies.iter_mut().enumerate() {
                let label = if mask[k] {
                    "missing"
                } else {
                    FIELDS[k][h.answers[k]]
                };
                table.push(vec![label.to_owned()]);
            }
        }
    }
    let c = g.compare(&views.iter().map(Vec::as_slice).collect::<Vec<_>>())?;
    let menu = QUESTIONS
        .iter()
        .zip(replies)
        .map(|(name, rows)| Question::stated(&c, name, Some(1), rows))
        .collect::<Vec<_>>();
    plan(&c, FIRST, &menu)
}

const NONE: [bool; 3] = [false; 3];
const ONE: [[bool; 3]; 4] = [
    NONE,
    [true, false, false],
    [false, true, false],
    [false, false, true],
];

fn verdict(c: &Case, h: &[History]) -> String {
    let mut minutes: Vec<_> = c.possible.iter().map(|&i| h[i].minutes.abs()).collect();
    minutes.sort();
    minutes.dedup();
    let gaps = minutes
        .iter()
        .map(ToString::to_string)
        .collect::<Vec<_>>()
        .join(" or ");
    match c.order {
        Order::VanFirst => format!("van first by {gaps} minutes"),
        Order::BellFirst => format!("bell first by {gaps} minutes"),
        Order::Unsettled => "either could come first".to_owned(),
        Order::NoFit => "no history fits".to_owned(),
    }
}

fn main() -> Result<(), String> {
    let h = histories(&graph()?)?;
    let available = price(&h, &[NONE])?;
    let one_missing = price(&h, &ONE)?;
    let shared_loss = price(&h, &[NONE, [true, false, true], [false, true, true]])?;
    let total_loss = price(&h, &[NONE, [true; 3]])?;
    let mut cases = vec![];
    for v in [Some(0), Some(1), None] {
        for b in [Some(0), Some(1), None] {
            for eq in [Some(0), Some(1), None] {
                for e in 0..=3 {
                    cases.push(assess(&h, [v, b, eq], e));
                }
            }
        }
    }
    let args: Vec<_> = std::env::args().skip(1).collect();
    if args == ["--json"] {
        println!(
            "{}",
            serde_json::json!({
                "scope": "Fictional reports. Correct local stamps and Auckland rules. Equal costs. No probabilities.",
                "histories": h, "cases": cases, "available": available, "one_missing": one_missing,
                "shared_loss": shared_loss, "total_loss": total_loss
            })
        );
    } else if args.is_empty() {
        println!("Auckland, 5 April 2026. Van 02:04, bell 02:30. Fictional records.");
        for r in &h {
            println!(
                "Van +{}  Bell +{}   van minus bell {:+} minutes",
                r.offsets[0], r.offsets[1], r.minutes
            );
        }
        println!("If at most one reported field is wrong:");
        for reports in [[0, 1, 0], [1, 0, 0]] {
            let c = assess(&h, reports.map(Some), 1);
            let names = std::array::from_fn::<_, 3, _>(|i| FIELDS[i][reports[i]]);
            println!("  {}: {}", names.join(", "), verdict(&c, &h));
        }
        println!("Fewest requests guaranteeing the order, assuming truthful replies");
        for (label, p) in [
            ("All fields available", available),
            ("At most one missing", one_missing),
            (
                "A lost offset takes the equality answer with it",
                shared_loss,
            ),
            ("All may be missing", total_loss),
        ] {
            println!(
                "{label}: {}",
                p.cost.map_or("no guarantee".into(), |n| n.to_string())
            );
        }
    } else {
        return Err("usage: clocks [--json]".into());
    }
    Ok(())
}

#[cfg(test)]
#[path = "../experiments/015-clocks/checks.rs"]
mod checks;
