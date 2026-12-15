//! One shared [`Graph`] for sealed quantitative cases.
//!
//! Arithmetic is [`model::rehearse`]. A letter is not copied off that
//! evaluation. [`Network::status`] runs [`Graph::check`] on the live path
//! and only then applies the review and support-resolution rules to the
//! recorded numbers. Retracting a leaf drops exactly the claims that cite
//! it. Replacing a number rebuilds the record and recalculates. Those are
//! different operations.
//!
//! A reading is a claim. Its antecedents are the source observations and
//! one interpretation assumption. It is never an observation. The evidence
//! seal covers the evidence. [`Network::open_sealed`] also requires the saved
//! [`Prepared::manifest_sha256`] for the case definitions and readings.
//! [`Network::seals_cover`] re-runs the gate. A stored flag is not authority.
//!
//! Portfolio nodes are not antecedents of letter nodes.
//!
//! # CLI
//!
//! [`prepare`] then [`Network::open`] or [`Network::open_sealed`].
//! Inspect with [`Network::catalogue`], [`Network::audit`],
//! [`Network::status`], [`Network::scenarios`], [`Network::missing_discriminators`],
//! [`Network::portfolio`], [`Network::route`].
//! Edit with [`Network::retract_evidence`], [`Network::restore_evidence`],
//! [`Network::replaced`], [`Network::contrast_input`], [`Network::status_without_link`].

use super::contract::{self, Letter};
use super::gate::{self, GateError};
use super::model::{self, Case, EvidenceCatalogue, EvidenceRow, EvidenceValue, EvalOpts, Expr};
use super::review::{self, PolicyBaseline, RobustFlag, Trial, TrialKind};
use crate::support::{self, Graph, Kind, Status};
use serde::{Deserialize, Serialize};
use sha2::{Digest, Sha256};
use std::collections::{BTreeMap, BTreeSet};
use std::fmt;

pub const STUDY_ANSWERS_EMITTED: bool = false;
const MANIFEST_DOMAIN: &[u8] = b"nzpolicy.network.manifest.v1\0";
const RUN_DOMAIN: &[u8] = b"nzpolicy.network.run.v1\0";

pub fn study_answers() -> Option<&'static [Letter]> {
    None
}

#[derive(Debug)]
pub enum NetError {
    Model(model::ModelError),
    Gate(GateError),
    Graph(String),
    Invalid(String),
}

impl fmt::Display for NetError {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        match self {
            Self::Model(e) => write!(f, "{e}"),
            Self::Gate(e) => write!(f, "{e}"),
            Self::Graph(e) => write!(f, "{e}"),
            Self::Invalid(e) => write!(f, "{e}"),
        }
    }
}

impl std::error::Error for NetError {}

impl From<model::ModelError> for NetError {
    fn from(e: model::ModelError) -> Self {
        Self::Model(e)
    }
}

fn bad(msg: impl Into<String>) -> NetError {
    NetError::Invalid(msg.into())
}

/// Deterministic interpretation of existing rows. Not an observation.
#[derive(Clone, Debug, PartialEq, Serialize, Deserialize)]
#[serde(deny_unknown_fields)]
pub struct Reading {
    pub id: String,
    pub sources: Vec<String>,
    pub value: f64,
    pub unit: String,
    pub rule: String,
}

#[derive(Clone, Debug, Default)]
pub struct BuildOpts {
    pub view: model::ViewSpec,
    /// If set, the working mix gives this mechanism weight 1.
    pub mechanism_weight_one: Option<String>,
}

#[derive(Clone, Debug)]
pub struct Prepared {
    pub evidence_sha256: String,
    pub manifest_sha256: String,
    pub rows_sha256: String,
    pub rows: Vec<EvidenceRow>,
    pub cases: Vec<Case>,
    pub readings: Vec<Reading>,
}

pub fn observation_node(evidence_id: &str) -> String {
    format!("obs:{evidence_id}")
}

pub fn reading_node(reading_id: &str) -> String {
    format!("read:{reading_id}")
}

pub fn interpret_node(reading_id: &str) -> String {
    format!("a:interpret:{reading_id}")
}

pub fn prepare(
    evidence_bytes: &[u8],
    cases: &[Case],
    readings: &[Reading],
) -> Result<Prepared, NetError> {
    if evidence_bytes.is_empty() {
        return Err(bad("empty evidence"));
    }
    let cat = model::load_evidence(evidence_bytes)?;
    let mut cases = cases.to_vec();
    cases.sort_by(|a, b| a.id.cmp(&b.id));
    let mut readings = readings.to_vec();
    readings.sort_by(|a, b| a.id.cmp(&b.id));
    check_package(&cat, &cases, &readings)?;
    let mut rows = Vec::new();
    for id in cat.ids() {
        rows.push(cat.get(id).expect("id from catalogue").clone());
    }
    rows.sort_by(|a, b| a.id.cmp(&b.id));
    let evidence_sha256 = gate::sha256_hex(evidence_bytes);
    let rows_sha256 = rows_sha(&rows)?;
    let manifest_sha256 = manifest_hash(&evidence_sha256, &cases, &readings)?;
    Ok(Prepared {
        evidence_sha256,
        manifest_sha256,
        rows_sha256,
        rows,
        cases,
        readings,
    })
}

fn rows_sha(rows: &[EvidenceRow]) -> Result<String, NetError> {
    let bytes = serde_json::to_vec(rows).map_err(|e| bad(e.to_string()))?;
    Ok(gate::sha256_hex(&bytes))
}

pub fn manifest_hash(
    evidence_sha256: &str,
    cases: &[Case],
    readings: &[Reading],
) -> Result<String, NetError> {
    let mut hasher = Sha256::new();
    hasher.update(MANIFEST_DOMAIN);
    hasher.update(evidence_sha256.as_bytes());
    hasher.update([0]);
    hasher.update(serde_json::to_vec(cases).map_err(|e| bad(e.to_string()))?);
    hasher.update([0]);
    hasher.update(serde_json::to_vec(readings).map_err(|e| bad(e.to_string()))?);
    Ok(format!("{:x}", hasher.finalize()))
}

fn check_package(cat: &EvidenceCatalogue, cases: &[Case], readings: &[Reading]) -> Result<(), NetError> {
    let mut seen_r = BTreeSet::new();
    let mut seen_c = BTreeSet::new();
    for r in readings {
        if !seen_r.insert(r.id.as_str()) {
            return Err(bad(format!("duplicate reading {}", r.id)));
        }
        if r.id.is_empty() || r.sources.is_empty() || r.rule.trim().is_empty() || !r.value.is_finite() {
            return Err(bad(format!("reading {} needs id, sources, rule, finite value", r.id)));
        }
        if cat.get(&r.id).is_some() {
            return Err(bad(format!("reading {} collides with an evidence id", r.id)));
        }
        for s in &r.sources {
            if cat.get(s).is_none() {
                return Err(bad(format!("reading {} source {s} is not in the evidence bundle", r.id)));
            }
            if readings.iter().any(|o| o.id == *s) {
                return Err(bad(format!("reading {} cannot source another reading", r.id)));
            }
            let row = cat.get(s).unwrap();
            if model::source_after_cutoff(&row.published).unwrap_or(true) {
                return Err(bad(format!("reading source {s} is undated or after cutoff")));
            }
        }
    }
    let reading_ids: BTreeSet<&str> = readings.iter().map(|r| r.id.as_str()).collect();
    for case in cases {
        model::validate_case(case)?;
        if !seen_c.insert(case.id.as_str()) {
            return Err(bad(format!("duplicate case {}", case.id)));
        }
        if case.id.contains(':') {
            return Err(bad(format!("case id cannot contain colon: {}", case.id)));
        }
        if reading_ids.contains(case.gdp.working_id.as_str())
            || reading_ids.contains(case.gdp.sensitivity_id.as_str())
        {
            return Err(bad("GDP ids must be observations, not readings"));
        }
        for id in cited_ids(case) {
            if cat.get(&id).is_none() && !reading_ids.contains(id.as_str()) {
                return Err(bad(format!("{} cites unknown id {id}", case.id)));
            }
        }
    }
    Ok(())
}

fn cited_ids(case: &Case) -> BTreeSet<String> {
    let mut ids = BTreeSet::new();
    for p in &case.params {
        if let model::ParamSource::Evidence { id, .. } = &p.source {
            ids.insert(id.clone());
        }
    }
    if let Some(id) = &case.status_quo.setting_evidence {
        ids.insert(id.clone());
    }
    if let Some(id) = &case.status_quo.practice_evidence {
        ids.insert(id.clone());
    }
    ids.insert(case.gdp.working_id.clone());
    ids.insert(case.gdp.sensitivity_id.clone());
    let mut walk = |e: &Expr| collect_ids(e, &mut ids);
    if let Some(e) = &case.baseline.reference_income {
        walk(e);
    }
    if let Some(e) = &case.baseline.deprivation_rate {
        walk(e);
    }
    if let Some(e) = &case.baseline.deprivation_weight {
        walk(e);
    }
    if let Some(e) = &case.option_penalty {
        walk(e);
    }
    if let Some(e) = &case.fiscal.mcf {
        walk(e);
    }
    if let Some(e) = &case.budget_total {
        walk(e);
    }
    for g in &case.groups {
        walk(&g.count);
        if let Some(e) = &g.baseline_income {
            walk(e);
        }
        if let Some(e) = &g.horizon_years {
            walk(e);
        }
    }
    for m in &case.mechanisms {
        for e in &m.effects {
            walk(&e.per_person_nzd);
        }
        if let Some(e) = &m.fiscal_cost_nzd {
            walk(e);
        }
    }
    for a in &case.alternatives {
        for e in &a.effects {
            walk(&e.per_person_nzd);
        }
        if let Some(e) = &a.fiscal_cost_nzd {
            walk(e);
        }
    }
    for p in &case.budget_parts {
        walk(&p.amount);
    }
    for s in &case.separators {
        ids.insert(s.observation.clone());
    }
    ids
}

fn collect_ids(e: &Expr, ids: &mut BTreeSet<String>) {
    match e {
        Expr::Lit { .. } => {}
        Expr::Param { .. } => {}
        Expr::Evidence { id, .. } => {
            ids.insert(id.clone());
        }
        Expr::Neg { a } => collect_ids(a, ids),
        Expr::Add { a, b }
        | Expr::Sub { a, b }
        | Expr::Mul { a, b }
        | Expr::Div { a, b }
        | Expr::Pow { a, b }
        | Expr::Min { a, b }
        | Expr::Max { a, b } => {
            collect_ids(a, ids);
            collect_ids(b, ids);
        }
        Expr::Clamp { v, lo, hi } => {
            collect_ids(v, ids);
            collect_ids(lo, ids);
            collect_ids(hi, ids);
        }
        Expr::Sum { xs } => xs.iter().for_each(|x| collect_ids(x, ids)),
    }
}

#[derive(Clone, Debug, Default)]
struct Dep {
    evidence: BTreeSet<String>,
    readings: BTreeSet<String>,
    judgements: BTreeSet<String>,
    fields: BTreeSet<String>,
}

impl Dep {
    fn merge(&mut self, other: &Dep) {
        self.evidence.extend(other.evidence.iter().cloned());
        self.readings.extend(other.readings.iter().cloned());
        self.judgements.extend(other.judgements.iter().cloned());
        self.fields.extend(other.fields.iter().cloned());
    }
}

struct CaseTrace {
    mechs: BTreeMap<String, Dep>,
    letter: Dep,
    portfolio: Dep,
    denom: Dep,
    separators: Vec<(String, String, String)>,
}

