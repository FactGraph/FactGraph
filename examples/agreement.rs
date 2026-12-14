//! A reading can settle a choice without settling the forecast.
//! All quantities and reply sets are invented. See experiments/014-agreement.
use factgraph::decisions::{Decisions, check};
use factgraph::questions::{Question, plan};
use factgraph::support::{Comparison, Graph, Status};
use std::collections::{BTreeMap, BTreeSet};

// Money is in half credits. The prices of measurements are in staff hours.
const BILL: u8 = 24;
const COST: &str = "Building costs twelve credits";
const TIE: &str = "Both towns accept breaking even";
const GAIN: &str = "Both towns require a positive gain";
const CANCEL: &str = "Cancelling without a fee meets the participation rule";
const CANCEL_FAILS: &str = "Cancelling leaves a required gain unmet";
const PROFILES: [(&str, &str, u8, u8); 3] = [
    (
        "North values the project at 5",
        "South values the project at 11",
        10,
        22,
    ),
    (
        "North values the project at 8",
        "South values the project at 8",
        16,
        16,
    ),
    (
        "North values the project at 11",
        "South values the project at 5",
        22,
        10,
    ),
];

fn credits(x: u8) -> String {
    format!("{}{}", x / 2, if x.is_multiple_of(2) { "" } else { ".5" })
}

fn offer(x: u8) -> String {
    format!(
        "Both accept North paying {} and South paying {}",
        credits(x),
        credits(BILL - x)
    )
}

fn model() -> Result<Graph, String> {
    let mut g = Graph::new();
    for premise in [COST, TIE, GAIN] {
        g.assume(premise)?;
    }
    g.conflict("Different participation rules", &[TIE, GAIN])?;
    for (i, &(north, south, _, _)) in PROFILES.iter().enumerate() {
        g.assume(north)?;
        g.assume(south)?;
        for &(n, s, _, _) in &PROFILES[..i] {
            // A partial profile must not be completed from a different row.
            for (a, b) in [(north, n), (south, s), (north, s), (south, n)] {
                g.conflict(&format!("Mixed rows ({a}, {b})"), &[a, b])?;
            }
        }
    }
    g.claim(CANCEL)?;
    g.claim(CANCEL_FAILS)?;
    g.oppose("Cancellation disputed", CANCEL, CANCEL_FAILS)?;
    g.support(CANCEL, &[TIE])?;
    g.support(CANCEL_FAILS, &[GAIN])?;
    for x in 0..=BILL {
        let deal = offer(x);
        let no = format!("At least one rejects the split {}", credits(x));
        g.claim(&deal)?;
        g.claim(&no)?;
        g.oppose(&format!("Split disputed at {}", credits(x)), &deal, &no)?;
        for (north, south, a, b) in PROFILES {
            for (rule, minimum) in [(TIE, 0), (GAIN, 1)] {
                // A positive gain on this grid is at least half a credit.
                let north_ok = a >= x + minimum;
                let south_ok = b >= BILL - x + minimum;
                if north_ok && south_ok {
                    g.support(&deal, &[COST, rule, north, south])?;
                }
                // One veto suffices without the other town's valuation.
                if !north_ok {
                    g.support(&no, &[COST, rule, north])?;
                }
                if !south_ok {
                    g.support(&no, &[COST, rule, south])?;
                }
            }
        }
    }
    Ok(g)
}

fn forecasts(g: &Graph, rule: &str) -> Result<Comparison, String> {
    let views = PROFILES.map(|(n, s, _, _)| [COST, rule, n, s]);
    g.compare(&views.each_ref().map(|v| v.as_slice()))
}

fn questions(cmp: &Comparison, blank: bool) -> [Question; 3] {
    let q = |name: &str, hours, answers: [&[&str]; 3]| {
        Question::stated(
            cmp,
            name,
            Some(hours),
            answers
                .map(|xs| xs.iter().map(|&s| s.to_owned()).collect())
                .into(),
        )
    };
    let answers: [&[&str]; 3] = if blank {
        [&["S", "blank"], &["S", "N", "blank"], &["N", "blank"]]
    } else {
        [&["S"], &["S", "N"], &["N"]]
    };
    [
        q("no test", 0, [&["no reading"]; 3]),
        q("meter", 1, answers),
        q(
            "assessment",
            4,
            [
                &["south benefits more"],
                &["equal"],
                &["north benefits more"],
            ],
        ),
    ]
}

#[derive(Debug, serde::Serialize)]
struct Choices {
    /// Accepted in every listed profile that permits this reply.
    accepted: Vec<u8>,
    /// No definite veto, but at least one open answer.
    uncertain: Vec<u8>,
    /// Tracked separately. Cancellation never counts as building the project.
    cancellation: Status,
}

type Responses = BTreeMap<String, Choices>;

/// Check the menu of building policies. A separate question about
/// cancellation keeps a policy of always cancelling off this menu.
fn building(comparison: &Comparison, q: &Question, halves: bool) -> Result<Decisions, String> {
    let offers = (0..=BILL)
        .step_by(if halves { 1 } else { 2 })
        .map(offer)
        .collect::<Vec<_>>();
    check(
        comparison,
        &offers.iter().map(String::as_str).collect::<Vec<_>>(),
        std::slice::from_ref(q),
    )
}

