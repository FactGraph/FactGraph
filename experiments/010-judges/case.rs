//! Read five hypothetical forecasts. No real verdict enters this graph.
#[path = "verify.rs"]
pub mod verify;
use factgraph::computation::Checked;
use factgraph::questions::{Plan, Question, plan};
use factgraph::support::{Graph, Status};
use serde::Serialize;
use verify::{Condition, Table, Verified};

pub const RULE: &str = "The fictional panel allows a draw.";
pub const MARGINS: &str = "For each judge, 20% against, 10% draw and 70% for.";
pub const GRID: &str = "Every joint probability is a multiple of 1/400.";
pub const SCALE: &str = "Use scores of minus one, zero and one.";
pub const SCORES: &str = "The signed scores have zero covariance.";
pub const INDICATORS: &str = "The two indicators of a vote against have zero covariance.";
pub const INDEPENDENT: &str = "The complete verdicts are independent.";
pub const FOUR: &str = "The chance of two votes against is exactly 4%.";
pub const EIGHT: &str = "The chance of a negative mean is at most 8%.";
pub const ABOVE: &str = "The chance of a negative mean is above 8%.";
pub const MERITS: &str = "The proposal deserves to fail.";
pub const MEAN: &str = "The expected mean score is 0.5.";
pub const JOINT_SET: &str = "All grid forecasts passing both covariance tests have been listed.";
pub const DRAW_CHECK: &str = "How many double draws does the model predict per 400?";
pub const NAMES: [&str; 5] = ["margins", "scores", "indicators", "both", "independent"];
pub const VIEWS: [&[&str]; 5] = [
    &[MARGINS, GRID, SCALE],
    &[MARGINS, GRID, SCALE, SCORES],
    &[MARGINS, GRID, SCALE, INDICATORS],
    &[MARGINS, GRID, SCALE, SCORES, INDICATORS],
    &[MARGINS, GRID, SCALE, INDEPENDENT],
];

fn scope(requires: &[Condition], uses_score: bool) -> Vec<&'static str> {
    // Every required condition is a closed enum. A new condition must
    // acquire a mapping here before the importer compiles.
    let mut conditions = vec![MARGINS, GRID];
    if uses_score || requires.contains(&Condition::Scores) {
        conditions.push(SCALE);
    }
    for requirement in requires {
        conditions.push(match requirement {
            Condition::Scores => SCORES,
            Condition::Indicators => INDICATORS,
            Condition::Independent => INDEPENDENT,
        });
    }
    conditions
}

/// Bounds stay true under stronger assumptions. Tightness belongs to the
/// models used to compute each row, so only inequalities propagate here.
pub fn graph(run: &Checked<Verified>) -> Result<Graph, String> {
    let mut g = Graph::new();
    run.record(&mut g, 1.)?;
    g.observe(RULE, 1.)?;
    for premise in [MARGINS, GRID, SCALE, SCORES, INDICATORS, INDEPENDENT] {
        g.assume(premise)?;
    }
    for target in [FOUR, EIGHT, ABOVE, MERITS] {
        g.claim(target)?;
    }
    g.oppose("Incompatible answers about the 8% threshold", EIGHT, ABOVE)?;
    // The expected score follows from the individual totals alone.
    // No discretisation of the joint distribution is needed.
    g.result(MEAN, run.id(), &[MARGINS, SCALE])?;
    // The Rust check retains these tables for the question planner.
    g.result(JOINT_SET, run.id(), VIEWS[3])?;
    for (name, row) in NAMES.iter().zip(&run.value().output.rows) {
        for (label, range, target, uses_score) in [
            ("both against", &row.both, FOUR, false),
            ("negative mean", &row.negative, EIGHT, true),
        ] {
            let (lo, hi) = (range.lower.count, range.upper.count);
            let result = format!("{name} / {label} lies within {lo} to {hi} per 400");
            g.result(&result, run.id(), &scope(&row.requires, uses_score))?;
            if (uses_score && hi <= 32) || (!uses_score && lo == 16 && hi == 16) {
                g.support(target, &[&result])?;
            }
        }
    }
    Ok(g)
}

#[derive(Serialize)]
pub struct Reading {
    pub name: String,
    pub four: Status,
    pub eight: Status,
    pub merits: Status,
    pub mean: Status,
    pub view: Vec<String>,
    pub four_support: Vec<Vec<String>>,
}

