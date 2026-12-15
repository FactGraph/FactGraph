//! Round 27. Keep the shared roll visible and ask for a real surviving witness.
//! Run with cargo run --locked --release --example representatives.

use factgraph::document::Document;
use factgraph::support::{Check, Status};
use std::time::Instant;

const RECORD: &str = include_str!("../experiments/019-paragraph/record.graph");
const TARGET: &str =
    "At least one no on the roll came from a delegation that backed the whole in its statement";
const ROLL: &str = "Paragraph 8 roll on page 7";
const REPORTS: [&str; 4] = [
    "Iran joins consensus on pages 7 and 8",
    "Argentina supports consensus on page 8",
    "Russia joins consensus on page 9",
    "Belarus supports adoption on page 9",
];

fn record() -> Result<(), String> {
    let mut factored = format!("observation | {ROLL}\nclaim | {TARGET}\nclaim | Any statement\n");
    let mut short = format!("observation | {ROLL}\nclaim | {TARGET}\n");
    for (i, name) in REPORTS.iter().enumerate() {
        let leaf = format!("observation | {name}\n");
        factored += &leaf;
        short += &leaf;
        factored += &format!("support | Any statement | {name}\n");
        if i > 0 {
            short += &format!("support | {TARGET} | {ROLL} ; {name}\n");
        }
    }
    factored += &format!("support | {TARGET} | {ROLL} ; Any statement\n");
    let names = std::iter::once(ROLL).chain(REPORTS).collect::<Vec<_>>();
    let mut disagreements = vec![];
    for mask in 0..32 {
        let mut original = Document::parse(RECORD)?;
        let mut compact = Document::parse(&factored)?;
        let mut pruned = Document::parse(&short)?;
        for (i, name) in names.iter().enumerate() {
            if mask & (1 << i) != 0 {
                for doc in [&mut original, &mut compact, &mut pruned] {
                    doc.withdraw(name)?;
                }
            }
        }
        let full = original.graph().check(&original.view(), TARGET)?;
        let other = compact.graph().check(&[], TARGET)?;
        let selection = pruned.graph().check(&[], TARGET)?;
        assert_eq!(full.status, other.status);
        // Compare all live explanations as well as the single witness.
        let arguments = |doc: &Document| -> Result<Vec<Vec<String>>, String> {
            let mut list = doc
                .reading()?
                .snapshot
                .claims
                .into_iter()
                .find(|s| s.name == TARGET)
                .unwrap()
                .support;
            list.iter_mut().for_each(|a| a.sort());
            list.sort();
            Ok(list)
        };
        let reasons = arguments(&original)?;
        assert_eq!(reasons, arguments(&compact)?);
        assert_eq!(
            reasons.len(),
            if mask & 1 == 1 {
                0
            } else {
                4 - (mask as u32).count_ones() as usize
            }
        );
        for ans in [&full, &other] {
            if let Some(mut example) = ans.witness.clone() {
                example.sort();
                assert!(reasons.contains(&example));
            } else {
                assert!(reasons.is_empty());
            }
        }
        if full.status != selection.status {
            disagreements.push(mask);
            let example = full.witness.unwrap();
            assert!(example.iter().any(|x| x == REPORTS[0]));
            assert_eq!(selection.status, Status::Open);
            println!("The shortened list missed {example:?}");
        }
    }
    assert_eq!(disagreements, [0b11100]);
    println!("Original and factored rules agreed on all 32 verdicts and every surviving argument.");
    Ok(())
}

