//! Quantitative case layer for the NZ policy study. No study answers.
//!
//! `rule_letter` is the working-view rule output for a later graph claim. It is
//! not a questionnaire response, not a probability, and not a party position.
//! `study_answers` is always empty. Real scoring calls [`score_sealed`], which
//! requires [`super::gate::open_scoring`]. [`rehearse`] is synthetic only.
//!
//! GDP choice (method, not an observation): the working denominator is actual
//! expenditure GDP at current prices for the four quarters ending June 2026,
//! the unrounded series the Treasury accounts match. The rounded headline is
//! sensitivity only. The Budget forecast vintage is not the outturn. Neither
//! figure is hardcoded. Both must be evidence rows. A scale that disagrees
//! with [`unit_scale_hint`] is an author error.
//!
//! HILS year-ended June 2025 income statistics are cautioned when used. The
//! 29 September 2026 notice is an evidence row, not a silent edit. Flagged
//! numbers are not zeroed.

use super::contract::{self, ChangeRead, Letter, LOCKED_THRESHOLDS};
use super::gate::{self, GateError};
use super::review::{self, PolicyBaseline, RobustFlag, Trial, TrialKind};
use serde::{Deserialize, Serialize};
use sha2::{Digest, Sha256};
use std::collections::{BTreeMap, BTreeSet};
use std::fmt;

pub const MODEL_REVISION: &str = "nzpolicy.model.v1";
pub const STUDY_ANSWERS_EMITTED: bool = false;
pub const GDP_WORKING_CHOICE: &str = "expenditure_current_price_sum_ye_jun2026";
pub const GDP_SENSITIVITY_CHOICE: &str = "headline_rounded_series";
pub const GDP_CHOICE_REASON: &str = "Working denominator is actual expenditure GDP at current prices for the four quarters ending June 2026, the series Treasury's accounts match. The rounded headline is sensitivity only. The Budget forecast vintage is not the outturn. Neither number is hardcoded; both must be evidence rows.";

pub const FIELD_NODES: &[(&str, &str)] = &[
    ("evidence.id", "shared observation leaf; credence is recording fidelity only"),
    ("param.judgement", "case assumption; never an observation"),
    ("param.evidence", "assumption binding a name to an evidence id and scale; the number stays on the evidence leaf"),
    ("param.lo/hi", "assumption; pre-registered empirical trial, not a new measurement"),
    ("gdp.choice_reason", "assumption selecting the working series against the rounded headline"),
    ("mechanism.weight_thousandths", "assumption; omitted weights are the uniform rule"),
    ("mechanism.predicts", "text on the mechanism claim; not a quantity"),
    ("status_quo.practice_evidence", "observation; 1 matches and 0 rejects is a separate coding assumption"),
    ("status_quo.setting_evidence", "observation of the current setting; missing is not zero and not C"),
    ("veto", "assumption; A only for a granted lexical ground while the liberty clause is granted"),
    ("option_penalty", "assumption expression; irreversible without it does not produce S"),
    ("rule_letter", "result claim for the graph; not a study answer"),
];

const MAX_EXPR_DEPTH: u32 = 32;
// The original authoring guide requested 128 nodes. An expanded income
// formula uses 139. Keep its arithmetic intact and bound the tree separately
// from the depth limit above.
const MAX_EXPR_NODES: usize = 256;
const HILS_INCOME_IDS: &[&str] = &[
    "nz_hils_avg_household_income_ye_jun2025",
    "nz_hils_eq_income_by_ethnicity_ye_jun2025",
    "nz_child_poverty_primary_ye_jun2025",
    "child_poverty_hils_ye2025_published",
];
const HILS_MILD_IDS: &[&str] = &["nz_material_hardship_people_ye_jun2025"];
const HILS_NOTICE_ID: &str = "nz_hils_error_notice_2026_09_29";

pub fn study_answers() -> Option<&'static [Letter]> {
    None
}

pub fn field_nodes() -> &'static [(&'static str, &'static str)] {
    FIELD_NODES
}

#[derive(Debug)]
pub enum ModelError {
    Gate(GateError),
    Invalid(String),
}

impl fmt::Display for ModelError {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        match self {
            Self::Gate(e) => write!(f, "{e}"),
            Self::Invalid(m) => write!(f, "invalid case: {m}"),
        }
    }
}

impl std::error::Error for ModelError {}

fn invalid(msg: impl Into<String>) -> ModelError {
    ModelError::Invalid(msg.into())
}

#[derive(Clone, Debug, Serialize, Deserialize)]
#[serde(untagged)]
pub enum EvidenceValue {
    Num(f64),
    Text(String),
    Map(BTreeMap<String, EvidenceValue>),
    List(Vec<EvidenceValue>),
    Bool(bool),
    Null,
}

#[derive(Clone, Debug, Serialize, Deserialize)]
#[serde(deny_unknown_fields)]
pub struct EvidenceRow {
    pub id: String,
    pub proposition: String,
    pub value: EvidenceValue,
    pub unit: String,
    pub period: String,
    pub population: String,
    pub publisher: String,
    pub title: String,
    pub locator: String,
    pub published: String,
    pub retrieved: String,
    pub credence: f64,
    pub credence_reason: String,
}

#[derive(Clone, Debug)]
pub struct EvidenceCatalogue {
    rows: BTreeMap<String, EvidenceRow>,
}

impl EvidenceCatalogue {
    pub fn get(&self, id: &str) -> Option<&EvidenceRow> {
        self.rows.get(id)
    }
    pub fn ids(&self) -> impl Iterator<Item = &str> {
        self.rows.keys().map(String::as_str)
    }
    pub fn upsert(&mut self, row: EvidenceRow) -> Result<(), ModelError> {
        check_row(&row)?;
        self.rows.insert(row.id.clone(), row);
        Ok(())
    }
    pub fn len(&self) -> usize {
        self.rows.len()
    }
    pub fn is_empty(&self) -> bool {
        self.rows.is_empty()
    }
}

fn check_row(row: &EvidenceRow) -> Result<(), ModelError> {
    if row.id.is_empty() || row.locator.is_empty() || row.published.is_empty() {
        return Err(invalid(format!("evidence {} needs id, locator, published", row.id)));
    }
    if !(0.0..=1.0).contains(&row.credence) {
        return Err(invalid(format!("credence outside [0, 1]: {}", row.id)));
    }
    Ok(())
}

pub fn load_evidence(bytes: &[u8]) -> Result<EvidenceCatalogue, ModelError> {
    let text = std::str::from_utf8(bytes).map_err(|e| invalid(e.to_string()))?;
    let trim = text.trim();
    if trim.is_empty() {
        return Err(invalid("empty evidence"));
    }
    let parsed: Vec<EvidenceRow> = if trim.starts_with('[') {
        serde_json::from_str(trim).map_err(|e| invalid(e.to_string()))?
    } else if trim.starts_with('{') && !text.lines().any(|l| {
        let t = l.trim();
        !t.is_empty() && t != trim && t.starts_with('{')
    }) && text.lines().filter(|l| !l.trim().is_empty()).count() == 1
    {
        vec![serde_json::from_str(trim).map_err(|e| invalid(e.to_string()))?]
    } else {
        let mut rows = vec![];
        for (i, line) in text.lines().enumerate() {
            let line = line.trim();
            if line.is_empty() {
                continue;
            }
            rows.push(
                serde_json::from_str(line)
                    .map_err(|e| invalid(format!("evidence line {}: {e}", i + 1)))?,
            );
        }
        rows
    };
    let mut rows_map = BTreeMap::new();
    for row in parsed {
        check_row(&row)?;
        if rows_map.insert(row.id.clone(), row).is_some() {
            return Err(invalid("duplicate evidence id"));
        }
    }
    if rows_map.is_empty() {
        return Err(invalid("empty evidence"));
    }
    Ok(EvidenceCatalogue { rows: rows_map })
}

#[derive(Clone, Debug, Serialize, Deserialize)]
#[serde(tag = "op", rename_all = "snake_case", deny_unknown_fields)]
pub enum Expr {
    Lit { v: f64 },
    Param { name: String },
    Evidence {
        id: String,
        #[serde(default)]
        field: Option<String>,
        #[serde(default)]
        index: Option<usize>,
        #[serde(default = "one_f")]
        scale: f64,
    },
    Add { a: Box<Expr>, b: Box<Expr> },
    Sub { a: Box<Expr>, b: Box<Expr> },
    Mul { a: Box<Expr>, b: Box<Expr> },
    Div { a: Box<Expr>, b: Box<Expr> },
    Neg { a: Box<Expr> },
    Pow { a: Box<Expr>, b: Box<Expr> },
    Min { a: Box<Expr>, b: Box<Expr> },
    Max { a: Box<Expr>, b: Box<Expr> },
    Clamp { v: Box<Expr>, lo: Box<Expr>, hi: Box<Expr> },
    Sum { xs: Vec<Expr> },
}

fn one_f() -> f64 {
    1.0
}

#[derive(Clone, Copy, Debug, Serialize, Deserialize, PartialEq, Eq)]
#[serde(rename_all = "snake_case")]
pub enum ItemScale {
    Agree,
    Amount,
    Number,
    Level,
}

#[derive(Clone, Copy, Debug, Serialize, Deserialize, PartialEq, Eq)]
#[serde(rename_all = "snake_case")]
pub enum Instrument {
    StatusQuo,
    StateProvision,
    TargetedSubsidy,
    Regulation,
    PrivateProvision,
    Other,
}

#[derive(Clone, Copy, Debug, Serialize, Deserialize, PartialEq, Eq)]
#[serde(rename_all = "snake_case")]
pub enum Scope {
    Resident,
    Migrant,
    Future,
    Animal,
    NonResident,
}

#[derive(Clone, Copy, Debug, Serialize, Deserialize, PartialEq, Eq)]
#[serde(rename_all = "snake_case")]
pub enum Channel {
    Income,
    Health,
    Liberty,
    Time,
    Dignity,
    Environment,
    Safety,
    Housing,
    Fisc,
    Association,
    TreatyDuty,
    Language,
    Representation,
    Fairness,
    SportSafety,
    Inclusion,
    TaxAbility,
    TaxDeadweight,
    AnimalSuffering,
    Other,
}

#[derive(Clone, Copy, Debug, Serialize, Deserialize, PartialEq, Eq)]
#[serde(rename_all = "snake_case")]
pub enum BaselineKind {
    Income,
    Deprivation,
}

#[derive(Clone, Copy, Debug, Serialize, Deserialize, PartialEq, Eq)]
#[serde(rename_all = "snake_case")]
pub enum FiscalMode {
    ExternalMcf,
    InGroups,
}

#[derive(Clone, Copy, Debug, Serialize, Deserialize, PartialEq, Eq)]
#[serde(rename_all = "snake_case")]
pub enum VetoGroundName {
    Torture,
    PunishmentOfTheInnocent,
    DeliberatePublicDeception,
    PropertyOrEconomicLiberty,
    Other,
}

#[derive(Clone, Debug, Serialize, Deserialize)]
#[serde(tag = "kind", rename_all = "snake_case", deny_unknown_fields)]
pub enum ParamSource {
    Evidence {
        id: String,
        #[serde(default)]
        field: Option<String>,
        #[serde(default)]
        index: Option<usize>,
        #[serde(default = "one_f")]
        scale: f64,
    },
    Judgement { value: f64 },
}

#[derive(Clone, Debug, Serialize, Deserialize)]
#[serde(deny_unknown_fields)]
pub struct Param {
    pub name: String,
    pub source: ParamSource,
    #[serde(default)]
    pub lo: Option<f64>,
    #[serde(default)]
    pub hi: Option<f64>,
    pub reason: String,
}

#[derive(Clone, Debug, Serialize, Deserialize, Default)]
#[serde(deny_unknown_fields)]
pub struct StatusQuo {
    #[serde(default)]
    pub setting_evidence: Option<String>,
    #[serde(default)]
    pub setting_field: Option<String>,
    #[serde(default)]
    pub setting_index: Option<usize>,
    #[serde(default)]
    pub setting_scale: Option<f64>,
    #[serde(default)]
    pub practice_evidence: Option<String>,
}

#[derive(Clone, Debug, Serialize, Deserialize)]
#[serde(deny_unknown_fields)]
pub struct GdpSpec {
    pub working_id: String,
    #[serde(default)]
    pub working_field: Option<String>,
    pub working_scale_to_nzd: f64,
    pub sensitivity_id: String,
    #[serde(default)]
    pub sensitivity_field: Option<String>,
    pub sensitivity_scale_to_nzd: f64,
    pub choice_reason: String,
}

#[derive(Clone, Debug, Serialize, Deserialize)]
#[serde(deny_unknown_fields)]
pub struct BaselineSpec {
    pub kind: BaselineKind,
    #[serde(default)]
    pub reference_income: Option<Expr>,
    #[serde(default)]
    pub deprivation_rate: Option<Expr>,
    #[serde(default)]
    pub deprivation_weight: Option<Expr>,
}

#[derive(Clone, Debug, Serialize, Deserialize)]
#[serde(deny_unknown_fields)]
pub struct Group {
    pub id: String,
    pub count: Expr,
    #[serde(default)]
    pub baseline_income: Option<Expr>,
    pub scope: Scope,
    #[serde(default)]
    pub horizon_years: Option<Expr>,
    #[serde(default)]
    pub channels: Vec<Channel>,
}

#[derive(Clone, Debug, Serialize, Deserialize)]
#[serde(deny_unknown_fields)]
pub struct Effect {
    pub group: String,
    pub per_person_nzd: Expr,
    pub channel: Channel,
    #[serde(default)]
    pub requires_clauses: Vec<String>,
}

#[derive(Clone, Debug, Serialize, Deserialize)]
#[serde(deny_unknown_fields)]
pub struct Mechanism {
    pub id: String,
    #[serde(default)]
    pub weight_thousandths: Option<u32>,
    pub predicts: String,
    pub response: String,
    pub effects: Vec<Effect>,
    #[serde(default)]
    pub fiscal_cost_nzd: Option<Expr>,
}

#[derive(Clone, Debug, Serialize, Deserialize)]
#[serde(deny_unknown_fields)]
pub struct Alternative {
    pub id: String,
    pub instrument: Instrument,
    pub effects: Vec<Effect>,
    #[serde(default)]
    pub fiscal_cost_nzd: Option<Expr>,
}

#[derive(Clone, Debug, Serialize, Deserialize)]
#[serde(deny_unknown_fields)]
pub struct Separator {
    pub observation: String,
    pub supports: String,
    pub against: String,
}

#[derive(Clone, Debug, Serialize, Deserialize)]
#[serde(deny_unknown_fields)]
pub struct VetoSpec {
    pub granted: bool,
    pub ground: VetoGroundName,
}

#[derive(Clone, Debug, Serialize, Deserialize)]
#[serde(deny_unknown_fields)]
pub struct FiscalSpec {
    #[serde(default)]
    pub mcf: Option<Expr>,
    pub mode: FiscalMode,
}

#[derive(Clone, Debug, Serialize, Deserialize)]
#[serde(deny_unknown_fields)]
pub struct BudgetPart {
    pub name: String,
    pub amount: Expr,
}

#[derive(Clone, Debug, Serialize, Deserialize)]
#[serde(deny_unknown_fields)]
pub struct StakeGap {
    pub who: String,
    pub why: String,
}

#[derive(Clone, Debug, Serialize, Deserialize)]
#[serde(deny_unknown_fields)]
pub struct Case {
    pub id: String,
    pub theme: String,
    pub scale: ItemScale,
    pub instrument: Instrument,
    #[serde(default)]
    pub migration_item: bool,
    #[serde(default)]
    pub irreversible: bool,
    #[serde(default)]
    pub regime_change_if_nonzero: bool,
    #[serde(default)]
    pub regime_if_abs_tenths_gt: Option<i64>,
    pub status_quo: StatusQuo,
    pub gdp: GdpSpec,
    pub baseline: BaselineSpec,
    pub params: Vec<Param>,
    pub groups: Vec<Group>,
    #[serde(default)]
    pub stakeholder_gaps: Vec<StakeGap>,
    pub mechanisms: Vec<Mechanism>,
    #[serde(default)]
    pub alternatives: Vec<Alternative>,
    #[serde(default)]
    pub separators: Vec<Separator>,
    #[serde(default)]
    pub move_grid_tenths: Vec<i64>,
    #[serde(default)]
    pub veto: Option<VetoSpec>,
    #[serde(default)]
    pub option_penalty: Option<Expr>,
    pub fiscal: FiscalSpec,
    #[serde(default)]
    pub budget_parts: Vec<BudgetPart>,
    #[serde(default)]
    pub budget_total: Option<Expr>,
    #[serde(default)]
    pub response_gap: Option<String>,
    #[serde(default)]
    pub instrument_gap: Option<String>,
    #[serde(default)]
    pub shared_refs: Vec<String>,
    #[serde(default)]
    pub notes: Vec<String>,
}

