//! Which complete stories can honour all the depot's active supports?
//!
//! This example makes an extra demand. In each story, a standing route
//! has to give the true order. The engine itself permits contested claims.
//! Here we retract a leaf to model a false flag. In other uses one might
//! withdraw evidence simply because it has yet to be checked.
use factgraph::support::{AFTER, BEFORE, INDEPENDENT, LOCAL, LOG, RELIABLE, UTC, depot};
use serde_json::json;

fn main() -> Result<(), String> {
    let mut g = depot();
    let leaves = [
        "Wire report",
        "Herald report",
        "Courier report",
        RELIABLE,
        LOG,
    ];
    let utc = g.snapshot(&[UTC, INDEPENDENT])?;
    let local = g.snapshot(&[LOCAL, INDEPENDENT])?;
    // Use the five credences as rates for the whole forecast. The route
    // probabilities below are a different calculation in a fixed view.
    let rates = leaves.map(|name| {
        utc.leaves
            .iter()
            .find(|l| l.name == name)
            .unwrap()
            .credence
            .unwrap()
    });

    // Each setting selects which routes fire. In a setting where neither
    // side has support, both orders are possible.
    let mut stories = vec![];
    for mask in 0..32 {
        let [a, b, c, guard, log] = std::array::from_fn(|i| mask & (1 << i) != 0);
        for (i, name) in leaves.iter().enumerate() {
            if mask & (1 << i) == 0 {
                g.retract(name)?;
            } else {
                g.restore(name)?;
            }
        }
        for (clock, u) in [(LOCAL, false), (UTC, true)] {
            let s = g.snapshot(&[clock])?;
            for early in [false, true] {
                if !s.claim(if early { AFTER } else { BEFORE }).holds {
                    stories.push([a, b, c, guard, log, u, early]);
                }
            }
        }
    }

    match std::env::args().nth(1).as_deref() {
        Some("--json") => println!(
            "{}",
            json!({
                "columns": ([leaves.as_slice(), &[UTC, BEFORE]].concat()),
                "rates": rates,
                "stories": stories,
                "utc_conflicts": utc.nogoods,
                "utc_repairs": utc.repairs,
                "route_probabilities": {
                    "local_before": local.claim(BEFORE).some_support_stands,
                    "utc_before": utc.claim(BEFORE).some_support_stands,
                    "utc_after": utc.claim(AFTER).some_support_stands,
                }
            })
        ),
        None => {
            println!(
                "{} of 128 stories make every active conclusion true.",
                stories.len()
            );
            println!("When the clock uses UTC, these routes conflict:");
            for set in &utc.nogoods {
                println!("  {}", set.join(" + "));
            }
            println!(
                "With independent observations the chances of active support in that view are"
            );
            for name in [BEFORE, AFTER] {
                println!(
                    "  {:.2}%  {name}",
                    100. * utc.claim(name).some_support_stands.unwrap()
                );
            }
            println!("These events can overlap. The two orders cannot.");
        }
        _ => return Err("usage: forecasts [--json]".into()),
    }
    Ok(())
}