fn trace_case(case: &Case, reading_ids: &BTreeSet<String>) -> Result<CaseTrace, NetError> {
    let mut shared = Dep::default();
    if let Some(e) = &case.baseline.reference_income {
        walk_dep(e, reading_ids, &mut shared);
    }
    if let Some(e) = &case.baseline.deprivation_rate {
        walk_dep(e, reading_ids, &mut shared);
    }
    if let Some(e) = &case.baseline.deprivation_weight {
        walk_dep(e, reading_ids, &mut shared);
    }
    if case.irreversible || case.option_penalty.is_some() {
        if let Some(e) = &case.option_penalty {
            walk_dep(e, reading_ids, &mut shared);
        }
    }
    let mut alts = Dep::default();
    for a in &case.alternatives {
        for e in &a.effects {
            walk_dep(&e.per_person_nzd, reading_ids, &mut alts);
            if let Some(g) = case.groups.iter().find(|g| g.id == e.group) {
                walk_group(g, reading_ids, &mut alts);
            }
        }
        if let Some(e) = &a.fiscal_cost_nzd {
            walk_dep(e, reading_ids, &mut alts);
            if let Some(m) = &case.fiscal.mcf {
                walk_dep(m, reading_ids, &mut alts);
            }
        }
    }
    let mut mechs = BTreeMap::new();
    for m in &case.mechanisms {
        let mut dep = shared.clone();
        dep.merge(&alts);
        for e in &m.effects {
            walk_dep(&e.per_person_nzd, reading_ids, &mut dep);
            let g = case
                .groups
                .iter()
                .find(|g| g.id == e.group)
                .ok_or_else(|| bad(format!("unknown group {}", e.group)))?;
            walk_group(g, reading_ids, &mut dep);
        }
        if let Some(e) = &m.fiscal_cost_nzd {
            walk_dep(e, reading_ids, &mut dep);
            if let Some(mcf) = &case.fiscal.mcf {
                walk_dep(mcf, reading_ids, &mut dep);
            }
        }
        bind_params(case, reading_ids, &mut dep)?;
        mechs.insert(m.id.clone(), dep);
    }
    let mut letter = Dep::default();
    letter.evidence.insert(case.gdp.working_id.clone());
    if let Some(id) = &case.status_quo.practice_evidence {
        push_id(id, reading_ids, &mut letter);
    }
    if let Some(id) = &case.status_quo.setting_evidence {
        push_id(id, reading_ids, &mut letter);
    }
    let mut portfolio = Dep::default();
    for p in &case.budget_parts {
        walk_dep(&p.amount, reading_ids, &mut portfolio);
    }
    if let Some(e) = &case.budget_total {
        walk_dep(e, reading_ids, &mut portfolio);
    }
    bind_params(case, reading_ids, &mut portfolio)?;
    let mut denom = Dep::default();
    denom.evidence.insert(case.gdp.sensitivity_id.clone());
    let separators = case
        .separators
        .iter()
        .map(|s| (s.observation.clone(), s.supports.clone(), s.against.clone()))
        .collect();
    Ok(CaseTrace {
        mechs,
        letter,
        portfolio,
        denom,
        separators,
    })
}

fn walk_group(g: &model::Group, reading_ids: &BTreeSet<String>, dep: &mut Dep) {
    walk_dep(&g.count, reading_ids, dep);
    if let Some(e) = &g.baseline_income {
        walk_dep(e, reading_ids, dep);
    }
    if let Some(e) = &g.horizon_years {
        walk_dep(e, reading_ids, dep);
    }
}

fn walk_dep(e: &Expr, reading_ids: &BTreeSet<String>, dep: &mut Dep) {
    match e {
        Expr::Lit { .. } => {}
        Expr::Param { name } => {
            dep.judgements.insert(name.clone());
        }
        Expr::Evidence { id, field, index, .. } => {
            push_id(id, reading_ids, dep);
            if field.is_some() || index.is_some() {
                dep.fields.insert(format!(
                    "a:field:{id}:{}:{}",
                    field.as_deref().unwrap_or(""),
                    index.map(|i| i.to_string()).unwrap_or_default()
                ));
            }
        }
        Expr::Neg { a } => walk_dep(a, reading_ids, dep),
        Expr::Add { a, b }
        | Expr::Sub { a, b }
        | Expr::Mul { a, b }
        | Expr::Div { a, b }
        | Expr::Pow { a, b }
        | Expr::Min { a, b }
        | Expr::Max { a, b } => {
            walk_dep(a, reading_ids, dep);
            walk_dep(b, reading_ids, dep);
        }
        Expr::Clamp { v, lo, hi } => {
            walk_dep(v, reading_ids, dep);
            walk_dep(lo, reading_ids, dep);
            walk_dep(hi, reading_ids, dep);
        }
        Expr::Sum { xs } => xs.iter().for_each(|x| walk_dep(x, reading_ids, dep)),
    }
}

fn push_id(id: &str, reading_ids: &BTreeSet<String>, dep: &mut Dep) {
    if reading_ids.contains(id) {
        dep.readings.insert(id.to_string());
    } else {
        dep.evidence.insert(id.to_string());
    }
}

fn bind_params(case: &Case, reading_ids: &BTreeSet<String>, dep: &mut Dep) -> Result<(), NetError> {
    let names: Vec<String> = dep.judgements.iter().cloned().collect();
    for name in names {
        if name == "move_tenths" || name == "move_percent" {
            dep.judgements.remove(&name);
            continue;
        }
        let p = case
            .params
            .iter()
            .find(|p| p.name == name)
            .ok_or_else(|| bad(format!("{} missing param {name}", case.id)))?;
        match &p.source {
            model::ParamSource::Judgement { .. } => {}
            model::ParamSource::Evidence { id, field, index, .. } => {
                dep.judgements.remove(&name);
                push_id(id, reading_ids, dep);
                if field.is_some() || index.is_some() {
                    dep.fields.insert(format!(
                        "a:field:{id}:{}:{}",
                        field.as_deref().unwrap_or(""),
                        index.map(|i| i.to_string()).unwrap_or_default()
                    ));
                }
            }
        }
    }
    Ok(())
}

struct MechRoute {
    id: String,
    weight: u32,
    s_nzd: Option<f64>,
    letter: Letter,
    hold: String,
    glyph: Option<String>,
    separated_claim: Option<String>,
}

struct TrialRoute {
    move_tenths: Option<i64>,
    name: String,
    kind: String,
    letter: Letter,
    hold: String,
    grant: String,
    revoke: Option<String>,
}

struct CaseWitness {
    record: String,
    record_hash: String,
    portfolio_record: String,
    portfolio_feasible: bool,
    point_s: Option<f64>,
    point_move: Option<i64>,
    regime: bool,
    gdp: Option<f64>,
    scale: model::ItemScale,
    practice_matches: Option<bool>,
    setting_ok: bool,
    practice_node: Option<String>,
    setting_node: Option<String>,
    gdp_node: String,
    weight_node: String,
    mechs: Vec<MechRoute>,
    trials: Vec<TrialRoute>,
    missing: Vec<String>,
    arithmetic_ok: bool,
    plan_antecedents: Vec<String>,
    mismatch: bool,
    ethic: Vec<model::EthicRow>,
    links: Vec<String>,
    veto: Option<model::VetoSpec>,
}

pub struct Network {
    graph: Graph,
    rows: Vec<EvidenceRow>,
    cases: Vec<Case>,
    readings: Vec<Reading>,
    evidence_sha256: String,
    manifest_sha256: String,
    original_rows_sha: String,
    protocol_seal: Option<String>,
    input_seal: Option<String>,
    freeze_checked: bool,
    view: Vec<String>,
    opts: BuildOpts,
    witnesses: BTreeMap<String, CaseWitness>,
    routes: BTreeMap<String, Vec<(String, Vec<String>)>>,
    reading_ids: BTreeSet<String>,
}

impl Network {
    pub fn open(prepared: Prepared) -> Result<Self, NetError> {
        Self::open_with(prepared, BuildOpts::default())
    }

    pub fn open_with(prepared: Prepared, opts: BuildOpts) -> Result<Self, NetError> {
        assemble(prepared, opts, false, None, None)
    }

    /// Gate first. Refuses a missing or mismatched freeze before rehearsal.
    /// Supply the manifest hash recorded before replay, independently of the
    /// current case and reading files. Does not call [`gate::derive_letters`].
    pub fn open_sealed(
        freeze_file: Option<&[u8]>,
        protocol_bytes: &[u8],
        evidence_bytes: &[u8],
        cases: &[Case],
        readings: &[Reading],
        expected_manifest: &str,
    ) -> Result<Self, NetError> {
        let ticket = gate::open_scoring(freeze_file, protocol_bytes, evidence_bytes).map_err(NetError::Gate)?;
        if ticket.letters_emitted() {
            return Err(bad("gate emitted letters"));
        }
        let prepared = prepare(evidence_bytes, cases, readings)?;
        if prepared.evidence_sha256 != ticket.evidence_sha256() {
            return Err(NetError::Gate(GateError::Mismatch {
                field: "evidence_sha256",
            }));
        }
        if prepared.manifest_sha256 != expected_manifest {
            return Err(NetError::Gate(GateError::Mismatch {
                field: "manifest_sha256",
            }));
        }
        assemble(
            prepared,
            BuildOpts::default(),
            true,
            Some(ticket.protocol_seal().to_string()),
            Some(ticket.input_seal().to_string()),
        )
    }

    pub fn freeze_checked(&self) -> bool {
        self.freeze_checked && !self.rows_changed()
    }

    pub fn rows_changed(&self) -> bool {
        rows_sha(&self.rows).ok().as_deref() != Some(self.original_rows_sha.as_str())
    }

    /// Recheck the original inputs against the saved freeze and manifest.
    /// This makes no claim about the currently selected view or retractions.
    pub fn seals_cover(
        &self,
        freeze_file: Option<&[u8]>,
        protocol_bytes: &[u8],
        evidence_bytes: &[u8],
        expected_manifest: &str,
    ) -> Result<bool, NetError> {
        if self.rows_changed() {
            return Ok(false);
        }
        let ticket = gate::open_scoring(freeze_file, protocol_bytes, evidence_bytes).map_err(NetError::Gate)?;
        Ok(ticket.evidence_sha256() == self.evidence_sha256
            && self.protocol_seal() == Some(ticket.protocol_seal())
            && self.input_seal() == Some(ticket.input_seal())
            && self.manifest_sha256 == expected_manifest
            && manifest_hash(&self.evidence_sha256, &self.cases, &self.readings)? == expected_manifest
            && !ticket.letters_emitted())
    }

    pub fn evidence_sha256(&self) -> &str {
        &self.evidence_sha256
    }
    pub fn manifest_sha256(&self) -> &str {
        &self.manifest_sha256
    }
    pub fn protocol_seal(&self) -> Option<&str> {
        self.protocol_seal.as_deref()
    }
    pub fn input_seal(&self) -> Option<&str> {
        self.input_seal.as_deref()
    }
    pub fn working_view(&self) -> &[String] {
        &self.view
    }
    pub fn graph(&self) -> &Graph {
        &self.graph
    }
    pub fn catalogue(&self) -> Vec<support::Entry> {
        self.graph.catalogue()
    }
    pub fn item_ids(&self) -> Vec<String> {
        self.cases.iter().map(|c| c.id.clone()).collect()
    }
    pub fn interpretation(&self, id: &str) -> Option<&Reading> {
        self.readings.iter().find(|r| r.id == id)
    }
    pub fn record_hash(&self, case_id: &str) -> Option<&str> {
        self.witnesses.get(case_id).map(|w| w.record_hash.as_str())
    }
    pub fn point_s(&self, case_id: &str) -> Option<f64> {
        self.witnesses.get(case_id).and_then(|w| w.point_s)
    }
    pub fn side_table(&self, case_id: &str) -> Result<&[model::EthicRow], NetError> {
        self.witnesses
            .get(case_id)
            .map(|w| w.ethic.as_slice())
            .ok_or_else(|| bad(format!("unknown case {case_id}")))
    }
    pub fn route(&self, case_id: &str, node: &str) -> Option<&[String]> {
        self.routes
            .get(case_id)?
            .iter()
            .find(|(n, _)| n == node)
            .map(|(_, a)| a.as_slice())
    }

    pub fn check(&self, node: &str) -> Result<support::Check, NetError> {
        let refs = self.view_refs();
        self.graph.check(&refs, node).map_err(NetError::Graph)
    }

    pub fn status(&self, case_id: &str) -> Result<ItemStatus, NetError> {
        self.status_in(case_id, &self.view)
    }

    pub fn statuses(&self) -> Result<Vec<ItemStatus>, NetError> {
        self.item_ids().iter().map(|id| self.status(id)).collect()
    }

