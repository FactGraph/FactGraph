//! A check of Edward Sang's claim in the Journal of the Institute of Actuaries.
#[path = "../experiments/012-logarithms/pencil.rs"]
mod pencil;
#[path = "../experiments/012-logarithms/sweep.rs"]
mod sweep;
use sweep::{FIRST, LAST, detection, digest, hits, seven};

fn main() -> Result<(), String> {
    let mut table = (FIRST..=LAST).map(seven).collect::<Result<Vec<_>, _>>()?;
    println!(
        "{} rounded values, {} triples",
        table.len(),
        table.len() - 2
    );
    println!("SHA-256 {}", digest(&table));
    let original = hits(&table, FIRST);
    println!("Flags before any change: {original:?}");
    for n in original {
        let i = (n - FIRST) as usize;
        println!(
            "At {n} the three scaled values are {:?}",
            &table[i - 1..=i + 1]
        );
    }
    for (n, printed) in [(52943, 47_238_086), (24626, 43_913_940)] {
        let i = (n - FIRST) as usize;
        let was = std::mem::replace(&mut table[i], printed);
        println!(
            "Only {n} changed from {was} to {printed}: {:?}",
            hits(&table, FIRST)
        );
        table[i] = was;
    }
    println!("Try each one-unit change separately. Count only new flags.");
    println!("{:?}", detection(&table));
    println!("\nFollow-up using second differences, with no logarithms in the repair step.");
    for mut page in pencil::bombay() {
        let diagnosis = page.diagnose(4);
        println!(
            "Starting at {}: {} failed triples. Common rows: {:?}.",
            page.first,
            diagnosis.failures.len(),
            diagnosis.suspects
        );
        println!(
            "Single changes that pass all checks (row, replacement): {:?}",
            diagnosis.repairs
        );
    }
    let mut clean = pencil::Page {
        first: FIRST,
        values: table,
    };
    for h in [1, 4] {
        println!("Spacings 1 through {h}: {:?}", clean.trial(h));
    }
    Ok(())
}