#[derive(Clone, Debug, Serialize, Deserialize, Default)]
#[serde(deny_unknown_fields)]
pub struct ViewSpec {
    #[serde(default)]
    pub withhold: Vec<String>,
    #[serde(default)]
    pub rivals: BTreeMap<String, String>,
}

#[derive(Clone, Copy, Debug, Serialize, Deserialize, PartialEq, Eq)]
#[serde(rename_all = "snake_case")]
pub enum GdpSlot {
    Working,
    Sensitivity,
}

#[derive(Clone, Debug, Serialize, Deserialize)]
pub struct EvalOpts {
    #[serde(default)]
    pub retracted: Vec<String>,
    #[serde(default)]
    pub view: ViewSpec,
    #[serde(default)]
    pub param_overrides: BTreeMap<String, f64>,
    #[serde(default)]
    pub mechanism_weight_one: Option<String>,
    #[serde(default)]
    pub gdp_slot: GdpSlot,
    #[serde(default = "yes")]
    pub run_trials: bool,
    #[serde(default = "yes")]
    pub run_side: bool,
}

fn yes() -> bool {
    true
}

impl Default for EvalOpts {
    fn default() -> Self {
        Self {
            retracted: vec![],
            view: ViewSpec::default(),
            param_overrides: BTreeMap::new(),
            mechanism_weight_one: None,
            gdp_slot: GdpSlot::Working,
            run_trials: true,
            run_side: true,
        }
    }
}

impl Default for GdpSlot {
    fn default() -> Self {
        Self::Working
    }
}

#[derive(Clone, Debug, Serialize)]
pub struct PlanLeaf {
    pub name: String,
    pub shared: bool,
    pub credence: Option<f64>,
    pub stands: bool,
    pub role: String,
}

#[derive(Clone, Debug, Serialize)]
pub struct PlanClaim {
    pub name: String,
    pub kind: String,
    pub antecedents: Vec<String>,
    pub display: String,
    pub determined: bool,
    #[serde(skip_serializing_if = "Option::is_none")]
    pub record: Option<String>,
    #[serde(default, skip_serializing_if = "Vec::is_empty")]
    pub conditions: Vec<String>,
}

#[derive(Clone, Debug, Serialize)]
pub struct NodePlan {
    pub observations: Vec<PlanLeaf>,
    pub assumptions: Vec<PlanLeaf>,
    pub claims: Vec<PlanClaim>,
    pub record: String,
    pub result: String,
}

#[derive(Clone, Debug, Serialize)]
pub struct TrialOut {
    pub name: String,
    pub letter: Letter,
    pub s_nzd: Option<f64>,
    pub move_tenths: Option<i64>,
    pub kind: String,
}

#[derive(Clone, Debug, Serialize)]
pub struct EthicRow {
    pub clause: String,
    pub rival: String,
    pub letter: Letter,
    pub s_nzd: Option<f64>,
    pub flip: bool,
    pub bound: bool,
    pub unresolved: bool,
}

#[derive(Clone, Debug, Serialize)]
pub struct MechOut {
    pub id: String,
    pub weight_thousandths: u32,
    pub meets_floor: bool,
    pub s_nzd: Option<f64>,
    pub s_ppm_unrounded: Option<f64>,
    pub letter: Letter,
    pub move_tenths: Option<i64>,
    pub predicts: String,
    pub separated: bool,
}

#[derive(Clone, Debug, Serialize)]
pub struct StakeOut {
    pub group: String,
    pub mechanism: String,
    pub channel: String,
    pub count: f64,
    pub weight: f64,
    pub per_person_nzd: f64,
    pub contribution_nzd: f64,
}

#[derive(Clone, Debug, Serialize)]
pub struct DenomOut {
    pub id: String,
    pub gdp_nzd: f64,
    pub modest_nzd: f64,
    pub strong_nzd: f64,
    pub s_ppm_unrounded: Option<f64>,
    pub letter: Letter,
    pub flips: bool,
}

#[derive(Clone, Debug, Serialize)]
pub struct Evaluation {
    pub case_id: String,
    pub synthetic: bool,
    pub freeze_bound: bool,
    pub study_answer_emitted: bool,
    pub gate_letters_emitted: bool,
    pub program_revision: &'static str,
    pub input_hash: String,
    pub retracted: Vec<String>,
    pub gdp_working_nzd: Option<f64>,
    pub gdp_id: String,
    pub thresholds_nzd: Option<(f64, f64)>,
    pub mechanisms: Vec<MechOut>,
    pub point_s_nzd: Option<f64>,
    pub point_s_ppm_unrounded: Option<f64>,
    pub point_s_ppm_map: Option<i64>,
    pub point_move_tenths: Option<i64>,
    pub regime_change: bool,
    pub stakeholders: Vec<StakeOut>,
    pub arithmetic_ok: bool,
    pub budget_sum: Option<f64>,
    pub budget_total: Option<f64>,
    pub budget_matches: Option<bool>,
    pub fiscal_cost_nzd: Option<f64>,
    pub portfolio_rewrites_letter: bool,
    pub robust: String,
    pub robust_vacuous_empirical: bool,
    pub trials: Vec<TrialOut>,
    pub ethic_flips: Vec<EthicRow>,
    pub denominator: Option<DenomOut>,
    pub rule_letter: Letter,
    pub frozen_map_letter: Letter,
    pub x_reason: Option<String>,
    pub missing: Vec<String>,
    pub warnings: Vec<String>,
    pub veto_applied: bool,
    pub node_plan: NodePlan,
    pub setting_observed: Option<f64>,
    pub practice_matches: Option<bool>,
}

#[derive(Clone, Debug, Serialize)]
pub struct SealedScore {
    pub protocol_seal: String,
    pub input_seal: String,
    pub evidence_sha256: String,
    pub evaluation: Evaluation,
}

#[derive(Clone, Debug)]
enum Need {
    Missing(String),
    Bad(String),
}

fn miss(id: impl Into<String>) -> Need {
    Need::Missing(id.into())
}

struct Knobs {
    eta_milli: Option<i64>,
    migrant_weight_milli: Option<i64>,
    time_bp: Option<i64>,
    animal_weight_milli: Option<i64>,
    liberty: bool,
    treaty: TreatyMode,
    political: bool,
    language: LangMode,
    sport: bool,
    border: BorderMode,
    tax: TaxMode,
    dignity: bool,
    apply_option_penalty: bool,
    status_quo_privilege: bool,
    compare_instruments: bool,
    presume_state: bool,
    prefer_reversible: bool,
    granted: BTreeSet<String>,
}

#[derive(Clone, Copy, PartialEq)]
enum TreatyMode {
    Specific,
    Trump,
    Private,
    Off,
}
#[derive(Clone, Copy, PartialEq)]
enum LangMode {
    Ordinary,
    Trump,
    Off,
}
#[derive(Clone, Copy, PartialEq)]
enum BorderMode {
    CountAll,
    Open,
    Closed,
    Unresolved,
}
#[derive(Clone, Copy, PartialEq)]
enum TaxMode {
    Both,
    Just,
    Unjust,
    Unresolved,
}

struct Point {
    mechs: Vec<MechCalc>,
    point_s: Option<f64>,
    point_move: Option<i64>,
    regime: bool,
    missing: Vec<String>,
    warnings: Vec<String>,
    used_evidence: BTreeSet<String>,
    used_judgements: BTreeSet<String>,
    stakeholders: Vec<StakeOut>,
    fiscal_cost: Option<f64>,
    gdp: Option<f64>,
    gdp_id: String,
    setting: Option<f64>,
    practice: Option<bool>,
    weights: BTreeMap<String, u32>,
    weights_uniform: bool,
}

struct MechCalc {
    id: String,
    weight: u32,
    s: Option<f64>,
    letter: Letter,
    move_tenths: Option<i64>,
    predicts: String,
    separated: bool,
    used: BTreeSet<String>,
}

pub fn load_case(bytes: &[u8]) -> Result<Case, ModelError> {
    let case: Case = serde_json::from_slice(bytes).map_err(|e| invalid(e.to_string()))?;
    validate_case(&case)?;
    Ok(case)
}

pub fn validate_case(case: &Case) -> Result<(), ModelError> {
    if case.id.is_empty() || case.theme.is_empty() {
        return Err(invalid("case id and theme are required"));
    }
    if case.id.contains("Q0") || case.theme.contains("Q0") {
        return Err(invalid("question ids are not case names"));
    }
    if case.mechanisms.len() < 3 {
        return Err(invalid("at least three mechanisms are required"));
    }
    if case.groups.is_empty() && case.stakeholder_gaps.is_empty() {
        return Err(invalid("groups or explicit stakeholder gaps are required"));
    }
    if case.gdp.choice_reason.trim().is_empty() {
        return Err(invalid("gdp choice reason is required"));
    }
    if case.gdp.working_scale_to_nzd == 0.0 || case.gdp.sensitivity_scale_to_nzd == 0.0 {
        return Err(invalid("gdp scale must be non-zero"));
    }
    let mut ids = BTreeSet::new();
    let mut predicts = BTreeSet::new();
    for m in &case.mechanisms {
        if !ids.insert(m.id.clone()) {
            return Err(invalid(format!("duplicate mechanism {}", m.id)));
        }
        if m.predicts.trim().is_empty() || !predicts.insert(m.predicts.clone()) {
            return Err(invalid("each mechanism needs a distinct predicts string"));
        }
        if m.response.trim().is_empty() {
            return Err(invalid(format!("mechanism {} needs a response", m.id)));
        }
        for e in &m.effects {
            if !case.groups.iter().any(|g| g.id == e.group) {
                return Err(invalid(format!("unknown group {}", e.group)));
            }
            check_expr(&e.per_person_nzd, 0)?;
        }
        if let Some(c) = &m.fiscal_cost_nzd {
            check_expr(c, 0)?;
        }
    }
    let mut names = BTreeSet::new();
    for p in &case.params {
        if p.name.is_empty() || !names.insert(p.name.clone()) {
            return Err(invalid("duplicate or empty param"));
        }
        if p.name == "move_tenths" || p.name == "move_percent" {
            return Err(invalid("move_tenths and move_percent are reserved"));
        }
        if p.reason.trim().is_empty() {
            return Err(invalid(format!("param {} needs a reason", p.name)));
        }
        if let (Some(lo), Some(hi)) = (p.lo, p.hi) {
            if lo > hi {
                return Err(invalid(format!("bounds inverted: {}", p.name)));
            }
        }
        if let ParamSource::Evidence { id, .. } = &p.source {
            if id.is_empty() {
                return Err(invalid(format!("param {} needs an evidence id", p.name)));
            }
        }
    }
    match case.scale {
        ItemScale::Agree => {
            if !case.move_grid_tenths.is_empty() {
                return Err(invalid("agree scale does not take a move grid"));
            }
        }
        _ => {
            if !case.move_grid_tenths.contains(&0) {
                return Err(invalid("change grid must include 0"));
            }
        }
    }
    if case.baseline.kind == BaselineKind::Income && case.baseline.reference_income.is_none() {
        return Err(invalid("income baseline needs reference_income"));
    }
    if case.baseline.kind == BaselineKind::Deprivation
        && (case.baseline.deprivation_rate.is_none() || case.baseline.deprivation_weight.is_none())
    {
        return Err(invalid("deprivation baseline needs a rate observation and a weight judgement"));
    }
    for g in &case.groups {
        check_expr(&g.count, 0)?;
        if g.scope != Scope::Animal {
            if g.baseline_income.is_none() && case.baseline.kind == BaselineKind::Income {
                return Err(invalid(format!("group {} needs baseline_income", g.id)));
            }
        }
        if g.scope == Scope::Future && g.horizon_years.is_none() {
            return Err(invalid(format!("future group {} needs horizon_years", g.id)));
        }
    }
    if case.fiscal.mode == FiscalMode::InGroups
        && case.mechanisms.iter().any(|m| m.fiscal_cost_nzd.is_some())
    {
        return Err(invalid("in_groups mode cannot also set fiscal_cost_nzd"));
    }
    let fiscal_needed = case.mechanisms.iter().any(|m| m.fiscal_cost_nzd.is_some())
        || case.alternatives.iter().any(|a| a.fiscal_cost_nzd.is_some());
    if fiscal_needed && case.fiscal.mode == FiscalMode::ExternalMcf && case.fiscal.mcf.is_none() {
        return Err(invalid("external fiscal cost needs mcf"));
    }
    weights_of(case)?;
    Ok(())
}

fn check_expr(e: &Expr, depth: u32) -> Result<usize, ModelError> {
    if depth > MAX_EXPR_DEPTH {
        return Err(invalid("expression too deep"));
    }
    let n = 1 + match e {
        Expr::Lit { .. } | Expr::Param { .. } | Expr::Evidence { .. } => 0,
        Expr::Neg { a } => check_expr(a, depth + 1)?,
        Expr::Add { a, b }
        | Expr::Sub { a, b }
        | Expr::Mul { a, b }
        | Expr::Div { a, b }
        | Expr::Pow { a, b }
        | Expr::Min { a, b }
        | Expr::Max { a, b } => check_expr(a, depth + 1)? + check_expr(b, depth + 1)?,
        Expr::Clamp { v, lo, hi } => {
            check_expr(v, depth + 1)? + check_expr(lo, depth + 1)? + check_expr(hi, depth + 1)?
        }
        Expr::Sum { xs } => {
            let mut n = 0;
            for x in xs {
                n += check_expr(x, depth + 1)?;
            }
            n
        }
    };
    if n > MAX_EXPR_NODES {
        return Err(invalid("expression too large"));
    }
    Ok(n)
}

fn weights_of(case: &Case) -> Result<(BTreeMap<String, u32>, bool), ModelError> {
    let all_none = case.mechanisms.iter().all(|m| m.weight_thousandths.is_none());
    let all_some = case.mechanisms.iter().all(|m| m.weight_thousandths.is_some());
    if !all_none && !all_some {
        return Err(invalid("weights must be all set or all omitted"));
    }
    let mut map = BTreeMap::new();
    if all_none {
        let n = case.mechanisms.len() as u32;
        let base = 1000 / n;
        let mut rem = 1000 - base * n;
        for m in &case.mechanisms {
            let extra = if rem > 0 {
                rem -= 1;
                1
            } else {
                0
            };
            map.insert(m.id.clone(), base + extra);
        }
        return Ok((map, true));
    }
    let mut sum = 0u32;
    for m in &case.mechanisms {
        let w = m.weight_thousandths.unwrap();
        sum = sum.checked_add(w).ok_or_else(|| invalid("weight overflow"))?;
        map.insert(m.id.clone(), w);
    }
    if sum != 1000 {
        return Err(invalid(format!("weights sum to {sum}, not 1000")));
    }
    Ok((map, false))
}