    pub fn status_without_link(&self, case_id: &str, link: &str) -> Result<ItemStatus, NetError> {
        let mut view = self.view.clone();
        if !view.iter().any(|n| n == link) {
            return Err(bad(format!("link not in the working view: {link}")));
        }
        view.retain(|n| n != link);
        self.status_in(case_id, &view)
    }

    pub fn audit(&self, case_id: &str) -> Result<Audit, NetError> {
        let w = self.witness(case_id)?;
        let refs = self.view_refs();
        let mut letter_leaves = BTreeSet::new();
        for m in &w.mechs {
            if let Some(g) = &m.glyph {
                if let Some(wit) = self.graph.check(&refs, g).map_err(NetError::Graph)?.witness {
                    letter_leaves.extend(wit);
                }
            }
        }
        let leaf_ids: BTreeSet<String> = letter_leaves
            .iter()
            .filter_map(|n| n.strip_prefix("obs:").map(str::to_string))
            .collect();
        let plan_ids: BTreeSet<String> = w
            .plan_antecedents
            .iter()
            .filter(|a| self.rows.iter().any(|r| r.id == **a) || self.reading_ids.contains(*a))
            .cloned()
            .collect();
        let dropped_as_not_genuine: Vec<String> = plan_ids.difference(&leaf_ids).cloned().collect();
        let added_dependencies: Vec<String> = leaf_ids
            .difference(&plan_ids)
            .map(|id| observation_node(id))
            .chain(letter_leaves.iter().filter(|n| n.starts_with("a:interpret:")).cloned())
            .collect();
        let reading_ids_observed = self
            .graph
            .catalogue()
            .into_iter()
            .filter(|e| e.kind == Kind::Observation)
            .filter_map(|e| e.name.strip_prefix("obs:").map(str::to_string))
            .filter(|id| self.reading_ids.contains(id))
            .collect();
        let portfolio = self.portfolio(case_id)?;
        let portfolio_in_letter_leaves = letter_leaves.iter().any(|n| n.starts_with("portfolio:"));
        let mut routes = Vec::new();
        for (node, ants) in self.routes.get(case_id).into_iter().flatten() {
            let live = self.graph.check(&refs, node).map_err(NetError::Graph)?.status;
            routes.push(Route {
                node: node.clone(),
                antecedents: ants.clone(),
                live,
            });
        }
        let cuts = if let Some(g) = w.mechs.iter().find_map(|m| m.glyph.as_ref()) {
            let snap = self.graph.snapshot(&refs).map_err(NetError::Graph)?;
            snap.claims
                .iter()
                .find(|c| c.name == *g)
                .map(|c| c.cuts.clone())
                .unwrap_or_default()
        } else {
            vec![]
        };
        Ok(Audit {
            case_id: case_id.to_string(),
            letter_leaves: letter_leaves.into_iter().collect(),
            plan_antecedents: w.plan_antecedents.clone(),
            dropped_as_not_genuine,
            added_dependencies,
            reading_ids_observed,
            portfolio_status: portfolio.status,
            portfolio_feasible: portfolio.feasible,
            portfolio_in_letter_leaves,
            routes,
            cuts,
            clauses_not_in_letter: decorative_clauses(self.case(case_id)?, &self.view),
        })
    }

    pub fn missing_discriminators(&self, case_id: &str) -> Result<Vec<String>, NetError> {
        let st = self.status(case_id)?;
        if st.rule_letter != Letter::X {
            return Ok(vec![]);
        }
        let mut out = st.missing.clone();
        let refs = self.view_refs();
        let w = self.witness(case_id)?;
        if let Some(node) = w
            .mechs
            .iter()
            .find_map(|m| m.glyph.clone())
            .or_else(|| w.mechs.first().map(|m| m.hold.clone()))
        {
            let mut allowed = Vec::new();
            for e in self.graph.catalogue() {
                if e.kind == Kind::Observation {
                    let c = self.graph.check(&refs, &e.name).map_err(NetError::Graph)?;
                    if c.status != Status::Supported {
                        allowed.push(e.name);
                    }
                } else if e.kind == Kind::Assumption
                    && e.name != "a:independence"
                    && !self.view.iter().any(|v| v == &e.name)
                {
                    allowed.push(e.name);
                }
            }
            let aref: Vec<&str> = allowed.iter().map(String::as_str).collect();
            if let Ok(miss) = self.graph.missing(&refs, &node, &aref) {
                for add in miss.support.additions {
                    for o in add.observations {
                        if !out.contains(&o) {
                            out.push(o);
                        }
                    }
                }
            }
        }
        out.sort();
        out.dedup();
        Ok(out)
    }

    pub fn scenarios(&self, case_id: &str) -> Result<Vec<ScenarioOffer>, NetError> {
        let w = self.witness(case_id)?;
        let mut offers = vec![ScenarioOffer {
            name: format!("retract-record:{case_id}"),
            kind: "retract_record",
            argument: w.record.clone(),
        }];
        for link in &w.links {
            offers.push(ScenarioOffer {
                name: format!("blank-link:{link}"),
                kind: "blank_link",
                argument: link.clone(),
            });
        }
        let mut ids = BTreeSet::new();
        for m in &w.mechs {
            if let Some(ants) = self.route(case_id, &m.hold) {
                for a in ants {
                    if let Some(id) = a.strip_prefix("obs:") {
                        ids.insert(id.to_string());
                    }
                }
            }
        }
        for id in ids {
            offers.push(ScenarioOffer {
                name: format!("retract:{id}"),
                kind: "retract_evidence",
                argument: id.clone(),
            });
            offers.push(ScenarioOffer {
                name: format!("replace:{id}"),
                kind: "replace_evidence",
                argument: id,
            });
        }
        Ok(offers)
    }

    pub fn portfolio(&self, case_id: &str) -> Result<PortfolioStatus, NetError> {
        let w = self.witness(case_id)?;
        let refs = self.view_refs();
        let feasible_node = format!("portfolio:{case_id}:feasible");
        let short_node = format!("portfolio:{case_id}:shortfall");
        let feasible = self.graph.check(&refs, &feasible_node).map_err(NetError::Graph)?;
        let short = self.graph.check(&refs, &short_node).map_err(NetError::Graph)?;
        let (status, feasible_flag) = if feasible.status == Status::Supported {
            (Status::Supported, true)
        } else if short.status == Status::Supported {
            (Status::Supported, false)
        } else {
            (Status::Open, false)
        };
        Ok(PortfolioStatus {
            case_id: case_id.to_string(),
            status,
            feasible: feasible_flag,
            rewrites_letters: false,
            record: w.portfolio_record.clone(),
        })
    }

    pub fn retract_evidence(&mut self, evidence_id: &str) -> Result<(), NetError> {
        if self.reading_ids.contains(evidence_id) {
            return Err(bad("a reading is not an observation; retract one of its sources"));
        }
        self.graph
            .retract(&observation_node(evidence_id))
            .map_err(NetError::Graph)
    }

    pub fn restore_evidence(&mut self, evidence_id: &str) -> Result<(), NetError> {
        self.graph
            .restore(&observation_node(evidence_id))
            .map_err(NetError::Graph)
    }

    pub fn retract_record(&mut self, case_id: &str) -> Result<(), NetError> {
        let name = self.witness(case_id)?.record.clone();
        self.graph.retract(&name).map_err(NetError::Graph)
    }

    pub fn restore_record(&mut self, case_id: &str) -> Result<(), NetError> {
        let name = self.witness(case_id)?.record.clone();
        self.graph.restore(&name).map_err(NetError::Graph)
    }

    /// New graph. Recalculates. Does not mutate `self`. Seal does not cover it.
    pub fn replaced(&self, evidence_id: &str, value: f64) -> Result<Network, NetError> {
        if self.reading_ids.contains(evidence_id) {
            return Err(bad("replace a reading by preparing a new reading, not by editing a number"));
        }
        if !value.is_finite() {
            return Err(bad("replacement is not finite"));
        }
        let mut rows = self.rows.clone();
        let row = rows
            .iter_mut()
            .find(|r| r.id == evidence_id)
            .ok_or_else(|| bad(format!("unknown evidence {evidence_id}")))?;
        // A reading can encode a sum, an extraction or a legal interpretation.
        // Changing a source alone would silently reuse the old interpretation.
        if let Some(r) = self.readings.iter().find(|r| r.sources.iter().any(|id| id == evidence_id)) {
            return Err(bad(format!(
                "{evidence_id} supports reading {}. Rebuild the input with updated readings.",
                r.id
            )));
        }
        if !matches!(&row.value, EvidenceValue::Num(_)) {
            return Err(bad(format!(
                "{evidence_id} is not a single numeric observation. Rebuild the complete row."
            )));
        }
        row.value = EvidenceValue::Num(value);
        let prepared = Prepared {
            evidence_sha256: self.evidence_sha256.clone(),
            manifest_sha256: self.manifest_sha256.clone(),
            rows_sha256: rows_sha(&rows)?,
            rows,
            cases: self.cases.clone(),
            readings: self.readings.clone(),
        };
        // original_rows_sha stays the sealed fingerprint inside assemble via evidence load.
        // Pass it through by patching after open: open_with recomputes original from these rows.
        // Keep the sealed fingerprint explicitly.
        let mut net = assemble(prepared, self.opts.clone(), false, None, None)?;
        net.original_rows_sha = self.original_rows_sha.clone();
        net.freeze_checked = false;
        Ok(net)
    }

    pub fn contrast_input(
        &mut self,
        case_id: &str,
        mechanism: &str,
        evidence_id: &str,
        replacement: f64,
    ) -> Result<InputContrast, NetError> {
        let before = self.status(case_id)?;
        let record_before = self.witness(case_id)?.record_hash.clone();
        let point_before = self.point_s(case_id);
        let link = format!("a:link:{case_id}:{mechanism}:{evidence_id}");
        let blank = self.status_without_link(case_id, &link)?;
        let obs_name = observation_node(evidence_id);
        let blank_obs = self.check(&obs_name)?;
        let other = self
            .witness(case_id)?
            .mechs
            .iter()
            .find(|m| m.id != mechanism)
            .and_then(|m| m.glyph.clone());
        let other_supported = if let Some(node) = other {
            let mut view = self.view.clone();
            view.retain(|n| n != &link);
            let refs: Vec<&str> = view.iter().map(String::as_str).collect();
            self.graph.check(&refs, &node).map_err(NetError::Graph)?.status == Status::Supported
        } else {
            false
        };
        self.retract_evidence(evidence_id)?;
        let retracted = self.status(case_id);
        let retract_obs = self.check(&obs_name);
        let retract_record = self.record_hash(case_id).unwrap_or("").to_string();
        let restored = self.restore_evidence(evidence_id);
        let retracted = retracted?;
        retract_obs.map_err(|e| e)?;
        restored?;
        let retract_stands = self.check(&obs_name)?.status == Status::Supported;
        let _ = retract_stands;
        let replaced = self.replaced(evidence_id, replacement)?;
        Ok(InputContrast {
            evidence_id: evidence_id.to_string(),
            mechanism: mechanism.to_string(),
            record_before: record_before.clone(),
            letter_before: before.rule_letter,
            point_s_before: point_before,
            blank_link_letter: blank.rule_letter,
            blank_link_target_open: blank.rule_letter == Letter::X,
            blank_link_other_supported: other_supported,
            blank_link_observation_stands: blank_obs.status == Status::Supported,
            blank_link_record: record_before.clone(),
            retract_letter: retracted.rule_letter,
            retract_observation_stands: false,
            retract_record,
            replace_letter: replaced.status(case_id)?.rule_letter,
            replace_record: replaced.record_hash(case_id).unwrap_or("").to_string(),
            replace_point_s: replaced.point_s(case_id),
            replace_rows_changed: replaced.rows_changed(),
        })
    }

    fn witness(&self, case_id: &str) -> Result<&CaseWitness, NetError> {
        self.witnesses
            .get(case_id)
            .ok_or_else(|| bad(format!("unknown case {case_id}")))
    }

    fn case(&self, case_id: &str) -> Result<&Case, NetError> {
        self.cases
            .iter()
            .find(|c| c.id == case_id)
            .ok_or_else(|| bad(format!("unknown case {case_id}")))
    }