// A witness explains one side only. Ask both sides and try dropping each
// candidate against the rest of the full, unpruned record.
fn van() -> Result<(), String> {
    let early = "The van arrived before the bell";
    let late = "The van arrived after the bell";
    let leaves = [
        "Courier report",
        "Herald report",
        "Wire report",
        "Gate log at 21:04",
        "The guard identified the right van",
        "The log uses UTC",
    ];
    let read = |mask: usize| -> Result<_, String> {
        let mut doc = Document::parse(include_str!("../docs/try/depot.graph"))?;
        for (i, x) in leaves.iter().enumerate() {
            if mask & (1 << i) != 0 {
                doc.withdraw(x)?;
            }
        }
        Ok(doc)
    };
    let mut candidates = 0;
    let mut exhaustive = 0;
    let mut changed = 0;
    let mut missed = 0;
    for mask in 0..64 {
        let doc = read(mask)?;
        let yes = doc.graph().check(&doc.view(), early)?;
        let no = doc.graph().check(&doc.view(), late)?;
        let cases = match (yes.witness.is_some(), no.witness.is_some()) {
            (true, true) => Status::Contested,
            (true, false) => Status::Supported,
            (false, true) => Status::Refuted,
            (false, false) => Status::Open,
        };
        assert_eq!(yes.status, cases);
        let possible = |x: &str| {
            [&yes, &no]
                .iter()
                .any(|c| c.witness.as_ref().is_some_and(|s| s.iter().any(|t| t == x)))
        };
        for (i, x) in leaves.iter().enumerate() {
            if mask & (1 << i) == 0 {
                exhaustive += 1;
                candidates += usize::from(possible(x));
                let after = read(mask | (1 << i))?;
                if after.graph().check(&after.view(), early)?.status != yes.status {
                    changed += 1;
                    if !yes
                        .witness
                        .as_ref()
                        .is_some_and(|s| s.iter().any(|t| t == x))
                    {
                        missed += 1;
                    }
                    assert!(possible(x), "missed {x} at {mask}");
                }
            }
        }
    }
    assert_eq!((exhaustive, candidates, changed, missed), (192, 88, 72, 32));
    println!(
        "Van: {candidates} candidates among {exhaustive} single withdrawals. They caught all {changed} status changes. One side missed {missed}."
    );
    Ok(())
}

fn paired(eight: bool) -> String {
    let mut s = "claim | Pass\n".to_string();
    for i in 0..70 {
        s += &format!("assumption | W{i}\n");
    }
    if eight {
        let groups = (0u8..=255)
            .filter(|m| m.count_ones() == 4 && m & 1 != 0)
            .collect::<Vec<_>>();
        assert_eq!(groups.len(), 35);
        for row in 0..8 {
            let names = groups
                .iter()
                .enumerate()
                .map(|(i, g)| {
                    let second = g & (1 << row) == 0;
                    format!("W{}", 2 * i + usize::from(second))
                })
                .collect::<Vec<_>>();
            s += &format!("support | Pass | {}\n", names.join(" ; "));
        }
    } else {
        let mut requirements = vec![];
        for i in 0..35 {
            let name = format!("Check {i}");
            s += &format!("claim | {name}\n");
            for j in [2 * i, 2 * i + 1] {
                s += &format!("support | {name} | W{j}\n");
            }
            requirements.push(name);
        }
        s += &format!("support | Pass | {}\n", requirements.join(" ; "));
    }
    s
}

fn validate(answer: &Check, allowed: &[bool]) {
    let ok = allowed.as_chunks::<2>().0.iter().all(|p| p[0] || p[1]);
    assert_eq!(
        answer.status,
        if ok { Status::Supported } else { Status::Open }
    );
    assert_eq!(ok, answer.witness.is_some());
    if let Some(witness) = &answer.witness {
        let mut seen = [false; 35];
        for leaf in witness {
            let i: usize = leaf.strip_prefix('W').unwrap().parse().unwrap();
            assert!(allowed[i] && !seen[i / 2]);
            seen[i / 2] = true;
        }
        assert!(seen.into_iter().all(|hit| hit));
    }
}

fn check_pairs(eight: bool) -> Result<(), String> {
    // Every question takes the same 70 named inputs. No expanded label.
    let start = Instant::now();
    let doc = Document::parse(&paired(eight))?;
    let names = doc.view();
    let built = start.elapsed();
    let mut questions = vec![[true; 70]];
    for i in 0..70 {
        let mut single = [true; 70];
        single[i] = false;
        questions.push(single);
        for j in i + 1..70 {
            let mut pair = single;
            pair[j] = false;
            questions.push(pair);
        }
    }
    assert_eq!(questions.len(), 2486);
    let begin = Instant::now();
    let mut answers = vec![];
    for keep in &questions {
        let view = names
            .iter()
            .zip(keep)
            .filter_map(|(&w, &on)| on.then_some(w))
            .collect::<Vec<_>>();
        answers.push(doc.graph().check(&view, "Pass")?);
    }
    let elapsed = begin.elapsed();
    for (answer, keep) in answers.iter().zip(&questions) {
        validate(answer, keep);
    }
    let cases = answers.iter().filter(|a| a.witness.is_some()).count();
    assert_eq!(cases, 2451);
    println!(
        "{}: build {built:?}, 2486 views including {cases} witnesses {elapsed:?}",
        if eight { "8 rows" } else { "35 pairs" }
    );
    Ok(())
}

fn main() -> Result<(), String> {
    record()?;
    van()?;
    check_pairs(false)?;
    check_pairs(true)
}