fn resolve_view(view: &ViewSpec) -> Result<Knobs, ModelError> {
    let mut withhold: BTreeSet<String> = view.withhold.iter().cloned().collect();
    let mut rivals = BTreeMap::new();
    for (clause, rival) in &view.rivals {
        if !contract::V1.iter().any(|c| c.id == clause) {
            return Err(invalid(format!("unknown clause {clause}")));
        }
        let spec = contract::V1.iter().find(|c| c.id == clause).unwrap();
        if !spec.rivals.contains(&rival.as_str()) {
            return Err(invalid(format!("unknown rival {rival} for {clause}")));
        }
        if rival == "withheld" {
            withhold.insert(clause.clone());
        } else {
            if withhold.contains(clause) {
                return Err(invalid(format!("withheld and rival both set for {clause}")));
            }
            rivals.insert(clause.clone(), rival.clone());
        }
    }
    for w in &withhold {
        if !contract::V1.iter().any(|c| c.id == w) {
            return Err(invalid(format!("unknown clause {w}")));
        }
    }
    let granted: BTreeSet<String> = contract::V1
        .iter()
        .map(|c| c.id.to_string())
        .filter(|id| !withhold.contains(id))
        .collect();
    let eta = if !granted.contains("equal_persons") {
        None
    } else if rivals.get("equal_persons").map(String::as_str) == Some("eta_0") {
        Some(0)
    } else if rivals.get("equal_persons").map(String::as_str) == Some("eta_2") {
        Some(2_000)
    } else {
        Some(1_000)
    };
    let migrant = if !granted.contains("resident_scope") {
        None
    } else if rivals.get("resident_scope").map(String::as_str) == Some("migrant_weight_0") {
        Some(0)
    } else if rivals.get("resident_scope").map(String::as_str) == Some("migrant_weight_1") {
        Some(1_000)
    } else {
        Some(300)
    };
    let time = if !granted.contains("future_people") {
        None
    } else if rivals.get("future_people").map(String::as_str) == Some("time_preference_0") {
        Some(0)
    } else if rivals.get("future_people").map(String::as_str) == Some("time_preference_3_5") {
        Some(350)
    } else {
        Some(150)
    };
    let animal = if !granted.contains("animals") {
        None
    } else if rivals.get("animals").map(String::as_str) == Some("animal_weight_0") {
        Some(0)
    } else if rivals.get("animals").map(String::as_str) == Some("animal_weight_0_2") {
        Some(200)
    } else {
        Some(50)
    };
    let treaty = if !granted.contains("treaty_duties") {
        TreatyMode::Off
    } else if rivals.get("treaty_duties").map(String::as_str) == Some("general_trump") {
        TreatyMode::Trump
    } else if rivals.get("treaty_duties").map(String::as_str) == Some("private_note") {
        TreatyMode::Private
    } else {
        TreatyMode::Specific
    };
    let language = if !granted.contains("language_continuity") {
        LangMode::Off
    } else if rivals.get("language_continuity").map(String::as_str) == Some("symbolic_trump") {
        LangMode::Trump
    } else {
        LangMode::Ordinary
    };
    let border = if !granted.contains("no_border_axiom") {
        BorderMode::Unresolved
    } else if rivals.get("no_border_axiom").map(String::as_str) == Some("open_borders_axiom") {
        BorderMode::Open
    } else if rivals.get("no_border_axiom").map(String::as_str) == Some("closed_borders_axiom") {
        BorderMode::Closed
    } else {
        BorderMode::CountAll
    };
    let tax = if !granted.contains("tax_both") {
        TaxMode::Unresolved
    } else if rivals.get("tax_both").map(String::as_str) == Some("wealth_tax_just_axiom") {
        TaxMode::Just
    } else if rivals.get("tax_both").map(String::as_str) == Some("wealth_tax_unjust_axiom") {
        TaxMode::Unjust
    } else {
        TaxMode::Both
    };
    Ok(Knobs {
        eta_milli: eta,
        migrant_weight_milli: migrant,
        time_bp: time,
        animal_weight_milli: animal,
        liberty: granted.contains("liberty_vetoes"),
        treaty,
        political: granted.contains("political_say"),
        language,
        sport: granted.contains("sex_segregated_sport"),
        border,
        tax,
        dignity: granted.contains("dignity"),
        apply_option_penalty: granted.contains("no_status_quo_privilege"),
        status_quo_privilege: rivals.get("no_status_quo_privilege").map(String::as_str)
            == Some("status_quo_privilege"),
        compare_instruments: granted.contains("compare_instruments"),
        presume_state: rivals.get("compare_instruments").map(String::as_str)
            == Some("presume_state_provision"),
        prefer_reversible: granted.contains("prefer_reversible_when_close"),
        granted,
    })
}

pub fn prioritarian_weight(y_ref: f64, y: f64, eta_milli: i64) -> Option<f64> {
    if !(y_ref.is_finite() && y.is_finite() && y_ref > 0.0 && y > 0.0) {
        return None;
    }
    let ratio = y_ref / y;
    match eta_milli {
        0 => Some(1.0),
        1_000 => Some(ratio),
        2_000 => Some(ratio * ratio),
        other => {
            let eta = other as f64 / 1000.0;
            let w = ratio.powf(eta);
            w.is_finite().then_some(w)
        }
    }
}

pub fn modest_threshold_nzd(gdp_nzd: f64) -> f64 {
    gdp_nzd * f64::from(LOCKED_THRESHOLDS.modest_gdp_ppm) / 1_000_000.0
}

pub fn strong_threshold_nzd(gdp_nzd: f64) -> f64 {
    gdp_nzd * f64::from(LOCKED_THRESHOLDS.strong_gdp_ppm) / 1_000_000.0
}

pub fn unit_scale_hint(unit: &str) -> Option<f64> {
    let u = unit.to_ascii_lowercase();
    if u.contains("billion") && u.contains("nzd") {
        Some(1e9)
    } else if u.contains("million") && u.contains("nzd") {
        Some(1e6)
    } else if u.contains("thousand") && u.contains("nzd") {
        Some(1e3)
    } else if u == "nzd" || u == "nzd_per_year" {
        Some(1.0)
    } else {
        None
    }
}

pub fn round_half_away(x: f64) -> Option<i64> {
    if !x.is_finite() {
        return None;
    }
    let y = if x >= 0.0 { (x + 0.5).floor() } else { (x - 0.5).ceil() };
    if y.abs() >= 9.22e18 {
        return None;
    }
    Some(y as i64)
}

pub fn ppm_unrounded(s_nzd: f64, gdp_nzd: f64) -> Option<f64> {
    if !s_nzd.is_finite() || !gdp_nzd.is_finite() || gdp_nzd <= 0.0 {
        return None;
    }
    Some(s_nzd / gdp_nzd * 1_000_000.0)
}

pub fn ppm_for_sealed_map(u: f64) -> Option<i64> {
    if !u.is_finite() {
        return None;
    }
    let modest = 200.0;
    let strong = 1500.0;
    let band = if u >= strong {
        3
    } else if u >= modest {
        2
    } else if u > -modest {
        1
    } else if u <= -strong {
        -3
    } else {
        -2
    };
    let rounded = round_half_away(u)?;
    let band_of = |r: i64| {
        let x = r as f64;
        if x >= strong {
            3
        } else if x >= modest {
            2
        } else if x > -modest {
            1
        } else if x <= -strong {
            -3
        } else {
            -2
        }
    };
    if band_of(rounded) == band {
        return Some(rounded);
    }
    Some(match band {
        3 => rounded.max(1500),
        2 => rounded.clamp(200, 1499),
        1 => rounded.clamp(-199, 199),
        -2 => rounded.clamp(-1499, -200),
        _ => rounded.min(-1500),
    })
}

pub fn shannon_at_least_one(supports: &[Vec<usize>], credence: &[f64]) -> f64 {
    fn exact(sets: &[Vec<usize>], credence: &[f64]) -> f64 {
        if sets.iter().any(Vec::is_empty) {
            return 1.0;
        }
        let Some(&leaf) = sets.first().and_then(|s| s.first()) else {
            return 0.0;
        };
        let with: Vec<Vec<usize>> = sets
            .iter()
            .map(|s| s.iter().copied().filter(|&x| x != leaf).collect())
            .collect();
        let without: Vec<Vec<usize>> = sets.iter().filter(|s| !s.contains(&leaf)).cloned().collect();
        let p = credence.get(leaf).copied().unwrap_or(0.0);
        p * exact(&with, credence) + (1.0 - p) * exact(&without, credence)
    }
    exact(supports, credence)
}

pub fn budget_gap(parts: &[f64], total: f64) -> f64 {
    parts.iter().sum::<f64>() - total
}

pub fn income_proxy_caution(ids: &[impl AsRef<str>], catalogue: &EvidenceCatalogue) -> Vec<String> {
    let mut out = vec![];
    let notice = catalogue.get(HILS_NOTICE_ID).is_some();
    for id in ids {
        let id = id.as_ref();
        if HILS_INCOME_IDS.contains(&id) {
            out.push(format!(
                "HILS income caution on {id}: 29 September 2026 qualification error has flow-on effects; income-based statistics stay uncorrected until February 2027. Not zeroed. notice_in_catalogue={notice}"
            ));
        } else if HILS_MILD_IDS.contains(&id) {
            out.push(format!(
                "material-hardship id {id} was not named in the income-error sentence; confirm before using it as a deprivation proxy"
            ));
        }
    }
    out.sort();
    out.dedup();
    out
}

pub fn source_after_cutoff(published: &str) -> Result<bool, ()> {
    let stamp = parse_utc(published)?;
    let (cy, cm, cd, cutoff_second) = (2026, 11, 2, (20 * 60 + 53) * 60);
    match stamp {
        Utc::DateOnly(y, m, d) => Ok((y, m, d) >= (cy, cm, cd)),
        Utc::At(y, m, d, second) => Ok((y, m, d, second) > (cy, cm, cd, cutoff_second)),
    }
}

enum Utc {
    DateOnly(i32, u32, u32),
    At(i32, u32, u32, i32),
}

fn parse_utc(published: &str) -> Result<Utc, ()> {
    let s = published.trim();
    if !s.is_ascii() || s.len() < 10 || !s[..10].bytes().enumerate().all(|(i,c)| i == 4 || i == 7 || c.is_ascii_digit()) {
        return Err(());
    }
    let y: i32 = s[0..4].parse().map_err(|_| ())?;
    if s.as_bytes().get(4) != Some(&b'-') || s.as_bytes().get(7) != Some(&b'-') {
        return Err(());
    }
    let mo: u32 = s[5..7].parse().map_err(|_| ())?;
    let d: u32 = s[8..10].parse().map_err(|_| ())?;
    if !(1..=12).contains(&mo) || !(1..=31).contains(&d) {
        return Err(());
    }
    if civil_from_days(days_from_civil(y, mo, d)) != (y, mo, d) { return Err(()); }
    if s.len() == 10 {
        return Ok(Utc::DateOnly(y, mo, d));
    }
    if s.as_bytes().get(10) != Some(&b'T') || s.len() < 16 {
        return Err(());
    }
    let hh: i32 = s[11..13].parse().map_err(|_| ())?;
    if s.as_bytes().get(13) != Some(&b':') {
        return Err(());
    }
    let mm: i32 = s[14..16].parse().map_err(|_| ())?;
    if hh > 23 || mm > 59 || !s[11..13].bytes().chain(s[14..16].bytes()).all(|c| c.is_ascii_digit()) {
        return Err(());
    }
    let mut second = 0;
    let rest = &s[16..];
    let rest = if let Some(stripped) = rest.strip_prefix(':') {
        if stripped.len() < 2 {
            return Err(());
        }
        if !stripped[..2].bytes().all(|c| c.is_ascii_digit()) { return Err(()); }
        second = stripped[..2].parse::<i32>().map_err(|_| ())?;
        if second > 59 { return Err(()); }
        &stripped[2..]
    } else {
        rest
    };
    if rest.is_empty() {
        return Err(());
    }
    let mut off = 0i32;
    if rest != "Z" {
        if !(rest.starts_with('+') || rest.starts_with('-')) || rest.len() != 6 || rest.as_bytes().get(3) != Some(&b':')
        {
            return Err(());
        }
        let sign = if rest.starts_with('+') { 1 } else { -1 };
        let oh: i32 = rest[1..3].parse().map_err(|_| ())?;
        let om: i32 = rest[4..6].parse().map_err(|_| ())?;
        if oh > 23 || om > 59 || !rest[1..3].bytes().chain(rest[4..6].bytes()).all(|c| c.is_ascii_digit()) {
            return Err(());
        }
        off = sign * (oh * 60 + om);
    }
    let mut days = days_from_civil(y, mo, d);
    let mut minute = hh * 60 + mm - off;
    if minute < 0 {
        days -= 1;
        minute += 24 * 60;
    } else if minute >= 24 * 60 {
        days += 1;
        minute -= 24 * 60;
    }
    let (y2, m2, d2) = civil_from_days(days);
    Ok(Utc::At(y2, m2, d2, minute * 60 + second))
}

fn days_from_civil(y: i32, m: u32, d: u32) -> i32 {
    let y = y - i32::from(m <= 2);
    let era = if y >= 0 { y } else { y - 399 } / 400;
    let yoe = (y - era * 400) as u32;
    let doy = (153 * (if m > 2 { m - 3 } else { m + 9 }) + 2) / 5 + d - 1;
    let doe = yoe * 365 + yoe / 4 - yoe / 100 + doy;
    era * 146097 + doe as i32 - 719468
}

fn civil_from_days(z: i32) -> (i32, u32, u32) {
    let z = z + 719468;
    let era = if z >= 0 { z } else { z - 146096 } / 146097;
    let doe = (z - era * 146097) as u32;
    let yoe = (doe - doe / 1460 + doe / 36524 - doe / 146096) / 365;
    let y = yoe as i32 + era * 400;
    let doy = doe - (365 * yoe + yoe / 4 - yoe / 100);
    let mp = (5 * doy + 2) / 153;
    let d = doy - (153 * mp + 2) / 5 + 1;
    let m = if mp < 10 { mp + 3 } else { mp - 9 };
    (if m <= 2 { y + 1 } else { y }, m, d)
}

struct Ctx<'a> {
    cat: &'a EvidenceCatalogue,
    retracted: &'a BTreeSet<String>,
    params: &'a BTreeMap<String, f64>,
    injected: &'a BTreeMap<String, f64>,
    used: &'a mut BTreeSet<String>,
    depth: u32,
}

fn eval_expr(e: &Expr, ctx: &mut Ctx<'_>) -> Result<f64, Need> {
    if ctx.depth > MAX_EXPR_DEPTH {
        return Err(Need::Bad("expression too deep".into()));
    }
    ctx.depth += 1;
    let out = eval_expr_inner(e, ctx);
    ctx.depth -= 1;
    out
}

fn eval_expr_inner(e: &Expr, ctx: &mut Ctx<'_>) -> Result<f64, Need> {
    let v = match e {
        Expr::Lit { v } => *v,
        Expr::Param { name } => {
            if let Some(v) = ctx.injected.get(name) {
                *v
            } else {
                *ctx.params.get(name).ok_or_else(|| miss(format!("param:{name}")))?
            }
        }
        Expr::Evidence { id, field, index, scale } => {
            ctx.used.insert(id.clone());
            lookup_evidence(ctx.cat, ctx.retracted, id, field.as_deref(), *index, *scale)?
        }
        Expr::Add { a, b } => eval_expr(a, ctx)? + eval_expr(b, ctx)?,
        Expr::Sub { a, b } => eval_expr(a, ctx)? - eval_expr(b, ctx)?,
        Expr::Mul { a, b } => eval_expr(a, ctx)? * eval_expr(b, ctx)?,
        Expr::Div { a, b } => {
            let d = eval_expr(b, ctx)?;
            if d == 0.0 || !d.is_finite() {
                return Err(Need::Bad("division by zero".into()));
            }
            eval_expr(a, ctx)? / d
        }
        Expr::Neg { a } => -eval_expr(a, ctx)?,
        Expr::Pow { a, b } => {
            let base = eval_expr(a, ctx)?;
            let exp = eval_expr(b, ctx)?;
            let v = base.powf(exp);
            if !v.is_finite() {
                return Err(Need::Bad("non-finite power".into()));
            }
            v
        }
        Expr::Min { a, b } => eval_expr(a, ctx)?.min(eval_expr(b, ctx)?),
        Expr::Max { a, b } => eval_expr(a, ctx)?.max(eval_expr(b, ctx)?),
        Expr::Clamp { v, lo, hi } => {
            let v = eval_expr(v, ctx)?;
            let lo = eval_expr(lo, ctx)?;
            let hi = eval_expr(hi, ctx)?;
            v.clamp(lo, hi)
        }
        Expr::Sum { xs } => {
            let mut t = 0.0;
            for x in xs {
                t += eval_expr(x, ctx)?;
            }
            t
        }
    };
    if !v.is_finite() {
        return Err(Need::Bad("non-finite value".into()));
    }
    Ok(v)
}

