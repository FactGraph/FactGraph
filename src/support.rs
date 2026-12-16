//! Who actually supports a claim? An assumption-based truth maintenance
//! system (de Kleer 1986) on Salsa.
//!
//! Every claim carries a label: the minimal sets of leaves, each enough to
//! support it. A leaf is an observation or an assumption. Two derivations that
//! share a leaf share it in the label, so one witness behind three reports is
//! one witness.
//!
//! Observations can be retracted. That is a Salsa input edit: labels are not
//! rebuilt, and only claims whose label mentions the leaf are checked again.
//! Assumptions are never toggled. A view names the assumptions it grants and
//! reads the same labels, so rival views share one graph.
//!
//! A view has to grant mutual independence of the observations before
//! either probability is reported. Represent shared inputs as shared
//! leaves. `some_support_stands` gives the chance that at least one support
//! has all its observations right. A claim can be true with no support,
//! and supported yet false. See [`MODEL`] for the assumptions.
//!
//! Labels can grow exponentially with the number of alternative derivations.
mod withdrawals;
pub use withdrawals::{FixedLeaf, Survives, WithdrawalCase, WithdrawalDiff};

use salsa::{Database, Setter};
use serde::Serialize;
use std::{cell::RefCell, collections::BTreeMap};

thread_local! {static COUNTS:RefCell<BTreeMap<&'static str,usize>>=const{RefCell::new(BTreeMap::new())};}
fn record(key: &'static str) {
    COUNTS.with_borrow_mut(|c| *c.entry(key).or_default() += 1)
}

#[salsa::input]
struct Node {
    #[returns(copy)]
    id: usize,
    #[returns(copy)]
    leaf: bool,
    /// Alternative justifications. Each is a conjunction of antecedents.
    #[returns(ref)]
    why: Vec<Vec<Node>>,
    #[returns(copy)]
    stands: bool,
}

/// A leaf inside a label, ordered by the order in which leaves were added.
#[derive(Clone, Copy)]
struct Root(usize, Node);
impl PartialEq for Root {
    fn eq(&self, other: &Self) -> bool {
        self.0 == other.0
    }
}
impl Eq for Root {}
impl PartialOrd for Root {
    fn partial_cmp(&self, other: &Self) -> Option<std::cmp::Ordering> {
        Some(self.cmp(other))
    }
}
impl Ord for Root {
    fn cmp(&self, other: &Self) -> std::cmp::Ordering {
        self.0.cmp(&other.0)
    }
}
type Label = Vec<Vec<Root>>;

/// Keep the inclusion-minimal sets. Each set must already be sorted.
fn minimal<T: Ord + Clone>(mut sets: Vec<Vec<T>>) -> Vec<Vec<T>> {
    sets.sort_by(|a, b| a.len().cmp(&b.len()).then_with(|| a.cmp(b)));
    sets.dedup();
    let mut kept: Vec<Vec<T>> = vec![];
    for set in sets {
        if !kept
            .iter()
            .any(|old| old.iter().all(|x| set.binary_search(x).is_ok()))
        {
            kept.push(set);
        }
    }
    kept
}

fn union<T: Ord + Clone>(a: &[T], b: &[T]) -> Vec<T> {
    let mut out = [a, b].concat();
    out.sort();
    out.dedup();
    out
}

/// The label ignores retraction, so it only changes when the graph is rewired.
/// Circular citations start from no support and iterate to the least fixed
/// point, so a loop of reports citing each other supports nothing.
#[salsa::tracked(returns(ref), cycle_fn = again, cycle_initial = unsupported)]
fn label(db: &dyn Database, node: Node) -> Label {
    record("label");
    if node.leaf(db) {
        return vec![vec![Root(node.id(db), node)]];
    }
    let mut all = vec![];
    for reasons in node.why(db) {
        let mut product: Label = vec![vec![]];
        for &antecedent in reasons {
            let next = label(db, antecedent);
            product = minimal(
                product
                    .iter()
                    .flat_map(|a| next.iter().map(|b| union(a, b)))
                    .collect(),
            );
        }
        all.extend(product);
    }
    minimal(all)
}
fn unsupported(_: &dyn Database, _: salsa::Id, _: Option<&Label>, _: Node) -> Label {
    vec![]
}
fn again(_: &dyn Database, _: &salsa::Cycle, _: &Label, value: Label, _: Node) -> Label {
    value
}

/// The part of the label that survives the current retractions.
#[salsa::tracked(returns(ref))]
fn standing(db: &dyn Database, node: Node) -> Label {
    record("standing");
    label(db, node)
        .iter()
        .filter(|set| set.iter().all(|leaf| leaf.1.stands(db)))
        .cloned()
        .collect()
}

/// Largest number of supports that pairwise share no leaf.
fn lines(sets: &[Vec<usize>]) -> usize {
    let Some((first, rest)) = sets.split_first() else {
        return 0;
    };
    let apart = rest
        .iter()
        .filter(|s| s.iter().all(|x| !first.contains(x)))
        .cloned()
        .collect::<Vec<_>>();
    lines(rest).max(1 + lines(&apart))
}

/// Inclusion-minimal sets of leaves that hit every support. Retracting any
/// one set leaves the claim with nothing.
fn cuts(sets: &[Vec<usize>]) -> Vec<Vec<usize>> {
    if sets.is_empty() {
        return vec![];
    }
    let mut hits: Vec<Vec<usize>> = vec![vec![]];
    for set in sets {
        hits = minimal(
            hits.iter()
                .flat_map(|hit| {
                    if set.iter().any(|x| hit.contains(x)) {
                        vec![hit.clone()]
                    } else {
                        set.iter().map(|&x| union(hit, &[x])).collect()
                    }
                })
                .collect(),
        );
    }
    hits
}

/// Probability that at least one support stands, by Shannon expansion on one
/// leaf at a time. Every leaf is counted once however many supports use it.
fn exact(sets: &[Vec<usize>], credence: &dyn Fn(usize) -> f64) -> f64 {
    if sets.iter().any(Vec::is_empty) {
        return 1.;
    }
    let Some(&leaf) = sets.first().and_then(|s| s.first()) else {
        return 0.;
    };
    let with = sets
        .iter()
        .map(|s| s.iter().copied().filter(|&x| x != leaf).collect())
        .collect::<Vec<Vec<_>>>();
    let without = sets
        .iter()
        .filter(|s| !s.contains(&leaf))
        .cloned()
        .collect::<Vec<_>>();
    let p = credence(leaf);
    p * exact(&with, credence) + (1. - p) * exact(&without, credence)
}

/// The mistake to avoid: treat every support as an independent witness.
fn naive(sets: &[Vec<usize>], credence: &dyn Fn(usize) -> f64) -> f64 {
    1. - sets
        .iter()
        .map(|s| 1. - s.iter().map(|&x| credence(x)).product::<f64>())
        .product::<f64>()
}

#[derive(Clone, Copy, Debug, PartialEq, Eq, Serialize)]
#[serde(rename_all = "lowercase")]
pub enum Kind {
    Observation,
    Assumption,
    Claim,
    Conflict,
    /// A piece of work. It is closed while any reason to leave it holds.
    Task,
}

/// How a claim reads in one view. A claim with no support is open, never
/// false. It is refuted only when a declared opposite has support.
#[derive(Clone, Copy, Debug, PartialEq, Eq, Serialize)]
#[serde(rename_all = "lowercase")]
pub enum Status {
    Open,
    Supported,
    Refuted,
    /// Both the claim and its opposite have support.
    Contested,
    /// A task with at least one standing reason to leave it.
    Closed,
    /// A conflict that holds.
    Active,
}

struct Meta {
    opposite: Option<usize>,
    /// A record of a computation. Only `result` may cite it.
    record: bool,
    /// Set on a result: the assumptions its record holds under.
    conditions: Option<(usize, Vec<usize>)>,
    id: String,
    name: String,
    kind: Kind,
    credence: f64,
}

#[derive(Clone, Debug, PartialEq, Serialize)]
pub struct Leaf {
    pub id: String,
    pub name: String,
    pub kind: Kind,
    /// An observation stands until retracted. An assumption is in when the
    /// view grants it.
    pub r#in: bool,
    pub credence: Option<f64>,
}

#[derive(Clone, Debug, PartialEq, Serialize)]
pub struct Standing {
    pub id: String,
    pub name: String,
    pub kind: Kind,
    pub holds: bool,
    pub status: Status,
    /// Each entry is enough for the claim, given the view and the retractions.
    /// An entry is dropped when another needs a subset of its observations.
    /// Two entries that differ only in assumptions are both listed, and count
    /// once in the probabilities.
    pub support: Vec<Vec<String>>,
    /// The distinct observations behind the support. Each counts once.
    pub origins: Vec<String>,
    /// Largest number of minimal supports sharing no observations after
    /// fixing the view. Granted assumptions can occur in all of them.
    /// Two records can still share an unrecorded cause. Disjointness
    /// alone tells us neither their probabilities nor the fewest
    /// retractions that would remove all support. For the latter see
    /// [`Self::cuts`].
    pub disjoint_supports: usize,
    /// Inclusion-minimal sets of retractions that would leave no support.
    /// They can differ in size.
    pub cuts: Vec<Vec<String>>,
    /// See `MODEL`. Present only when the view grants the graph's
    /// independence assumption. Without it the engine gives no probability.
    pub some_support_stands: Option<f64>,
    /// The same event and credences with every entry of `support` treated as
    /// a separate witness. Derivations that reduce to the same leaves are one
    /// entry, so this understates how far a count of citations would go.
    /// Present on the same condition as `some_support_stands`.
    pub naive_some_support_stands: Option<f64>,
}

/// One justification. IDs stay the same across snapshots of one graph.
#[derive(Clone, Debug, PartialEq, Serialize)]
pub struct Link {
    pub id: String,
    pub to: String,
    pub from: Vec<String>,
    /// Every antecedent holds in this view. Inside a grounded citation loop
    /// the back edge is active too, though it adds no minimal support.
    pub active: bool,
}

/// The joint model behind the two probabilities in a snapshot.
pub const MODEL: &str = "The two probabilities appear only in a view that grants the graph's independence assumption. Under it, each observation is right with its credence, independently of every other observation. A retracted observation is wrong. A granted assumption is true. some_support_stands is the probability that at least one support has all its observations right. It is not the probability that the claim is true. naive_some_support_stands is the same event with the same credences, wrongly treating every support as independent. Disjoint supports share no recorded leaf. They may still share a cause that is not in the graph. Supports, conflicts and repairs do not depend on the independence assumption.";

/// One row of the catalogue. Conflicts are listed whether or not they hold.
#[derive(Clone, Debug, PartialEq, Serialize)]
pub struct Entry {
    pub id: String,
    pub name: String,
    pub kind: Kind,
    /// True for the record of a computation. Left out of JSON otherwise.
    #[serde(skip_serializing_if = "std::ops::Not::not")]
    pub record: bool,
    /// For a result: its record, then the conditions it holds under.
    #[serde(skip_serializing_if = "Option::is_none")]
    pub scope: Option<Scope>,
}

/// What a result rests on.
#[derive(Clone, Debug, PartialEq, Serialize)]
pub struct Scope {
    pub record: String,
    pub conditions: Vec<String>,
}

#[derive(Clone, Debug, Serialize)]
pub struct Snapshot {
    pub model: &'static str,
    pub view: Vec<String>,
    pub links: Vec<Link>,
    pub leaves: Vec<Leaf>,
    pub claims: Vec<Standing>,
    /// Conflicts that hold in this view, with the sets that cause them.
    pub conflicts: Vec<Standing>,
    /// The distinct inclusion-minimal sets of leaves behind the conflicts.
    /// Several conflict nodes can come down to one such set.
    pub nogoods: Vec<Vec<String>>,
    /// Inclusion-minimal sets of leaves that hit every entry of `nogoods`.
    /// Giving up any one set clears every conflict. These are possible
    /// repairs. Nothing here says which one is right.
    pub repairs: Vec<Vec<String>>,
    /// Tracked functions that ran to bring this snapshot up to date.
    pub calls: BTreeMap<&'static str, usize>,
}
impl Snapshot {
    pub fn claim(&self, name: &str) -> &Standing {
        self.claims
            .iter()
            .chain(&self.conflicts)
            .find(|c| c.name == name)
            .unwrap_or_else(|| panic!("no claim or active conflict named {name}"))
    }
}

/// In how many of the listed views something is the case.
#[derive(Clone, Copy, Debug, PartialEq, Eq, Serialize)]
#[serde(rename_all = "lowercase")]
pub enum Extent {
    All,
    Some,
    None,
}
fn extent(hits: usize, of: usize) -> Extent {
    match hits {
        0 => Extent::None,
        n if n == of => Extent::All,
        _ => Extent::Some,
    }
}

#[derive(Clone, Debug, PartialEq, Serialize)]
pub struct Verdict {
    pub view: Vec<String>,
    pub status: Status,
}

#[derive(Clone, Debug, PartialEq, Serialize)]
pub struct Row {
    pub id: String,
    pub name: String,
    pub kind: Kind,
    /// One per listed view, in the caller's order. `supported_in: none`
    /// covers both refuted everywhere and open everywhere: read these to
    /// tell them apart.
    pub verdicts: Vec<Verdict>,
    /// Views where the status is exactly supported. A contested claim does
    /// not count.
    pub supported_in: Extent,
    pub refuted_in: Extent,
}

/// The same claims read under several views. The views are a list someone
/// wrote down. They carry no weights, they are not votes, and nothing is
/// said about a view that is not listed.
#[derive(Clone, Debug, Serialize)]
pub struct Comparison {
    pub scope: &'static str,
    pub views: Vec<Vec<String>>,
    pub claims: Vec<Row>,
    pub snapshots: Vec<Snapshot>,
}

#[derive(Clone, Debug, Serialize)]
pub struct Trace {
    pub action: String,
    pub changed: Vec<String>,
    pub unchanged: Vec<String>,
    /// Tasks that were closed before and are open after: work to do.
    pub reopened: Vec<String>,
    /// Links that were active before and are not after. A task can lose one
    /// reason and stay closed on another, so read this beside `reopened`.
    pub broken: Vec<String>,
    pub before: Snapshot,
    pub after: Snapshot,
}
/// Compare two snapshots claim by claim. The views may differ.
pub fn trace(action: &str, before: Snapshot, after: Snapshot) -> Trace {
    let find = |s: &Snapshot, name: &str| {
        s.claims
            .iter()
            .chain(&s.conflicts)
            .find(|c| c.name == name)
            .cloned()
    };
    let mut names = vec![];
    for c in [&before, &after]
        .into_iter()
        .flat_map(|s| s.claims.iter().chain(&s.conflicts))
    {
        if !names.contains(&c.name) {
            names.push(c.name.clone());
        }
    }
    let (changed, unchanged) = names
        .into_iter()
        .partition(|n| find(&before, n) != find(&after, n));
    let open = |s: &Snapshot, name: &str| {
        s.claims
            .iter()
            .any(|c| c.name == name && c.status == Status::Open)
    };
    let reopened = before
        .claims
        .iter()
        .filter(|c| c.status == Status::Closed && open(&after, &c.name))
        .map(|c| c.name.clone())
        .collect();
    let broken = before
        .links
        .iter()
        .filter(|l| l.active && after.links.iter().any(|m| m.id == l.id && !m.active))
        .map(|l| l.id.clone())
        .collect();
    Trace {
        action: action.into(),
        changed,
        unchanged,
        reopened,
        broken,
        before,
        after,
    }
}

fn read(kind: Kind, holds: bool, against: bool) -> Status {
    match (kind, holds, against) {
        (Kind::Conflict, true, _) => Status::Active,
        (Kind::Task, true, _) => Status::Closed,
        (_, true, true) => Status::Contested,
        (_, true, false) => Status::Supported,
        (_, false, true) => Status::Refuted,
        (_, false, false) => Status::Open,
    }
}

/// The answer to `Graph::missing`.
///
/// It reads the routes someone wrote into the graph. An empty list says that
/// no declared route can be finished from the allowed leaves. It does not
/// say the claim cannot be shown. An addition says what would give support
/// if those leaves were in. It says nothing about what a reading that has
/// not been taken will turn out to be, and it carries no probability.
#[derive(Clone, Debug, PartialEq, Serialize)]
pub struct Missing {
    pub view: Vec<String>,
    pub target: String,
    /// The leaves the caller chose to consider, as given. This is a
    /// selection for one query. It is not access control.
    pub allowed: Vec<String>,
    /// How the target reads now.
    pub status: Status,
    pub support: Side,
    /// `None` when no opposite was declared. Refutation then cannot be
    /// expressed for this claim, which differs from an opposite with no routes.
    pub opposite: Option<Side>,
}

/// One claim and what would give it support.
#[derive(Clone, Debug, PartialEq, Serialize)]
pub struct Side {
    pub name: String,
    /// The claim already has support in this view. `additions` is then empty.
    pub holds: bool,
    /// Sets of leaves that reach the claim, whether or not they stand or
    /// were allowed. Zero means no grounded set reaches it at all: a
    /// definition or a warrant is missing, and no reading could help.
    /// Rules that only cite each other count for nothing.
    pub declared: usize,
    /// Inclusion-minimal sets of allowed leaves, smallest first. This is
    /// minimal support. It is not a search for a route free of dispute: a
    /// larger addition that opens a clean route is not listed when a
    /// smaller one already gives support.
    pub additions: Vec<Addition>,
    /// Additions left out because their assumptions, together with the
    /// view, contradict each other. `compare` would refuse such a view.
    pub contradictory: usize,
}

#[derive(Clone, Debug, PartialEq, Serialize)]
pub struct Addition {
    /// Observations that are withdrawn or not yet made.
    pub observations: Vec<String>,
    /// Assumptions the view does not grant.
    pub assumptions: Vec<String>,
    /// Every full support that these leaves complete.
    pub routes: Vec<Vec<String>>,
    /// How the original target would read with these leaves in, on either side.
    pub status: Status,
    /// Conflicts that would be active and share a leaf with a route. Each
    /// is kept as declared. A conflict elsewhere in the graph never stands
    /// in for one that touches the route. This sees shared leaves only. A
    /// step through a contested claim can have none, so read `disputed` too.
    pub conflicts: Vec<Vec<String>>,
    /// Claims that would read as contested and that some firing rule on
    /// the way to this side's claim cites. A redundant rule counts, so a
    /// name here does not mean every route needs it. The claim itself is
    /// left out. Its own opposite is named when a rule on the way cites it.
    pub disputed: Vec<String>,
    /// The claim would still follow with every other contested claim taken
    /// out. False means each route to it passes through one of them. True
    /// is still possible when the claim is itself contested: see `status`.
    /// This says nothing about the conflicts listed by leaf.
    pub avoids_contested_steps: bool,
}

/// The answer to `Graph::check`.
#[derive(Clone, Debug, PartialEq, Serialize)]
pub struct Check {
    pub name: String,
    pub status: Status,
    /// One inclusion-minimal set of leaves that supports the node in this
    /// view, when it holds. Others may exist. `snapshot` lists them all.
    pub witness: Option<Vec<String>>,
}

#[derive(Default)]
pub struct Graph {
    db: salsa::DatabaseImpl,
    nodes: Vec<Node>,
    meta: Vec<Meta>,
    independence: Option<usize>,
}
type Done = Result<(), String>;

impl Graph {
    pub fn new() -> Self {
        Self::default()
    }
    fn find(&self, name: &str) -> Result<usize, String> {
        self.meta
            .iter()
            .position(|m| m.name == name)
            .ok_or_else(|| format!("unknown node: {name}"))
    }
    fn add(&mut self, name: &str, kind: Kind, credence: f64) -> Done {
        if name.is_empty() || self.find(name).is_ok() {
            return Err(format!("node name is empty or taken: {name}"));
        }
        let leaf = matches!(kind, Kind::Observation | Kind::Assumption);
        let prefix = match kind {
            Kind::Observation => "o",
            Kind::Assumption => "a",
            Kind::Claim => "c",
            Kind::Conflict => "x",
            Kind::Task => "t",
        };
        let nth = 1 + self.meta.iter().filter(|m| m.kind == kind).count();
        self.nodes
            .push(Node::new(&self.db, self.meta.len(), leaf, vec![], true));
        self.meta.push(Meta {
            opposite: None,
            record: false,
            conditions: None,
            id: format!("{prefix}{nth}"),
            name: name.into(),
            kind,
            credence,
        });
        Ok(())
    }
    /// Something seen or recorded. `credence` is the chance that it is right,
    /// independent of every other observation.
    pub fn observe(&mut self, name: &str, credence: f64) -> Done {
        if !(0. ..=1.).contains(&credence) {
            return Err(format!("credence outside [0, 1]: {name}"));
        }
        self.add(name, Kind::Observation, credence)
    }
    /// The record that a computation gave an output. It says nothing about
    /// when the output applies, so no justification may cite it. Give each
    /// use of it with `result`.
    pub fn record(&mut self, name: &str, credence: f64) -> Done {
        self.observe(name, credence)?;
        self.meta.last_mut().expect("just added").record = true;
        Ok(())
    }
    /// A result that holds when `record` stands and every condition is
    /// granted. Each condition is an assumption. The conditions sit in the
    /// result's only justification, so every claim that follows from the
    /// result carries them, whatever path it takes. One record can back
    /// several results with different conditions.
    pub fn result(&mut self, name: &str, record: &str, conditions: &[&str]) -> Done {
        let source = self.find(record)?;
        if !self.meta[source].record {
            return Err(format!("a result needs a record: {name}"));
        }
        if conditions.is_empty() {
            return Err(format!("a result needs a condition: {name}"));
        }
        let mut under = vec![];
        for condition in conditions {
            let i = self.find(condition)?;
            if self.meta[i].kind != Kind::Assumption || Some(i) == self.independence {
                return Err(format!("a condition must be an assumption: {condition}"));
            }
            if under.contains(&i) {
                return Err(format!("a condition is listed twice: {condition}"));
            }
            under.push(i);
        }
        self.add(name, Kind::Claim, 1.)?;
        let reasons = std::iter::once(source)
            .chain(under.iter().copied())
            .map(|j| self.nodes[j])
            .collect();
        let node = *self.nodes.last().expect("just added");
        node.set_why(&mut self.db).to(vec![reasons]);
        self.meta.last_mut().expect("just added").conditions = Some((source, under));
        Ok(())
    }
    /// The conditions of a result, in the order they were given.
    pub fn conditions(&self, result: &str) -> Result<Vec<String>, String> {
        let i = self.find(result)?;
        let (_, under) = self.meta[i]
            .conditions
            .as_ref()
            .ok_or_else(|| format!("not a result: {result}"))?;
        Ok(under.iter().map(|&j| self.meta[j].name.clone()).collect())
    }
    /// A premise that a view may grant or withhold.
    pub fn assume(&mut self, name: &str) -> Done {
        self.add(name, Kind::Assumption, 1.)
    }
    /// The assumption that the observations err independently of one
    /// another. A view must grant it before any probability is given. It
    /// belongs in no justification, so it changes no support or repair.
    pub fn independent(&mut self, name: &str) -> Done {
        if self.independence.is_some() {
            return Err(format!("independence is already declared: {name}"));
        }
        self.add(name, Kind::Assumption, 1.)?;
        self.independence = Some(self.meta.len() - 1);
        Ok(())
    }
    /// A claim with no support yet.
    pub fn claim(&mut self, name: &str) -> Done {
        self.add(name, Kind::Claim, 1.)
    }
    /// Add one justification: `claim` follows if every antecedent holds.
    /// Call again for an alternative justification.
    pub fn support(&mut self, claim: &str, antecedents: &[&str]) -> Done {
        let i = self.find(claim)?;
        if antecedents
            .iter()
            .any(|a| self.find(a).ok() == self.independence && self.independence.is_some())
        {
            return Err(format!("independence supports no claim: {claim}"));
        }
        if self.nodes[i].leaf(&self.db) {
            return Err(format!("a leaf takes no justification: {claim}"));
        }
        if self.meta[i].conditions.is_some() {
            return Err(format!("a result takes no other justification: {claim}"));
        }
        for antecedent in antecedents {
            if self.meta[self.find(antecedent)?].record {
                return Err(format!("a record is cited through a result: {antecedent}"));
            }
        }
        if antecedents.is_empty() {
            return Err(format!("a justification needs an antecedent: {claim}"));
        }
        let reasons = antecedents
            .iter()
            .map(|a| self.find(a).map(|j| self.nodes[j]))
            .collect::<Result<Vec<_>, _>>()?;
        let mut why = self.nodes[i].why(&self.db).clone();
        why.push(reasons);
        self.nodes[i].set_why(&mut self.db).to(why);
        Ok(())
    }
    /// Work that someone set aside. Give each reason for leaving it with
    /// `support`. The task is open when no reason holds.
    pub fn task(&mut self, name: &str) -> Done {
        self.add(name, Kind::Task, 1.)
    }
    /// Declare two claims contradictory and add the conflict between them.
    /// Each then reads as refuted when only the other has support.
    pub fn oppose(&mut self, name: &str, a: &str, b: &str) -> Done {
        let (i, j) = (self.find(a)?, self.find(b)?);
        for k in [i, j] {
            if self.meta[k].kind != Kind::Claim || self.meta[k].opposite.is_some() || i == j {
                return Err(format!("needs two claims with no opposite yet: {name}"));
            }
        }
        self.conflict(name, &[a, b])?;
        self.meta[i].opposite = Some(j);
        self.meta[j].opposite = Some(i);
        Ok(())
    }
    /// These cannot all hold. The conflict is reported, never used to prune.
    pub fn conflict(&mut self, name: &str, members: &[&str]) -> Done {
        if members.is_empty() {
            return Err(format!("a conflict needs members: {name}"));
        }
        // Check everything `support` would refuse, before adding the node.
        for member in members {
            let i = self.find(member)?;
            if Some(i) == self.independence {
                return Err(format!("independence supports no claim: {name}"));
            }
            if self.meta[i].record {
                return Err(format!("a record is cited through a result: {member}"));
            }
        }
        self.add(name, Kind::Conflict, 1.)?;
        self.support(name, members)
    }
    fn set(&mut self, name: &str, stands: bool) -> Done {
        let i = self.find(name)?;
        if self.meta[i].kind != Kind::Observation {
            return Err(format!("only an observation can be retracted: {name}"));
        }
        if self.nodes[i].stands(&self.db) != stands {
            self.nodes[i].set_stands(&mut self.db).to(stands);
        }
        Ok(())
    }
    pub fn retract(&mut self, name: &str) -> Done {
        self.set(name, false)
    }
    pub fn restore(&mut self, name: &str) -> Done {
        self.set(name, true)
    }

    /// Every node in the order it was added. IDs never change.
    pub fn catalogue(&self) -> Vec<Entry> {
        self.meta
            .iter()
            .map(|m| Entry {
                id: m.id.clone(),
                name: m.name.clone(),
                kind: m.kind,
                record: m.record,
                scope: m.conditions.as_ref().map(|(record, under)| Scope {
                    record: self.meta[*record].name.clone(),
                    conditions: under.iter().map(|&j| self.meta[j].name.clone()).collect(),
                }),
            })
            .collect()
    }

    /// Forward chaining with some nodes held off. `check` and `missing`
    /// share this one calculation. It builds no label.
    fn chain_without(&self, leaf_in: &dyn Fn(usize) -> bool, off: &[usize]) -> Vec<bool> {
        let db = &self.db;
        let mut on = (0..self.nodes.len())
            .map(|i| self.nodes[i].leaf(db) && leaf_in(i))
            .collect::<Vec<_>>();
        let mut grew = true;
        while grew {
            grew = false;
            for (i, node) in self.nodes.iter().enumerate() {
                let fires = |why: &Vec<Node>| why.iter().all(|a| on[a.id(db)]);
                if !on[i] && !off.contains(&i) && !node.leaf(db) && node.why(db).iter().any(fires) {
                    on[i] = true;
                    grew = true;
                }
            }
        }
        on
    }

    /// Which nodes follow from the given leaves, by forward chaining over the
    /// justifications. Polynomial in the size of the graph.
    fn chain(&self, leaf_in: &dyn Fn(usize) -> bool) -> Vec<bool> {
        self.chain_without(leaf_in, &[])
    }

    /// The status of one node in one view, with one witness. It builds no
    /// label, so its cost does not grow with the number of supports or cuts.
    /// Use it when `snapshot` would list more than anyone will read.
    fn granted(&self, view: &[&str]) -> Result<Vec<usize>, String> {
        let mut granted = vec![];
        for assumption in view {
            let i = self.find(assumption)?;
            if self.meta[i].kind != Kind::Assumption {
                return Err(format!("a view lists assumptions only: {assumption}"));
            }
            granted.push(i);
        }
        Ok(granted)
    }

    /// Every node that follows in one view. One forward chaining run.
    fn on_in(&self, granted: &[usize]) -> Vec<bool> {
        self.chain(&|i| match self.meta[i].kind {
            Kind::Assumption => granted.contains(&i),
            _ => self.nodes[i].stands(&self.db),
        })
    }

    /// The status `check` reports, without the witness. `check` reruns the
    /// chaining once per available leaf to shrink a witness. This runs it once.
    pub fn status(&self, view: &[&str], name: &str) -> Result<Status, String> {
        let target = self.find(name)?;
        let on = self.on_in(&self.granted(view)?);
        let against = self.meta[target].opposite.is_some_and(|j| on[j]);
        Ok(if self.nodes[target].leaf(&self.db) {
            read(Kind::Claim, on[target], false)
        } else {
            read(self.meta[target].kind, on[target], against)
        })
    }

    /// Whether `snapshot` would list an active conflict in this view. It
    /// builds no label, so its cost does not grow with the number of supports.
    pub fn any_conflict(&self, view: &[&str]) -> Result<bool, String> {
        let on = self.on_in(&self.granted(view)?);
        Ok((0..self.nodes.len()).any(|i| self.meta[i].kind == Kind::Conflict && on[i]))
    }

    pub fn check(&self, view: &[&str], name: &str) -> Result<Check, String> {
        let target = self.find(name)?;
        let granted = self.granted(view)?;
        let available = |i: usize| match self.meta[i].kind {
            Kind::Assumption => granted.contains(&i),
            _ => self.nodes[i].stands(&self.db),
        };
        let on = self.chain(&available);
        let against = self.meta[target].opposite.is_some_and(|j| on[j]);
        let status = if self.nodes[target].leaf(&self.db) {
            read(Kind::Claim, on[target], false)
        } else {
            read(self.meta[target].kind, on[target], against)
        };
        // Shrink the available leaves one at a time. What is left supports
        // the node, and dropping any one of them would not.
        let witness = on[target].then(|| {
            let mut keep = (0..self.nodes.len())
                .filter(|&i| self.nodes[i].leaf(&self.db) && available(i))
                .collect::<Vec<_>>();
            let mut k = 0;
            while k < keep.len() {
                let dropped = keep.remove(k);
                if !self.chain(&|i| keep.contains(&i))[target] {
                    keep.insert(k, dropped);
                    k += 1;
                }
            }
            keep.into_iter()
                .map(|i| self.meta[i].name.clone())
                .collect()
        });
        Ok(Check {
            name: name.into(),
            status,
            witness,
        })
    }

    /// Read every claim under each listed view. Rejects an empty list, a view
    /// listed twice and a view whose own assumptions contradict each other.
    pub fn compare(&self, views: &[&[&str]]) -> Result<Comparison, String> {
        if views.is_empty() {
            return Err("no views listed".into());
        }
        let mut seen: Vec<Vec<&str>> = vec![];
        let mut snapshots = vec![];
        for view in views {
            let mut key = view.to_vec();
            key.sort_unstable();
            key.dedup();
            if seen.contains(&key) {
                return Err(format!("view listed twice: {view:?}"));
            }
            seen.push(key);
            let s = self.snapshot(view)?;
            let assumed = |name: &String| view.contains(&name.as_str());
            if let Some(clash) = s.nogoods.iter().find(|n| n.iter().all(assumed)) {
                return Err(format!("view contradicts itself: {clash:?}"));
            }
            snapshots.push(s);
        }
        let claims = snapshots[0]
            .claims
            .iter()
            .enumerate()
            .map(|(k, c)| {
                let verdicts = snapshots
                    .iter()
                    .map(|s| Verdict {
                        view: s.view.clone(),
                        status: s.claims[k].status,
                    })
                    .collect::<Vec<_>>();
                let count = |status| verdicts.iter().filter(|v| v.status == status).count();
                Row {
                    id: c.id.clone(),
                    name: c.name.clone(),
                    kind: c.kind,
                    supported_in: extent(count(Status::Supported), verdicts.len()),
                    refuted_in: extent(count(Status::Refuted), verdicts.len()),
                    verdicts,
                }
            })
            .collect();
        Ok(Comparison {
            scope: "listed views",
            views: snapshots.iter().map(|s| s.view.clone()).collect(),
            claims,
            snapshots,
        })
    }

    /// Which allowed leaves, added to what stands in this view, would give
    /// the claim support, and which would give its declared opposite support.
    ///
    /// Everything that stands and every granted assumption is kept. Only
    /// the leaves in `allowed` are considered, so a missing leaf left off
    /// the list is never named. Leaves that already stand do appear in
    /// routes. A retracted observation may have been withdrawn as wrong or
    /// may not have been collected yet. The graph has one state for both,
    /// and the caller's list is what tells them apart.
    ///
    /// The routes come from labels, as in `snapshot`. In the worst case a
    /// label grows exponentially with the number of alternative derivations,
    /// and the labels of every conflict are read, including conflicts that
    /// have nothing to do with the target. Each addition then takes two
    /// forward passes over the graph. `snapshot` is untouched, and `check`
    /// still builds no label.
    pub fn missing(
        &self,
        view: &[&str],
        target: &str,
        allowed: &[&str],
    ) -> Result<Missing, String> {
        let db = &self.db;
        let this = self.find(target)?;
        if self.meta[this].kind != Kind::Claim {
            return Err(format!("only a claim can be asked about: {target}"));
        }
        let assumed = |i: usize| self.meta[i].kind == Kind::Assumption;
        let mut granted = vec![];
        for name in view {
            let i = self.find(name)?;
            if !assumed(i) {
                return Err(format!("a view lists assumptions only: {name}"));
            }
            granted.push(i);
        }
        let mut extra = vec![];
        for name in allowed {
            let i = self.find(name)?;
            if !self.nodes[i].leaf(db) {
                return Err(format!("only a leaf can be added: {name}"));
            }
            extra.push(i);
        }
        let stands = |i: usize| {
            if assumed(i) {
                granted.contains(&i)
            } else {
                self.nodes[i].stands(db)
            }
        };
        let ids = |set: &[Root]| set.iter().map(|leaf| leaf.0).collect::<Vec<_>>();
        // Each conflict keeps its own sets. Nothing is reduced across conflicts.
        let mut clashes: Vec<Vec<usize>> = vec![];
        for (node, meta) in self.nodes.iter().zip(&self.meta) {
            if meta.kind == Kind::Conflict {
                clashes.extend(label(db, *node).iter().map(|set| ids(set)));
            }
        }
        if let Some(clash) = clashes
            .iter()
            .find(|n| n.iter().all(|&i| granted.contains(&i)))
        {
            let clash = clash
                .iter()
                .map(|&i| &self.meta[i].name)
                .collect::<Vec<_>>();
            return Err(format!("view contradicts itself: {clash:?}"));
        }
        let name = |i: &usize| self.meta[*i].name.clone();
        let other = self.meta[this].opposite;
        let reaches = |node: usize, added: &[usize]| {
            label(db, self.nodes[node]).iter().any(|set| {
                set.iter()
                    .all(|leaf| stands(leaf.0) || added.contains(&leaf.0))
            })
        };
        let side = |node: usize| {
            let routes = label(db, self.nodes[node])
                .iter()
                .map(|set| ids(set))
                .collect::<Vec<_>>();
            let need = |route: &Vec<usize>| {
                route
                    .iter()
                    .copied()
                    .filter(|&i| !stands(i))
                    .collect::<Vec<_>>()
            };
            let holds = routes.iter().any(|route| need(route).is_empty());
            let wanted = if holds {
                vec![]
            } else {
                minimal(
                    routes
                        .iter()
                        .map(need)
                        .filter(|n| n.iter().all(|i| extra.contains(i)))
                        .collect(),
                )
            };
            let mut additions = vec![];
            let mut contradictory = 0;
            for added in wanted {
                let within =
                    |set: &&Vec<usize>| set.iter().all(|&i| stands(i) || added.contains(&i));
                if clashes
                    .iter()
                    .filter(within)
                    .any(|n| n.iter().all(|&i| assumed(i)))
                {
                    contradictory += 1;
                    continue;
                }
                let completed = routes
                    .iter()
                    .filter(|r| need(r) == added)
                    .collect::<Vec<_>>();
                // Filter by overlap with a route first, and only then drop repeats.
                let mut conflicts = clashes
                    .iter()
                    .filter(within)
                    .filter(|n| completed.iter().any(|r| r.iter().any(|i| n.contains(i))))
                    .cloned()
                    .collect::<Vec<_>>();
                conflicts.sort();
                conflicts.dedup();
                let (on, against) = if node == this {
                    (true, other.is_some_and(|j| reaches(j, &added)))
                } else {
                    (reaches(this, &added), true)
                };
                // Claims that would be contested, other than the one asked about here.
                let world = |i: usize| stands(i) || added.contains(&i);
                let lit = self.chain_without(&world, &[]);
                let torn = (0..self.nodes.len())
                    .filter(|&i| i != node && self.meta[i].kind == Kind::Claim && lit[i])
                    .filter(|&i| self.meta[i].opposite.is_some_and(|j| lit[j]))
                    .collect::<Vec<_>>();
                let mut seen = vec![node];
                let mut k = 0;
                while k < seen.len() {
                    for why in self.nodes[seen[k]].why(db) {
                        if why.iter().all(|a| lit[a.id(db)]) {
                            for a in why {
                                if !seen.contains(&a.id(db)) {
                                    seen.push(a.id(db));
                                }
                            }
                        }
                    }
                    k += 1;
                }
                let disputed = torn.iter().filter(|i| seen.contains(i)).map(name).collect();
                let avoids_contested_steps = self.chain_without(&world, &torn)[node];
                let pick = |want: bool| {
                    added
                        .iter()
                        .filter(|&&i| assumed(i) == want)
                        .map(name)
                        .collect::<Vec<_>>()
                };
                additions.push(Addition {
                    observations: pick(false),
                    assumptions: pick(true),
                    routes: completed
                        .iter()
                        .map(|r| r.iter().map(name).collect())
                        .collect(),
                    status: read(Kind::Claim, on, against),
                    conflicts: conflicts
                        .iter()
                        .map(|n| n.iter().map(name).collect())
                        .collect(),
                    disputed,
                    avoids_contested_steps,
                });
            }
            Side {
                name: self.meta[node].name.clone(),
                holds,
                declared: routes.len(),
                additions,
                contradictory,
            }
        };
        let support = side(this);
        let opposite = other.map(side);
        Ok(Missing {
            view: view.iter().map(|s| s.to_string()).collect(),
            target: target.into(),
            allowed: allowed.iter().map(|s| s.to_string()).collect(),
            status: read(
                Kind::Claim,
                support.holds,
                opposite.as_ref().is_some_and(|o| o.holds),
            ),
            support,
            opposite,
        })
    }

    /// Read every claim under the assumptions the view grants.
    pub fn snapshot(&self, view: &[&str]) -> Result<Snapshot, String> {
        let db = &self.db;
        let mut granted = vec![];
        for name in view {
            let i = self.find(name)?;
            if self.meta[i].kind != Kind::Assumption {
                return Err(format!("a view lists assumptions only: {name}"));
            }
            granted.push(i);
        }
        COUNTS.take();
        let name = |i: usize| self.meta[i].name.clone();
        let names = |sets: &[Vec<usize>]| {
            sets.iter()
                .map(|s| s.iter().copied().map(name).collect())
                .collect::<Vec<Vec<_>>>()
        };
        let assumed = |i: &usize| self.meta[*i].kind == Kind::Assumption;
        let credence = |i: usize| self.meta[i].credence;
        let weigh = self.independence.is_some_and(|i| granted.contains(&i));
        let mut rows = vec![];
        let mut clashes = vec![];
        let mut leaves = vec![];
        let mut holds = vec![];
        for (i, (&node, meta)) in self.nodes.iter().zip(&self.meta).enumerate() {
            if node.leaf(db) {
                holds.push(if assumed(&i) {
                    granted.contains(&i)
                } else {
                    node.stands(db)
                });
                leaves.push(Leaf {
                    id: meta.id.clone(),
                    name: name(i),
                    kind: meta.kind,
                    r#in: holds[i],
                    credence: (!assumed(&i)).then_some(meta.credence),
                });
                continue;
            }
            let support = standing(db, node)
                .iter()
                .map(|set| set.iter().map(|leaf| leaf.0).collect::<Vec<_>>())
                .filter(|set| {
                    set.iter()
                        .filter(|i| assumed(i))
                        .all(|i| granted.contains(i))
                })
                .collect::<Vec<_>>();
            // A repair may give up a granted assumption, so conflicts keep
            // every granted support. Dropping the ones that are redundant once
            // the view is fixed would hide a repair's missing half.
            if meta.kind == Kind::Conflict {
                clashes.extend(support.iter().map(|set| {
                    let mut s = set.clone();
                    s.sort_unstable();
                    s
                }));
            }
            // With the view fixed, only observations are left to doubt.
            let observed = minimal(
                support
                    .iter()
                    .map(|set| {
                        let mut s = set
                            .iter()
                            .copied()
                            .filter(|i| !assumed(i))
                            .collect::<Vec<_>>();
                        s.sort_unstable();
                        s
                    })
                    .collect(),
            );
            let support = support
                .into_iter()
                .filter(|set| {
                    let seen = set.iter().copied().filter(|i| !assumed(i));
                    observed.iter().any(|o| seen.clone().eq(o.iter().copied()))
                })
                .collect::<Vec<_>>();
            let mut origins = observed.concat();
            origins.sort_unstable();
            origins.dedup();
            holds.push(!support.is_empty());
            let entry = Standing {
                id: meta.id.clone(),
                name: name(i),
                kind: meta.kind,
                holds: !support.is_empty(),
                status: Status::Open,
                support: names(&support),
                origins: origins.into_iter().map(name).collect(),
                disjoint_supports: lines(&observed),
                cuts: names(&cuts(&observed)),
                some_support_stands: weigh.then(|| exact(&observed, &credence)),
                naive_some_support_stands: weigh.then(|| naive(&observed, &credence)),
            };
            rows.push((i, entry));
        }
        let mut claims = vec![];
        let mut conflicts = vec![];
        for (i, mut entry) in rows {
            let against = self.meta[i].opposite.is_some_and(|j| holds[j]);
            entry.status = read(self.meta[i].kind, entry.holds, against);
            match (self.meta[i].kind, entry.holds) {
                (Kind::Conflict, true) => conflicts.push(entry),
                (Kind::Conflict, false) => {}
                _ => claims.push(entry),
            }
        }
        let nogoods = minimal(clashes);
        let mut links = vec![];
        for (&node, meta) in self.nodes.iter().zip(&self.meta) {
            for (k, reasons) in node.why(db).iter().enumerate() {
                let from = reasons.iter().map(|r| r.id(db)).collect::<Vec<_>>();
                links.push(Link {
                    id: format!("{}.{}", meta.id, k + 1),
                    to: meta.id.clone(),
                    active: from.iter().all(|&j| holds[j]),
                    from: from.iter().map(|&j| self.meta[j].id.clone()).collect(),
                });
            }
        }
        Ok(Snapshot {
            model: MODEL,
            links,
            view: view.iter().map(|s| s.to_string()).collect(),
            leaves,
            claims,
            conflicts,
            repairs: names(&cuts(&nogoods)),
            nogoods: names(&nogoods),
            calls: COUNTS.take(),
        })
    }
}

pub const INDEPENDENT: &str = "the observations err independently of one another (made up)";
pub const LOCAL: &str = "gate clock shows local time";
pub const UTC: &str = "gate clock shows UTC";
pub const SAID: &str = "guard said the van came before the alarm";
pub const RELIABLE: &str = "guard's account is reliable";
pub const LOG: &str = "gate log entry at 21:04";
pub const BEFORE: &str = "van entered before the alarm";
pub const AFTER: &str = "van entered after the alarm";

/// Minutes from the alarm to the gate entry, if the gate clock runs
/// `clock_offset` minutes ahead of UTC. The alarm rang on 14 March 2026 at
/// 21:30+01:00. The gate log reads 21:04 on the same date.
pub fn entry_after_alarm(clock_offset: i32) -> i32 {
    let alarm_utc = 21 * 60 + 30 - 60;
    let entry_utc = 21 * 60 + 4 - clock_offset;
    entry_utc - alarm_utc
}

/// An invented case. Three news reports quote a guard saying a van came in
/// before the alarm. Each report's credence is the chance that it passes the
/// quotation on faithfully. Whether the guard's account can be relied on is one
/// separate leaf, shared by every route through the guard. The gate log has
/// one entry, and nobody recorded which zone the gate clock keeps. The clock
/// assumption decides which claim the entry supports. The credences are made
/// up, and so is their independence.
pub fn depot() -> Graph {
    let mut g = Graph::new();
    let reports = ["Courier report", "Herald report", "Wire report"];
    let build = |g: &mut Graph| -> Done {
        for r in reports {
            g.observe(r, 0.9)?;
        }
        g.observe(RELIABLE, 0.6)?;
        g.observe(LOG, 0.7)?;
        g.assume(LOCAL)?;
        g.assume(UTC)?;
        g.claim(SAID)?;
        for r in reports {
            g.support(SAID, &[r])?;
        }
        g.claim(BEFORE)?;
        g.support(BEFORE, &[SAID, RELIABLE])?;
        g.claim(AFTER)?;
        for (clock, offset) in [(LOCAL, 60), (UTC, 0)] {
            let claim = if entry_after_alarm(offset) < 0 {
                BEFORE
            } else {
                AFTER
            };
            g.support(claim, &[LOG, clock])?;
        }
        g.conflict("one clock, two time zones", &[LOCAL, UTC])?;
        // The two claims exclude each other, so each reads as refuted when
        // only the other has support and as contested when both do.
        g.oppose("before and after the alarm", BEFORE, AFTER)?;
        g.independent(INDEPENDENT)
    };
    build(&mut g).expect("the depot case is well formed");
    g
}

#[cfg(test)]
mod tests {
    use super::*;
    #[test]
    fn set_operations() {
        let sets = vec![vec![1, 2], vec![2], vec![1, 3], vec![1, 2, 3], vec![2]];
        assert_eq!(minimal(sets), [vec![2], vec![1, 3]]);
        assert_eq!(lines(&[vec![1, 2], vec![1, 3], vec![4]]), 2);
        assert_eq!(lines(&[vec![1, 2], vec![2, 3], vec![3, 4]]), 2);
        assert_eq!(
            cuts(&[vec![1, 2], vec![1, 3], vec![4]]),
            [vec![1, 4], vec![2, 3, 4]]
        );
        assert!(cuts(&[]).is_empty());
        assert!(cuts(&[vec![]]).is_empty());
    }

    /// `status` and `any_conflict` must agree with `check` and `snapshot`
    /// in every view of the depot case, with observations in and out.
    #[test]
    fn one_pass_reads_agree_with_check_and_snapshot() {
        let views: [&[&str]; 4] = [&[], &[LOCAL], &[UTC], &[LOCAL, UTC]];
        let outs: [&[&str]; 4] = [&[], &[LOG], &[RELIABLE], &[LOG, "Courier report", "Herald report", "Wire report"]];
        let mut compared = 0;
        for out in outs {
            let mut g = depot();
            for name in out {
                g.retract(name).unwrap();
            }
            for view in views {
                let snap = g.snapshot(view).unwrap();
                assert_eq!(g.any_conflict(view).unwrap(), !snap.conflicts.is_empty());
                for entry in g.catalogue() {
                    let fast = g.status(view, &entry.name).unwrap();
                    assert_eq!(fast, g.check(view, &entry.name).unwrap().status, "{}", entry.name);
                    if let Some(row) = snap.claims.iter().chain(&snap.conflicts).find(|c| c.name == entry.name) {
                        assert_eq!(fast, row.status, "{}", entry.name);
                        compared += 1;
                    }
                }
            }
        }
        assert!(compared > 40);
        assert!(depot().any_conflict(&[LOCAL, UTC]).unwrap());
        assert!(!depot().any_conflict(&[LOCAL]).unwrap());
        assert!(depot().status(&[RELIABLE], BEFORE).is_err());
    }
}
