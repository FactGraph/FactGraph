//! Replay the two-judge forecast in experiments/010-judges.
#[path = "../experiments/010-judges/case.rs"]
mod case;

fn main() -> Result<(), String> {
    let checked = case::verify::recorded()?;
    let report = case::report(&checked)?;
    if std::env::args().any(|s| s == "--json") {
        println!(
            "{}",
            serde_json::to_string_pretty(&report).map_err(|e| e.to_string())?
        );
        return Ok(());
    }
    println!("{}\n{}\n", report.run.description, checked.id());
    println!("Counts per 400. The last two columns show what follows on this grid.");
    println!(
        "{:16} {:14} {:15} {:12} negative ≤ 8%",
        "Conditions", "Both against", "Negative mean", "Both = 4%"
    );
    for (r, row) in report.readings.iter().zip(&checked.value().output.rows) {
        let range = |b: &case::verify::Range| format!("{}..{}", b.lower.count, b.upper.count);
        println!(
            "{:16} {:14} {:15} {:12} {:?}",
            r.name,
            range(&row.both),
            range(&row.negative),
            format!("{:?}", r.four),
            r.eight
        );
    }
    println!("\nThe expected mean score is 0.5. The merits of the proposal stay open.");
    let [under, over] = report.inquiry.class_sizes;
    println!(
        "Of the {} grid forecasts passing both tests, {under} have a loss rate at or below 8% and {over} above.",
        under + over
    );
    println!("These are counts of tables. We have assigned no probabilities to them.");
    println!(
        "With illustrative costs and exact answers, the cheapest question separating these grid forecasts is"
    );
    for bundle in &report.inquiry.plan.bundles {
        println!("  {}", bundle.join(" + "));
    }
    println!(
        "If the answers can be missing, there is no guaranteed way to tell these forecasts apart."
    );
    Ok(())
}