fn lookup_evidence(
    cat: &EvidenceCatalogue,
    retracted: &BTreeSet<String>,
    id: &str,
    field: Option<&str>,
    index: Option<usize>,
    scale: f64,
) -> Result<f64, Need> {
    if retracted.contains(id) {
        return Err(miss(format!("retracted:{id}")));
    }
    let Some(row) = cat.get(id) else {
        return Err(miss(format!("evidence:{id}")));
    };
    match source_after_cutoff(&row.published) {
        Ok(true) => return Err(miss(format!("after_cutoff:{id}"))),
        Err(()) => return Err(miss(format!("undated:{id}"))),
        Ok(false) => {}
    }
    if let Some(hint) = unit_scale_hint(&row.unit) {
        if (hint - scale).abs() > 1e-6 * hint.abs().max(1.0) {
            return Err(Need::Bad(format!("unit scale mismatch:{id}")));
        }
    }
    let n = extract_number(&row.value, field, index).map_err(|_| miss(format!("non_numeric:{id}")))?;
    Ok(n * scale)
}

fn extract_number(value: &EvidenceValue, field: Option<&str>, index: Option<usize>) -> Result<f64, ()> {
    match (value, field) {
        (EvidenceValue::Num(n), None) if index.is_none() => finite(*n),
        (EvidenceValue::Text(t), None) if index.is_none() => t.trim().parse::<f64>().map_err(|_| ()).and_then(finite),
        (EvidenceValue::Text(t), Some(f)) => {
            let raw = keyed_fields(t).get(f).cloned().ok_or(())?;
            if let Some(i) = index {
                let p = raw.split(',').nth(i).ok_or(())?.trim();
                p.parse::<f64>().map_err(|_| ()).and_then(finite)
            } else {
                raw.parse::<f64>().map_err(|_| ()).and_then(finite)
            }
        }
        (EvidenceValue::Map(m), Some(f)) => {
            let v = m.get(f).ok_or(())?;
            extract_number(v, None, index)
        }
        (EvidenceValue::List(xs), None) => {
            let i = index.ok_or(())?;
            extract_number(xs.get(i).ok_or(())?, None, None)
        }
        _ => Err(()),
    }
}

fn finite(n: f64) -> Result<f64, ()> {
    n.is_finite().then_some(n).ok_or(())
}

fn keyed_fields(text: &str) -> BTreeMap<String, String> {
    let mut m = BTreeMap::new();
    for part in text.split(';') {
        let part = part.trim();
        if part.is_empty() {
            continue;
        }
        if let Some((k, v)) = part.split_once(':') {
            m.insert(k.trim().to_string(), v.trim().to_string());
        }
    }
    m
}

pub(super) fn resolve_params(
    case: &Case,
    cat: &EvidenceCatalogue,
    retracted: &BTreeSet<String>,
    overrides: &BTreeMap<String, f64>,
) -> (BTreeMap<String, f64>, BTreeSet<String>, BTreeSet<String>, Vec<String>) {
    let mut params = BTreeMap::new();
    let mut used = BTreeSet::new();
    let mut judgements = BTreeSet::new();
    let mut missing = vec![];
    for p in &case.params {
        if let Some(v) = overrides.get(&p.name) {
            params.insert(p.name.clone(), *v);
            if let ParamSource::Evidence { id, .. } = &p.source {
                used.insert(id.clone());
            } else {
                judgements.insert(p.name.clone());
            }
            continue;
        }
        match &p.source {
            ParamSource::Judgement { value } => {
                if value.is_finite() {
                    params.insert(p.name.clone(), *value);
                    judgements.insert(p.name.clone());
                } else {
                    missing.push(format!("param:{}", p.name));
                }
            }
            ParamSource::Evidence { id, field, index, scale } => {
                used.insert(id.clone());
                match lookup_evidence(cat, retracted, id, field.as_deref(), *index, *scale) {
                    Ok(v) => {
                        params.insert(p.name.clone(), v);
                    }
                    Err(Need::Missing(m)) => missing.push(m),
                    Err(Need::Bad(m)) => missing.push(m),
                }
            }
        }
    }
    (params, used, judgements, missing)
}

fn channel_factor(ch: Channel, knobs: &Knobs, params: &BTreeMap<String, f64>) -> Result<f64, Need> {
    if !knobs.dignity && ch == Channel::Dignity {
        return Ok(0.0);
    }
    if !knobs.political && ch == Channel::Representation {
        return Ok(0.0);
    }
    if !knobs.sport && matches!(ch, Channel::Fairness | Channel::SportSafety | Channel::Inclusion) {
        return Ok(0.0);
    }
    match (ch, knobs.treaty) {
        (Channel::TreatyDuty, TreatyMode::Off | TreatyMode::Private) => return Ok(0.0),
        (Channel::TreatyDuty, TreatyMode::Trump) => {
            return params
                .get("treaty_trump_factor")
                .copied()
                .ok_or_else(|| miss("param:treaty_trump_factor"));
        }
        _ => {}
    }
    match (ch, knobs.language) {
        (Channel::Language, LangMode::Off) => return Ok(0.0),
        (Channel::Language, LangMode::Trump) => {
            return params
                .get("symbolic_trump_factor")
                .copied()
                .ok_or_else(|| miss("param:symbolic_trump_factor"));
        }
        _ => {}
    }
    if knobs.tax == TaxMode::Unresolved && matches!(ch, Channel::TaxAbility | Channel::TaxDeadweight) {
        return Err(miss("tax_clause_unresolved"));
    }
    if knobs.tax == TaxMode::Just && ch == Channel::TaxDeadweight {
        return Ok(0.0);
    }
    if knobs.tax == TaxMode::Unjust && ch == Channel::TaxAbility {
        return Ok(0.0);
    }
    Ok(1.0)
}

fn scope_weight(
    group: &Group,
    knobs: &Knobs,
    migration_item: bool,
    y_ref: Option<f64>,
    y: Option<f64>,
    horizon: Option<f64>,
    deprivation_w: Option<f64>,
) -> Result<f64, Need> {
    if knobs.border == BorderMode::Unresolved && migration_item {
        return Err(miss("border_clause_unresolved"));
    }
    if knobs.border == BorderMode::Closed && matches!(group.scope, Scope::Migrant | Scope::NonResident) {
        return Ok(0.0);
    }
    let prio = if group.scope == Scope::Animal {
        1.0
    } else if let Some(extra) = deprivation_w {
        extra
    } else {
        let eta = knobs.eta_milli.ok_or_else(|| miss("equal_persons"))?;
        let y_ref = y_ref.ok_or_else(|| miss("reference_income"))?;
        let y = y.ok_or_else(|| miss(format!("baseline:{}", group.id)))?;
        prioritarian_weight(y_ref, y, eta).ok_or_else(|| miss(format!("baseline:{}", group.id)))?
    };
    let scope_w = match group.scope {
        Scope::Resident => 1.0,
        Scope::Migrant | Scope::NonResident => {
            if !migration_item {
                0.0
            } else {
                knobs.migrant_weight_milli.ok_or_else(|| miss("resident_scope"))? as f64 / 1000.0
            }
        }
        Scope::Future => {
            if knobs.time_bp.is_none() && !knobs.granted.contains("future_people") {
                return Ok(0.0);
            }
            let r = knobs.time_bp.ok_or_else(|| miss("future_people"))? as f64 / 10_000.0;
            let t = horizon.ok_or_else(|| miss(format!("horizon:{}", group.id)))?;
            let d = (1.0 + r).powf(t);
            if !d.is_finite() || d == 0.0 {
                return Err(Need::Bad("bad discount".into()));
            }
            1.0 / d
        }
        Scope::Animal => knobs.animal_weight_milli.unwrap_or(0) as f64 / 1000.0,
    };
    Ok(prio * scope_w)
}

struct Built {
    s: f64,
    stakes: Vec<StakeOut>,
    fiscal: f64,
    used: BTreeSet<String>,
}

fn effects_s(
    case: &Case,
    effects: &[Effect],
    fiscal_cost: Option<&Expr>,
    mechanism: &str,
    knobs: &Knobs,
    cat: &EvidenceCatalogue,
    retracted: &BTreeSet<String>,
    params: &BTreeMap<String, f64>,
    injected: &BTreeMap<String, f64>,
    y_ref: Option<f64>,
    dep_w: Option<f64>,
    apply_penalty: bool,
) -> Result<Built, Need> {
    let mut used = BTreeSet::new();
    let mut stakes = vec![];
    let mut s = 0.0;
    for effect in effects {
        if effect.requires_clauses.iter().any(|c| !knobs.granted.contains(c)) {
            continue;
        }
        let group = case.groups.iter().find(|g| g.id == effect.group).ok_or_else(|| miss(effect.group.clone()))?;
        let mut ctx = Ctx { cat, retracted, params, injected, used: &mut used, depth: 0 };
        let count = eval_expr(&group.count, &mut ctx)?;
        if count < 0.0 {
            return Err(Need::Bad(format!("negative count:{}", group.id)));
        }
        let per = eval_expr(&effect.per_person_nzd, &mut ctx)?;
        let y = if let Some(b) = &group.baseline_income {
            Some(eval_expr(b, &mut ctx)?)
        } else {
            None
        };
        let horizon = if let Some(h) = &group.horizon_years {
            Some(eval_expr(h, &mut ctx)?)
        } else {
            None
        };
        let mut w = scope_weight(group, knobs, case.migration_item, y_ref, y, horizon, dep_w)?;
        if knobs.border == BorderMode::Open
            && group.scope == Scope::Resident
            && matches!(effect.channel, Channel::Income | Channel::Housing | Channel::Fisc | Channel::Association)
        {
            w = 0.0;
        }
        let factor = channel_factor(effect.channel, knobs, params)?;
        let contribution = count * w * per * factor;
        s += contribution;
        stakes.push(StakeOut {
            group: group.id.clone(),
            mechanism: mechanism.to_string(),
            channel: format!("{:?}", effect.channel).to_ascii_lowercase(),
            count,
            weight: w * factor,
            per_person_nzd: per,
            contribution_nzd: contribution,
        });
    }
    let mut fiscal = 0.0;
    if let Some(cost_e) = fiscal_cost {
        let mut ctx = Ctx { cat, retracted, params, injected, used: &mut used, depth: 0 };
        let cost = eval_expr(cost_e, &mut ctx)?;
        let mcf = match &case.fiscal.mcf {
            Some(m) => eval_expr(m, &mut ctx)?,
            None => return Err(miss("marginal cost of public funds")),
        };
        fiscal = cost * mcf;
        s -= fiscal;
        stakes.push(StakeOut {
            group: "fisc".into(),
            mechanism: mechanism.to_string(),
            channel: "fisc".into(),
            count: 1.0,
            weight: mcf,
            per_person_nzd: -cost,
            contribution_nzd: -fiscal,
        });
    }
    if apply_penalty {
        if let Some(pen) = &case.option_penalty {
            let mut ctx = Ctx { cat, retracted, params, injected, used: &mut used, depth: 0 };
            let p = eval_expr(pen, &mut ctx)?;
            s -= p;
            stakes.push(StakeOut {
                group: "option_value".into(),
                mechanism: mechanism.to_string(),
                channel: "option_value".into(),
                count: 1.0,
                weight: 1.0,
                per_person_nzd: -p,
                contribution_nzd: -p,
            });
        } else if case.irreversible && knobs.apply_option_penalty {
            return Err(miss("option-value penalty"));
        }
        if knobs.status_quo_privilege {
            let p = params
                .get("status_quo_privilege_penalty_nzd")
                .copied()
                .ok_or_else(|| miss("param:status_quo_privilege_penalty_nzd"))?;
            s -= p;
        }
    }
    Ok(Built { s, stakes, fiscal, used })
}

fn separated_ids(case: &Case, cat: &EvidenceCatalogue, retracted: &BTreeSet<String>) -> BTreeSet<String> {
    let mut out = BTreeSet::new();
    for sep in &case.separators {
        if retracted.contains(&sep.observation) {
            continue;
        }
        if let Some(row) = cat.get(&sep.observation) {
            if matches!(source_after_cutoff(&row.published), Ok(false)) {
                out.insert(sep.against.clone());
            }
        }
    }
    out
}

fn mechanism_letter_agree(s: Option<f64>, gdp: Option<f64>, baseline: PolicyBaseline, veto: Option<review::VetoClaim>) -> Letter {
    if review::lexical_veto_against_p(veto) {
        return Letter::A;
    }
    let ppm = s.and_then(|sv| gdp.and_then(|g| ppm_unrounded(sv, g))).and_then(ppm_for_sealed_map);
    review::review_agree(baseline, ppm, RobustFlag::Yes, None).letter
}

fn mechanism_letter_change(mv: Option<i64>, regime: bool, baseline: PolicyBaseline) -> Letter {
    review::review_change(
        baseline,
        ChangeRead {
            move_tenths: mv,
            regime_change: regime,
            direction_robust: mv.is_some(),
            size_robust: true,
        },
    )
    .letter
}

fn pick_move(points: &[(i64, f64)], prefer_close: bool) -> Result<(i64, f64), Need> {
    if points.is_empty() {
        return Err(miss("move grid"));
    }
    let best = points.iter().map(|(_, s)| *s).fold(f64::NEG_INFINITY, f64::max);
    let mut tied: Vec<i64> = points.iter().filter(|(_, s)| (*s - best).abs() <= 1e-6).map(|(m, _)| *m).collect();
    tied.sort_unstable();
    tied.dedup();
    if tied.len() == 1 {
        return Ok((tied[0], best));
    }
    if prefer_close {
        tied.sort_by_key(|m| (m.abs(), *m));
        let d0 = tied[0].abs();
        let n = tied.iter().filter(|m| m.abs() == d0).count();
        if n == 1 {
            return Ok((tied[0], best));
        }
    }
    Err(miss("tied optima"))
}

pub(super) fn regime_of(case: &Case, mv: i64) -> bool {
    if mv == 0 {
        return false;
    }
    if case.regime_change_if_nonzero {
        return true;
    }
    case.regime_if_abs_tenths_gt.is_some_and(|t| mv.abs() > t)
}

