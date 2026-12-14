//! What can we learn about twelve checks from pairwise counts alone?
//! All inputs are invented. See experiments/016-shared for the enumeration.
use factgraph::questions::{Question, plan};
use factgraph::support::{Graph, Status};
use serde::Serialize;
use std::collections::BTreeMap;

const INPUTS: &str = "ABCDEFGHIJKL";
const INDEPENDENT: &str = "The twelve inputs fail mutually independently";
const STANDS: &str = "At least one of the twelve checks retains all its inputs";
const VULNERABLE: &str = "Four failed inputs can disable all twelve checks";
const TOLERANT: &str = "Every loss of four inputs leaves a complete check";
type Layout = [String; 12];

fn layouts() -> Result<BTreeMap<String, Layout>, String> {
    serde_json::from_str(include_str!("../experiments/016-shared/layouts.json"))
        .map_err(|e| e.to_string())
}

/// Each letter denotes the same input everywhere within one layout.
/// The event is loss of support. The underlying claim can still be true.
fn build(paths: &Layout, failure_f: f64) -> Result<Graph, String> {
    let mut g = Graph::new();
    for c in INPUTS.chars() {
        let p = if c == 'F' { failure_f } else { 0.5 };
        g.observe(&c.to_string(), 1.0 - p)?;
    }
    g.independent(INDEPENDENT)?;
    g.claim(STANDS)?;
    for path in paths {
        let letters: Vec<_> = path.chars().map(|c| c.to_string()).collect();
        if letters.len() != 3 || !letters.windows(2).all(|p| p[0] < p[1]) {
            return Err(format!("expected three distinct letters in order: {path}"));
        }
        g.support(
            STANDS,
            &letters.iter().map(String::as_str).collect::<Vec<_>>(),
        )?;
    }
    Ok(g)
}

#[derive(Serialize)]
struct Analysis {
    disjoint: usize,
    minimal_cuts: Vec<String>,
    /// No numerical answer without the extra assumption.
    failure_without_independence: Option<f64>,
    /// In both models all other inputs fail with probability 1/2.
    failure_f_half: f64,
    failure_f_eighth: f64,
}

fn analyse(paths: &Layout) -> Result<Analysis, String> {
    let g = build(paths, 0.5)?;
    let snapshot = g.snapshot(&[])?;
    let s = snapshot.claim(STANDS);
    let probability = |g: &Graph| {
        g.snapshot(&[INDEPENDENT])?
            .claim(STANDS)
            .some_support_stands
            .map(|p| 1. - p)
            .ok_or_else(|| "no probability under independence".to_owned())
    };
    Ok(Analysis {
        disjoint: s.disjoint_supports,
        minimal_cuts: s.cuts.iter().map(|names| names.concat()).collect(),
        failure_without_independence: s.some_support_stands.map(|p| 1. - p),
        failure_f_half: probability(&g)?,
        failure_f_eighth: probability(&build(paths, 0.125)?)?,
    })
}

fn overlaps(a: &str, b: &str) -> usize {
    a.chars().filter(|&c| b.contains(c)).count()
}

