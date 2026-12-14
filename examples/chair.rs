//! Which draft should the chair ask about? See experiments/021-counts.
//! Each view is a possible complete list for Arden. All four delegations
//! remain at the table in every view. The other three accept both offers.

use factgraph::decisions::{Decisions, announce, announce_for_all_priors, check};
use factgraph::questions::{Question, about};
use factgraph::support::{Comparison, Graph};
use serde_json::json;

type Draft = [&'static str; 5]; // audit, summary, joint review, peer review, deadline
const IN: &str = "included";
const OUT: &str = "omitted";
const EARLY: &str = "Day 30";
const LATE: &str = "Day 60";
const WITH: Draft = [OUT, IN, IN, IN, OUT];
const WITHOUT: Draft = [OUT, IN, OUT, IN, OUT];
const OFFERS: [&str; 2] = ["With joint review", "Without joint review"];

const FLEXIBLE: &str = "Arden would let both drafts pass";
const FIRM: &str = "Arden would refuse at least one of the drafts";

fn lists() -> Vec<Vec<Draft>> {
    let mut base = vec![];
    let mut six = vec![];
    for audit in [OUT, "mandated", "prohibited"] {
        for due in [OUT, EARLY] {
            for (q, r) in [(OUT, OUT), (IN, OUT), (IN, IN)] {
                base.push([audit, q, r, OUT, due]);
            }
            six.push([audit, IN, IN, IN, due]);
        }
    }
    base.extend_from_slice(&six);
    let mut lists = vec![base.clone()];
    // If the one late draft lacks joint review, all six peer review
    // drafts have joint review. The audit counts force silence here.
    lists[0].push([OUT, IN, OUT, OUT, LATE]);
    // Otherwise replace one of the six with a peer review draft without
    // joint review on the same deadline. Its audit and the late draft's
    // audit must be the one removed and an omission, in either order.
    for old in six {
        let audit = old[0];
        for (peer, late) in [(audit, OUT), (OUT, audit)] {
            let mut list = base.clone();
            list.retain(|d| *d != old);
            list.push([peer, IN, OUT, IN, old[4]]);
            list.push([late, IN, IN, OUT, LATE]);
            lists.push(list);
            if audit == OUT {
                break;
            }
        }
    }
    for list in &mut lists {
        list.sort();
    }
    lists.sort();
    lists
}

fn comparison(lists: &[Vec<Draft>]) -> Result<Comparison, String> {
    let mut g = Graph::new();
    let states: Vec<_> = (1..=lists.len())
        .map(|i| format!("Arden list {i}"))
        .collect();
    for (i, name) in states.iter().enumerate() {
        g.assume(name)?;
        for other in &states[..i] {
            g.conflict(&format!("{name} excludes {other}"), &[name, other])?;
        }
    }
    g.claim(FLEXIBLE)?;
    g.claim(FIRM)?;
    g.oppose("Can the chair choose either draft?", FLEXIBLE, FIRM)?;
    for (offer, draft) in OFFERS.into_iter().zip([WITH, WITHOUT]) {
        let veto = format!("Arden refuses the draft {}", offer.to_lowercase());
        g.claim(offer)?;
        g.claim(&veto)?;
        g.support(FIRM, &[&veto])?;
        g.oppose(&format!("Dispute over {offer}"), offer, &veto)?;
        for (name, list) in states.iter().zip(lists) {
            let claim = if list.contains(&draft) { offer } else { &veto };
            g.support(claim, &[name])?;
        }
    }
    g.support(FLEXIBLE, &OFFERS)?;
    let views: Vec<_> = states.iter().map(|s| [s.as_str()]).collect();
    g.compare(&views.iter().map(|a| a.as_slice()).collect::<Vec<_>>())
}

fn reports(c: &Comparison) -> Result<Vec<Decisions>, String> {
    let with = about(c, OFFERS[0], Some(1))?;
    let without = about(c, OFFERS[1], Some(1))?;
    let mut replies = without.replies().to_vec();
    for row in &mut replies {
        row.push("silent".into());
    }
    let optional = Question::stated(c, "Without joint review, answer optional", Some(1), replies);
    Ok(vec![
        check(c, &OFFERS, &[])?,
        check(c, &OFFERS, &[with])?,
        check(c, &OFFERS, &[without])?,
        check(c, &OFFERS, &[optional])?,
    ])
}

fn main() -> Result<(), String> {
    let lists = lists();
    let c = comparison(&lists)?;
    let reports = reports(&c)?;
    let args: Vec<_> = std::env::args().skip(1).collect();
    if args == ["--announcements"] || args == ["--odds"] {
        // A different question from the original exercise. Suppose Arden
        // knows the list, sends one name, and the observer weights lists
        // equally. Which fact does Arden want to keep to itself?
        let index = lists
            .iter()
            .position(|s| !s.contains(&WITH))
            .ok_or("expected one refusal")?;
        let twice = format!("Arden list {}", index + 1);
        let mut rules = vec![];
        for fact in [OFFERS[0], OFFERS[1], FLEXIBLE, FLEXIBLE] {
            // Only the fourth run doubles the weight of the one list
            // that rules out joint review.
            let skew = rules.len() == 3;
            let weight = |v: &[String]| {
                if skew && v[0] == twice { 2 } else { 1 }
            };
            if args == ["--odds"] {
                rules.push(json!(announce_for_all_priors(&c, &OFFERS, fact, weight)?));
            } else {
                rules.push(json!(announce(&c, &OFFERS, fact, weight)?));
            }
        }
        println!("{}", json!(rules));
    } else if args == ["--decisions"] {
        println!("{}", json!(reports));
    } else if args == ["--json"] {
        let mut outcomes = vec![];
        for report in &reports {
            let mut row = serde_json::Map::new();
            if report.questions().is_empty() {
                row.insert("unasked".into(), json!(report.after(&[])?));
            } else {
                for label in ["yes", "no", "silent", "other"] {
                    row.insert(label.into(), json!(report.after(&[label])?));
                }
            }
            outcomes.push(row);
        }
        println!(
            "{}",
            json!({"lists":lists, "reports": reports, "outcomes": outcomes})
        );
    } else if args.is_empty() {
        println!("{} possible lists for Arden", lists.len());
        for report in &reports {
            let Some(q) = report.questions().first() else {
                println!(
                    "Before asking, {} pairs have no draft in common.",
                    report.gaps().len()
                );
                continue;
            };
            println!("\n{}    {:?}", q.name(), report.coverage());
            for reply in ["yes", "no", "silent"] {
                if let Some(cell) = report.after(&[reply])? {
                    let count = cell.states.len();
                    let action = if cell.supported.is_empty() {
                        "No draft is safe to offer".to_string()
                    } else {
                        cell.supported.join(" or ")
                    };
                    println!(
                        "  {reply:6}    {count:2} {} left    {action}",
                        if count == 1 { "list" } else { "lists" }
                    );
                }
            }
        }
    } else {
        return Err("usage: chair [--json | --decisions | --announcements | --odds]".into());
    }
    Ok(())
}