fn inner(
    case: &Case,
    cat: &EvidenceCatalogue,
    opts: &EvalOpts,
    knobs: &Knobs,
) -> Result<Point, ModelError> {
    let retracted: BTreeSet<String> = opts.retracted.iter().cloned().collect();
    let (mut weights, uniform) = weights_of(case)?;
    if let Some(id) = &opts.mechanism_weight_one {
        if !weights.contains_key(id) {
            return Err(invalid(format!("unknown mechanism {id}")));
        }
        for (k, w) in weights.iter_mut() {
            *w = if k == id { 1000 } else { 0 };
        }
    }
    let (params, mut used_evidence, used_judgements, mut missing) =
        resolve_params(case, cat, &retracted, &opts.param_overrides);
    let mut warnings = vec![];
    if case.instrument == Instrument::StateProvision && case.alternatives.is_empty() && case.instrument_gap.is_none()
    {
        warnings.push("instrument comparison not estimated for state provision".into());
    }
    if case.mechanisms.iter().all(|m| m.weight_thousandths.is_none()) {
        warnings.push("mechanism weights left uniform".into());
    }
    let responses = case.mechanisms.iter().map(|m| m.response.as_str()).collect::<Vec<_>>().join(" ");
    let vocab = ["avoidance", "substitution", "migration", "labour_supply", "queues", "black_markets", "legal_challenge", "compliance_cost"];
    if case.response_gap.is_none() && !vocab.iter().any(|w| responses.contains(w)) {
        warnings.push("no required response word and no response_gap".into());
    }
    let gdp_id = match opts.gdp_slot {
        GdpSlot::Working => case.gdp.working_id.clone(),
        GdpSlot::Sensitivity => case.gdp.sensitivity_id.clone(),
    };
    let gdp_field = match opts.gdp_slot {
        GdpSlot::Working => case.gdp.working_field.as_deref(),
        GdpSlot::Sensitivity => case.gdp.sensitivity_field.as_deref(),
    };
    let gdp_scale = match opts.gdp_slot {
        GdpSlot::Working => case.gdp.working_scale_to_nzd,
        GdpSlot::Sensitivity => case.gdp.sensitivity_scale_to_nzd,
    };
    used_evidence.insert(gdp_id.clone());
    let gdp = match lookup_evidence(cat, &retracted, &gdp_id, gdp_field, None, gdp_scale) {
        Ok(v) => Some(v),
        Err(Need::Missing(m)) => {
            missing.push(m);
            None
        }
        Err(Need::Bad(m)) => return Err(invalid(m)),
    };
    let practice = if let Some(id) = &case.status_quo.practice_evidence {
        used_evidence.insert(id.clone());
        match lookup_evidence(cat, &retracted, id, None, None, 1.0) {
            Ok(1.0) => Some(true),
            Ok(0.0) => Some(false),
            Ok(_) => {
                missing.push(format!("practice_code:{id}"));
                None
            }
            Err(Need::Missing(m)) => {
                missing.push(m);
                None
            }
            Err(Need::Bad(m)) => return Err(invalid(m)),
        }
    } else {
        None
    };
    let setting = if let Some(id) = &case.status_quo.setting_evidence {
        used_evidence.insert(id.clone());
        let scale = case.status_quo.setting_scale.unwrap_or(1.0);
        match lookup_evidence(cat, &retracted, id, case.status_quo.setting_field.as_deref(), case.status_quo.setting_index, scale)
        {
            Ok(v) => Some(v),
            Err(Need::Missing(m)) => {
                missing.push(m);
                None
            }
            Err(Need::Bad(m)) => return Err(invalid(m)),
        }
    } else {
        None
    };
    let mut y_ref = None;
    let mut dep_w = None;
    let injected = BTreeMap::new();
    if case.baseline.kind == BaselineKind::Income {
        if let Some(expr) = &case.baseline.reference_income {
            let mut ctx = Ctx {
                cat,
                retracted: &retracted,
                params: &params,
                injected: &injected,
                used: &mut used_evidence,
                depth: 0,
            };
            match eval_expr(expr, &mut ctx) {
                Ok(v) => y_ref = Some(v),
                Err(Need::Missing(m)) => missing.push(m),
                Err(Need::Bad(m)) => return Err(invalid(m)),
            }
        }
    } else if let (Some(rate_e), Some(w_e)) = (&case.baseline.deprivation_rate, &case.baseline.deprivation_weight) {
        let mut ctx = Ctx {
            cat,
            retracted: &retracted,
            params: &params,
            injected: &injected,
            used: &mut used_evidence,
            depth: 0,
        };
        match (eval_expr(rate_e, &mut ctx), eval_expr(w_e, &mut ctx)) {
            (Ok(r), Ok(w)) => dep_w = Some(1.0 + r * w),
            (Err(Need::Missing(m)), _) | (_, Err(Need::Missing(m))) => missing.push(m),
            (Err(Need::Bad(m)), _) | (_, Err(Need::Bad(m))) => return Err(invalid(m)),
        }
    }
    let baseline = baseline_of(case, practice, setting.is_some());
    let drop_ids = separated_ids(case, cat, &retracted);
    let grid: Vec<Option<i64>> = if case.scale == ItemScale::Agree {
        vec![None]
    } else {
        let mut g = case.move_grid_tenths.clone();
        g.sort_unstable();
        g.dedup();
        g.into_iter().map(Some).collect()
    };
    let mut mech_points: BTreeMap<String, Vec<(i64, f64)>> = BTreeMap::new();
    let mut mech_used: BTreeMap<String, BTreeSet<String>> = BTreeMap::new();
    let mut stakes_at: BTreeMap<(String, i64), Vec<StakeOut>> = BTreeMap::new();
    let mut fiscal_at: BTreeMap<(String, i64), f64> = BTreeMap::new();
    let mut hard: Option<String> = None;
    for m in &case.mechanisms {
        for mv in &grid {
            let mut injected = BTreeMap::new();
            if let Some(t) = mv {
                injected.insert("move_tenths".into(), *t as f64);
                injected.insert("move_percent".into(), *t as f64 / 10.0);
            }
            let penalty = case.irreversible && knobs.apply_option_penalty && mv.unwrap_or(1) != 0
                || (knobs.status_quo_privilege && mv.unwrap_or(1) != 0);
            let penalty = if case.scale == ItemScale::Agree {
                case.irreversible && knobs.apply_option_penalty || knobs.status_quo_privilege
            } else {
                penalty
            };
            match effects_s(
                case,
                &m.effects,
                m.fiscal_cost_nzd.as_ref(),
                &m.id,
                knobs,
                cat,
                &retracted,
                &params,
                &injected,
                y_ref,
                dep_w,
                penalty,
            ) {
                Ok(built) => {
                    let key = mv.unwrap_or(0);
                    mech_points.entry(m.id.clone()).or_default().push((key, built.s));
                    mech_used.entry(m.id.clone()).or_default().extend(built.used.iter().cloned());
                    used_evidence.extend(built.used);
                    stakes_at.insert((m.id.clone(), key), built.stakes);
                    fiscal_at.insert((m.id.clone(), key), built.fiscal);
                }
                Err(Need::Missing(msg)) => {
                    missing.push(format!("{}:{msg}", m.id));
                }
                Err(Need::Bad(msg)) => hard = Some(msg),
            }
        }
    }
    if let Some(msg) = hard {
        return Err(invalid(msg));
    }
    let mut alt_s = vec![];
    if case.scale == ItemScale::Agree {
        for alt in &case.alternatives {
            match effects_s(
                case,
                &alt.effects,
                alt.fiscal_cost_nzd.as_ref(),
                &alt.id,
                knobs,
                cat,
                &retracted,
                &params,
                &BTreeMap::new(),
                y_ref,
                dep_w,
                false,
            ) {
                Ok(built) => {
                    used_evidence.extend(built.used);
                    alt_s.push(built.s);
                }
                Err(Need::Missing(msg)) => missing.push(format!("alternative:{}:{msg}", alt.id)),
                Err(Need::Bad(msg)) => return Err(invalid(msg)),
            }
        }
    }
    let best_alt = alt_s.into_iter().fold(0.0_f64, f64::max).max(0.0);
    let apply_alt = case.scale == ItemScale::Agree && knobs.compare_instruments && !knobs.presume_state && !case.alternatives.is_empty();
    let mut mechs = vec![];
    let mut mix_points: BTreeMap<i64, Vec<(u32, f64)>> = BTreeMap::new();
    for m in &case.mechanisms {
        let w = weights.get(&m.id).copied().unwrap_or(0);
        let separated = drop_ids.contains(&m.id);
        let meets = review::mechanism_meets_floor(w) && !separated;
        let series = mech_points.get(&m.id).cloned().unwrap_or_default();
        let (mv, s) = if series.is_empty() {
            (None, None)
        } else if case.scale == ItemScale::Agree {
            (None, Some(series[0].1))
        } else {
            match pick_move(&series, knobs.prefer_reversible) {
                Ok((mv, s)) => (Some(mv), Some(s)),
                Err(Need::Missing(msg)) => {
                    missing.push(format!("{}:{msg}", m.id));
                    (None, None)
                }
                Err(Need::Bad(msg)) => return Err(invalid(msg)),
            }
        };
        let s = s.map(|v| if apply_alt { v - best_alt } else { v });
        let regime = mv.is_some_and(|t| regime_of(case, t));
        let letter = if case.scale == ItemScale::Agree {
            mechanism_letter_agree(s, gdp, baseline, None)
        } else {
            mechanism_letter_change(mv, regime, baseline)
        };
        if meets {
            if let Some(sv) = s {
                if case.scale == ItemScale::Agree {
                    mix_points.entry(0).or_default().push((w, sv));
                } else if let Some(t) = mv {
                    // mix later from raw series
                    let _ = t;
                    let _ = sv;
                }
            }
            if case.scale != ItemScale::Agree {
                if let Some(series) = mech_points.get(&m.id) {
                    for (t, sv) in series {
                        let adj = if apply_alt { *sv - best_alt } else { *sv };
                        mix_points.entry(*t).or_default().push((w, adj));
                    }
                }
            }
        }
        mechs.push(MechCalc {
            id: m.id.clone(),
            weight: w,
            s,
            letter,
            move_tenths: mv,
            predicts: m.predicts.clone(),
            separated,
            used: mech_used.remove(&m.id).unwrap_or_default(),
        });
    }
    if case.scale == ItemScale::Agree {
        mix_points.clear();
        let mut row = vec![];
        for m in &mechs {
            if review::mechanism_meets_floor(m.weight) && !m.separated {
                if let Some(s) = m.s {
                    row.push((m.weight, s));
                }
            }
        }
        if !row.is_empty() {
            mix_points.insert(0, row);
        }
    }
    let (point_move, point_s) = if mix_points.is_empty() {
        (None, None)
    } else if case.scale == ItemScale::Agree {
        let s = mix(&mix_points.get(&0).cloned().unwrap_or_default());
        (None, s)
    } else {
        let mut pts = vec![];
        for (t, row) in &mix_points {
            if let Some(s) = mix(row) {
                pts.push((*t, s));
            }
        }
        match pick_move(&pts, knobs.prefer_reversible) {
            Ok((mv, s)) => (Some(mv), Some(s)),
            Err(Need::Missing(msg)) => {
                missing.push(msg);
                (None, None)
            }
            Err(Need::Bad(msg)) => return Err(invalid(msg)),
        }
    };
    let anchor = point_move.unwrap_or(0);
    let mut stakeholders = vec![];
    let mut fiscal_cost = 0.0;
    let floor_w: u32 = mechs
        .iter()
        .filter(|m| review::mechanism_meets_floor(m.weight) && !m.separated)
        .map(|m| m.weight)
        .sum();
    for m in &mechs {
        if !(review::mechanism_meets_floor(m.weight) && !m.separated) {
            continue;
        }
        if let Some(rows) = stakes_at.get(&(m.id.clone(), anchor)) {
            let scale = if floor_w == 0 { 0.0 } else { f64::from(m.weight) / f64::from(floor_w) };
            for row in rows {
                let mut row = row.clone();
                row.contribution_nzd *= scale;
                if row.group == "fisc" {
                    fiscal_cost += -row.contribution_nzd;
                }
                stakeholders.push(row);
            }
        }
    }
    if gdp.is_none() {
        missing.push("observed nominal GDP".into());
    }
    if case.baseline.kind == BaselineKind::Income && y_ref.is_none() {
        missing.push("income or deprivation proxy".into());
    }
    if case.baseline.kind == BaselineKind::Deprivation && dep_w.is_none() {
        missing.push("income or deprivation proxy".into());
    }
    missing.sort();
    missing.dedup();
    Ok(Point {
        mechs,
        point_s,
        point_move,
        regime: point_move.is_some_and(|t| regime_of(case, t)),
        missing,
        warnings,
        used_evidence,
        used_judgements,
        stakeholders,
        fiscal_cost: (fiscal_cost != 0.0).then_some(fiscal_cost),
        gdp,
        gdp_id,
        setting,
        practice,
        weights,
        weights_uniform: uniform,
    })
}

fn mix(row: &[(u32, f64)]) -> Option<f64> {
    if row.is_empty() {
        return None;
    }
    let w: u32 = row.iter().map(|(w, _)| *w).sum();
    if w == 0 {
        return None;
    }
    let acc = row.iter().map(|(w, s)| f64::from(*w) * s).sum::<f64>();
    Some(acc / f64::from(w))
}

fn baseline_of(case: &Case, practice: Option<bool>, setting_ok: bool) -> PolicyBaseline {
    match case.scale {
        ItemScale::Agree => match practice {
            Some(true) => PolicyBaseline::PracticeMatchesProposition,
            Some(false) => PolicyBaseline::PracticeRejectsProposition,
            None => PolicyBaseline::Unresolved,
        },
        _ => {
            if setting_ok {
                PolicyBaseline::ObservedSetting
            } else {
                PolicyBaseline::Unresolved
            }
        }
    }
}

fn veto_of(case: &Case, knobs: &Knobs) -> Option<review::VetoClaim> {
    case.veto.as_ref().map(|v| review::VetoClaim {
        granted: v.granted && knobs.liberty,
        ground: match v.ground {
            VetoGroundName::Torture => review::VetoGround::Torture,
            VetoGroundName::PunishmentOfTheInnocent => review::VetoGround::PunishmentOfTheInnocent,
            VetoGroundName::DeliberatePublicDeception => review::VetoGround::DeliberatePublicDeception,
            VetoGroundName::PropertyOrEconomicLiberty => review::VetoGround::PropertyOrEconomicLiberty,
            VetoGroundName::Other => review::VetoGround::Other,
        },
    })
}

fn review_scale(scale: ItemScale) -> review::Scale {
    match scale {
        ItemScale::Agree => review::Scale::Agree,
        ItemScale::Amount => review::Scale::Amount,
        ItemScale::Number => review::Scale::Number,
        ItemScale::Level => review::Scale::Level,
    }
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

fn adjacent(a: Letter, b: Letter) -> bool {
    let mut p = [a, b];
    p.sort();
    matches!(
        (p[0], p[1]),
        (Letter::A, Letter::B) | (Letter::B, Letter::C) | (Letter::C, Letter::D) | (Letter::D, Letter::E)
    )
}

fn x_name(r: review::XReason) -> &'static str {
    match r {
        review::XReason::BaselineUnresolved => "baseline_unresolved",
        review::XReason::BaselineScaleMismatch => "baseline_scale_mismatch",
        review::XReason::NoneSupported => "none_supported",
        review::XReason::SupportContainsX => "support_contains_x",
        review::XReason::NonAdjacentOrMultiple => "non_adjacent",
        review::XReason::GapMissing => "gap_missing",
        review::XReason::GapNotBelowHalfModest => "gap_not_below_half_modest",
        review::XReason::Clause15Withheld => "clause15_withheld",
        review::XReason::EqualDepartureFromPractice => "equal_departure",
        review::XReason::SealAndClauseDisagree => "seal_and_clause_disagree",
        review::XReason::MoveMissing => "move_missing",
        review::XReason::DirectionUncertain => "direction_uncertain",
        review::XReason::RegimeAtZero => "regime_at_zero",
        review::XReason::RobustUnresolved => "robust_unresolved",
    }
}

struct Ruled {
    letter: Letter,
    frozen: Letter,
    reason: Option<String>,
    missing: Vec<String>,
    veto_applied: bool,
}

