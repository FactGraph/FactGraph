//! Cross-check solve.py by enumerating *asymmetric* integer tables.
//! The separate proof in proof/Judges.lean bounds all real entries.
use factgraph::computation::{self, Checked};
use serde::{Deserialize, Serialize};

pub type Table = [[u16; 3]; 3];

#[derive(Deserialize)]
#[serde(deny_unknown_fields)]
pub struct Forecast {
    outcomes: [String; 3],
    weights: [u16; 3],
    scores: [i8; 3],
}

#[derive(Clone, Copy, Debug, Deserialize, Serialize, PartialEq, Eq)]
#[serde(rename_all = "lowercase")]
pub enum Condition {
    Scores,
    Indicators,
    Independent,
}
use Condition::*;

const SCOPES: [&[Condition]; 5] = [
    &[],
    &[Scores],
    &[Indicators],
    &[Scores, Indicators],
    &[Independent],
];

#[derive(Clone, Debug, Deserialize, Serialize)]
#[serde(deny_unknown_fields)]
pub struct End {
    pub count: u16,
    pub table: Table,
}

#[derive(Clone, Debug, Deserialize, Serialize)]
#[serde(deny_unknown_fields)]
pub struct Range {
    pub lower: End,
    pub upper: End,
}

#[derive(Clone, Debug, Deserialize, Serialize)]
#[serde(deny_unknown_fields)]
pub struct Row {
    pub requires: Vec<Condition>,
    pub both: Range,
    pub negative: Range,
}

#[derive(Debug, Deserialize, Serialize)]
#[serde(deny_unknown_fields)]
pub struct Output {
    pub per: u16,
    pub score_sum_per_judge: i32,
    pub rows: [Row; 5],
}

#[derive(Debug, Serialize)]
pub struct Verified {
    pub output: Output,
    /// A grid size, not the number of possible real forecasts.
    pub tables_checked: [usize; 5],
    /// The inquiry uses all tables passing both covariance tests,
    /// including asymmetric ones.
    #[serde(skip)]
    pub(super) joint: Vec<Table>,
}

pub fn recorded() -> Result<Checked<Verified>, String> {
    computation::check(
        include_bytes!("run.json"),
        ("solve.py", include_bytes!("solve.py")),
        ("forecast.json", include_bytes!("forecast.json")),
        ("bounds.json", include_bytes!("bounds.json")),
        verify,
    )
}

fn margins(t: &Table) -> bool {
    // Validate before any narrow arithmetic on untrusted cells.
    [80, 40, 280].iter().enumerate().all(|(i, &n)| {
        let row: u32 = (0..3).map(|j| u32::from(t[i][j])).sum();
        let col: u32 = (0..3).map(|j| u32::from(t[j][i])).sum();
        row == n && col == n
    })
}

/// For tables with the fixed margins, compare products of scores directly.
/// The sum of each judge's signed scores is 200 and the sum of the
/// indicators is 80. All nine cells have to factor for independence.
fn matches(t: &Table) -> [bool; 5] {
    let scores = t[0][0] + t[2][2] == 100 + t[0][2] + t[2][0];
    let indicators = u32::from(t[0][0]) * 400 == 80 * 80;
    let independent = t == &[[16, 8, 56], [8, 4, 28], [56, 28, 196]];
    [true, scores, indicators, scores && indicators, independent]
}

pub(super) fn counts(t: &Table) -> [u16; 2] {
    [t[0][0], t[0][0] + t[0][1] + t[1][0]]
}

#[derive(Debug)]
struct Grid {
    lo: [u16; 2],
    hi: [u16; 2],
    tables: usize,
}

fn enumerate() -> ([Grid; 5], Vec<Table>) {
    let mut joint = Vec::new();
    let mut grid = [const {
        Grid {
            lo: [u16::MAX; 2],
            hi: [0; 2],
            tables: 0,
        }
    }; 5];
    // Pick two rows independently. Skip columns that would exceed
    // their total. Subtraction forces the final row.
    for aa in 0..=80 {
        for ad in 0..=40.min(80 - aa) {
            for da in 0..=40.min(80 - aa) {
                for dd in 0..=(40 - da).min(40 - ad) {
                    let af = 80 - aa - ad;
                    let df = 40 - da - dd;
                    let t = [
                        [aa, ad, af],
                        [da, dd, df],
                        [80 - aa - da, 40 - ad - dd, 280 - af - df],
                    ];
                    let events = counts(&t);
                    let accepted = matches(&t);
                    if accepted[3] {
                        joint.push(t);
                    }
                    for (cell, included) in grid.iter_mut().zip(accepted) {
                        if !included {
                            continue;
                        }
                        cell.tables += 1;
                        for (j, count) in events.iter().enumerate() {
                            cell.lo[j] = cell.lo[j].min(*count);
                            cell.hi[j] = cell.hi[j].max(*count);
                        }
                    }
                }
            }
        }
    }
    (grid, joint)
}

pub fn verify(input: Forecast, output: Output) -> Result<Verified, String> {
    if input.outcomes != ["against", "draw", "for"]
        || input.scores != [-1, 0, 1]
        || input.weights != [80, 40, 280]
        || output.per != 400
    {
        return Err("outside the checked forecast".into());
    }
    // Each judge has the same marginal distribution. Hence the mean
    // across the two judges has this same total for every joint table.
    let score_sum = i32::from(input.weights[2]) - i32::from(input.weights[0]);
    if output.score_sum_per_judge != score_sum || 2 * score_sum != i32::from(output.per) {
        return Err("wrong expected score".into());
    }
    let (grid, joint) = enumerate();
    for (i, row) in output.rows.iter().enumerate() {
        if row.requires != SCOPES[i] {
            return Err(format!("wrong conditions in row {i}"));
        }
        for (j, range) in [&row.both, &row.negative].into_iter().enumerate() {
            for (end, limit) in [(&range.lower, grid[i].lo[j]), (&range.upper, grid[i].hi[j])] {
                if end.count != limit {
                    return Err(format!("wrong endpoint for row {i}, event {j}"));
                }
                let t = &end.table;
                if !margins(t) || !matches(t)[i] || counts(t)[j] != end.count {
                    return Err(format!("bad endpoint witness for row {i}, event {j}"));
                }
            }
        }
    }
    Ok(Verified {
        output,
        tables_checked: grid.map(|g| g.tables),
        joint,
    })
}