    fn view_refs(&self) -> Vec<&str> {
        self.view.iter().map(String::as_str).collect()
    }

    fn status_in(&self, case_id: &str, view: &[String]) -> Result<ItemStatus, NetError> {
        let w = self.witness(case_id)?;
        if w.mismatch || !w.arithmetic_ok {
            return Ok(ItemStatus::x(
                case_id,
                "arithmetic_disagreement",
                vec!["recorded arithmetic disagreed with the live rule".into()],
            ));
        }
        let refs: Vec<&str> = view.iter().map(String::as_str).collect();
        if !self
            .graph
            .snapshot(&refs)
            .map_err(NetError::Graph)?
            .conflicts
            .is_empty()
        {
            return Ok(ItemStatus::x(case_id, "conflict", vec!["active conflict".into()]));
        }
        let veto = veto_claim(w.veto.as_ref(), view);
        if review::lexical_veto_against_p(veto) {
            return Ok(ItemStatus {
                case_id: case_id.to_string(),
                rule_letter: Letter::A,
                study_answer_emitted: false,
                x_reason: None,
                missing: vec![],
                robust: "not_applicable",
                veto_applied: true,
                portfolio_rewrites_letter: false,
                derivation: "lexical veto; not a welfare score".into(),
            });
        }
        let mut mech_letters = Vec::new();
        let mut missing = w.missing.clone();
        let mut open = Vec::new();
        for m in &w.mechs {
            if !review::mechanism_meets_floor(m.weight) {
                continue;
            }
            if let Some(sep) = &m.separated_claim {
                let sep_st = self.graph.check(&refs, sep).map_err(NetError::Graph)?;
                if sep_st.status == Status::Supported {
                    continue;
                }
            }
            let Some(glyph) = &m.glyph else {
                mech_letters.push(review::MechanismLetter {
                    weight_thousandths: m.weight,
                    letter: Letter::X,
                });
                open.push(m.hold.clone());
                continue;
            };
            let st = self.graph.check(&refs, glyph).map_err(NetError::Graph)?;
            if st.status == Status::Supported {
                mech_letters.push(review::MechanismLetter {
                    weight_thousandths: m.weight,
                    letter: m.letter,
                });
            } else {
                mech_letters.push(review::MechanismLetter {
                    weight_thousandths: m.weight,
                    letter: Letter::X,
                });
                open.push(glyph.clone());
            }
        }
        if mech_letters.is_empty() {
            missing.push("no mechanism at or above the weight floor".into());
            return Ok(ItemStatus::x(case_id, "mechanisms_undetermined", missing));
        }
        let joined = review::join_mechanisms(&mech_letters);
        if matches!(joined, review::MechanismJoin::Undetermined) {
            missing.extend(open);
            missing.push("separator observation between floor mechanisms".into());
            let letters: Vec<Letter> = mech_letters.iter().map(|m| m.letter).collect();
            let _ = contract::resolve_supported(&letters, false, false);
            return Ok(ItemStatus::x(case_id, "mechanisms_undetermined", missing));
        }
        let baseline = live_baseline(self, w, &refs)?;
        if matches!(baseline, PolicyBaseline::Unresolved) {
            missing.push(if w.scale == model::ItemScale::Agree {
                review::MISSING_STATUS_QUO_OPTION.into()
            } else {
                review::MISSING_CURRENT_SETTING.into()
            });
            return Ok(ItemStatus::x(case_id, "baseline_unresolved", missing));
        }
        let (robust, direction, size) = self.robust_flag(case_id, view, w)?;
        let prefer = view.iter().any(|n| n == "v1:prefer_reversible_when_close");
        let letter = match joined {
            review::MechanismJoin::Single(_) => match w.scale {
                model::ItemScale::Agree => {
                    let ppm = w.point_s.and_then(|s| w.gdp.and_then(|g| model::ppm_unrounded(s, g))).and_then(model::ppm_for_sealed_map);
                    review::review_agree(baseline, ppm, robust, None).letter
                }
                _ => review::review_change(
                    baseline,
                    contract::ChangeRead {
                        move_tenths: w.point_move,
                        regime_change: w.regime,
                        direction_robust: direction,
                        size_robust: size,
                    },
                )
                .letter,
            },
            review::MechanismJoin::AdjacentPair(pair) => {
                let gap = gap_ppm(&w.mechs, pair, w.gdp);
                let reviewed = review::review_clause15(scale_of(w.scale), baseline, &pair, gap, prefer);
                let mut letter = reviewed.report_under_current_seal;
                if letter != Letter::X && robust != RobustFlag::Yes && w.scale == model::ItemScale::Agree {
                    letter = downgrade(letter);
                }
                if w.scale != model::ItemScale::Agree && !direction {
                    letter = Letter::X;
                } else if w.scale != model::ItemScale::Agree && !size {
                    letter = downgrade(letter);
                }
                letter
            }
            review::MechanismJoin::Undetermined => Letter::X,
        };
        let supported: Vec<Letter> = match &joined {
            review::MechanismJoin::Single(l) => vec![*l],
            review::MechanismJoin::AdjacentPair(p) => p.to_vec(),
            review::MechanismJoin::Undetermined => vec![Letter::X],
        };
        let resolved = contract::resolve_supported(
            &supported,
            gap_ppm(
                &w.mechs,
                match joined {
                    review::MechanismJoin::AdjacentPair(p) => p,
                    _ => [Letter::C, Letter::C],
                },
                w.gdp,
            )
            .is_some_and(contract::gap_below_half_modest),
            prefer,
        );
        let _ = resolved;
        if letter == Letter::X {
            missing.extend(open);
            return Ok(ItemStatus::x(case_id, "missing_input", missing));
        }
        Ok(ItemStatus {
            case_id: case_id.to_string(),
            rule_letter: letter,
            study_answer_emitted: false,
            x_reason: None,
            missing: vec![],
            robust: match robust {
                RobustFlag::Yes => "yes",
                RobustFlag::No => "no",
                RobustFlag::Unresolved => "unresolved",
            },
            veto_applied: false,
            portfolio_rewrites_letter: false,
            derivation: format!("check+join+{:?}", joined_name(&joined)),
        })
    }

    fn robust_flag(
        &self,
        case_id: &str,
        view: &[String],
        w: &CaseWitness,
    ) -> Result<(RobustFlag, bool, bool), NetError> {
        let candidate = candidate_letter(w);
        let mut trials = Vec::new();
        let mut moves = Vec::new();
        let floor = w.mechs.iter().filter(|m| review::mechanism_meets_floor(m.weight) && m.separated_claim.is_none()).count();
        for t in &w.trials {
            let mut tv = view.to_vec();
            if let Some(drop) = &t.revoke {
                tv.retain(|n| n != drop);
            }
            if !tv.iter().any(|n| n == &t.grant) {
                tv.push(t.grant.clone());
            }
            let refs: Vec<&str> = tv.iter().map(String::as_str).collect();
            let st = self.graph.check(&refs, &t.hold).map_err(NetError::Graph)?;
            if st.status != Status::Supported {
                continue;
            }
            let kind = if t.kind == "empirical_bound" {
                TrialKind::EmpiricalBound
            } else if t.kind == "mechanism_weight_one" {
                TrialKind::MechanismAtWeightOne
            } else {
                continue;
            };
            moves.push(t.move_tenths);
            trials.push(Trial { kind, letter: t.letter });
        }
        let n_bounds = self
            .case(case_id)?
            .params
            .iter()
            .map(|p| usize::from(p.lo.is_some()) + usize::from(p.hi.is_some()))
            .sum();
        let flag = review::assess_robustness(candidate, &trials, n_bounds, floor);
        if w.scale == model::ItemScale::Agree {
            return Ok((flag, true, true));
        }
        let Some(point) = w.point_move else {
            return Ok((flag, false, false));
        };
        let known = flag != RobustFlag::Unresolved;
        let direction = known && moves.iter().all(|m| m.is_some_and(|x| x.signum() == point.signum()));
        let far = i64::from(contract::LOCKED_THRESHOLDS.amount_far_tenths);
        let point_large = w.regime || point.abs() > far;
        let case = self.case(case_id)?;
        let size = known && moves.iter().all(|m| {
            m.is_some_and(|x| (model::regime_of(case, x) || x.abs() > far) == point_large)
        });
        Ok((flag, direction, size))
    }
}

fn joined_name(j: &review::MechanismJoin) -> &'static str {
    match j {
        review::MechanismJoin::Single(_) => "single",
        review::MechanismJoin::AdjacentPair(_) => "adjacent",
        review::MechanismJoin::Undetermined => "undetermined",
    }
}

fn candidate_letter(w: &CaseWitness) -> Letter {
    let items: Vec<review::MechanismLetter> = w
        .mechs
        .iter()
        .filter(|m| review::mechanism_meets_floor(m.weight) && m.separated_claim.is_none() && m.glyph.is_some())
        .map(|m| review::MechanismLetter {
            weight_thousandths: m.weight,
            letter: m.letter,
        })
        .collect();
    match review::join_mechanisms(&items) {
        review::MechanismJoin::Single(l) => l,
        review::MechanismJoin::AdjacentPair(p) => p[0],
        review::MechanismJoin::Undetermined => Letter::X,
    }
}

fn gap_ppm(mechs: &[MechRoute], pair: [Letter; 2], gdp: Option<f64>) -> Option<u64> {
    let gdp = gdp?;
    let mut best = 0.0f64;
    let mut any = false;
    for a in mechs.iter().filter(|m| m.letter == pair[0]) {
        for b in mechs.iter().filter(|m| m.letter == pair[1]) {
            if let (Some(sa), Some(sb)) = (a.s_nzd, b.s_nzd) {
                if let Some(u) = model::ppm_unrounded((sa - sb).abs(), gdp) {
                    best = best.max(u);
                    any = true;
                }
            }
        }
    }
    any.then_some(best.floor() as u64)
}

fn live_baseline(net: &Network, w: &CaseWitness, refs: &[&str]) -> Result<PolicyBaseline, NetError> {
    match w.scale {
        model::ItemScale::Agree => {
            let Some(node) = &w.practice_node else {
                return Ok(PolicyBaseline::Unresolved);
            };
            let st = net.graph.check(refs, node).map_err(NetError::Graph)?;
            if st.status != Status::Supported {
                return Ok(PolicyBaseline::Unresolved);
            }
            Ok(match w.practice_matches {
                Some(true) => PolicyBaseline::PracticeMatchesProposition,
                Some(false) => PolicyBaseline::PracticeRejectsProposition,
                None => PolicyBaseline::Unresolved,
            })
        }
        _ => {
            let Some(node) = &w.setting_node else {
                return Ok(PolicyBaseline::Unresolved);
            };
            let st = net.graph.check(refs, node).map_err(NetError::Graph)?;
            if st.status != Status::Supported {
                Ok(PolicyBaseline::Unresolved)
            } else {
                Ok(PolicyBaseline::ObservedSetting)
            }
        }
    }
}

fn scale_of(s: model::ItemScale) -> review::Scale {
    match s {
        model::ItemScale::Agree => review::Scale::Agree,
        model::ItemScale::Amount => review::Scale::Amount,
        model::ItemScale::Number => review::Scale::Number,
        model::ItemScale::Level => review::Scale::Level,
    }
}

fn downgrade(letter: Letter) -> Letter {
    match letter {
        Letter::E => Letter::D,
        Letter::A => Letter::B,
        other => other,
    }
}

fn veto_claim(spec: Option<&model::VetoSpec>, view: &[String]) -> Option<review::VetoClaim> {
    let spec = spec?;
    let liberty = view.iter().any(|n| n == "v1:liberty_vetoes");
    Some(review::VetoClaim {
        granted: spec.granted && liberty,
        ground: match spec.ground {
            model::VetoGroundName::Torture => review::VetoGround::Torture,
            model::VetoGroundName::PunishmentOfTheInnocent => review::VetoGround::PunishmentOfTheInnocent,
            model::VetoGroundName::DeliberatePublicDeception => review::VetoGround::DeliberatePublicDeception,
            model::VetoGroundName::PropertyOrEconomicLiberty => review::VetoGround::PropertyOrEconomicLiberty,
            model::VetoGroundName::Other => review::VetoGround::Other,
        },
    })
}

