//! The consequences of reading five entries on one page. See page91.md.
//!
//! The model knows relative spacings, no absolute logarithm. Project every
//! consulted entry onto the unknown value at 52943, then allow a stated
//! number of entries to be wrong. A bad digit and a bad dot in the same
//! entry use one allowance. A hidden mark has no effect.
use factgraph::support::{Graph, Status};
use serde::{Deserialize, Serialize};
use serde_json::{Value, json};

pub const EVIDENCE: [&str; 7] = [
    "52922 ends in 6362",
    "52931 ends in 7101",
    "52942 ends in 8003",
    "52943 ends in 8086",
    "52944 ends in 8167",
    "52931 has a dot",
    "52942 has no dot",
];
pub const ALL: u8 = 127;
const DIGIT31: u8 = 1 << 1;
const DIGIT42: u8 = 1 << 2;
const TARGET: u8 = 1 << 3;
const DOT31: u8 = 1 << 5;
const BARE42: u8 = 1 << 6;
pub const RECORD: &str = "The four gap bounds in Tables.lean";
pub const ROUND: &str = "The entries share the prefix 4.723 and use seven-place rounding";
pub const DOTS: &str = "A dot marks rounding up and an undotted ending rounds down or is exact";
pub const ONE: &str = "At most one of the five entries is wrong";
pub const TWO: &str = "At most two of the five entries are wrong";
pub const CLAIMS: [&str; 4] = [
    "The readings cannot all be correct",
    "The reading 8086 at 52943 is not the correct ending",
    "The correct ending at 52943 is 8085",
    "The correct entry at 52943 is 8085 without a dot",
];
pub const SOURCE: &str = "The error descends from Vlacq’s 1628 table";
pub const TASK: &str = "Settle both the ending and the mark";
const SPACING: &str = "The gap bounds apply to the printed units";

#[derive(Serialize, Deserialize)]
#[serde(deny_unknown_fields)]
pub struct Entry {
    pub n: u32,
    pub ending: i32,
    pub dot: Option<bool>,
    /// Bounds on the true value at 52943 minus the true value here.
    /// The unit is a hundredth of one last printed place.
    pub offset: [i32; 2],
}

#[derive(Serialize, Deserialize)]
#[serde(deny_unknown_fields)]
pub struct Page {
    pub scan: String,
    pub entries: [Entry; 5],
}

pub fn read() -> Page {
    serde_json::from_str(include_str!("readings.json")).unwrap()
}

// All intervals below are half-open. Rounding ties go up. The four
// nonzero offset bounds are strict, so closing the lower end is safe.
#[derive(Clone, Copy)]
struct Interval {
    lo: i32,
    hi: i32,
}

impl Interval {
    const WHOLE: Self = Self {
        lo: i32::MIN,
        hi: i32::MAX,
    };
    fn printed(ending: i32, dot: Option<bool>) -> Self {
        Self {
            lo: 100 * ending - if dot == Some(false) { 0 } else { 50 },
            hi: 100 * ending + if dot == Some(true) { 0 } else { 50 },
        }
    }
    fn meets(self, other: Self) -> bool {
        self.lo < other.hi && other.lo < self.hi
    }
}

/// Intersect every retained strip, trying each choice of up to k bad
/// entries. The union can have gaps. Keep the pieces separate.
fn possible(page: &Page, mask: u8, k: u32) -> Vec<Interval> {
    let mut regions = vec![];
    for omit in 0u8..32 {
        if omit & !mask != 0 || omit.count_ones() > k {
            continue;
        }
        let mut window = Interval::WHOLE;
        for (i, entry) in page.entries.iter().enumerate() {
            if (mask & !omit) & (1 << i) == 0 {
                continue;
            }
            let dot = match i {
                1 if mask & DOT31 != 0 => entry.dot,
                2 if mask & BARE42 != 0 => entry.dot,
                _ => None,
            };
            let interval = Interval::printed(entry.ending, dot);
            window.lo = window.lo.max(interval.lo + entry.offset[0]);
            window.hi = window.hi.min(interval.hi + entry.offset[1]);
        }
        if window.lo < window.hi {
            regions.push(window);
        }
    }
    regions
}

// Positive conclusions require a nonempty region. A missing explanation
// never establishes a digit by vacuous implication.
fn follows(page: &Page, mask: u8, k: u32) -> Result<[bool; 4], String> {
    let regions = possible(page, mask, k);
    if k == 0 {
        return Ok([regions.is_empty(), false, false, false]);
    }
    if regions.is_empty() {
        return Err(format!("no fit for mask {mask} with {k} errors"));
    }
    let printed = Interval::printed(page.entries[3].ending, None);
    let wrong = mask & TARGET != 0 && regions.iter().all(|s| !s.meets(printed));
    let digit = regions.iter().all(|s| s.lo >= 808450 && s.hi <= 808550);
    let direction = digit && regions.iter().all(|s| s.lo >= 808500);
    Ok([false, wrong, digit, direction])
}