/// Try each triple as a single question about a common input. The two
/// readings of the pair counts allow different lists of layouts. Only
/// reconstruct.py checks whether the supplied lists are exhaustive.
fn decisive(
    layouts: &BTreeMap<String, Layout>,
    analyses: &BTreeMap<String, Analysis>,
    exact_counts: bool,
) -> Result<Vec<[usize; 3]>, String> {
    let mut g = Graph::new();
    g.claim(VULNERABLE)?;
    g.claim(TOLERANT)?;
    g.oppose("Opposite answers", VULNERABLE, TOLERANT)?;
    let mut views = vec![];
    let mut candidates = vec![];
    for (name, paths) in layouts {
        let mut fits = true;
        for (i, path) in paths.iter().enumerate() {
            for (j, other) in paths[..i].iter().enumerate() {
                let expected = overlaps(&layouts["X"][i], &layouts["X"][j]);
                let count = overlaps(path, other);
                fits &= if exact_counts {
                    count == expected
                } else {
                    (count == 0) == (expected == 0)
                };
            }
        }
        if !fits {
            continue;
        }
        let vulnerable = analyses[name].minimal_cuts.iter().any(|c| c.len() <= 4);
        g.assume(name)?;
        g.support(if vulnerable { VULNERABLE } else { TOLERANT }, &[name])?;
        views.push([name.as_str()]);
        candidates.push(paths);
    }
    let c = g.compare(&views.iter().map(|v| v.as_slice()).collect::<Vec<_>>())?;
    let mut out = vec![];
    for i in 0..12 {
        for j in i + 1..12 {
            for k in j + 1..12 {
                let subset = [i + 1, j + 1, k + 1];
                let answers = candidates
                    .iter()
                    .map(|paths| {
                        let shared = paths[i]
                            .chars()
                            .any(|ch| paths[j].contains(ch) && paths[k].contains(ch));
                        vec![shared.to_string()]
                    })
                    .collect();
                let question = Question::stated(
                    &c,
                    &format!("Shared input in {subset:?}?"),
                    Some(1),
                    answers,
                );
                let p = plan(&c, VULNERABLE, &[question])?;
                if p.pairs.is_empty()
                    || !p
                        .statuses
                        .iter()
                        .all(|s| matches!(s, Status::Supported | Status::Refuted))
                {
                    return Err("the listed layouts must disagree on the four-input test".into());
                }
                if p.cost == Some(1) {
                    out.push(subset);
                }
            }
        }
    }
    Ok(out)
}

fn main() -> Result<(), String> {
    let data = layouts()?;
    let args: Vec<_> = std::env::args().skip(1).collect();
    if args == ["--withdrawals"] {
        // Here a letter identifies the same physical file across versions.
        // No probabilities or assumption of independence enter this test.
        let files: Vec<_> = INPUTS.chars().map(|c| c.to_string()).collect();
        let leaves: Vec<_> = files.iter().map(String::as_str).collect();
        let diff = |old: &str, new: &str| {
            build(&data[old], 0.5)?.withdrawal_diff(&build(&data[new], 0.5)?, &[], STANDS, &leaves)
        };
        let report = serde_json::json!({"XY": diff("X", "Y")?, "UV": diff("U", "V")?});
        println!("{report}");
        return Ok(());
    }
    let mut results = BTreeMap::new();
    for (name, paths) in &data {
        results.insert(name.clone(), analyse(paths)?);
    }
    let counted = decisive(&data, &results, true)?;
    let yes_no = decisive(&data, &results, false)?;
    if args == ["--json"] {
        println!(
            "{}",
            serde_json::json!({
                "scope": "Twelve invented checks. One failed input disables a check. Probabilities assume mutually independent failures. All except F fail with probability one half.",
                "layouts": results, "counted": counted, "yes_no": yes_no
            })
        );
    } else if args.is_empty() {
        for name in ["X", "Y"] {
            let r = &results[name];
            let cut = r.minimal_cuts.iter().min_by_key(|s| s.len()).unwrap();
            println!(
                "{name}: {} disjoint checks. A smallest set that disables all twelve is {cut} ({} inputs).",
                r.disjoint,
                cut.len()
            );
        }
        println!("Triples that settle whether four failures can disable all checks:");
        println!("With exact pair counts: {counted:?}");
        println!("With only yes or no:    {yes_no:?}");
        println!(
            "If the input failures are mutually independent and each probability is 1/2 except F:"
        );
        for name in ["X", "Y"] {
            let r = &results[name];
            println!(
                "{name}: chance of losing every check is {:.8} at F = 1/2 and {:.8} at F = 1/8.",
                r.failure_f_half, r.failure_f_eighth
            );
        }
    } else {
        return Err("usage: shared [--json | --withdrawals]".into());
    }
    Ok(())
}