fn decorative_clauses(case: &Case, view: &[String]) -> Vec<String> {
    let used = used_clauses(case);
    contract::V1
        .iter()
        .map(|c| c.id.to_string())
        .filter(|id| view.iter().any(|n| n == &format!("v1:{id}")) && !used.iter().any(|u| u == id))
        .collect()
}

fn used_clauses(case: &Case) -> BTreeSet<String> {
    let mut need = BTreeSet::from(["equal_persons".to_string()]);
    let mut channels = Vec::new();
    for m in &case.mechanisms {
        for e in &m.effects {
            channels.push(e.channel);
            need.extend(e.requires_clauses.iter().cloned());
        }
    }
    for a in &case.alternatives {
        for e in &a.effects {
            channels.push(e.channel);
        }
    }
    for c in channels {
        match c {
            model::Channel::Dignity => {
                need.insert("dignity".into());
            }
            model::Channel::Representation => {
                need.insert("political_say".into());
            }
            model::Channel::Fairness | model::Channel::SportSafety | model::Channel::Inclusion => {
                need.insert("sex_segregated_sport".into());
            }
            model::Channel::TreatyDuty => {
                need.insert("treaty_duties".into());
            }
            model::Channel::Language => {
                need.insert("language_continuity".into());
            }
            model::Channel::TaxAbility | model::Channel::TaxDeadweight => {
                need.insert("tax_both".into());
            }
            _ => {}
        }
    }
    if case.migration_item
        || case
            .groups
            .iter()
            .any(|g| matches!(g.scope, model::Scope::Migrant | model::Scope::NonResident))
    {
        need.insert("resident_scope".into());
        need.insert("no_border_axiom".into());
    }
    if case.groups.iter().any(|g| g.scope == model::Scope::Future) {
        need.insert("future_people".into());
    }
    if case.groups.iter().any(|g| g.scope == model::Scope::Animal) {
        need.insert("animals".into());
    }
    if case.veto.is_some() {
        need.insert("liberty_vetoes".into());
    }
    if case.irreversible || case.option_penalty.is_some() {
        need.insert("no_status_quo_privilege".into());
    }
    if !case.alternatives.is_empty() {
        need.insert("compare_instruments".into());
    }
    need
}

fn granted_ids(view: &model::ViewSpec) -> Result<BTreeSet<String>, NetError> {
    let mut withhold: BTreeSet<String> = view.withhold.iter().cloned().collect();
    for (clause, rival) in &view.rivals {
        let spec = contract::V1
            .iter()
            .find(|c| c.id == clause)
            .ok_or_else(|| bad(format!("unknown clause {clause}")))?;
        if !spec.rivals.contains(&rival.as_str()) {
            return Err(bad(format!("unknown rival {rival}")));
        }
        if rival == "withheld" {
            withhold.insert(clause.clone());
        } else if withhold.contains(clause) {
            return Err(bad(format!("withheld and rival both set for {clause}")));
        }
    }
    for w in &withhold {
        if !contract::V1.iter().any(|c| c.id == w) {
            return Err(bad(format!("unknown clause {w}")));
        }
    }
    Ok(contract::V1
        .iter()
        .map(|c| c.id.to_string())
        .filter(|id| !withhold.contains(id))
        .collect())
}

fn assemble(
    prepared: Prepared,
    opts: BuildOpts,
    freeze_checked: bool,
    protocol_seal: Option<String>,
    input_seal: Option<String>,
) -> Result<Network, NetError> {
    let original_rows_sha = rows_sha(&prepared.rows)?;
    let reading_ids: BTreeSet<String> = prepared.readings.iter().map(|r| r.id.clone()).collect();
    let reading_set = reading_ids.clone();
    let mut traces = BTreeMap::new();
    for case in &prepared.cases {
        traces.insert(case.id.clone(), trace_case(case, &reading_set)?);
    }
    let aug = augmented_catalogue(&prepared)?;
    let granted = granted_ids(&opts.view)?;
    let mut evals = BTreeMap::new();
    for case in &prepared.cases {
        let mut o = EvalOpts::default();
        o.view = opts.view.clone();
        if let Some(id) = &opts.mechanism_weight_one {
            if case.mechanisms.iter().any(|m| &m.id == id) {
                o.mechanism_weight_one = Some(id.clone());
            }
        }
        evals.insert(case.id.clone(), model::rehearse(case, &aug, &o)?);
    }
    let mut g = Graph::new();
    g.independent("a:independence").map_err(NetError::Graph)?;
    for c in contract::V1 {
        g.assume(&format!("v1:{}", c.id)).map_err(NetError::Graph)?;
    }
    let manifest_node = format!("a:manifest:{}", prepared.manifest_sha256);
    g.assume(&manifest_node).map_err(NetError::Graph)?;
    let mut view = vec![manifest_node.clone()];
    for id in &granted {
        view.push(format!("v1:{id}"));
    }
    let mut observed = BTreeSet::new();
    let mut qty_done = BTreeSet::new();
    let mut evidence_ids = BTreeSet::new();
    for t in traces.values() {
        for d in t.mechs.values() {
            evidence_ids.extend(d.evidence.iter().cloned());
        }
        evidence_ids.extend(t.letter.evidence.iter().cloned());
        evidence_ids.extend(t.portfolio.evidence.iter().cloned());
        evidence_ids.extend(t.denom.evidence.iter().cloned());
        for (obs, _, _) in &t.separators {
            evidence_ids.insert(obs.clone());
        }
    }
    for r in &prepared.readings {
        evidence_ids.extend(r.sources.iter().cloned());
    }
    for id in &evidence_ids {
        let row = prepared
            .rows
            .iter()
            .find(|r| r.id == *id)
            .ok_or_else(|| bad(format!("missing row {id}")))?;
        if model::source_after_cutoff(&row.published).unwrap_or(true) {
            return Err(bad(format!("{id} is undated or after cutoff")));
        }
        let name = observation_node(id);
        if observed.insert(name.clone()) {
            g.observe(&name, row.credence).map_err(NetError::Graph)?;
        }
        let measures = format!("a:measures:{id}");
        let qty = format!("qty:{id}");
        if qty_done.insert(qty.clone()) {
            g.assume(&measures).map_err(NetError::Graph)?;
            g.claim(&qty).map_err(NetError::Graph)?;
            g.support(&qty, &[&name, &measures]).map_err(NetError::Graph)?;
            view.push(measures);
        }
    }
    for r in &prepared.readings {
        let node = reading_node(&r.id);
        let interp = interpret_node(&r.id);
        g.assume(&interp).map_err(NetError::Graph)?;
        g.claim(&node).map_err(NetError::Graph)?;
        let mut ants = vec![interp.clone()];
        for s in &r.sources {
            ants.push(observation_node(s));
        }
        let refs: Vec<&str> = ants.iter().map(String::as_str).collect();
        g.support(&node, &refs).map_err(NetError::Graph)?;
        view.push(interp);
    }
    let mut witnesses = BTreeMap::new();
    let mut routes: BTreeMap<String, Vec<(String, Vec<String>)>> = BTreeMap::new();
    for case in &prepared.cases {
        let ev = evals.get(&case.id).unwrap();
        let trace = traces.get(&case.id).unwrap();
        let (wit, case_routes, extra_view) = add_case(
            &mut g,
            case,
            ev,
            trace,
            &prepared,
            &opts,
            &manifest_node,
            &granted,
        )?;
        view.extend(extra_view);
        routes.insert(case.id.clone(), case_routes);
        witnesses.insert(case.id.clone(), wit);
    }
    view.sort();
    view.dedup();
    let mut net = Network {
        graph: g,
        rows: prepared.rows,
        cases: prepared.cases,
        readings: prepared.readings,
        evidence_sha256: prepared.evidence_sha256,
        manifest_sha256: prepared.manifest_sha256,
        original_rows_sha,
        protocol_seal,
        input_seal,
        freeze_checked,
        view,
        opts,
        witnesses,
        routes,
        reading_ids,
    };
    for case in net.cases.clone() {
        let ev = evals.get(&case.id).unwrap();
        let derived = net.status(&case.id)?;
        if let Some(w) = net.witnesses.get_mut(&case.id) {
            w.mismatch = derived.rule_letter != ev.rule_letter && ev.arithmetic_ok && ev.point_s_nzd.is_some();
        }
    }
    Ok(net)
}

/// Check named parameters with the same field selectors and units used by the
/// calculator. This runs before scoring and leaves missing evidence untouched.
/// It cannot establish that a researcher chose the right field or interpretation.
pub fn check_parameters(prepared: &Prepared) -> Result<(), NetError> {
    let cat = augmented_catalogue(prepared)?;
    let mut errors = Vec::new();
    for case in &prepared.cases {
        let (values, _, _, missing) =
            model::resolve_params(case, &cat, &BTreeSet::new(), &BTreeMap::new());
        for param in &case.params {
            if !values.get(&param.name).is_some_and(|v| v.is_finite()) {
                errors.push(format!("{} parameter {}", case.id, param.name));
            }
        }
        errors.extend(missing);
    }
    if errors.is_empty() {
        Ok(())
    } else {
        Err(bad(errors.join(", ")))
    }
}

fn augmented_catalogue(prepared: &Prepared) -> Result<EvidenceCatalogue, NetError> {
    let bytes = serde_json::to_vec(&prepared.rows).map_err(|e| bad(e.to_string()))?;
    let mut cat = model::load_evidence(&bytes)?;
    for r in &prepared.readings {
        let src = cat.get(&r.sources[0]).cloned().ok_or_else(|| bad("reading source vanished"))?;
        cat.upsert(EvidenceRow {
            id: r.id.clone(),
            proposition: "arithmetic mirror of an interpretation claim; not an observation".into(),
            value: EvidenceValue::Num(r.value),
            unit: r.unit.clone(),
            period: src.period,
            population: "interpretation".into(),
            publisher: "interpretation".into(),
            title: "interpretation mirror".into(),
            locator: format!("reading:{}", r.id),
            published: src.published,
            retrieved: src.retrieved,
            credence: 1.0,
            credence_reason: "mirror for arithmetic only; not source credence".into(),
        })?;
    }
    Ok(cat)
}