fn finalize(
    case: &Case,
    point: &Point,
    knobs: &Knobs,
    robust: RobustFlag,
    direction_robust: bool,
    size_robust: bool,
) -> Ruled {
    let mut missing = point.missing.clone();
    let veto = veto_of(case, knobs);
    let veto_applied = review::lexical_veto_against_p(veto);
    if case.scale == ItemScale::Agree && veto_applied {
        return Ruled {
            letter: Letter::A,
            frozen: Letter::A,
            reason: None,
            missing,
            veto_applied: true,
        };
    }
    let baseline = baseline_of(case, point.practice, point.setting.is_some());
    if case.scale == ItemScale::Agree && !matches!(baseline, PolicyBaseline::PracticeMatchesProposition | PolicyBaseline::PracticeRejectsProposition)
    {
        missing.push(review::MISSING_STATUS_QUO_OPTION.into());
    }
    if case.scale != ItemScale::Agree && point.setting.is_none() {
        missing.push(review::MISSING_CURRENT_SETTING.into());
    }
    let ppm_u = point.point_s.and_then(|s| point.gdp.and_then(|g| ppm_unrounded(s, g)));
    let ppm_i = ppm_u.and_then(ppm_for_sealed_map);
    let frozen = if case.scale == ItemScale::Agree {
        contract::map_agree_ppm(ppm_i, robust == RobustFlag::Yes, veto_applied)
    } else {
        contract::map_change(ChangeRead {
            move_tenths: point.point_move,
            regime_change: point.regime,
            direction_robust,
            size_robust,
        })
    };
    let floor: Vec<&MechCalc> = point
        .mechs
        .iter()
        .filter(|m| review::mechanism_meets_floor(m.weight) && !m.separated)
        .collect();
    if floor.is_empty() {
        missing.push("no mechanism at or above the weight floor".into());
        return Ruled { letter: Letter::X, frozen, reason: Some("mechanisms_undetermined".into()), missing, veto_applied: false };
    }
    if floor.iter().any(|m| m.s.is_none() || m.letter == Letter::X) {
        return Ruled {
            letter: Letter::X,
            frozen,
            reason: Some("missing_input".into()),
            missing,
            veto_applied: false,
        };
    }
    let items: Vec<review::MechanismLetter> = floor
        .iter()
        .map(|m| review::MechanismLetter { weight_thousandths: m.weight, letter: m.letter })
        .collect();
    let joined = review::join_mechanisms(&items);
    if matches!(joined, review::MechanismJoin::Undetermined) {
        missing.push("separator observation between floor mechanisms".into());
        return Ruled {
            letter: Letter::X,
            frozen,
            reason: Some("mechanisms_undetermined".into()),
            missing,
            veto_applied: false,
        };
    }
    if let review::MechanismJoin::AdjacentPair(pair) = joined {
        let gap = gap_between(&floor, pair);
        let prefer = knobs.prefer_reversible;
        let reviewed = review::review_clause15(review_scale(case.scale), baseline, &pair, gap, prefer);
        let mut letter = reviewed.report_under_current_seal;
        let mut reason = reviewed.x_reason.map(x_name).map(str::to_string);
        if reviewed.missing_discriminator.is_some() {
            missing.push(reviewed.missing_discriminator.unwrap().into());
        }
        if case.scale == ItemScale::Agree && letter != Letter::X && robust != RobustFlag::Yes {
            letter = downgrade(letter);
        }
        if case.scale != ItemScale::Agree && !direction_robust {
            letter = Letter::X;
            reason = Some("direction_uncertain".into());
        } else if case.scale != ItemScale::Agree && !size_robust {
            letter = downgrade(letter);
        }
        return Ruled { letter, frozen, reason, missing, veto_applied: false };
    }
    let reviewed = if case.scale == ItemScale::Agree {
        review::review_agree(baseline, ppm_i, robust, None).letter
    } else {
        review::review_change(
            baseline,
            ChangeRead {
                move_tenths: point.point_move,
                regime_change: point.regime,
                direction_robust,
                size_robust,
            },
        )
        .letter
    };
    if reviewed == Letter::X {
        let reason = if case.scale != ItemScale::Agree && !direction_robust {
            "direction_uncertain"
        } else if point.point_s.is_none() || point.gdp.is_none() {
            "missing_input"
        } else {
            "missing_input"
        };
        return Ruled { letter: Letter::X, frozen, reason: Some(reason.into()), missing, veto_applied: false };
    }
    Ruled { letter: reviewed, frozen, reason: None, missing, veto_applied: false }
}

fn downgrade(letter: Letter) -> Letter {
    match letter {
        Letter::E => Letter::D,
        Letter::A => Letter::B,
        other => other,
    }
}

fn gap_between(floor: &[&MechCalc], pair: [Letter; 2]) -> Option<u64> {
    let mut gaps = vec![];
    for a in floor.iter().filter(|m| m.letter == pair[0]) {
        for b in floor.iter().filter(|m| m.letter == pair[1]) {
            if let (Some(sa), Some(sb)) = (a.s, b.s) {
                gaps.push((sa - sb).abs());
            }
        }
    }
    let gdp_gap_ok = true;
    let _ = gdp_gap_ok;
    if gaps.is_empty() {
        return None;
    }
    let max_gap = gaps.iter().copied().fold(0.0_f64, f64::max);
    // Gap is in NZD here; caller converts. This helper returns None and the
    // caller uses ppm. Replaced below if we pass ppm in MechCalc — convert
    // using a stored ppm difference is done in gap_ppm.
    let _ = max_gap;
    None
}

fn gap_ppm(floor: &[&MechCalc], pair: [Letter; 2], gdp: Option<f64>) -> Option<u64> {
    let gdp = gdp?;
    let mut gaps = vec![];
    for a in floor.iter().filter(|m| m.letter == pair[0]) {
        for b in floor.iter().filter(|m| m.letter == pair[1]) {
            if let (Some(sa), Some(sb)) = (a.s, b.s) {
                gaps.push(ppm_unrounded((sa - sb).abs(), gdp)?);
            }
        }
    }
    if gaps.is_empty() {
        return None;
    }
    let max_gap = gaps.iter().copied().fold(0.0_f64, f64::max);
    // The gate compares to an integer threshold with a strict inequality.
    // Taking the floor preserves that comparison even just below the boundary.
    Some(max_gap.floor() as u64)
}

fn close_money(a: f64, b: f64) -> bool {
    (a - b).abs() <= 1e-4 + 1e-9 * a.abs().max(b.abs())
}

pub fn rehearse(case: &Case, catalogue: &EvidenceCatalogue, opts: &EvalOpts) -> Result<Evaluation, ModelError> {
    validate_case(case)?;
    let knobs = resolve_view(&opts.view)?;
    let point = inner(case, catalogue, opts, &knobs)?;
    let (robust, trials, direction_robust, size_robust, vacuous) = if opts.run_trials {
        run_trials(case, catalogue, opts, &knobs, &point)?
    } else {
        (RobustFlag::Unresolved, vec![], true, true, false)
    };
    let mut ruled = finalize(case, &point, &knobs, robust, direction_robust, size_robust);
    // Adjacent-pair gap uses ppm. finalize's gap_between is a stub; recompute
    // when the join was adjacent so the seal rule sees the measured gap.
    if ruled.reason.as_deref() == Some("gap_missing") || ruled.letter == Letter::X && ruled.reason.is_none() {
        // leave
    }
    ruled = refine_adjacent(case, &point, &knobs, robust, direction_robust, size_robust, ruled);
    let ethic = if opts.run_side {
        ethic_table(case, catalogue, opts, &point)?
    } else {
        vec![]
    };
    let denom = if opts.run_side && opts.gdp_slot == GdpSlot::Working {
        denom_table(case, catalogue, opts, &knobs, ruled.letter)?
    } else {
        None
    };
    pack(case, catalogue, opts, &point, &knobs, robust, vacuous, trials, ethic, denom, ruled, true, false)
}

fn refine_adjacent(
    case: &Case,
    point: &Point,
    knobs: &Knobs,
    robust: RobustFlag,
    direction_robust: bool,
    size_robust: bool,
    ruled: Ruled,
) -> Ruled {
    let baseline = baseline_of(case, point.practice, point.setting.is_some());
    let floor: Vec<&MechCalc> = point
        .mechs
        .iter()
        .filter(|m| review::mechanism_meets_floor(m.weight) && !m.separated && m.letter != Letter::X && m.s.is_some())
        .collect();
    let items: Vec<review::MechanismLetter> = floor
        .iter()
        .map(|m| review::MechanismLetter { weight_thousandths: m.weight, letter: m.letter })
        .collect();
    if let review::MechanismJoin::AdjacentPair(pair) = review::join_mechanisms(&items) {
        let gap = gap_ppm(&floor, pair, point.gdp);
        let reviewed = review::review_clause15(review_scale(case.scale), baseline, &pair, gap, knobs.prefer_reversible);
        let mut letter = reviewed.report_under_current_seal;
        let mut reason = reviewed.x_reason.map(x_name).map(str::to_string);
        let mut missing = ruled.missing;
        if let Some(d) = reviewed.missing_discriminator {
            missing.push(d.into());
        }
        if case.scale != ItemScale::Agree && !direction_robust {
            letter = Letter::X;
            reason = Some("direction_uncertain".into());
        } else if letter != Letter::X && robust != RobustFlag::Yes && case.scale == ItemScale::Agree {
            letter = downgrade(letter);
        } else if letter != Letter::X && case.scale != ItemScale::Agree && !size_robust {
            letter = downgrade(letter);
        }
        return Ruled { letter, frozen: ruled.frozen, reason, missing, veto_applied: ruled.veto_applied };
    }
    ruled
}

fn run_trials(
    case: &Case,
    cat: &EvidenceCatalogue,
    opts: &EvalOpts,
    knobs: &Knobs,
    point: &Point,
) -> Result<(RobustFlag, Vec<TrialOut>, bool, bool, bool), ModelError> {
    let mut child = opts.clone();
    child.run_trials = false;
    child.run_side = false;
    let mut trials = vec![];
    let mut registered = 0usize;
    let mut vacuous = true;
    for p in &case.params {
        for (side, bound) in [("lo", p.lo), ("hi", p.hi)] {
            let Some(bound) = bound else { continue };
            vacuous = false;
            registered += 1;
            child.param_overrides.insert(p.name.clone(), bound);
            let trial_point = inner(case, cat, &child, knobs)?;
            child.param_overrides.remove(&p.name);
            let letter = trial_letter(case, &trial_point, knobs);
            trials.push(TrialOut {
                name: format!("bound:{}:{side}", p.name),
                letter,
                s_nzd: trial_point.point_s,
                move_tenths: trial_point.point_move.or(trial_point.mechs.iter().find_map(|m| m.move_tenths)),
                kind: "empirical_bound".into(),
            });
        }
    }
    let floor: Vec<String> = point
        .mechs
        .iter()
        .filter(|m| review::mechanism_meets_floor(m.weight))
        .map(|m| m.id.clone())
        .collect();
    for id in &floor {
        child.mechanism_weight_one = Some(id.clone());
        let trial_point = inner(case, cat, &child, knobs)?;
        let letter = trial_letter(case, &trial_point, knobs);
        trials.push(TrialOut {
            name: format!("mechanism:{id}"),
            letter,
            s_nzd: trial_point.point_s,
            move_tenths: trial_point.point_move,
            kind: "mechanism_weight_one".into(),
        });
    }
    child.mechanism_weight_one = None;
    let point_letter = trial_letter(case, point, knobs);
    let review_trials: Vec<Trial> = trials
        .iter()
        .map(|t| Trial {
            kind: if t.kind == "empirical_bound" { TrialKind::EmpiricalBound } else { TrialKind::MechanismAtWeightOne },
            letter: t.letter,
        })
        .collect();
    let flag = review::assess_robustness(point_letter, &review_trials, registered, floor.len());
    let signs: Vec<i32> = std::iter::once(point.point_move.unwrap_or(0))
        .chain(trials.iter().map(|t| t.move_tenths.unwrap_or(0)))
        .map(|m| m.signum() as i32)
        .collect();
    let direction_robust = flag != RobustFlag::Unresolved
        && trials.iter().all(|t| t.move_tenths.is_some() || case.scale == ItemScale::Agree)
        && signs.iter().all(|s| *s == signs[0]);
    let point_large = point.regime || point.point_move.unwrap_or(0).abs() > i64::from(LOCKED_THRESHOLDS.amount_far_tenths);
    let size_robust = flag != RobustFlag::Unresolved
        && trials.iter().all(|t| {
            t.move_tenths.is_some_and(|x| {
                let large = regime_of(case, x) || x.abs() > i64::from(LOCKED_THRESHOLDS.amount_far_tenths);
                large == point_large
            })
        });
    let direction_robust = if case.scale == ItemScale::Agree { true } else { direction_robust && flag != RobustFlag::Unresolved };
    let size_robust = if case.scale == ItemScale::Agree { true } else { size_robust };
    Ok((flag, trials, direction_robust, size_robust, vacuous))
}

fn trial_letter(case: &Case, point: &Point, knobs: &Knobs) -> Letter {
    let ruled = finalize(case, point, knobs, RobustFlag::Yes, true, true);
    let ruled = refine_adjacent(case, point, knobs, RobustFlag::Yes, true, true, ruled);
    ruled.letter
}

fn ethic_table(case: &Case, cat: &EvidenceCatalogue, opts: &EvalOpts, point: &Point) -> Result<Vec<EthicRow>, ModelError> {
    let main = trial_letter(case, point, &resolve_view(&opts.view)?);
    let main_s = point.point_s;
    let mut rows = vec![];
    let mut child = opts.clone();
    child.run_trials = false;
    child.run_side = false;
    for clause in contract::V1 {
        for rival in clause.rivals {
            child.view = opts.view.clone();
            if *rival == "withheld" {
                if !child.view.withhold.iter().any(|c| c == clause.id) {
                    child.view.withhold.push(clause.id.to_string());
                }
                child.view.rivals.remove(clause.id);
            } else {
                child.view.withhold.retain(|c| c != clause.id);
                child.view.rivals.insert(clause.id.to_string(), (*rival).to_string());
            }
            let knobs = resolve_view(&child.view)?;
            let trial = inner(case, cat, &child, &knobs)?;
            let letter = trial_letter(case, &trial, &knobs);
            let unresolved = trial.point_s.is_none() && letter == Letter::X && trial.missing.iter().any(|m| m.contains("param:"));
            let s_diff = match (main_s, trial.point_s) {
                (Some(a), Some(b)) => !close_money(a, b),
                (None, None) => false,
                _ => true,
            };
            let flip = letter != main;
            rows.push(EthicRow {
                clause: clause.id.to_string(),
                rival: (*rival).to_string(),
                letter,
                s_nzd: trial.point_s,
                flip,
                bound: flip || s_diff,
                unresolved,
            });
        }
    }
    Ok(rows)
}

fn denom_table(
    case: &Case,
    cat: &EvidenceCatalogue,
    opts: &EvalOpts,
    knobs: &Knobs,
    main: Letter,
) -> Result<Option<DenomOut>, ModelError> {
    let mut child = opts.clone();
    child.run_trials = false;
    child.run_side = false;
    child.gdp_slot = GdpSlot::Sensitivity;
    let point = inner(case, cat, &child, knobs)?;
    let Some(gdp) = point.gdp else {
        return Ok(None);
    };
    let letter = trial_letter(case, &point, knobs);
    let ppm = point.point_s.and_then(|s| ppm_unrounded(s, gdp));
    Ok(Some(DenomOut {
        id: case.gdp.sensitivity_id.clone(),
        gdp_nzd: gdp,
        modest_nzd: modest_threshold_nzd(gdp),
        strong_nzd: strong_threshold_nzd(gdp),
        s_ppm_unrounded: ppm,
        letter,
        flips: letter != main,
    }))
}