#[derive(Serialize)]
pub struct Inquiry {
    pub record: String,
    pub conditions: Vec<&'static str>,
    pub interpretation: &'static str,
    pub classes: [&'static str; 2],
    /// Counts in the two classes are counts of grid points. Neither
    /// class has a probability attached to it.
    pub class_sizes: [usize; 2],
    pub examples: [Table; 2],
    pub candidates: Vec<Question>,
    pub plan: Plan,
    pub without_joint_counts: Plan,
    pub with_uncertain_replies: Plan,
}

/// Ask about the forecast itself. The two views name classes of joint
/// tables. The reply sets include every table in each class.
/// Reject both a wider and a narrower scope. Even a stronger assumption
/// such as independence can change which replies are possible.
pub fn inquiry(run: &Checked<Verified>, mut g: Graph, view: &[&str]) -> Result<Inquiry, String> {
    let origin = g.check(view, JOINT_SET)?;
    let leaves = origin.witness.unwrap_or_default();
    if view.len() != VIEWS[3].len()
        || !VIEWS[3].iter().all(|p| view.contains(p))
        || origin.status != Status::Supported
        || leaves.len() != view.len() + 1
        || !view
            .iter()
            .chain([&run.id()])
            .all(|p| leaves.iter().any(|s| s == p))
    {
        return Err("the listed forecasts do not apply to this view or record".into());
    }
    let (under, over): (Vec<_>, Vec<_>) = run
        .value()
        .joint
        .iter()
        .partition(|t| verify::counts(t)[1] <= 32);
    let classes: [Vec<&Table>; 2] = [under, over];
    if classes.iter().any(Vec::is_empty) {
        return Err("the threshold does not split these forecasts".into());
    }
    let names = [
        "The table belongs to the class at or below the threshold.",
        "The table belongs to the class above the threshold.",
    ];
    for name in names {
        g.assume(name)?;
    }
    g.conflict("A forecast belongs to only one class", &names)?;
    let mut views = [view.to_vec(), view.to_vec()];
    for (k, target) in [EIGHT, ABOVE].iter().enumerate() {
        views[k].push(names[k]);
        // These are alternative answers we want to separate. Neither
        // classification is evidence about any particular pair of judges.
        g.support(target, &[names[k], SCALE])?;
    }
    let comparison = g.compare(&[&views[0], &views[1]])?;
    let question = |name: &str, cost, answer: fn(&Table) -> u16| {
        Question::stated(
            &comparison,
            name,
            Some(cost),
            classes
                .iter()
                .map(|tables| {
                    let mut counts: Vec<_> = tables.iter().map(|t| answer(t)).collect();
                    counts.sort_unstable();
                    counts.dedup();
                    counts.iter().map(u16::to_string).collect()
                })
                .collect(),
        )
    };
    let candidates = vec![
        question("How often does judge A vote against per 400?", 1, |t| {
            t[0].iter().sum()
        }),
        question("How many double votes against per 400?", 1, |t| t[0][0]),
        question(
            "How often does A vote against and B draw per 400?",
            1,
            |t| t[0][1],
        ),
        question(DRAW_CHECK, 2, |t| t[1][1]),
        question("How many mixed draw and against pairs per 400?", 3, |t| {
            t[0][1] + t[1][0]
        }),
        question("How many double votes for per 400?", 4, |t| t[2][2]),
    ];
    let uncertain = candidates
        .iter()
        .map(|q| {
            let mut replies = q.replies().to_vec();
            for answers in &mut replies {
                answers.push("missing".into());
            }
            Question::stated(&comparison, q.name(), q.cost, replies)
        })
        .collect::<Vec<_>>();
    let ends = &run.value().output.rows[3].negative;
    Ok(Inquiry {
        record: run.id().into(),
        conditions: VIEWS[3].to_vec(),
        interpretation: "Ask for exact forecast probabilities per 400. Costs are invented. Class sizes count tables and carry no odds. In the uncertain variant, any answer may be missing.",
        classes: ["Negative mean at most 8%", "Negative mean above 8%"],
        class_sizes: [classes[0].len(), classes[1].len()],
        examples: [ends.lower.table, ends.upper.table],
        plan: plan(&comparison, EIGHT, &candidates)?,
        without_joint_counts: plan(&comparison, EIGHT, &candidates[..1])?,
        with_uncertain_replies: plan(&comparison, EIGHT, &uncertain)?,
        candidates,
    })
}

#[derive(Serialize)]
pub struct Report {
    pub run: CheckedReport,
    pub readings: Vec<Reading>,
    pub inquiry: Inquiry,
    pub catalogue: Vec<factgraph::support::Entry>,
}

#[derive(Serialize)]
pub struct CheckedReport {
    pub description: &'static str,
    pub id: String,
    pub receipt: serde_json::Value,
    pub verified: serde_json::Value,
}

pub fn report(run: &Checked<Verified>) -> Result<Report, String> {
    let g = graph(run)?;
    let mut readings = vec![];
    for (s, name) in g.compare(&VIEWS)?.snapshots.iter().zip(NAMES) {
        readings.push(Reading {
            name: name.into(),
            four: s.claim(FOUR).status,
            eight: s.claim(EIGHT).status,
            mean: s.claim(MEAN).status,
            merits: s.claim(MERITS).status,
            view: s.view.clone(),
            four_support: s.claim(FOUR).support.clone(),
        });
    }
    Ok(Report {
        run: CheckedReport {
            description: "Checked grid bounds for two judges and a fixed forecast.",
            id: run.id().into(),
            receipt: serde_json::to_value(run.receipt()).map_err(|e| e.to_string())?,
            verified: serde_json::to_value(run.value()).map_err(|e| e.to_string())?,
        },
        readings,
        catalogue: g.catalogue(),
        inquiry: inquiry(run, g, VIEWS[3])?,
    })
}