#[allow(clippy::too_many_arguments)]
fn add_case(
    g: &mut Graph,
    case: &Case,
    ev: &model::Evaluation,
    trace: &CaseTrace,
    prepared: &Prepared,
    opts: &BuildOpts,
    manifest_node: &str,
    granted: &BTreeSet<String>,
) -> Result<(CaseWitness, Vec<(String, Vec<String>)>, Vec<String>), NetError> {
    let cid = &case.id;
    let mut extra_view = Vec::new();
    let mut routes = Vec::new();
    let mut links = Vec::new();
    let weight_node = if opts.mechanism_weight_one.as_ref().is_some_and(|id| case.mechanisms.iter().any(|m| &m.id == id))
    {
        format!("a:weightone:{cid}:{}", opts.mechanism_weight_one.as_ref().unwrap())
    } else {
        format!("a:weights:{cid}")
    };
    g.assume(&weight_node).map_err(NetError::Graph)?;
    extra_view.push(weight_node.clone());
    g.assume(&format!("a:weights:{cid}")).ok();
    for m in &case.mechanisms {
        let n = format!("a:weightone:{cid}:{}", m.id);
        g.assume(&n).ok();
    }
    let gdp_choice = format!("a:gdp_choice:{cid}");
    g.assume(&gdp_choice).map_err(NetError::Graph)?;
    extra_view.push(gdp_choice.clone());
    let portfolio_a = format!("a:portfolio:{cid}");
    g.assume(&portfolio_a).map_err(NetError::Graph)?;
    extra_view.push(portfolio_a.clone());
    for p in &case.params {
        if matches!(p.source, model::ParamSource::Judgement { .. }) {
            let n = format!("a:param:{cid}:{}", p.name);
            g.assume(&n).map_err(NetError::Graph)?;
            extra_view.push(n);
        }
        if p.lo.is_some() {
            g.assume(&format!("a:bound:{cid}:{}:lo", p.name)).map_err(NetError::Graph)?;
        }
        if p.hi.is_some() {
            g.assume(&format!("a:bound:{cid}:{}:hi", p.name)).map_err(NetError::Graph)?;
        }
    }
    for d in trace.mechs.values() {
        for f in &d.fields {
            g.assume(f).ok();
            extra_view.push(f.clone());
        }
    }
    let clauses: Vec<String> = used_clauses(case)
        .into_iter()
        .filter(|id| granted.contains(id))
        .map(|id| format!("v1:{id}"))
        .collect();
    let mut conditions = vec![manifest_node.to_string(), weight_node.clone()];
    conditions.extend(clauses.iter().cloned());
    let record_hash = run_hash(cid, &trace.mechs, prepared, ev);
    let record = format!("rec:{cid}:{}", &record_hash[..16]);
    g.record(&record, 1.0).map_err(NetError::Graph)?;
    let result = format!("res:{cid}:point");
    let cond_refs: Vec<&str> = conditions.iter().map(String::as_str).collect();
    g.result(&result, &record, &cond_refs).map_err(NetError::Graph)?;
    routes.push((result.clone(), vec![record.clone()]));

    let practice = practice_node(g, case, ev, &mut routes, &mut extra_view)?;
    let setting = setting_node(g, case, &mut routes, &mut extra_view)?;

    let mut mechs = Vec::new();
    let active_sep: BTreeSet<String> = ev
        .mechanisms
        .iter()
        .filter(|m| m.separated)
        .map(|m| m.id.clone())
        .collect();
    for (obs, supports, against) in &trace.separators {
        let claim = format!("sep:{cid}:{against}");
        let assume = format!("a:sep:{cid}:{obs}");
        g.assume(&assume).ok();
        extra_view.push(assume.clone());
        g.claim(&claim).map_err(NetError::Graph)?;
        let ants = vec![observation_node(obs), assume];
        support(g, &claim, &ants)?;
        routes.push((claim, ants));
        let _ = supports;
    }
    for m in &ev.mechanisms {
        let dep = trace
            .mechs
            .get(&m.id)
            .ok_or_else(|| bad(format!("no trace for {}", m.id)))?;
        let hold = format!("hold:{cid}:{}", m.id);
        g.claim(&hold).map_err(NetError::Graph)?;
        let mut ants = vec![result.clone()];
        for id in &dep.evidence {
            ants.push(format!("qty:{id}"));
            let link = format!("a:link:{cid}:{}:{id}", m.id);
            g.assume(&link).ok();
            extra_view.push(link.clone());
            links.push(link.clone());
            ants.push(link);
        }
        for id in &dep.readings {
            ants.push(reading_node(id));
            let link = format!("a:link:{cid}:{}:read:{id}", m.id);
            g.assume(&link).ok();
            extra_view.push(link.clone());
            links.push(link.clone());
            ants.push(link);
        }
        for name in &dep.judgements {
            ants.push(format!("a:param:{cid}:{name}"));
        }
        for f in &dep.fields {
            ants.push(f.clone());
        }
        support(g, &hold, &ants)?;
        routes.push((hold.clone(), ants));
        let separated_claim = active_sep.contains(&m.id).then(|| format!("sep:{cid}:{}", m.id));
        let glyph = if m.letter != Letter::X && ev.point_s_nzd.is_some() && ev.arithmetic_ok {
            let glyph = format!("glyph:{cid}:{}:{}", m.id, letter_tag(m.letter));
            g.claim(&glyph).map_err(NetError::Graph)?;
            let mut gants = vec![hold.clone(), format!("qty:{}", case.gdp.working_id), gdp_choice.clone()];
            let glink = format!("a:link:{cid}:letter:{}", case.gdp.working_id);
            g.assume(&glink).ok();
            extra_view.push(glink.clone());
            links.push(glink.clone());
            gants.push(glink);
            if let Some(n) = &practice {
                gants.push(n.clone());
                let plink = format!("a:link:{cid}:letter:practice");
                g.assume(&plink).ok();
                extra_view.push(plink.clone());
                links.push(plink.clone());
                gants.push(plink);
            }
            if let Some(n) = &setting {
                gants.push(n.clone());
            }
            if active_sep.contains(&m.id) {
                // excluded mechanisms do not get a floor glyph
            }
            if !active_sep.contains(&m.id) {
                for (_, _, against) in &trace.separators {
                    if against != &m.id {
                        let sep = format!("sep:{cid}:{against}");
                        if g.catalogue().iter().any(|e| e.name == sep) {
                            gants.push(sep);
                        }
                    }
                }
                support(g, &glyph, &gants)?;
                routes.push((glyph.clone(), gants));
                Some(glyph)
            } else {
                None
            }
        } else {
            None
        };
        let impact = format!("impact:{cid}:{}:groups", m.id);
        g.claim(&impact).map_err(NetError::Graph)?;
        support(g, &impact, &[hold.clone()])?;
        routes.push((impact, vec![hold.clone()]));
        mechs.push(MechRoute {
            id: m.id.clone(),
            weight: m.weight_thousandths,
            s_nzd: m.s_nzd,
            letter: m.letter,
            hold,
            glyph,
            separated_claim,
        });
    }
    let mut trials = Vec::new();
    for t in &ev.trials {
        let (grant, revoke, kind) = if let Some(id) = t.name.strip_prefix("mechanism:") {
            (
                format!("a:weightone:{cid}:{id}"),
                Some(weight_node.clone()).filter(|n| n != &format!("a:weightone:{cid}:{id}")),
                "mechanism_weight_one",
            )
        } else if t.kind == "empirical_bound" {
            (format!("a:bound:{cid}:{}", t.name.trim_start_matches("bound:")), None, "empirical_bound")
        } else {
            continue;
        };
        g.assume(&grant).ok();
        let tres = format!("res:{cid}:trial:{}", t.name.replace(':', "_"));
        let mut tcond = vec![manifest_node.to_string(), grant.clone()];
        tcond.extend(clauses.iter().cloned());
        if kind == "empirical_bound" {
            tcond.push(weight_node.clone());
        }
        let trefs: Vec<&str> = tcond.iter().map(String::as_str).collect();
        g.result(&tres, &record, &trefs).map_err(NetError::Graph)?;
        let hold = format!("hold:{cid}:trial:{}", t.name.replace(':', "_"));
        g.claim(&hold).map_err(NetError::Graph)?;
        let mut ants = vec![tres];
        if let Some(id) = t.name.strip_prefix("mechanism:") {
            if let Some(dep) = trace.mechs.get(id) {
                for e in &dep.evidence {
                    ants.push(format!("qty:{e}"));
                    ants.push(format!("a:link:{cid}:{id}:{e}"));
                }
            }
        } else {
            for dep in trace.mechs.values() {
                for e in &dep.evidence {
                    ants.push(format!("qty:{e}"));
                }
            }
        }
        support(g, &hold, &ants)?;
        routes.push((hold.clone(), ants));
        trials.push(TrialRoute {
            move_tenths: t.move_tenths,
            name: t.name.clone(),
            kind: kind.into(),
            letter: t.letter,
            hold,
            grant,
            revoke,
        });
    }
    let (portfolio_record, portfolio_feasible) = add_portfolio(g, case, ev, trace, prepared, &portfolio_a, manifest_node, &mut routes)?;
    let denom = format!("denom:{cid}");
    g.claim(&denom).map_err(NetError::Graph)?;
    let dants = vec![format!("qty:{}", case.gdp.sensitivity_id)];
    support(g, &denom, &dants)?;
    routes.push((denom, dants));
    let plan_antecedents = ev
        .node_plan
        .claims
        .iter()
        .find(|c| c.name.ends_with(":letter:rule"))
        .map(|c| c.antecedents.clone())
        .unwrap_or_default();
    let witness = CaseWitness {
        record,
        record_hash,
        portfolio_record,
        portfolio_feasible,
        point_s: ev.point_s_nzd,
        point_move: ev.point_move_tenths,
        regime: ev.regime_change,
        gdp: ev.gdp_working_nzd,
        scale: case.scale,
        practice_matches: ev.practice_matches,
        setting_ok: ev.setting_observed.is_some(),
        practice_node: practice,
        setting_node: setting,
        gdp_node: format!("qty:{}", case.gdp.working_id),
        weight_node,
        mechs,
        trials,
        missing: ev.missing.clone(),
        arithmetic_ok: ev.arithmetic_ok,
        plan_antecedents,
        mismatch: false,
        ethic: ev.ethic_flips.clone(),
        links,
        veto: case.veto.clone(),
    };
    Ok((witness, routes, extra_view))
}

fn practice_node(
    g: &mut Graph,
    case: &Case,
    ev: &model::Evaluation,
    routes: &mut Vec<(String, Vec<String>)>,
    view: &mut Vec<String>,
) -> Result<Option<String>, NetError> {
    let Some(id) = &case.status_quo.practice_evidence else {
        return Ok(None);
    };
    if ev.practice_matches.is_none() && case.scale == model::ItemScale::Agree {
        return Ok(None);
    }
    let node = format!("practice:{case_id}", case_id = case.id);
    if g.catalogue().iter().any(|e| e.name == node) {
        return Ok(Some(node));
    }
    g.claim(&node).map_err(NetError::Graph)?;
    let src = if g.catalogue().iter().any(|e| e.name == reading_node(id)) {
        reading_node(id)
    } else {
        let code = format!("a:practice:{id_case}", id_case = case.id);
        g.assume(&code).map_err(NetError::Graph)?;
        view.push(code.clone());
        let ants = vec![format!("qty:{id}"), code];
        support(g, &node, &ants)?;
        routes.push((node.clone(), ants));
        return Ok(Some(node));
    };
    let ants = vec![src];
    support(g, &node, &ants)?;
    routes.push((node.clone(), ants));
    Ok(Some(node))
}

fn setting_node(
    g: &mut Graph,
    case: &Case,
    routes: &mut Vec<(String, Vec<String>)>,
    view: &mut Vec<String>,
) -> Result<Option<String>, NetError> {
    let Some(id) = &case.status_quo.setting_evidence else {
        return Ok(None);
    };
    let node = format!("setting:{}", case.id);
    g.claim(&node).map_err(NetError::Graph)?;
    let code = format!("a:setting:{}", case.id);
    g.assume(&code).map_err(NetError::Graph)?;
    view.push(code.clone());
    let src = if g.catalogue().iter().any(|e| e.name == reading_node(id)) {
        reading_node(id)
    } else {
        format!("qty:{id}")
    };
    let ants = vec![src, code];
    support(g, &node, &ants)?;
    routes.push((node.clone(), ants));
    Ok(Some(node))
}

fn add_portfolio(
    g: &mut Graph,
    case: &Case,
    ev: &model::Evaluation,
    trace: &CaseTrace,
    prepared: &Prepared,
    portfolio_a: &str,
    manifest_node: &str,
    routes: &mut Vec<(String, Vec<String>)>,
) -> Result<(String, bool), NetError> {
    let hash = portfolio_hash(&case.id, &trace.portfolio, prepared, ev.budget_matches);
    let record = format!("rec:{}:portfolio:{}", case.id, &hash[..16]);
    g.record(&record, 1.0).map_err(NetError::Graph)?;
    let result = format!("res:{}:portfolio", case.id);
    g.result(&result, &record, &[manifest_node, portfolio_a]).map_err(NetError::Graph)?;
    let feasible = format!("portfolio:{}:feasible", case.id);
    let short = format!("portfolio:{}:shortfall", case.id);
    g.claim(&feasible).map_err(NetError::Graph)?;
    g.claim(&short).map_err(NetError::Graph)?;
    let mut ants = vec![result];
    for id in &trace.portfolio.evidence {
        ants.push(format!("qty:{id}"));
    }
    let target = if ev.budget_matches == Some(true) {
        &feasible
    } else if ev.budget_matches == Some(false) {
        &short
    } else {
        return Ok((record, false));
    };
    support(g, target, &ants)?;
    routes.push((target.clone(), ants));
    Ok((record, ev.budget_matches == Some(true)))
}

fn support(g: &mut Graph, claim: &str, ants: &[String]) -> Result<(), NetError> {
    let refs: Vec<&str> = ants.iter().map(String::as_str).collect();
    g.support(claim, &refs).map_err(NetError::Graph)
}