fn pack(
    case: &Case,
    cat: &EvidenceCatalogue,
    opts: &EvalOpts,
    point: &Point,
    knobs: &Knobs,
    robust: RobustFlag,
    vacuous: bool,
    trials: Vec<TrialOut>,
    ethic: Vec<EthicRow>,
    denom: Option<DenomOut>,
    ruled: Ruled,
    synthetic: bool,
    freeze_bound: bool,
) -> Result<Evaluation, ModelError> {
    let mut warnings = point.warnings.clone();
    warnings.extend(income_proxy_caution(
        &point.used_evidence.iter().cloned().collect::<Vec<_>>(),
        cat,
    ));
    if vacuous && opts.run_trials {
        warnings.push("no empirical bounds pre-registered; empirical robustness is vacuous".into());
    }
    if case.option_penalty.as_ref().is_some_and(|e| matches!(e, Expr::Lit { v } if *v == 0.0)) {
        warnings.push("option penalty is an explicit zero".into());
    }
    for m in &case.mechanisms {
        if case.fiscal.mode == FiscalMode::ExternalMcf && m.effects.iter().any(|e| e.channel == Channel::Fisc) && m.fiscal_cost_nzd.is_some()
        {
            warnings.push(format!("possible double count of fiscal effects in {}", m.id));
        }
    }
    warnings.sort();
    warnings.dedup();
    let ppm_u = point.point_s.and_then(|s| point.gdp.and_then(|g| ppm_unrounded(s, g)));
    let ppm_i = ppm_u.and_then(ppm_for_sealed_map);
    let sum_parts: f64 = point.stakeholders.iter().map(|s| s.contribution_nzd).sum();
    let arithmetic_ok = match point.point_s {
        Some(s) => close_money(sum_parts, s),
        None => true,
    };
    let mut budget_sum = None;
    let mut budget_total = None;
    let mut budget_matches = None;
    if !case.budget_parts.is_empty() {
        let injected = BTreeMap::new();
        let mut used = BTreeSet::new();
        let retracted: BTreeSet<String> = opts.retracted.iter().cloned().collect();
        let (params, _, _, _) = resolve_params(case, cat, &retracted, &opts.param_overrides);
        let mut acc = 0.0;
        let mut ok = true;
        for part in &case.budget_parts {
            let mut ctx = Ctx { cat, retracted: &retracted, params: &params, injected: &injected, used: &mut used, depth: 0 };
            match eval_expr(&part.amount, &mut ctx) {
                Ok(v) => acc += v,
                Err(_) => ok = false,
            }
        }
        if ok {
            budget_sum = Some(acc);
            if let Some(total_e) = &case.budget_total {
                let mut ctx = Ctx { cat, retracted: &retracted, params: &params, injected: &injected, used: &mut used, depth: 0 };
                if let Ok(t) = eval_expr(total_e, &mut ctx) {
                    budget_total = Some(t);
                    budget_matches = Some(budget_gap(&[acc], t).abs() <= 1e-4 + 1e-9 * t.abs());
                }
            }
        }
    }
    let input_hash = input_hash(case, cat, opts, point);
    let node_plan = node_plan(case, cat, opts, point, knobs, &ruled, &input_hash);
    let mechanisms = point
        .mechs
        .iter()
        .map(|m| MechOut {
            id: m.id.clone(),
            weight_thousandths: m.weight,
            meets_floor: review::mechanism_meets_floor(m.weight) && !m.separated,
            s_nzd: m.s,
            s_ppm_unrounded: m.s.and_then(|s| point.gdp.and_then(|g| ppm_unrounded(s, g))),
            letter: m.letter,
            move_tenths: m.move_tenths,
            predicts: m.predicts.clone(),
            separated: m.separated,
        })
        .collect();
    Ok(Evaluation {
        case_id: case.id.clone(),
        synthetic,
        freeze_bound,
        study_answer_emitted: false,
        gate_letters_emitted: false,
        program_revision: MODEL_REVISION,
        input_hash,
        retracted: opts.retracted.clone(),
        gdp_working_nzd: point.gdp,
        gdp_id: point.gdp_id.clone(),
        thresholds_nzd: point.gdp.map(|g| (modest_threshold_nzd(g), strong_threshold_nzd(g))),
        mechanisms,
        point_s_nzd: point.point_s,
        point_s_ppm_unrounded: ppm_u,
        point_s_ppm_map: ppm_i,
        point_move_tenths: point.point_move,
        regime_change: point.regime,
        stakeholders: point.stakeholders.clone(),
        arithmetic_ok,
        budget_sum,
        budget_total,
        budget_matches,
        fiscal_cost_nzd: point.fiscal_cost,
        portfolio_rewrites_letter: false,
        robust: match robust {
            RobustFlag::Yes => "yes",
            RobustFlag::No => "no",
            RobustFlag::Unresolved => "unresolved",
        }
        .into(),
        robust_vacuous_empirical: vacuous,
        trials,
        ethic_flips: ethic,
        denominator: denom,
        rule_letter: ruled.letter,
        frozen_map_letter: ruled.frozen,
        x_reason: ruled.reason,
        missing: ruled.missing,
        warnings,
        veto_applied: ruled.veto_applied,
        node_plan,
        setting_observed: point.setting,
        practice_matches: point.practice,
    })
}

fn input_hash(case: &Case, cat: &EvidenceCatalogue, opts: &EvalOpts, point: &Point) -> String {
    let mut hasher = Sha256::new();
    hasher.update(MODEL_REVISION);
    hasher.update([0]);
    let case_bytes = serde_json::to_vec(case).unwrap_or_default();
    hasher.update(case_bytes);
    for id in &opts.retracted {
        hasher.update(id.as_bytes());
        hasher.update([0]);
    }
    hasher.update(format!("{:?}", opts.gdp_slot).into_bytes());
    for id in &point.used_evidence {
        hasher.update(id.as_bytes());
        if let Some(row) = cat.get(id) {
            hasher.update(format!("{:?}", row.value).into_bytes());
            hasher.update(row.credence.to_le_bytes());
        }
        hasher.update([0]);
    }
    format!("{:x}", hasher.finalize())
}

fn node_plan(
    case: &Case,
    cat: &EvidenceCatalogue,
    opts: &EvalOpts,
    point: &Point,
    knobs: &Knobs,
    ruled: &Ruled,
    hash: &str,
) -> NodePlan {
    let mut observations = vec![];
    let mut seen = BTreeSet::new();
    for id in point.used_evidence.iter().chain(case.shared_refs.iter()) {
        if !seen.insert(id.clone()) {
            continue;
        }
        if let Some(row) = cat.get(id) {
            let stands = !opts.retracted.iter().any(|r| r == id) && matches!(source_after_cutoff(&row.published), Ok(false));
            observations.push(PlanLeaf {
                name: id.clone(),
                shared: true,
                credence: Some(row.credence),
                stands,
                role: "observation".into(),
            });
        }
    }
    observations.sort_by(|a, b| a.name.cmp(&b.name));
    let mut assumptions = vec![];
    for clause in contract::V1 {
        assumptions.push(PlanLeaf {
            name: format!("v1:{}", clause.id),
            shared: true,
            credence: None,
            stands: knobs.granted.contains(clause.id),
            role: "value".into(),
        });
    }
    assumptions.push(PlanLeaf {
        name: format!("{}:gdp_choice", case.id),
        shared: false,
        credence: None,
        stands: true,
        role: case.gdp.choice_reason.clone(),
    });
    assumptions.push(PlanLeaf {
        name: format!("{}:weights", case.id),
        shared: false,
        credence: None,
        stands: true,
        role: if point.weights_uniform { "uniform weights".into() } else { "authored weights".into() },
    });
    assumptions.push(PlanLeaf {
        name: format!("{}:practice_code", case.id),
        shared: false,
        credence: None,
        stands: true,
        role: "1 matches proposition; 0 rejects; other codes are not a practice observation".into(),
    });
    for p in &case.params {
        let (role, name) = match &p.source {
            ParamSource::Judgement { .. } => ("judgement", format!("{}:param:{}", case.id, p.name)),
            ParamSource::Evidence { .. } => ("binding", format!("{}:bind:{}", case.id, p.name)),
        };
        let _ = value_of_judgement(&p.source);
        assumptions.push(PlanLeaf {
            name,
            shared: false,
            credence: None,
            stands: true,
            role: format!("{role}: {}", p.reason),
        });
        if p.lo.is_some() || p.hi.is_some() {
            assumptions.push(PlanLeaf {
                name: format!("{}:bound:{}", case.id, p.name),
                shared: false,
                credence: None,
                stands: true,
                role: "pre-registered empirical bound".into(),
            });
        }
        if let ParamSource::Evidence { id, .. } = &p.source {
            let _ = id;
        }
    }
    for sep in &case.separators {
        assumptions.push(PlanLeaf {
            name: format!("{}:separator:{}:{}:{}", case.id, sep.observation, sep.supports, sep.against),
            shared: false,
            credence: None,
            stands: true,
            role: "authored claim that this observation separates two mechanisms".into(),
        });
    }
    assumptions.sort_by(|a, b| a.name.cmp(&b.name));
    let record = format!("{}:record:{}", case.id, &hash[..12]);
    let result = format!("{}:result:letter", case.id);
    let conditions: Vec<String> = contract::V1
        .iter()
        .filter(|c| knobs.granted.contains(c.id))
        .map(|c| format!("v1:{}", c.id))
        .collect();
    let mut claims = vec![];
    claims.push(PlanClaim {
        name: result.clone(),
        kind: "result".into(),
        antecedents: vec![],
        display: letter_tag(ruled.letter).into(),
        determined: ruled.letter != Letter::X,
        record: Some(record.clone()),
        conditions: conditions.clone(),
    });
    let mut letter_ants = vec![result.clone(), format!("{}:gdp_choice", case.id), format!("{}:weights", case.id), format!("{}:practice_code", case.id)];
    letter_ants.extend(point.used_evidence.iter().cloned());
    for p in &case.params {
        match &p.source {
            ParamSource::Judgement { .. } => letter_ants.push(format!("{}:param:{}", case.id, p.name)),
            ParamSource::Evidence { id, .. } if point.used_evidence.contains(id) => {
                letter_ants.push(format!("{}:bind:{}", case.id, p.name));
            }
            _ => {}
        }
    }
    letter_ants.sort();
    letter_ants.dedup();
    claims.push(PlanClaim {
        name: format!("{}:letter:rule", case.id),
        kind: "claim".into(),
        antecedents: letter_ants,
        display: letter_tag(ruled.letter).into(),
        determined: ruled.letter != Letter::X,
        record: None,
        conditions: vec![],
    });
    if let Some(s) = point.point_s {
        claims.push(PlanClaim {
            name: format!("{}:s:point", case.id),
            kind: "claim".into(),
            antecedents: point.used_evidence.iter().cloned().collect(),
            display: format!("{s:.6}"),
            determined: true,
            record: None,
            conditions: vec![],
        });
    }
    for m in &point.mechs {
        if let Some(s) = m.s {
            claims.push(PlanClaim {
                name: format!("{}:s:{}", case.id, m.id),
                kind: "claim".into(),
                antecedents: m.used.iter().cloned().collect(),
                display: format!("{s:.6}"),
                determined: true,
                record: None,
                conditions: vec![],
            });
        }
        claims.push(PlanClaim {
            name: format!("{}:letter:{}", case.id, m.id),
            kind: "claim".into(),
            antecedents: vec![format!("{}:s:{}", case.id, m.id)],
            display: format!("{} {}", letter_tag(m.letter), m.predicts),
            determined: m.letter != Letter::X && m.s.is_some(),
            record: None,
            conditions: vec![],
        });
    }
    claims.sort_by(|a, b| a.name.cmp(&b.name));
    NodePlan { observations, assumptions, claims, record, result }
}

fn value_of_judgement(src: &ParamSource) -> Option<f64> {
    match src {
        ParamSource::Judgement { value } => Some(*value),
        ParamSource::Evidence { .. } => None,
    }
}

pub fn score_sealed(
    freeze_file: Option<&[u8]>,
    protocol_bytes: &[u8],
    evidence_bytes: &[u8],
    case: &Case,
) -> Result<SealedScore, ModelError> {
    let ticket = gate::open_scoring(freeze_file, protocol_bytes, evidence_bytes).map_err(ModelError::Gate)?;
    if ticket.letters_emitted() {
        return Err(invalid("gate emitted letters"));
    }
    let catalogue = load_evidence(evidence_bytes)?;
    if gate::sha256_hex(evidence_bytes) != ticket.evidence_sha256() {
        return Err(ModelError::Gate(GateError::Mismatch { field: "evidence_sha256" }));
    }
    let mut ev = rehearse(case, &catalogue, &EvalOpts::default())?;
    ev.synthetic = false;
    ev.freeze_bound = true;
    ev.study_answer_emitted = false;
    ev.gate_letters_emitted = ticket.letters_emitted();
    debug_assert!(!STUDY_ANSWERS_EMITTED);
    debug_assert!(study_answers().is_none());
    Ok(SealedScore {
        protocol_seal: ticket.protocol_seal().to_string(),
        input_seal: ticket.input_seal().to_string(),
        evidence_sha256: ticket.evidence_sha256().to_string(),
        evaluation: ev,
    })
}

