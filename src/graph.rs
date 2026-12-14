//! The run-time graph controls membership, with one Salsa key per observation.
//! Numerical operators work on correlated blocks, never on individual odds.
use crate::{
    data,
    gaussian::{Family, Projection},
    infer::{self, Comparison, Fits, Outcome},
    sky::{self, Band},
};
use salsa::{Database, Setter};
use serde::{Deserialize, Serialize};
use serde_json::{Value, json};
use std::{cell::RefCell, collections::BTreeMap, sync::Arc, time::Instant};

thread_local! {static COUNTS:RefCell<BTreeMap<&'static str,usize>>=const{RefCell::new(BTreeMap::new())};}
fn record(key: &'static str) {
    COUNTS.with_borrow_mut(|c| *c.entry(key).or_default() += 1)
}

#[salsa::input]
struct Node {
    op: Op,
    #[returns(copy)]
    enabled: bool,
}

#[derive(Clone)]
enum Op {
    Observation(usize),
    Union(Vec<Node>),
}

#[salsa::tracked(returns(ref))]
fn selected(db: &dyn Database, node: Node) -> Vec<usize> {
    record("membership");
    if !node.enabled(db) {
        return vec![];
    }
    match node.op(db) {
        Op::Observation(j) => vec![*j],
        Op::Union(children) => {
            let mut ids: Vec<_> = children
                .iter()
                .flat_map(|&n| selected(db, n))
                .copied()
                .collect();
            ids.sort_unstable();
            ids.dedup();
            ids
        }
    }
}

struct Fixed {
    sn: Family,
    offsets: Option<Vec<f64>>,
    bands: Vec<Band>,
    table: [Vec<Vec<f64>>; 2],
    n: usize,
}
#[salsa::input]
struct Run {
    fixed: Arc<Fixed>,
    #[returns(copy)]
    sn: Node,
    #[returns(copy)]
    bao: Node,
    #[returns(copy)]
    fraction: u16,
    #[returns(copy)]
    width: u16,
    #[returns(copy)]
    split: bool,
    #[returns(copy)]
    revised: bool,
}

#[salsa::tracked(returns(ref), no_eq)]
fn projected(db: &dyn Database, run: Run) -> Projection {
    record("covariance");
    let f = run.fixed(db);
    let keep = selected(db, run.sn(db));
    let drops = (0..f.n)
        .filter(|j| keep.binary_search(j).is_err())
        .collect::<Vec<_>>();
    f.sn.omit(&drops)
}
#[salsa::tracked(returns(ref), no_eq)]
fn translated(db: &dyn Database, run: Run) -> Projection {
    record("magnitudes");
    let delta = run
        .fixed(db)
        .offsets
        .as_deref()
        .expect("missing correction");
    projected(db, run).shifted(delta)
}

fn current(db: &dyn Database, run: Run) -> &Projection {
    if run.revised(db) {
        translated(db, run)
    } else {
        projected(db, run)
    }
}

#[salsa::tracked(returns(ref), no_eq)]
fn fitted(db: &dyn Database, run: Run) -> Fits {
    record("curves");
    infer::fit(
        current(db, run),
        f64::from(run.fraction(db)) / 100.,
        f64::from(run.width(db)) / 100.,
    )
}
#[salsa::tracked(returns(ref), no_eq)]
fn scored(db: &dyn Database, run: Run) -> Comparison {
    record("subsets");
    infer::compare(
        fitted(db, run),
        &run.fixed(db).table[usize::from(run.split(db))],
    )
}
#[salsa::tracked(returns(ref), no_eq)]
fn plan(db: &dyn Database, run: Run) -> Vec<Option<f64>> {
    record("forecast");
    let p = current(db, run);
    let w = f64::from(run.width(db)) / 100.;
    let masses = infer::normalize(
        &(0..sky::N)
            .map(|j| -0.5 * p.cost(j, 1., w))
            .collect::<Vec<_>>(),
    )
    .1;
    run.fixed(db)
        .bands
        .iter()
        .map(|b| infer::gain(&b.prediction, &masses))
        .collect()
}
#[salsa::tracked(returns(ref), no_eq)]
fn conclusion(db: &dyn Database, run: Run) -> Outcome {
    record("conclusion");
    let mask = selected(db, run.bao(db))
        .iter()
        .fold(0, |m, j| m | (1 << j));
    infer::result(
        scored(db, run),
        current(db, run),
        mask,
        f64::from(run.width(db)) / 100.,
    )
}

#[derive(Clone, Debug, Serialize, Deserialize)]
#[serde(deny_unknown_fields)]
pub struct Scenario {
    pub fraction: u16,
    pub width: u16,
    pub mask: u8,
    #[serde(default)]
    pub split: bool,
    pub omit: Vec<usize>,
}
impl Default for Scenario {
    fn default() -> Self {
        Self {
            fraction: 100,
            width: 0,
            mask: 0,
            split: false,
            omit: vec![],
        }
    }
}
/// Select a pinned set of supernova magnitudes. The row numbers, omissions
/// and covariance always refer to the original Pantheon+ release.
#[derive(Clone, Copy, Debug, Default, PartialEq, Eq, Serialize, Deserialize)]
#[serde(rename_all = "lowercase")]
pub enum Edition {
    #[default]
    Original,
    Hoyt,
}

pub struct Engine {
    changed: Option<Vec<usize>>,
    db: salsa::DatabaseImpl,
    run: Run,
    leaves: Vec<Node>,
    switches: Vec<Node>,
    pub catalog: Value,
}
impl Default for Engine {
    fn default() -> Self {
        Self::new()
    }
}
impl Engine {
    pub fn new() -> Self {
        let db = salsa::DatabaseImpl::new();
        let data = data::load();
        let magnitudes = data::hoyt(&data.rows);
        let offsets = magnitudes.as_ref().map(|new| {
            new.iter()
                .zip(&data.rows)
                .map(|(m, row)| m - row.mag)
                .collect::<Vec<_>>()
        });
        let changed = offsets.as_ref().map(|d| {
            d.iter()
                .enumerate()
                .filter_map(|(i, &x)| (x != 0.).then_some(i))
                .collect::<Vec<_>>()
        });
        let sn = sky::with_offsets(&data, offsets.as_deref());
        let bands = sky::bands(&data);
        assert_eq!(bands.len(), 7);
        let n = data.rows.len();
        let table = [
            infer::subset_table(&bands, false),
            infer::subset_table(&bands, true),
        ];
        let leaves = (0..n)
            .map(|i| Node::new(&db, Op::Observation(i), true))
            .collect::<Vec<_>>();
        let mut groups = BTreeMap::new();
        for (j, row) in data.rows.iter().enumerate() {
            groups
                .entry(&row.survey)
                .or_insert_with(Vec::new)
                .push(leaves[j]);
        }
        let surveys = groups
            .values()
            .map(|g| Node::new(&db, Op::Union(g.clone()), true))
            .collect();
        let switches = (0..bands.len())
            .map(|i| Node::new(&db, Op::Observation(i), false))
            .collect::<Vec<_>>();
        let revision = magnitudes
            .as_ref()
            .map(|m| json!({"source": data::hoyt_digest(), "mag": m, "changed": changed}));
        let catalog = json!({
            "rows": data.rows,
            "rulers": data.rulers,
            "bands": bands,
            "hashes": data::HASHES,
            "hoyt": revision,
            "grid": sky::N,
            "nodes": n + groups.len() + switches.len() + 2,
            "intercept": sky::ZERO,
        });
        let sn_root = Node::new(&db, Op::Union(surveys), true);
        let bao = Node::new(&db, Op::Union(switches.clone()), true);
        let fixed = Arc::new(Fixed {
            sn,
            offsets,
            bands,
            table,
            n,
        });
        let run = Run::new(&db, fixed, sn_root, bao, 100, 0, false, false);
        Self {
            changed,
            db,
            run,
            leaves,
            switches,
            catalog,
        }
    }
    pub fn evaluate(&mut self, scenario: Scenario) -> Result<Value, &'static str> {
        self.replay(Edition::Original, scenario)
    }
    /// Evaluate the same scenario against one edition. The engine never
    /// substitutes the original catalogue for an unavailable revision.
    pub fn replay(
        &mut self,
        edition: Edition,
        mut scenario: Scenario,
    ) -> Result<Value, &'static str> {
        let start = Instant::now();
        scenario.omit.sort_unstable();
        scenario.omit.dedup();
        if scenario.mask >= 128 || scenario.fraction > 150 || scenario.width > 100 {
            return Err("parameter outside range");
        }
        if scenario.omit.len() >= self.leaves.len()
            || scenario.omit.iter().any(|&j| j >= self.leaves.len())
        {
            return Err("need at least one valid supernova row");
        }
        let revised = match edition {
            Edition::Original => false,
            Edition::Hoyt => self
                .changed
                .as_ref()
                .ok_or("Run make fetch-hoyt and restart to use the Hoyt catalogue")?
                .iter()
                .any(|i| scenario.omit.binary_search(i).is_err()),
        };
        let db = &mut self.db;
        if self.run.revised(db) != revised {
            self.run.set_revised(db).to(revised);
        }
        for (j, &row) in self.leaves.iter().enumerate() {
            let on = scenario.omit.binary_search(&j).is_err();
            if row.enabled(db) != on {
                row.set_enabled(db).to(on);
            }
        }
        for (i, &bit) in self.switches.iter().enumerate() {
            let on = scenario.mask & (1 << i) != 0;
            if bit.enabled(db) != on {
                bit.set_enabled(db).to(on);
            }
        }
        if self.run.split(db) != scenario.split {
            self.run.set_split(db).to(scenario.split);
        }
        if self.run.width(db) != scenario.width {
            self.run.set_width(db).to(scenario.width);
        }
        if self.run.fraction(db) != scenario.fraction {
            self.run.set_fraction(db).to(scenario.fraction);
        }
        COUNTS.take();
        let fit = scored(db, self.run);
        let info = plan(db, self.run);
        let out = conclusion(db, self.run);
        let scales = infer::scales(fit, &self.run.fixed(db).bands);
        let elapsed = start.elapsed().as_secs_f64() * 1000.;
        Ok(json!({
            "scenario": scenario,
            "edition": edition,
            "revision": (edition == Edition::Hoyt).then(data::hoyt_digest),
            "candle": fit.candle,
            "mimic": fit.mimic,
            "gain": info,
            "scales": scales,
            "coalitions": fit.odds,
            "out": out,
            "ms": elapsed,
            "calls": COUNTS.take(),
        }))
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    #[test]
    fn reuse_and_backdating() {
        let db = &mut salsa::DatabaseImpl::new();
        let a = Node::new(db, Op::Observation(7), true);
        let b = Node::new(db, Op::Observation(7), true);
        let union = Node::new(db, Op::Union(vec![a, b]), true);
        let root = Node::new(db, Op::Union(vec![union]), true);
        assert_eq!(selected(db, root), &[7]);
        a.set_enabled(db).to(false);
        COUNTS.take();
        assert_eq!(selected(db, root), &[7]);
        assert_eq!(COUNTS.take()["membership"], 2);
    }
}