fn choices(comparison: &Comparison, q: &Question, halves: bool) -> Result<Responses, String> {
    let build = building(comparison, q, halves)?;
    let cancel = check(comparison, &[CANCEL], std::slice::from_ref(q))?;
    let mut responses = Responses::new();
    for reply in q.replies().iter().flatten().collect::<BTreeSet<_>>() {
        let on = |report: &Decisions| {
            report
                .after(&[reply])?
                .ok_or_else(|| format!("no profile allows {reply}"))
        };
        let deals = on(&build)?;
        let costs = |names: &[String]| (0..=BILL).filter(|&x| names.contains(&offer(x))).collect();
        let fallback = on(&cancel)?;
        let cancellation = if !fallback.supported.is_empty() {
            Status::Supported
        } else if !fallback.vetoed.is_empty() {
            Status::Refuted
        } else {
            Status::Open
        };
        responses.insert(
            reply.clone(),
            Choices {
                accepted: costs(&deals.supported),
                uncertain: costs(&deals.unresolved),
                cancellation,
            },
        );
    }
    Ok(responses)
}

/// Count complete building policies. Zero certified choices alone would
/// not prove impossibility if an acceptance condition were unresolved.
fn count(branches: &Responses) -> Option<usize> {
    if branches
        .values()
        .any(|c| c.accepted.is_empty() && c.uncertain.is_empty())
    {
        return Some(0);
    }
    if branches.values().any(|c| !c.uncertain.is_empty()) {
        return None;
    }
    Some(branches.values().map(|c| c.accepted.len()).product())
}

const TERMS: [(&str, bool); 4] = [(TIE, false), (TIE, true), (GAIN, false), (GAIN, true)];

/// Export the inputs with the policy counts so a chart never has to reconstruct
/// the possible readings or silently assume a blank is impossible.
fn export(g: &Graph) -> Result<serde_json::Value, String> {
    use serde_json::json;
    let mut rows = vec![];
    for (rule, halves) in TERMS {
        let cmp = forecasts(g, rule)?;
        let menu = questions(&cmp, false);
        let equal = plan(&cmp, &offer(BILL / 2), &menu)?;
        let cases = |q: &Question| -> Result<serde_json::Value, String> {
            let branches = choices(&cmp, q, halves)?;
            Ok(
                json!({"hours":q.cost,"replies":q.replies(),"choices":branches,
                "complete_rules": count(&branches)}),
            )
        };
        rows.push(json!({
            "rule":rule,"step": if halves {1} else {2},
            "views":cmp.views, "equal_split":equal,
            "unconditional":cases(&menu[0])?,"meter":cases(&menu[1])?,
            "assessment":cases(&menu[2])?,"meter_with_blank":cases(&questions(&cmp, true)[1])?,
        }));
    }
    Ok(json!({
        "unit":"half credits", "bill":BILL,"meter_fee":0,
        "scope":"Fictional. Build on every listed reply. Stop for review on unlisted replies.",
        "benefits": PROFILES.map(|(_,_,north,south)| [north,south]),
        "payments":"North pays the indicated amount. South pays the rest.",
        "cases":rows
    }))
}

fn main() -> Result<(), String> {
    let g = model()?;
    let args: Vec<_> = std::env::args().skip(1).collect();
    if args == ["--json"] {
        println!("{}", export(&g)?);
        return Ok(());
    }
    if args == ["--decisions"] {
        let mut reports = vec![];
        for (term, halves) in TERMS {
            let c = forecasts(&g, term)?;
            for q in &questions(&c, false) {
                reports.push(building(&c, q, halves)?);
            }
            reports.push(building(&c, &questions(&c, true)[1], halves)?);
        }
        // Leave the participation rule open. No acceptance or veto follows.
        let views = PROFILES.map(|(n, s, _, _)| [COST, n, s]);
        let c = g.compare(&views.each_ref().map(|v| v.as_slice()))?;
        reports.push(building(&c, &questions(&c, false)[1], true)?);
        println!(
            "{}",
            serde_json::to_string(&reports).map_err(|e| e.to_string())?
        );
        return Ok(());
    }
    if !args.is_empty() {
        return Err("usage: agreement [--json | --decisions]".into());
    }
    println!("Two fictional towns want to build under every listed forecast.");
    println!("North pays x credits. South pays 12 minus x. Staff hours are budgeted separately.");
    println!(
        "S permits (5,11) or (8,8). N permits (8,8) or (11,5). The first benefit goes to North."
    );
    println!("An unlisted reply stops the process for review.");
    for (rule, halves) in TERMS {
        let cmp = forecasts(&g, rule)?;
        let menu = questions(&cmp, false);
        let equal = plan(&cmp, &offer(BILL / 2), &menu)?;
        println!(
            "\n{rule}. {}",
            if halves {
                "Half credits allowed."
            } else {
                "Whole credits only."
            }
        );
        println!(
            "Deciding whether both would accept 6 each takes {} hours.",
            equal.cost.unwrap()
        );
        for q in &menu {
            let branches = choices(&cmp, q, halves)?;
            let policies = count(&branches).expect("complete fixture");
            println!(
                "  {} ({} h) gives {policies} complete payment {}.",
                q.name(),
                q.cost.unwrap(),
                if policies == 1 { "rule" } else { "rules" }
            );
            if q.name() == "meter" {
                for (reply, cell) in branches {
                    let shares = cell.accepted.into_iter().map(credits).collect::<Vec<_>>();
                    if shares.is_empty() {
                        println!("    On {reply}, no amount works in both forecasts.");
                    } else {
                        println!("    On {reply}, North can pay {}.", shares.join(" or "));
                    }
                }
            }
        }
        let failure = choices(&cmp, &questions(&cmp, true)[1], halves)?;
        let cancel = match failure["blank"].cancellation {
            Status::Supported => "Both would accept cancelling.",
            Status::Refuted => "Cancelling would give no gain.",
            _ => "Acceptance of cancellation is unresolved.",
        };
        println!(
            "  With a possible blank in every forecast, {} building rules remain. {cancel}",
            count(&failure).unwrap()
        );
    }
    Ok(())
}

#[cfg(test)]
#[path = "../experiments/014-agreement/checks.rs"]
mod tests;