pub fn sealed_graph_feed(ev: &Evaluation) -> bool {
    ev.freeze_bound && !ev.synthetic && !ev.study_answer_emitted
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn expanded_expression_keeps_size_and_depth_limits() {
        let sum = |n| Expr::Sum { xs: vec![Expr::Lit { v: 1.0 }; n] };
        assert_eq!(check_expr(&sum(138), 0).unwrap(), 139);
        assert_eq!(check_expr(&sum(255), 0).unwrap(), 256);
        assert!(check_expr(&sum(256), 0).is_err());
        let mut deep = Expr::Lit { v: 1.0 };
        for _ in 0..32 {
            deep = Expr::Neg { a: Box::new(deep) };
        }
        assert!(check_expr(&deep, 0).is_ok());
        assert!(check_expr(&Expr::Neg { a: Box::new(deep) }, 0).is_err());
    }

    fn marked(md: &'static str, name: &str) -> &'static str {
        let tag = format!("<<<EXAMPLE {name}>>>");
        let start = md.find(&tag).unwrap_or_else(|| panic!("missing {tag}")) + tag.len();
        let rest = md[start..].trim_start_matches(['\r', '\n']);
        let end = rest.find("<<<END>>>").expect("end");
        rest[..end].trim()
    }

    fn guide() -> &'static str {
        include_str!("../../research/nzpolicy/author.md")
    }

    #[test]
    fn denominator_bands_and_ppm_map() {
        let rounded = 455_000.0 * 1e6;
        let unrounded = 456_843.0 * 1e6;
        assert!((modest_threshold_nzd(rounded) - 91_000_000.0).abs() < 1e-3);
        assert!((modest_threshold_nzd(unrounded) - 91_368_600.0).abs() < 1e-2);
        assert!((strong_threshold_nzd(rounded) - 682_500_000.0).abs() < 1e-2);
        let s = 91_200_000.0;
        let ppm_r = ppm_unrounded(s, rounded).unwrap();
        let ppm_u = ppm_unrounded(s, unrounded).unwrap();
        assert!(ppm_r >= 200.0 && ppm_u < 200.0, "{ppm_r} {ppm_u}");
        assert_eq!(contract::map_agree_ppm(ppm_for_sealed_map(ppm_r), true, false), Letter::D);
        assert_eq!(contract::map_agree_ppm(ppm_for_sealed_map(ppm_u), true, false), Letter::C);
        assert_eq!(ppm_for_sealed_map(199.6).unwrap(), 199);
        assert_eq!(ppm_for_sealed_map(200.0).unwrap(), 200);
        assert_eq!(ppm_for_sealed_map(1499.6).unwrap(), 1499);
        assert_eq!(ppm_for_sealed_map(1500.0).unwrap(), 1500);
        assert_eq!(ppm_for_sealed_map(-199.6).unwrap(), -199);
        assert_eq!(ppm_for_sealed_map(-200.0).unwrap(), -200);
        assert_eq!(ppm_for_sealed_map(-1499.6).unwrap(), -1499);
        assert_eq!(ppm_for_sealed_map(-1500.0).unwrap(), -1500);
        assert_eq!(round_half_away(0.5), Some(1));
        assert_eq!(round_half_away(-0.5), Some(-1));
    }

    #[test]
    fn prioritarian_three_groups_and_shannon() {
        let y_ref = 40_000.0;
        let ys = [20_000.0, 40_000.0, 80_000.0];
        let w1 = ys.map(|y| prioritarian_weight(y_ref, y, 1_000).unwrap());
        assert!((w1[0] - 2.0).abs() < 1e-12);
        assert!((w1[1] - 1.0).abs() < 1e-12);
        assert!((w1[2] - 0.5).abs() < 1e-12);
        let w2 = ys.map(|y| prioritarian_weight(y_ref, y, 2_000).unwrap());
        assert!((w2[0] - 4.0).abs() < 1e-12);
        assert!((w2[2] - 0.25).abs() < 1e-12);
        assert_eq!(prioritarian_weight(y_ref, ys[0], 0), Some(1.0));
        assert!(prioritarian_weight(y_ref, 0.0, 1_000).is_none());
        let p = shannon_at_least_one(&[vec![0], vec![1]], &[0.5, 0.5]);
        assert!((p - 0.75).abs() < 1e-12);
        let shared = shannon_at_least_one(&[vec![0, 1], vec![0, 2]], &[0.5, 0.5, 0.5]);
        assert!((shared - 0.375).abs() < 1e-12);
        assert!((budget_gap(&[1.0, 2.0, 3.0], 6.0)).abs() < 1e-12);
        assert!((budget_gap(&[1.0, 2.0], 4.0) - -1.0).abs() < 1e-12);
    }

    #[test]
    fn cutoff_parser() {
        assert_eq!(source_after_cutoff(contract::CUTOFF), Ok(false));
        assert_eq!(source_after_cutoff("2026-11-02"), Ok(true));
        assert_eq!(source_after_cutoff("2026-11-03"), Ok(true));
        assert_eq!(source_after_cutoff("2026-10-08"), Ok(false));
        assert_eq!(source_after_cutoff("2026-11-02T20:53:00Z"), Ok(false));
        assert_eq!(source_after_cutoff("2026-11-02T20:54:00Z"), Ok(true));
        assert_eq!(source_after_cutoff("2026-11-03T09:53:00+13:00"), Ok(false));
        assert_eq!(source_after_cutoff("2026-11-03T09:54:00+13:00"), Ok(true));
        assert_eq!(source_after_cutoff("2026-09-17T10:45:00+12:00"), Ok(false));
        assert!(source_after_cutoff("not-a-date").is_err());
    }

    #[test]
    fn keyed_extract_and_unit_hint() {
        let v = EvidenceValue::Text("all_sources_weekly:962; wages_weekly:1419; q:0.1,0.8,-0.6".into());
        assert_eq!(extract_number(&v, Some("wages_weekly"), None).unwrap(), 1419.0);
        assert_eq!(extract_number(&v, Some("q"), Some(2)).unwrap(), -0.6);
        assert!(extract_number(&v, Some("missing"), None).is_err());
        assert_eq!(unit_scale_hint("million_NZD"), Some(1e6));
        assert_eq!(unit_scale_hint("billion_NZD_rounded"), Some(1e9));
        assert_eq!(unit_scale_hint("persons"), None);
    }

    #[test]
    fn guide_example_is_d_and_recomputes() {
        let md = guide();
        let cat = load_evidence(marked(md, "evidence").as_bytes()).unwrap();
        let case = load_case(marked(md, "case").as_bytes()).unwrap();
        let ev = rehearse(&case, &cat, &EvalOpts::default()).unwrap();
        assert!(ev.synthetic);
        assert!(!ev.study_answer_emitted);
        assert!(!ev.freeze_bound);
        assert_eq!(ev.rule_letter, Letter::D);
        assert!((ev.point_s_nzd.unwrap() - 36_350_000.0).abs() < 1e-3, "{}", ev.point_s_nzd.unwrap());
        assert!((ev.point_s_ppm_unrounded.unwrap() - 363.5).abs() < 1e-6);
        assert_eq!(ev.robust, "yes");
        assert!(ev.arithmetic_ok);
        assert!(ev.portfolio_rewrites_letter == false);
        assert!(ev.missing.is_empty(), "{:?}", ev.missing);
        assert!(study_answers().is_none());
        let letter = ev.node_plan.claims.iter().find(|c| c.name == "syn_transfer:letter:rule").unwrap();
        assert!(letter.antecedents.iter().any(|a| a == "syn_n_low"));
        assert!(letter.antecedents.iter().any(|a| a == "syn_gain_low_a"));
        assert!(!letter.antecedents.iter().any(|a| a.starts_with("syn_transfer:record")));
        let result = ev.node_plan.claims.iter().find(|c| c.kind == "result").unwrap();
        assert!(result.record.is_some());
        assert!(result.conditions.iter().any(|c| c == "v1:equal_persons"));
        let mut cat2 = cat.clone();
        let mut row = cat2.get("syn_gain_low_a").unwrap().clone();
        row.value = EvidenceValue::Num(25_000.0);
        cat2.upsert(row).unwrap();
        let ev2 = rehearse(&case, &cat2, &EvalOpts::default()).unwrap();
        assert!((ev2.point_s_nzd.unwrap() - ev.point_s_nzd.unwrap()).abs() > 1.0);
        assert_eq!(ev2.rule_letter, Letter::D);
        assert_ne!(ev2.input_hash, ev.input_hash);
        let mut opts = EvalOpts::default();
        opts.retracted.push("syn_n_low".into());
        let ev3 = rehearse(&case, &cat, &opts).unwrap();
        assert_eq!(ev3.rule_letter, Letter::X);
        assert!(ev3.missing.iter().any(|m| m.contains("syn_n_low")), "{:?}", ev3.missing);
    }

    #[test]
    fn floor_opposition_and_separator() {
        let (mut case, cat) = money_case(53_000_000.0, 100_000.0, 110_000.0);
        case.mechanisms[2].effects[0].per_person_nzd = Expr::Lit { v: -200_000_000.0 };
        let ev = rehearse(&case, &cat, &EvalOpts::default()).unwrap();
        assert_eq!(ev.rule_letter, Letter::X, "{:?}", ev.x_reason);
        assert_eq!(ev.x_reason.as_deref(), Some("mechanisms_undetermined"));
        assert!(ev.missing.iter().any(|m| m.contains("separator")), "{:?}", ev.missing);
        assert_ne!(ev.rule_letter, Letter::D);

        case.separators.push(Separator {
            observation: "mon_sep".into(),
            supports: "m0".into(),
            against: "m2".into(),
        });
        let ev = rehearse(&case, &cat, &EvalOpts::default()).unwrap();
        assert_eq!(ev.rule_letter, Letter::D);
        assert!(ev.mechanisms.iter().any(|m| m.id == "m2" && m.separated && !m.meets_floor));
        let expected = 53_000_000.0 * 100_000.0 / 110_000.0;
        assert!((ev.point_s_nzd.unwrap() - expected).abs() < 1.0, "{}", ev.point_s_nzd.unwrap());

        let mut opts = EvalOpts::default();
        opts.retracted.push("mon_sep".into());
        let ev = rehearse(&case, &cat, &opts).unwrap();
        assert_eq!(ev.rule_letter, Letter::X);

        case.separators.clear();
        case.mechanisms[0].weight_thousandths = Some(800);
        case.mechanisms[1].weight_thousandths = Some(0);
        case.mechanisms[2].weight_thousandths = Some(200);
        let ev = rehearse(&case, &cat, &EvalOpts::default()).unwrap();
        assert_eq!(ev.rule_letter, Letter::D);
        assert!((ev.point_s_nzd.unwrap() - expected).abs() < 1.0, "{}", ev.point_s_nzd.unwrap());
        assert!(ev.arithmetic_ok);
        assert!(ev.mechanisms.iter().any(|m| m.id == "m2" && !m.meets_floor));
        assert!(ev.mechanisms.iter().any(|m| m.id == "m0" && m.meets_floor));
    }

    #[test]
    fn external_mcf_is_subtracted_once() {
        let (mut case, cat) = money_case(53_000_000.0, 100_000.0, 110_000.0);
        case.fiscal.mcf = Some(Expr::Lit { v: 1.5 });
        for m in &mut case.mechanisms {
            m.fiscal_cost_nzd = Some(Expr::Lit { v: 2_000_000.0 });
        }
        let ev = rehearse(&case, &cat, &EvalOpts::default()).unwrap();
        let expect = 53_000_000.0 * 100_000.0 / 110_000.0 - 2_000_000.0 * 1.5;
        assert!((ev.point_s_nzd.unwrap() - expect).abs() < 1.0, "{}", ev.point_s_nzd.unwrap());
        assert!(ev.arithmetic_ok);
        assert!(!ev.portfolio_rewrites_letter);
    }

    #[test]
    fn lexical_veto_forces_a_only_for_a_listed_ground() {
        let (mut case, cat) = money_case(53_000_000.0, 100_000.0, 110_000.0);
        case.veto = Some(VetoSpec { granted: true, ground: VetoGroundName::Torture });
        let ev = rehearse(&case, &cat, &EvalOpts::default()).unwrap();
        assert_eq!(ev.rule_letter, Letter::A);
        assert!(ev.veto_applied);
        case.veto = Some(VetoSpec {
            granted: true,
            ground: VetoGroundName::PropertyOrEconomicLiberty,
        });
        let ev = rehearse(&case, &cat, &EvalOpts::default()).unwrap();
        assert!(!ev.veto_applied);
        assert_ne!(ev.rule_letter, Letter::A);
    }

    #[test]
    fn change_grid_maximises_value() {
        let (mut case, cat) = money_case(0.0, 100_000.0, 110_000.0);
        case.scale = ItemScale::Amount;
        case.status_quo.setting_evidence = Some("mon_set".into());
        case.move_grid_tenths = vec![-100, 0, 200];
        let per = Expr::Mul {
            a: Box::new(Expr::Param { name: "move_tenths".into() }),
            b: Box::new(Expr::Lit { v: 1_000.0 }),
        };
        for m in &mut case.mechanisms {
            m.effects[0].per_person_nzd = per.clone();
        }
        let ev = rehearse(&case, &cat, &EvalOpts::default()).unwrap();
        assert_eq!(ev.point_move_tenths, Some(200));
        assert_eq!(ev.setting_observed, Some(10.0));
        assert!(ev.arithmetic_ok);
    }

    #[test]
    fn missing_gdp_is_not_a_letter() {
        let (case, cat) = money_case(53_000_000.0, 100_000.0, 110_000.0);
        let mut opts = EvalOpts::default();
        opts.retracted.push("mon_gdp".into());
        let ev = rehearse(&case, &cat, &opts).unwrap();
        assert_eq!(ev.rule_letter, Letter::X);
        assert!(ev.point_s_ppm_unrounded.is_none());
        assert!(ev.gdp_working_nzd.is_none());
        assert!(ev.missing.iter().any(|m| m.contains("mon_gdp") || m.contains("GDP")), "{:?}", ev.missing);
    }

    #[test]
    fn guide_pins_working_gdp_leaf() {
        let md = guide();
        assert!(md.contains("nz_gdp_expenditure_ye_jun2026"));
        assert!(md.contains("456843"));
        assert!(md.contains("million_NZD"));
        assert!(md.contains("nz_gdp_nominal_ye_jun2026_rounded"));
        assert!(md.contains("billion_NZD_rounded"));
    }

    fn money_case(per: f64, y_ref: f64, y: f64) -> (Case, EvidenceCatalogue) {
        let cat = load_evidence(
            br#"[{"id":"mon_gdp","proposition":"Synthetic current-price expenditure total.","value":100000,"unit":"million_NZD","period":"ye","population":"synthetic economy","publisher":"Synthetic","title":"Synthetic GDP","locator":"synthetic://mon/gdp","published":"2026-06-01","retrieved":"2026-06-02","credence":1,"credence_reason":"fixture"},{"id":"mon_gdp_r","proposition":"Synthetic rounded headline.","value":100,"unit":"billion_NZD_rounded","period":"ye","population":"synthetic economy","publisher":"Synthetic","title":"Synthetic rounded GDP","locator":"synthetic://mon/gdp-r","published":"2026-06-01","retrieved":"2026-06-02","credence":1,"credence_reason":"fixture"},{"id":"mon_practice","proposition":"Synthetic code 0 means practice rejects the proposition.","value":0,"unit":"code","period":"2026","population":"synthetic","publisher":"Synthetic","title":"Synthetic practice","locator":"synthetic://mon/practice","published":"2026-06-01","retrieved":"2026-06-02","credence":1,"credence_reason":"fixture"},{"id":"mon_sep","proposition":"Synthetic separator observation stands.","value":1,"unit":"code","period":"2026","population":"synthetic","publisher":"Synthetic","title":"Synthetic separator","locator":"synthetic://mon/sep","published":"2026-06-01","retrieved":"2026-06-02","credence":1,"credence_reason":"fixture"},{"id":"mon_set","proposition":"Synthetic current setting level.","value":10,"unit":"index","period":"2026","population":"synthetic","publisher":"Synthetic","title":"Synthetic setting","locator":"synthetic://mon/set","published":"2026-06-01","retrieved":"2026-06-02","credence":1,"credence_reason":"fixture"}]"#,
        )
        .unwrap();
        let effect = || Effect {
            group: "g".into(),
            per_person_nzd: Expr::Lit { v: per },
            channel: Channel::Income,
            requires_clauses: vec![],
        };
        let mech = |id: &str, predicts: &str, response: &str| Mechanism {
            id: id.into(),
            weight_thousandths: None,
            predicts: predicts.into(),
            response: response.into(),
            effects: vec![effect()],
            fiscal_cost_nzd: None,
        };
        let case = Case {
            id: "mon".into(),
            theme: "synthetic money case".into(),
            scale: ItemScale::Agree,
            instrument: Instrument::TargetedSubsidy,
            migration_item: false,
            irreversible: false,
            regime_change_if_nonzero: false,
            regime_if_abs_tenths_gt: None,
            status_quo: StatusQuo {
                practice_evidence: Some("mon_practice".into()),
                ..StatusQuo::default()
            },
            gdp: GdpSpec {
                working_id: "mon_gdp".into(),
                working_field: None,
                working_scale_to_nzd: 1_000_000.0,
                sensitivity_id: "mon_gdp_r".into(),
                sensitivity_field: None,
                sensitivity_scale_to_nzd: 1_000_000_000.0,
                choice_reason: "synthetic expenditure total".into(),
            },
            baseline: BaselineSpec {
                kind: BaselineKind::Income,
                reference_income: Some(Expr::Param { name: "y_ref".into() }),
                deprivation_rate: None,
                deprivation_weight: None,
            },
            params: vec![
                Param {
                    name: "y_ref".into(),
                    source: ParamSource::Judgement { value: y_ref },
                    lo: None,
                    hi: None,
                    reason: "synthetic reference income".into(),
                },
                Param {
                    name: "y".into(),
                    source: ParamSource::Judgement { value: y },
                    lo: None,
                    hi: None,
                    reason: "synthetic group income".into(),
                },
            ],
            groups: vec![Group {
                id: "g".into(),
                count: Expr::Lit { v: 1.0 },
                baseline_income: Some(Expr::Param { name: "y".into() }),
                scope: Scope::Resident,
                horizon_years: None,
                channels: vec![Channel::Income],
            }],
            stakeholder_gaps: vec![],
            mechanisms: vec![
                mech("m0", "gain sticks", "substitution does not bind"),
                mech("m1", "gain partly offset", "avoidance is partial"),
                mech("m2", "gain reverses", "compliance_cost dominates"),
            ],
            alternatives: vec![],
            separators: vec![],
            move_grid_tenths: vec![],
            veto: None,
            option_penalty: None,
            fiscal: FiscalSpec { mcf: None, mode: FiscalMode::ExternalMcf },
            budget_parts: vec![],
            budget_total: None,
            response_gap: None,
            instrument_gap: None,
            shared_refs: vec![],
            notes: vec![],
        };
        (case, cat)
    }
}

#[cfg(test)]
mod independent_checks {
    use super::*;

    #[test]
    fn do_not_accept_a_second_after_the_cutoff() {
        assert_eq!(source_after_cutoff("2026-11-02T20:53:00Z"), Ok(false));
        assert_eq!(source_after_cutoff("2026-11-02T20:53:01Z"), Ok(true));
        assert_eq!(source_after_cutoff("2026-11-03T09:53:01+13:00"), Ok(true));
    }

    #[test]
    fn a_malformed_timestamp_cannot_qualify_a_report() {
        for stamp in ["2026-02-31", "2026-09-01T25:62:00Z", "2026-09-01T06:15:xxZ",
                      "2026-09-01T06:15:00+13:00bad", "2026-09-01T06:15:00+99:00"] {
            assert!(source_after_cutoff(stamp).is_err(), "{stamp}");
        }
    }

    #[test]
    fn gaps_preserve_the_strict_inequality() {
        let mechanism = |letter, s| MechCalc {
            id: format!("{letter:?}"), weight: 500, s: Some(s), letter,
            move_tenths: None, predicts: String::new(), separated: false,
            used: BTreeSet::new(),
        };
        for delta in [99_000.0, 99_499.0, 99_500.0, 99_800.0, 99_999.0, 100_000.0, 100_001.0] {
            let a = mechanism(Letter::C, 160_000.0);
            let b = mechanism(Letter::D, 160_000.0 + delta);
            let gap = gap_ppm(&[&a, &b], [Letter::C, Letter::D], Some(1_000_000_000.0)).unwrap();
            assert_eq!(contract::gap_below_half_modest(gap), delta < 100_000.0, "gap in dollars {delta}");
        }
    }
}
