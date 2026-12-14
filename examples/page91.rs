//! Re-run the page 91 investigation without evaluating an absolute logarithm.
#[path = "../experiments/012-logarithms/page.rs"]
mod page;

use factgraph::support::{Graph, Status};
use page::{CLAIMS, EVIDENCE, SOURCE, TASK, VIEWS};

fn report(g: &Graph, view: usize, label: &str) -> Result<(), String> {
    let s = g.snapshot(VIEWS[view])?;
    println!("\n{label}");
    for name in CLAIMS {
        let r = s.claim(name);
        println!("{:?}  {name} ({} routes)", r.status, r.support.len());
    }
    println!("{:?}  {TASK}", s.claim(TASK).status);
    assert_eq!(s.claim(SOURCE).status, Status::Open);
    Ok(())
}

fn main() -> Result<(), String> {
    match std::env::args().nth(1).as_deref() {
        Some("--css") => {
            print!("{}", page::stylesheet()?);
            return Ok(());
        }
        Some("--json") => {
            println!("{}", page::exhibit()?);
            return Ok(());
        }
        Some("--reasons") => {
            let all = page::graph(&page::read())?.compare(&VIEWS)?;
            println!(
                "{}",
                serde_json::to_string_pretty(&all).map_err(|e| e.to_string())?
            );
            return Ok(());
        }
        Some(s) => return Err(format!("unexpected option {s}")),
        None => {}
    }
    let mut g = page::graph(&page::read())?;
    println!(
        "Page 91. Only the selected readings and the bounds on their differences enter this check."
    );
    report(&g, 0, "No limit on errors")?;
    report(
        &g,
        1,
        "At most one bad entry, counting a digit and its mark together",
    )?;
    g.retract(EVIDENCE[5])?;
    report(&g, 1, "The dot at 52931 becomes unreadable")?;
    g.retract(EVIDENCE[0])?;
    report(&g, 1, "We also lose 52922")?;
    g.restore(EVIDENCE[0])?;
    g.retract(EVIDENCE[6])?;
    report(
        &g,
        1,
        "Both marks are missing, but all five numbers are legible",
    )?;
    g.restore(EVIDENCE[5])?;
    g.restore(EVIDENCE[6])?;
    report(&g, 2, "All readings, allowing two bad entries")?;
    println!("\nOpen in every view: {SOURCE}");
    Ok(())
}