/// Admit only this transcription. An edited value, order, mark or bound
/// needs a fresh check against the scan and arithmetic before it can be used.
pub fn graph(page: &Page) -> Result<Graph, String> {
    // These intervals are the statements in proof/Tables.lean. Static labels
    // and the proof cannot silently travel with a new version of the data.
    let proven = [
        (52922, [172297, 172299], None),
        (52931, [98447, 98449], Some(true)),
        (52942, [8200, 8204], Some(false)),
        (52943, [0, 0], None),
        (52944, [-8204, -8200], None),
    ];
    for ((row, label), statement) in page.entries.iter().zip(EVIDENCE).zip(proven) {
        if (row.n, row.offset, row.dot) != statement
            || format!("{} ends in {}", row.n, row.ending) != label
        {
            return Err(format!("unverified reading or offset at {}", row.n));
        }
    }
    if page.scan != "https://archive.org/details/india.history.resource.37569/page/n112/mode/1up" {
        return Err("different source page".into());
    }
    let mut g = Graph::new();
    for a in [ROUND, DOTS, ONE, TWO] {
        g.assume(a)?;
    }
    // No independence assumption. These records come from the same page.
    for name in EVIDENCE {
        g.observe(name, 1.0)?;
    }
    g.record(RECORD, 1.0)?;
    g.result(SPACING, RECORD, &[ROUND])?;
    for c in CLAIMS {
        g.claim(c)?;
    }
    g.claim(SOURCE)?;
    g.task(TASK)?;
    g.support(TASK, &[CLAIMS[3]])?;

    // Enumerate sufficient inputs, subsets before supersets. A mark is
    // usable only when we have the digits of its entry. This graph is
    // built once. Withdrawing evidence later never reruns the arithmetic.
    for k in 0..=2 {
        let mut enough: [Vec<u8>; 4] = Default::default();
        for mask in 1..=ALL {
            if mask & DOT31 != 0 && mask & DIGIT31 == 0 || mask & BARE42 != 0 && mask & DIGIT42 == 0
            {
                continue;
            }
            for (j, yes) in follows(page, mask, k)?.into_iter().enumerate() {
                if !yes || enough[j].iter().any(|m| mask & m == *m) {
                    continue;
                }
                enough[j].push(mask);
                let mut why = vec![SPACING];
                if k > 0 {
                    why.push(if k == 1 { ONE } else { TWO });
                }
                if mask & (DOT31 | BARE42) != 0 {
                    why.push(DOTS);
                }
                for (i, name) in EVIDENCE.iter().enumerate() {
                    if mask & (1 << i) != 0 {
                        why.push(name);
                    }
                }
                g.support(CLAIMS[j], &why)?;
            }
        }
    }
    Ok(g)
}

pub const VIEWS: [&[&str]; 3] = [&[ROUND, DOTS], &[ROUND, DOTS, ONE], &[ROUND, DOTS, TWO]];

/// Export exactly the supports reported by the engine in each view.
/// The interactive page takes the record and its units as fixed.
pub fn exhibit() -> Result<Value, String> {
    let g = graph(&read())?;
    let mut views = vec![];
    for view in VIEWS {
        let snap = g.snapshot(view)?;
        let mut sets = vec![];
        for claim in CLAIMS {
            let mut masks = vec![];
            for reasons in &snap.claim(claim).support {
                if !reasons.iter().any(|x| x == RECORD) || !reasons.iter().any(|x| x == ROUND) {
                    return Err("missing scope".into());
                }
                let mut mask = 0_u8;
                for name in reasons {
                    if let Some(i) = EVIDENCE.iter().position(|e| e == name) {
                        mask |= 1 << i;
                    } else if name != RECORD && !view.contains(&name.as_str()) {
                        return Err("unknown premise".into());
                    }
                }
                masks.push(mask);
            }
            masks.sort_unstable();
            sets.push(masks);
        }
        if snap.claim(SOURCE).status != Status::Open {
            return Err("unsupported attribution".into());
        }
        views.push(sets);
    }
    Ok(
        json!({"page":read(),"evidence":EVIDENCE,"claims":CLAIMS,"assumptions":VIEWS,"fixed":RECORD,"supports":views}),
    )
}

/// The offline page uses checkboxes and CSS. Each selector is a minimal
/// sufficient set of readings returned by the graph in one listed view.
pub fn stylesheet() -> Result<String, String> {
    let payload = exhibit()?;
    let views = payload["supports"].as_array().unwrap();
    let inputs = ["n22", "n31", "n42", "n43", "n44", "dot31", "dot42"];
    let mut css = String::from("/* Generated by cargo run -q --example page91 -- --css */\n");
    for (j, claim) in ["clash", "wrong", "digit", "mark"].iter().enumerate() {
        let mut rules = vec![];
        for (v, view) in views.iter().enumerate() {
            let cap = ["any", "one", "two"][v];
            for m in view[j].as_array().unwrap() {
                let mask = m.as_u64().unwrap();
                let mut selector = format!("form:has(#{cap}:checked)");
                for (i, id) in inputs.iter().enumerate() {
                    if mask & (1 << i) != 0 {
                        selector.push_str(&format!(":has(#{id}:checked)"));
                    }
                }
                rules.push(selector);
            }
        }
        if rules.is_empty() {
            return Err(format!("no support in any view for {claim}"));
        }
        css.push_str(&rules.join(",\n"));
        css.push_str(&format!(" {{ --{claim}: inline; --no-{claim}: none; }}\n"));
    }
    Ok(css)
}