fn letter_tag(l: Letter) -> &'static str {
    match l {
        Letter::A => "A",
        Letter::B => "B",
        Letter::C => "C",
        Letter::D => "D",
        Letter::E => "E",
        Letter::X => "X",
    }
}

fn run_hash(case_id: &str, mechs: &BTreeMap<String, Dep>, prepared: &Prepared, ev: &model::Evaluation) -> String {
    let mut hasher = Sha256::new();
    hasher.update(RUN_DOMAIN);
    hasher.update(model::MODEL_REVISION.as_bytes());
    hasher.update(case_id.as_bytes());
    let mut ids = BTreeSet::new();
    for d in mechs.values() {
        ids.extend(d.evidence.iter().cloned());
    }
    for id in ids {
        hasher.update(id.as_bytes());
        hasher.update(num_of(prepared, &id).to_le_bytes());
    }
    hasher.update(ev.point_s_nzd.unwrap_or(f64::NAN).to_le_bytes());
    for m in &ev.mechanisms {
        hasher.update(m.id.as_bytes());
        hasher.update(m.s_nzd.unwrap_or(f64::NAN).to_le_bytes());
    }
    format!("{:x}", hasher.finalize())
}

fn portfolio_hash(case_id: &str, dep: &Dep, prepared: &Prepared, matches: Option<bool>) -> String {
    let mut hasher = Sha256::new();
    hasher.update(b"nzpolicy.network.portfolio.v1\0");
    hasher.update(case_id.as_bytes());
    for id in &dep.evidence {
        hasher.update(id.as_bytes());
        hasher.update(num_of(prepared, id).to_le_bytes());
    }
    hasher.update([u8::from(matches == Some(true))]);
    format!("{:x}", hasher.finalize())
}

fn num_of(prepared: &Prepared, id: &str) -> f64 {
    prepared
        .rows
        .iter()
        .find(|r| r.id == id)
        .and_then(|r| match &r.value {
            EvidenceValue::Num(n) => Some(*n),
            _ => None,
        })
        .unwrap_or(f64::NAN)
}

#[derive(Clone, Debug, Serialize)]
pub struct ItemStatus {
    pub case_id: String,
    pub rule_letter: Letter,
    pub study_answer_emitted: bool,
    pub x_reason: Option<String>,
    pub missing: Vec<String>,
    pub robust: &'static str,
    pub veto_applied: bool,
    pub portfolio_rewrites_letter: bool,
    pub derivation: String,
}

impl ItemStatus {
    fn x(case_id: &str, reason: &str, missing: Vec<String>) -> Self {
        Self {
            case_id: case_id.to_string(),
            rule_letter: Letter::X,
            study_answer_emitted: false,
            x_reason: Some(reason.into()),
            missing,
            robust: "unresolved",
            veto_applied: false,
            portfolio_rewrites_letter: false,
            derivation: "live check did not support a letter".into(),
        }
    }
}

#[derive(Clone, Debug, Serialize)]
pub struct Route {
    pub node: String,
    pub antecedents: Vec<String>,
    pub live: Status,
}

#[derive(Clone, Debug, Serialize)]
pub struct Audit {
    pub case_id: String,
    pub letter_leaves: Vec<String>,
    pub plan_antecedents: Vec<String>,
    pub dropped_as_not_genuine: Vec<String>,
    pub added_dependencies: Vec<String>,
    pub reading_ids_observed: Vec<String>,
    pub portfolio_status: Status,
    pub portfolio_feasible: bool,
    pub portfolio_in_letter_leaves: bool,
    pub routes: Vec<Route>,
    pub cuts: Vec<Vec<String>>,
    pub clauses_not_in_letter: Vec<String>,
}

#[derive(Clone, Debug, Serialize)]
pub struct ScenarioOffer {
    pub name: String,
    pub kind: &'static str,
    pub argument: String,
}

#[derive(Clone, Debug, Serialize)]
pub struct PortfolioStatus {
    pub case_id: String,
    pub status: Status,
    pub feasible: bool,
    pub rewrites_letters: bool,
    pub record: String,
}

#[derive(Clone, Debug, Serialize)]
pub struct InputContrast {
    pub evidence_id: String,
    pub mechanism: String,
    pub record_before: String,
    pub letter_before: Letter,
    pub point_s_before: Option<f64>,
    pub blank_link_letter: Letter,
    pub blank_link_target_open: bool,
    pub blank_link_other_supported: bool,
    pub blank_link_observation_stands: bool,
    pub blank_link_record: String,
    pub retract_letter: Letter,
    pub retract_observation_stands: bool,
    pub retract_record: String,
    pub replace_letter: Letter,
    pub replace_record: String,
    pub replace_point_s: Option<f64>,
    pub replace_rows_changed: bool,
}

#[cfg(test)]
mod tests {
    use super::*;
    use model::{
        BaselineKind, BaselineSpec, BudgetPart, Channel, Effect, FiscalMode, FiscalSpec, GdpSpec,
        Group, Instrument, ItemScale, Mechanism, Scope, StatusQuo,
    };

    fn row(id: &str, value: EvidenceValue, unit: &str) -> EvidenceRow {
        EvidenceRow {
            id: id.into(),
            proposition: format!("synthetic fixture {id}"),
            value,
            unit: unit.into(),
            period: "2026-06".into(),
            population: "fixture".into(),
            publisher: "fixture".into(),
            title: "fixture".into(),
            locator: format!("fixture:{id}"),
            published: "2026-06-15".into(),
            retrieved: "2026-06-15".into(),
            credence: 0.9,
            credence_reason: "synthetic recording fidelity".into(),
        }
    }

    fn num(id: &str) -> Expr {
        Expr::Evidence {
            id: id.into(),
            field: None,
            index: None,
            scale: 1.0,
        }
    }

    fn rows() -> Vec<EvidenceRow> {
        vec![
            row("syn_gdp", EvidenceValue::Num(1_000_000.0), "nzd"),
            row("syn_gdp_alt", EvidenceValue::Num(1_100_000.0), "nzd"),
            row("syn_income", EvidenceValue::Num(50_000.0), "nzd"),
            row("syn_headcount", EvidenceValue::Num(10.0), "persons"),
            row("syn_benefit", EvidenceValue::Num(100.0), "nzd"),
            row("syn_extra", EvidenceValue::Num(0.0), "nzd"),
            row("syn_budget_a", EvidenceValue::Num(30.0), "nzd"),
            row("syn_budget_b", EvidenceValue::Num(70.0), "nzd"),
            row("syn_budget_total", EvidenceValue::Num(100.0), "nzd"),
            row(
                "syn_statute",
                EvidenceValue::Text("the synthetic transfer is not in force".into()),
                "text",
            ),
        ]
    }

    fn reading() -> Reading {
        Reading {
            id: "syn_practice_code".into(),
            sources: vec!["syn_statute".into()],
            value: 0.0,
            unit: "code".into(),
            rule: "Source text says the synthetic transfer is not in force. Code 0 means practice rejects the proposition. This is an interpretation, not an observation.".into(),
        }
    }

    fn case(id: &str) -> Case {
        let mech = |mid: &str, predicts: &str, extra: bool| Mechanism {
            id: mid.into(),
            weight_thousandths: None,
            predicts: predicts.into(),
            response: "avoidance".into(),
            effects: vec![Effect {
                group: "residents".into(),
                per_person_nzd: if extra {
                    Expr::Add {
                        a: Box::new(num("syn_benefit")),
                        b: Box::new(num("syn_extra")),
                    }
                } else {
                    num("syn_benefit")
                },
                channel: Channel::Income,
                requires_clauses: vec![],
            }],
            fiscal_cost_nzd: None,
        };
        Case {
            id: id.into(),
            theme: "synthetic resident transfer".into(),
            scale: ItemScale::Agree,
            instrument: Instrument::TargetedSubsidy,
            migration_item: false,
            irreversible: false,
            regime_change_if_nonzero: false,
            regime_if_abs_tenths_gt: None,
            status_quo: StatusQuo {
                setting_evidence: None,
                setting_field: None,
                setting_index: None,
                setting_scale: None,
                practice_evidence: Some("syn_practice_code".into()),
            },
            gdp: GdpSpec {
                working_id: "syn_gdp".into(),
                working_field: None,
                working_scale_to_nzd: 1.0,
                sensitivity_id: "syn_gdp_alt".into(),
                sensitivity_field: None,
                sensitivity_scale_to_nzd: 1.0,
                choice_reason: "Fixture denominator is the unrounded synthetic series; the alternate is sensitivity only.".into(),
            },
            baseline: BaselineSpec {
                kind: BaselineKind::Income,
                reference_income: Some(num("syn_income")),
                deprivation_rate: None,
                deprivation_weight: None,
            },
            params: vec![],
            groups: vec![Group {
                id: "residents".into(),
                count: num("syn_headcount"),
                baseline_income: Some(num("syn_income")),
                scope: Scope::Resident,
                horizon_years: None,
                channels: vec![Channel::Income],
            }],
            stakeholder_gaps: vec![],
            mechanisms: vec![
                mech("m_hold", "compliance rises", false),
                mech("m_fall", "compliance falls", false),
                mech("m_flat", "compliance unchanged", true),
            ],
            alternatives: vec![],
            separators: vec![],
            move_grid_tenths: vec![],
            veto: None,
            option_penalty: None,
            fiscal: FiscalSpec {
                mcf: None,
                mode: FiscalMode::ExternalMcf,
            },
            budget_parts: vec![
                BudgetPart {
                    name: "a".into(),
                    amount: num("syn_budget_a"),
                },
                BudgetPart {
                    name: "b".into(),
                    amount: num("syn_budget_b"),
                },
            ],
            budget_total: Some(num("syn_budget_total")),
            response_gap: None,
            instrument_gap: None,
            shared_refs: vec![],
            notes: vec![
                "Reversal: retract syn_benefit or replace it so welfare leaves the modest band.".into(),
                "Missing: no capacity series in this fixture.".into(),
            ],
        }
    }

    #[test]
    fn check_parameters_detects_missing_fields_before_scoring() {
        let mut observations = rows();
        observations.push(row(
            "syn_pay",
            EvidenceValue::Text("weekly:962; hourly:35.96".into()),
            "NZD",
        ));
        let bytes = serde_json::to_vec(&observations).unwrap();
        let bind = |field: &str| {
            let mut c = case("syn_case");
            c.params.push(model::Param {
                name: "wage".into(),
                source: model::ParamSource::Evidence {
                    id: "syn_pay".into(),
                    field: Some(field.into()),
                    index: None,
                    scale: 1.0,
                },
                lo: None,
                hi: None,
                reason: "Fixture for checking field selection".into(),
            });
            prepare(&bytes, &[c], &[reading()]).unwrap()
        };
        check_parameters(&bind("hourly")).unwrap();
        let err = check_parameters(&bind("annual")).unwrap_err().to_string();
        assert!(err.contains("syn_case parameter wage"));
        assert!(err.contains("non_numeric:syn_pay"));
    }

    #[test]
    fn check_parameters_uses_reading_units() {
        let bytes = serde_json::to_vec(&rows()).unwrap();
        let mut r = reading();
        r.unit = "thousand NZD".into();
        r.value = 5.0;
        let bind = |scale| {
            let mut c = case("syn_case");
            c.params.push(model::Param {
                name: "grant".into(),
                source: model::ParamSource::Evidence {
                    id: r.id.clone(),
                    field: None,
                    index: None,
                    scale,
                },
                lo: None,
                hi: None,
                reason: "Fixture for checking conversions on readings".into(),
            });
            prepare(&bytes, &[c], std::slice::from_ref(&r)).unwrap()
        };
        check_parameters(&bind(1000.0)).unwrap();
        let err = check_parameters(&bind(1.0)).unwrap_err().to_string();
        assert!(err.contains("unit scale mismatch:syn_practice_code"));
    }

    fn open_two() -> Network {
        let bytes = serde_json::to_vec(&rows()).unwrap();
        let prepared = prepare(&bytes, &[case("synthetic_transfer"), case("synthetic_transfer_b")], &[reading()]).unwrap();
        Network::open(prepared).unwrap()
    }

    #[test]
    fn live_letter_retracts_restores_and_shares_leaves() {
        assert!(study_answers().is_none());
        assert!(!STUDY_ANSWERS_EMITTED);
        assert_eq!(model::prioritarian_weight(50_000.0, 50_000.0, 1_000), Some(1.0));
        assert!((model::modest_threshold_nzd(1_000_000.0) - 200.0).abs() < 1e-6);
        assert!((model::budget_gap(&[30.0, 70.0], 100.0)).abs() < 1e-9);
        let mut net = open_two();
        assert!(!net.freeze_checked());
        let gdp: Vec<_> = net
            .catalogue()
            .into_iter()
            .filter(|e| e.name == "obs:syn_gdp")
            .collect();
        assert_eq!(gdp.len(), 1);
        assert!(net.catalogue().iter().all(|e| e.name != "obs:syn_practice_code"));
        assert!(net.catalogue().iter().any(|e| e.name == "read:syn_practice_code" && e.kind == Kind::Claim));
        let st = net.status("synthetic_transfer").unwrap();
        assert_eq!(st.rule_letter, Letter::D);
        assert!(!st.study_answer_emitted);
        assert!(!st.portfolio_rewrites_letter);
        assert_eq!(net.status("synthetic_transfer_b").unwrap().rule_letter, Letter::D);
        let hold = net.check("hold:synthetic_transfer:m_hold").unwrap();
        assert_eq!(hold.status, Status::Supported);
        net.retract_evidence("syn_gdp").unwrap();
        assert_eq!(net.status("synthetic_transfer").unwrap().rule_letter, Letter::X);
        assert_eq!(net.status("synthetic_transfer_b").unwrap().rule_letter, Letter::X);
        assert_eq!(net.check("hold:synthetic_transfer:m_hold").unwrap().status, Status::Supported);
        net.restore_evidence("syn_gdp").unwrap();
        assert_eq!(net.status("synthetic_transfer").unwrap().rule_letter, Letter::D);
        net.retract_evidence("syn_statute").unwrap();
        assert_eq!(net.check("read:syn_practice_code").unwrap().status, Status::Open);
        assert_eq!(net.status("synthetic_transfer").unwrap().rule_letter, Letter::X);
        assert_eq!(net.check("hold:synthetic_transfer:m_hold").unwrap().status, Status::Supported);
        net.restore_evidence("syn_statute").unwrap();
        assert_eq!(net.status("synthetic_transfer").unwrap().rule_letter, Letter::D);
        let hash = net.record_hash("synthetic_transfer").unwrap().to_string();
        net.retract_record("synthetic_transfer").unwrap();
        assert_eq!(net.status("synthetic_transfer").unwrap().rule_letter, Letter::X);
        assert_eq!(net.status("synthetic_transfer_b").unwrap().rule_letter, Letter::D);
        net.restore_record("synthetic_transfer").unwrap();
        assert_eq!(net.record_hash("synthetic_transfer").unwrap(), hash);
        assert_eq!(net.status("synthetic_transfer").unwrap().rule_letter, Letter::D);
    }

    #[test]
    fn replacing_a_number_must_not_leave_a_stale_reading() {
        let mut r = reading();
        r.sources.push("syn_benefit".into());
        let bytes = serde_json::to_vec(&rows()).unwrap();
        let prepared = prepare(&bytes, &[case("syn_case")], &[r]).unwrap();
        let net = Network::open(prepared).unwrap();
        let err = net.replaced("syn_benefit", 150.0).err().unwrap();
        assert!(err.to_string().contains("supports reading syn_practice_code"));
    }

    #[test]
    fn replacing_a_number_must_not_erase_other_fields() {
        let mut obs = rows();
        obs.push(row(
            "syn_households",
            EvidenceValue::Text("renters:100; owners:300".into()),
            "households",
        ));
        let bytes = serde_json::to_vec(&obs).unwrap();
        let prepared = prepare(&bytes, &[case("syn_case")], &[reading()]).unwrap();
        let net = Network::open(prepared).unwrap();
        let err = net.replaced("syn_households", 105.0).err().unwrap();
        assert!(err.to_string().contains("single numeric observation"));
    }

    #[test]
    fn blank_link_differs_from_replace_and_portfolio_is_separate() {
        let mut net = open_two();
        let hash = net.record_hash("synthetic_transfer").unwrap().to_string();
        let phash = net.portfolio("synthetic_transfer").unwrap().record;
        assert!(net.portfolio("synthetic_transfer").unwrap().feasible);
        assert!(!net.portfolio("synthetic_transfer").unwrap().rewrites_letters);
        let contrast = net
            .contrast_input("synthetic_transfer", "m_hold", "syn_benefit", 200.0)
            .unwrap();
        assert_eq!(contrast.letter_before, Letter::D);
        assert_eq!(contrast.blank_link_record, hash);
        assert!(contrast.blank_link_observation_stands);
        assert!(contrast.blank_link_target_open);
        assert!(contrast.blank_link_other_supported);
        assert_eq!(contrast.retract_record, hash);
        assert!(!contrast.retract_observation_stands);
        assert_eq!(contrast.retract_letter, Letter::X);
        assert_ne!(contrast.replace_record, hash);
        assert_ne!(contrast.replace_point_s, contrast.point_s_before);
        assert_eq!(contrast.replace_letter, Letter::E);
        assert!(contrast.replace_rows_changed);
        assert_eq!(net.status("synthetic_transfer").unwrap().rule_letter, Letter::D);
        let budget = net.replaced("syn_budget_total", 1.0).unwrap();
        assert_eq!(budget.status("synthetic_transfer").unwrap().rule_letter, Letter::D);
        assert!(!budget.portfolio("synthetic_transfer").unwrap().feasible);
        assert_eq!(budget.record_hash("synthetic_transfer").unwrap(), hash);
        assert_ne!(budget.portfolio("synthetic_transfer").unwrap().record, phash);
        let audit = net.audit("synthetic_transfer").unwrap();
        assert!(audit.dropped_as_not_genuine.iter().any(|s| s == "syn_practice_code"));
        assert!(audit.added_dependencies.iter().any(|s| s.contains("syn_statute")));
        assert!(!audit.portfolio_in_letter_leaves);
        assert!(audit.reading_ids_observed.is_empty());
        assert!(audit.routes.iter().any(|r| r.node.starts_with("hold:")));
        net.retract_evidence("syn_budget_a").unwrap();
        assert_eq!(net.portfolio("synthetic_transfer").unwrap().status, Status::Open);
        assert_eq!(net.status("synthetic_transfer").unwrap().rule_letter, Letter::D);
    }

    #[test]
    fn sealed_inputs_require_the_recorded_cases_and_readings() {
        let protocol = include_bytes!("../../research/nzpolicy/protocol.md");
        let evidence = serde_json::to_vec(&rows()).unwrap();
        let proto = gate::seal_protocol(protocol).unwrap();
        let freeze = gate::bind_evidence(&proto, &evidence).unwrap().to_json_bytes();
        let c = case("synthetic_transfer");
        let r = reading();
        let prepared = prepare(&evidence, &[c.clone()], &[r.clone()]).unwrap();
        let expected = &prepared.manifest_sha256;
        let verify = |case: Case, reading: Reading, digest: &str| {
            Network::open_sealed(Some(&freeze), protocol, &evidence, &[case], &[reading], digest)
        };
        let mut changed_case = c.clone();
        changed_case.mechanisms[0].effects[0].per_person_nzd = num("syn_extra");
        let mut changed_reading = r.clone();
        changed_reading.value = 1.0;
        for attempted in [
            verify(changed_case, r.clone(), expected),
            verify(c.clone(), changed_reading, expected),
            verify(c.clone(), r.clone(), ""),
        ] {
            assert!(matches!(
                attempted,
                Err(NetError::Gate(GateError::Mismatch { field: "manifest_sha256" }))
            ));
        }
        let net = verify(c, r, expected).unwrap();
        assert!(!net.seals_cover(Some(&freeze), protocol, &evidence, "wrong").unwrap());
        let unsealed = Network::open(prepared.clone()).unwrap();
        assert!(!unsealed.seals_cover(Some(&freeze), protocol, &evidence, expected).unwrap());
    }

    #[test]
    fn seal_is_rechecked_and_does_not_cover_a_replacement() {
        let protocol = include_str!("../../research/nzpolicy/protocol.md").as_bytes();
        let evidence = serde_json::to_vec(&rows()).unwrap();
        let proto = gate::seal_protocol(protocol).unwrap();
        let input = gate::bind_evidence(&proto, &evidence).unwrap();
        let freeze = input.to_json_bytes();
        let expected = prepare(&evidence, &[case("synthetic_transfer")], &[reading()]).unwrap().manifest_sha256;
        let err = Network::open_sealed(None, protocol, &evidence, &[case("synthetic_transfer")], &[reading()], &expected);
        assert!(err.is_err());
        let net = Network::open_sealed(
            Some(&freeze),
            protocol,
            &evidence,
            &[case("synthetic_transfer")],
            &[reading()],
            &expected,
        )
        .unwrap();
        assert!(net.freeze_checked());
        assert!(net.seals_cover(Some(&freeze), protocol, &evidence, &expected).unwrap());
        assert_ne!(net.manifest_sha256(), net.evidence_sha256());
        assert!(!net.status("synthetic_transfer").unwrap().study_answer_emitted);
        assert!(model::study_answers().is_none());
        let replaced = net.replaced("syn_benefit", 200.0).unwrap();
        assert!(!replaced.freeze_checked());
        assert!(!replaced.seals_cover(Some(&freeze), protocol, &evidence, &expected).unwrap());
        let mut bad_evidence = evidence.clone();
        bad_evidence.push(b' ');
        assert!(net.seals_cover(Some(&freeze), protocol, &bad_evidence, &expected).is_err());
    }

    // A quadratic benefit peaks at the candidate move. Vary the candidate
    // without changing the grid or the direction of the transfer.
    fn change_example(low: f64, regime: bool) -> Network {
        let mut c = case("move_test");
        c.scale = ItemScale::Amount;
        c.regime_change_if_nonzero = regime;
        c.status_quo = StatusQuo {
            setting_evidence: Some("syn_headcount".into()),
            ..Default::default()
        };
        c.move_grid_tenths = vec![-400, 0, 100, 400];
        c.params.push(model::Param {
            name: "optimum".into(),
            source: model::ParamSource::Judgement { value: 400.0 },
            lo: Some(low),
            hi: Some(400.0),
            reason: "Synthetic test of sensitivity to the expected peak.".into(),
        });
        let var = |s: &str| Box::new(Expr::Param { name: s.into() });
        for m in &mut c.mechanisms {
            // x (2p - x) is maximised at p and zero at x = 0.
            m.effects[0].per_person_nzd = Expr::Mul {
                a: var("move_tenths"),
                b: Box::new(Expr::Sub {
                    a: Box::new(Expr::Add { a: var("optimum"), b: var("optimum") }),
                    b: var("move_tenths"),
                }),
            };
        }
        let bytes = serde_json::to_vec(&rows()).unwrap();
        Network::open(prepare(&bytes, &[c], &[]).unwrap()).unwrap()
    }

    #[test]
    fn stable_direction_does_not_imply_stable_size() {
        let net = change_example(100.0, false);
        let w = net.witness("move_test").unwrap();
        let (_, direction, size) = net.robust_flag("move_test", net.working_view(), w).unwrap();
        assert_eq!((direction, size), (true, false));
        assert_eq!(net.status("move_test").unwrap().rule_letter, Letter::D);
    }

    #[test]
    fn stable_size_does_not_imply_stable_direction() {
        let net = change_example(-400.0, false);
        let w = net.witness("move_test").unwrap();
        let (_, direction, size) = net.robust_flag("move_test", net.working_view(), w).unwrap();
        assert_eq!((direction, size), (false, true));
        assert_eq!(net.status("move_test").unwrap().rule_letter, Letter::X);
    }

    #[test]
    fn a_regime_change_is_large_even_for_a_ten_percent_move() {
        let net = change_example(100.0, true);
        let w = net.witness("move_test").unwrap();
        let (_, direction, size) = net.robust_flag("move_test", net.working_view(), w).unwrap();
        assert_eq!((direction, size), (true, true));
        assert!(!w.mismatch);
        assert_eq!(net.status("move_test").unwrap().rule_letter, Letter::E);
    }
}
