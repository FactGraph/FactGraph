//! Prospective review of the frozen decision rule. Not a freeze input.
//!
//! The published protocol and the first implementation stay as they are.
//! Nothing here is hashed into `seal_protocol`. Nothing here is an item
//! letter, a party position, or a questionnaire response.
//!
//! # What a letter can mean
//!
//! A determined letter, once a future sealed run exists, means only that the
//! working view’s rule mapped a recorded `S`, a derived robustness flag, and
//! a granted-or-not lexical veto to that glyph. `X` means that rule did not
//! determine a letter. A rival-ethic flip is reported beside a determined
//! letter. It is not `X`, and it is not a downgrade from `E` to `D`.
//!
//! # What a letter cannot mean
//!
//! The glyph is not a probability. `some_support_stands` is not the probability
//! that a letter is right. Source credence is recording fidelity only. The
//! glyph is not a party, a poll, or a questionnaire response. `C` on an agree
//! item is `|S| < τ_m`, not current practice. `robust` does not include rival
//! ethics. A letter does not say the portfolio meets the budget identity; that
//! node may be supported without rewriting letters. A missing input is not
//! zero, not a default GDP, and not a default penalty. A veto is not inferred
//! unless a granted lexical ground is recorded. This increment emits no study
//! answer.
//!
//! # Unresolved policy baseline
//!
//! `S` is versus the status-quo-compatible option. If that option was not
//! observed, `S` is not produced and clause 15 does not run. Name the missing
//! discriminator: the observed status-quo-compatible option on an agree item,
//! or the observed current setting on amount, number, and level. Do not
//! substitute `C`, zero, or another item’s letter. The collection expectation
//! is stated here, so the absence counts. A granted lexical veto can still
//! force `A` without the baseline; that is not a welfare score.
//!
//! # Clause 15 and `closer`
//!
//! Hashed values say: prefer the letter closer to the status quo. Hashed
//! rules say: `C` is closer than `B` or `D`. Those coincide on a change scale,
//! where `C` is the no-move letter. They do not coincide on an agree item
//! whose practice is `P` or not-`P`. Under the current seal that conflict is
//! `X`. Adopting the practice-departure proposal is a new freeze, not a
//! revision of this one.

use super::contract::{
    ChangeRead, LOCKED_THRESHOLDS, Letter, gap_below_half_modest, map_agree_ppm, map_change,
    resolve_supported,
};
#[cfg(test)]
use super::contract::{PROTOCOL_SHA256, STAGE_PROTOCOL, rules_canon, values_canon};
#[cfg(test)]
use super::gate::{seal_protocol, sha256_hex};

/// No item letters are emitted by this module or this increment.
pub const STUDY_ANSWERS_EMITTED: bool = false;
pub const ITEM_LETTERS_EMITTED: usize = 0;

pub const MISSING_STATUS_QUO_OPTION: &str = "observed status-quo-compatible option";
pub const MISSING_CURRENT_SETTING: &str = "observed current setting";
pub const MISSING_GAP: &str = "gap between adjacent supported letters, in millionths of GDP";

pub const UNRESOLVED_BASELINE: &str = "Do not score. Name the missing discriminator: observed status-quo-compatible option on an agree item, or observed current setting on amount, number, and level. Do not substitute C, zero, or another item's letter. Absence counts because this collection expectation is stated. A granted lexical veto can still force A without the baseline; that is not a welfare score. Clause 15 does not run. This increment does not collect the observation.";

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Adoption {
    /// Hashed text already requires the guard. The raw function can still be misused.
    GuardOnCurrentSeal,
    /// Hashed clause 15 and the hashed closer line disagree. Do not pick either letter.
    NewFreezeRequired,
    /// Protocol wording is ambiguous at a boundary. The hashed canon already chose.
    FrozenReading,
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct Discrepancy {
    pub id: &'static str,
    pub adoption: Adoption,
    pub frozen_behavior: &'static str,
    pub protocol_tension: &'static str,
    pub prospective_rule: &'static str,
}

pub const DISCREPANCIES: &[Discrepancy] = &[
    Discrepancy {
        id: "D1_closer_vs_practice",
        adoption: Adoption::NewFreezeRequired,
        frozen_behavior: "closer() ranks C nearer than B or D, and B or D nearer than A or E, on every scale. rules_canon hashes that ranking.",
        protocol_tension: "Clause 15 prefers the letter closer to the status quo. On an agree item, practice may be the proposition or its rejection. That is not the neutral letter. Distance-to-C then prefers neutral over a letter that matches practice, and it prefers a weaker endorsement when both letters match practice.",
        prospective_rule: "Change scales with an observed setting keep the frozen ranking. Agree items use departure from observed practice. Letters on the practice side are equally close; do not invent an intensity ranking and do not fall back to C. Under the current seal, a conflict is X. Adopting the practice ranking is a new freeze.",
    },
    Discrepancy {
        id: "D2_unsigned_modest_move",
        adoption: Adoption::GuardOnCurrentSeal,
        frozen_behavior: "map_change emits C inside 5%, and B or D on a 5–30% point estimate, without reading direction_robust. Large moves already return X when direction is not robust.",
        protocol_tension: "Those bands require a signed move. Two floor-meeting mechanisms that give opposite letters are X, not a downgrade. A sign flip is B against D, which are not adjacent. The hashed change line presupposes a direction.",
        prospective_rule: "If direction_robust is false, the sealed-honest letter is X, including a zero or inside-near point estimate. If direction is robust and size is not, keep the frozen downgrade. Do not retune 5% or 30%.",
    },
    Discrepancy {
        id: "D3_exactly_five_percent",
        adoption: Adoption::FrozenReading,
        frozen_behavior: "Inside the near band is strict. Exactly 50 tenths is B or D. Exactly 300 tenths is B or D. Strictly beyond 300 tenths is large.",
        protocol_tension: "The prose says both 'within 5%' and '5–30%'. Those phrases meet at 5%. 'Beyond 30%' and '5–30%' meet at 30% only if 'beyond' is not strict.",
        prospective_rule: "Keep the hashed reading. Exactly 5% and exactly 30% sit in the modest band. A retune would be a new freeze, and this review does not propose one.",
    },
    Discrepancy {
        id: "D4_robust_flag_not_derived",
        adoption: Adoption::GuardOnCurrentSeal,
        frozen_behavior: "map_agree_ppm takes a caller-supplied robust boolean. The gate does not derive it.",
        protocol_tension: "Robust means unchanged at each pre-registered empirical bound and when each rival mechanism at or above 0.25 is given weight 1. It does not mean unchanged under rival ethics. A missing trial is not a pass. Filing an ethic flip as an empirical trial downgrades E to D and hides the flip.",
        prospective_rule: "assess_robustness returns Yes, No, or Unresolved. Rival-ethic trials are ignored for the flag. Unresolved blocks E and A and is not recorded as a failed trial. Coercing Unresolved to true is refused.",
    },
    Discrepancy {
        id: "D5_gap_boolean",
        adoption: Adoption::GuardOnCurrentSeal,
        frozen_behavior: "resolve_supported takes a boolean. A missing gap and a gap that is not below half modest are the same call if the caller passes false.",
        protocol_tension: "The tie-break fires only when the letters differ by less than half the modest threshold. A missing gap is a missing observation, not zero and not a large gap. Neighbouring letters are not themselves a small welfare gap.",
        prospective_rule: "The gap is Option<u64>, an absolute difference of S in millionths of GDP. None is X and names the discriminator. Exactly 100 ppm does not fire. The comparison stays the frozen strict less-than.",
    },
    Discrepancy {
        id: "D6_veto_ground_unchecked",
        adoption: Adoption::GuardOnCurrentSeal,
        frozen_behavior: "map_agree_ppm forces A whenever veto_against_granted is true, before the missing-S check, with no ground.",
        protocol_tension: "Hashed values limit lexical vetoes to torture, punishment of the innocent, and deliberate public deception. Property and economic liberty do not veto. A veto forces A only if that assumption is granted.",
        prospective_rule: "A is forced only for a granted lexical ground. A property or economic-liberty claim does not force A. An ungranted claim does not. A bare flag with no ground does not. A granted lexical veto still forces A if S or the baseline is missing. That A is not a study answer.",
    },
    Discrepancy {
        id: "D7_robust_false_collapses_mechanisms",
        adoption: Adoption::GuardOnCurrentSeal,
        frozen_behavior: "One S plus robust=false cannot see two mechanism letters. A positive strong S with robust false becomes D, including when the mechanisms gave A and E.",
        protocol_tension: "Non-adjacent letters both supported is a preserved failure: X, not a downgrade. The trigger is mechanisms at or above 0.25. A weight below that floor does not enter the rule. Adjacent letters are not averaged.",
        prospective_rule: "join_mechanisms returns Undetermined for a non-adjacent floor-meeting pair, including B and D. An adjacent pair is handed to clause 15. Below-floor letters are ignored. Do not blend letters into a mean.",
    },
];

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct Check {
    pub id: &'static str,
    pub finding: &'static str,
}

pub const CHECKS: &[Check] = &[
    Check {
        id: "agree_bands",
        finding: "Exactly modest is D. Just inside modest is C. Exactly strong and robust is E. Exactly strong and not robust is D. The negative side mirrors that. Missing S is X, not zero, unless a granted lexical veto forces A.",
    },
    Check {
        id: "support_set",
        finding: "Empty support, a support set containing X, a non-adjacent pair, and three or more letters are X. A withheld clause 15 is X. Adjacent letters with a gap of at least half modest are X.",
    },
    Check {
        id: "half_modest_strict",
        finding: "Half of modest is 100 ppm. Less than half is strict. Exactly 100 ppm does not break a tie.",
    },
    Check {
        id: "exactly_five_and_thirty",
        finding: "Exactly 5% and exactly 30% stay in the modest band. Strictly beyond 30%, or a signed regime change, is large. A zero move that is also a regime change has no sign and stays X.",
    },
    Check {
        id: "large_direction",
        finding: "A large move with direction not robust is X in the frozen map and in the guard. Direction robust and size not robust downgrades A or E to B or D.",
    },
    Check {
        id: "ethics_table",
        finding: "A rival-ethic flip is a separate table. It does not clear robust, it does not clear direction_robust, and it is not X.",
    },
];

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Scale {
    Agree,
    Amount,
    Number,
    Level,
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum PolicyBaseline {
    /// Amount, number, or level, and the current setting was observed.
    ObservedSetting,
    /// Agree item. Current practice is the proposition.
    PracticeMatchesProposition,
    /// Agree item. Current practice is not the proposition.
    PracticeRejectsProposition,
    /// The required status-quo observation was not recorded. Not zero. Not C.
    Unresolved,
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum XReason {
    BaselineUnresolved,
    BaselineScaleMismatch,
    NoneSupported,
    SupportContainsX,
    NonAdjacentOrMultiple,
    GapMissing,
    GapNotBelowHalfModest,
    Clause15Withheld,
    EqualDepartureFromPractice,
    SealAndClauseDisagree,
    MoveMissing,
    DirectionUncertain,
    RegimeAtZero,
    RobustUnresolved,
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum TieGround {
    NotApplied,
    ChangeScaleNoMove,
    ObservedPractice,
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct Clause15Review {
    pub hashed_closer: Letter,
    pub proposed: Letter,
    /// `X` when the hashed closer line and the clause sentence do not agree,
    /// or when a required input is missing. Not a study answer.
    pub report_under_current_seal: Letter,
    pub conflict: bool,
    pub x_reason: Option<XReason>,
    pub missing_discriminator: Option<&'static str>,
    pub proposed_ground: TieGround,
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum VetoGround {
    Torture,
    PunishmentOfTheInnocent,
    DeliberatePublicDeception,
    PropertyOrEconomicLiberty,
    Other,
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct VetoClaim {
    pub granted: bool,
    pub ground: VetoGround,
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum RobustFlag {
    Yes,
    No,
    Unresolved,
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum TrialKind {
    EmpiricalBound,
    MechanismAtWeightOne,
    RivalEthic,
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct Trial {
    pub kind: TrialKind,
    pub letter: Letter,
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct AgreeOutcome {
    pub letter: Letter,
    pub x_reason: Option<XReason>,
    pub veto_applied: bool,
    pub strong_letter_blocked_by_unresolved_robustness: bool,
    pub robust_input: RobustFlag,
    pub raw_frozen_letter: Letter,
    pub differs_from_raw_boolean: bool,
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct ChangeOutcome {
    pub letter: Letter,
    pub x_reason: Option<XReason>,
    pub raw_frozen_letter: Letter,
    pub differs_from_raw_map: bool,
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct MechanismLetter {
    pub weight_thousandths: u32,
    pub letter: Letter,
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum MechanismJoin {
    Single(Letter),
    AdjacentPair([Letter; 2]),
    Undetermined,
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum GlyphReading {
    WorkingViewRuleProducedThisLetter,
    RuleDidNotDetermineALetter,
    ProbabilityLetterIsRight,
    PartyPollOrQuestionnaireResponse,
    AgreeNeutralIsCurrentPractice,
    RobustCoversRivalEthics,
    PortfolioJointlyFeasible,
    MissingInputWasZero,
    VetoFired,
    StudyAnswerOfThisIncrement,
    MoralDisagreement,
    StatusQuoWithoutARecordedBaseline,
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum SideNote {
    EthicFlip,
    BudgetIdentityFailure,
    MissingDiscriminator,
}

pub fn study_answers() -> Option<&'static [Letter]> {
    None
}

pub fn mechanism_meets_floor(weight_thousandths: u32) -> bool {
    weight_thousandths >= LOCKED_THRESHOLDS.mechanism_weight_thousandths
}

pub fn lexical_veto_against_p(claim: Option<VetoClaim>) -> bool {
    matches!(
        claim,
        Some(VetoClaim {
            granted: true,
            ground: VetoGround::Torture
                | VetoGround::PunishmentOfTheInnocent
                | VetoGround::DeliberatePublicDeception,
        })
    )
}

/// Refuses to coerce an unresolved robustness flag into the frozen boolean.
pub fn robust_as_frozen_bool(flag: RobustFlag) -> Result<bool, XReason> {
    match flag {
        RobustFlag::Yes => Ok(true),
        RobustFlag::No => Ok(false),
        RobustFlag::Unresolved => Err(XReason::RobustUnresolved),
    }
}

/// Rival-ethic flips are not a direction observation.
pub fn direction_flag_from_ethic_flip(ethic_flipped: bool) -> Result<bool, &'static str> {
    if ethic_flipped {
        Err("rival ethics are a separate table; they do not clear direction_robust")
    } else {
        Ok(true)
    }
}

pub fn gap_ppm_between(left: i64, right: i64) -> u64 {
    left.abs_diff(right)
}

pub fn glyph_entails(letter: Letter, reading: GlyphReading) -> bool {
    match reading {
        GlyphReading::WorkingViewRuleProducedThisLetter => letter != Letter::X,
        GlyphReading::RuleDidNotDetermineALetter => letter == Letter::X,
        GlyphReading::ProbabilityLetterIsRight
        | GlyphReading::PartyPollOrQuestionnaireResponse
        | GlyphReading::AgreeNeutralIsCurrentPractice
        | GlyphReading::RobustCoversRivalEthics
        | GlyphReading::PortfolioJointlyFeasible
        | GlyphReading::MissingInputWasZero
        | GlyphReading::VetoFired
        | GlyphReading::StudyAnswerOfThisIncrement
        | GlyphReading::MoralDisagreement
        | GlyphReading::StatusQuoWithoutARecordedBaseline => false,
    }
}

pub fn may_report_beside_letter(letter: Letter, note: SideNote) -> bool {
    match note {
        SideNote::EthicFlip | SideNote::BudgetIdentityFailure => letter != Letter::X,
        SideNote::MissingDiscriminator => letter == Letter::X,
    }
}

pub fn assess_robustness(
    point_letter: Letter,
    trials: &[Trial],
    empirical_bounds_registered: usize,
    mechanisms_at_or_above_floor: usize,
) -> RobustFlag {
    let empirical = trials
        .iter()
        .filter(|trial| trial.kind == TrialKind::EmpiricalBound)
        .count();
    let mechanisms = trials
        .iter()
        .filter(|trial| trial.kind == TrialKind::MechanismAtWeightOne)
        .count();
    if empirical < empirical_bounds_registered || mechanisms < mechanisms_at_or_above_floor {
        return RobustFlag::Unresolved;
    }
    let changed = trials.iter().any(|trial| {
        matches!(
            trial.kind,
            TrialKind::EmpiricalBound | TrialKind::MechanismAtWeightOne
        ) && trial.letter != point_letter
    });
    if changed {
        RobustFlag::No
    } else {
        RobustFlag::Yes
    }
}

pub fn join_mechanisms(items: &[MechanismLetter]) -> MechanismJoin {
    let kept: Vec<Letter> = items
        .iter()
        .filter(|item| mechanism_meets_floor(item.weight_thousandths))
        .map(|item| item.letter)
        .collect();
    if kept.is_empty() || kept.iter().any(|letter| *letter == Letter::X) {
        return MechanismJoin::Undetermined;
    }
    let mut uniq = kept;
    uniq.sort();
    uniq.dedup();
    match uniq.as_slice() {
        [one] => MechanismJoin::Single(*one),
        [left, right] if adjacent_sorted(*left, *right) => {
            MechanismJoin::AdjacentPair([*left, *right])
        }
        _ => MechanismJoin::Undetermined,
    }
}

/// Clause 15 as hashed, as proposed, and as reportable under the current seal.
///
/// `proposed` is not adopted. Where it differs from `hashed_closer`, the
/// report is `X`. Fixture letters are not study answers.
pub fn review_clause15(
    scale: Scale,
    baseline: PolicyBaseline,
    supported: &[Letter],
    gap_ppm: Option<u64>,
    prefer_reversible_granted: bool,
) -> Clause15Review {
    let hashed_closer = resolve_supported(
        supported,
        gap_ppm.is_some_and(gap_below_half_modest),
        prefer_reversible_granted,
    );
    let proposed_read = propose_clause15(
        scale,
        baseline,
        supported,
        gap_ppm,
        prefer_reversible_granted,
    );
    let conflict = proposed_read.letter != hashed_closer;
    let x_reason = if !conflict {
        proposed_read.reason
    } else if proposed_read.reason.is_some() {
        proposed_read.reason
    } else {
        Some(XReason::SealAndClauseDisagree)
    };
    Clause15Review {
        hashed_closer,
        proposed: proposed_read.letter,
        report_under_current_seal: if conflict {
            Letter::X
        } else {
            proposed_read.letter
        },
        conflict,
        x_reason,
        missing_discriminator: proposed_read.missing,
        proposed_ground: proposed_read.ground,
    }
}

struct ProposedRead {
    letter: Letter,
    reason: Option<XReason>,
    missing: Option<&'static str>,
    ground: TieGround,
}

fn propose_clause15(
    scale: Scale,
    baseline: PolicyBaseline,
    supported: &[Letter],
    gap_ppm: Option<u64>,
    prefer_reversible_granted: bool,
) -> ProposedRead {
    if let Some(blocked) = baseline_block(scale, baseline) {
        return blocked;
    }
    if supported.is_empty() {
        return refuse(XReason::NoneSupported);
    }
    if supported.contains(&Letter::X) {
        return refuse(XReason::SupportContainsX);
    }
    let mut uniq = supported.to_vec();
    uniq.sort();
    uniq.dedup();
    if uniq.len() > 2 {
        return refuse(XReason::NonAdjacentOrMultiple);
    }
    if uniq.len() == 1 {
        return ProposedRead {
            letter: uniq[0],
            reason: None,
            missing: None,
            ground: TieGround::NotApplied,
        };
    }
    if !adjacent_sorted(uniq[0], uniq[1]) {
        return refuse(XReason::NonAdjacentOrMultiple);
    }
    let Some(gap) = gap_ppm else {
        return ProposedRead {
            letter: Letter::X,
            reason: Some(XReason::GapMissing),
            missing: Some(MISSING_GAP),
            ground: TieGround::NotApplied,
        };
    };
    if !gap_below_half_modest(gap) {
        return refuse(XReason::GapNotBelowHalfModest);
    }
    if !prefer_reversible_granted {
        return refuse(XReason::Clause15Withheld);
    }
    let left = departure(baseline, uniq[0]);
    let right = departure(baseline, uniq[1]);
    match (left, right) {
        (Some(a), Some(b)) if a == b => refuse(XReason::EqualDepartureFromPractice),
        (Some(a), Some(b)) => ProposedRead {
            letter: if a < b { uniq[0] } else { uniq[1] },
            reason: None,
            missing: None,
            ground: if baseline == PolicyBaseline::ObservedSetting {
                TieGround::ChangeScaleNoMove
            } else {
                TieGround::ObservedPractice
            },
        },
        _ => refuse(XReason::BaselineUnresolved),
    }
}

fn baseline_block(scale: Scale, baseline: PolicyBaseline) -> Option<ProposedRead> {
    let change = matches!(scale, Scale::Amount | Scale::Number | Scale::Level);
    let agree = scale == Scale::Agree;
    match (change, agree, baseline) {
        (true, false, PolicyBaseline::ObservedSetting) => None,
        (
            false,
            true,
            PolicyBaseline::PracticeMatchesProposition | PolicyBaseline::PracticeRejectsProposition,
        ) => None,
        (_, _, PolicyBaseline::Unresolved) => Some(ProposedRead {
            letter: Letter::X,
            reason: Some(XReason::BaselineUnresolved),
            missing: Some(if agree {
                MISSING_STATUS_QUO_OPTION
            } else {
                MISSING_CURRENT_SETTING
            }),
            ground: TieGround::NotApplied,
        }),
        _ => Some(ProposedRead {
            letter: Letter::X,
            reason: Some(XReason::BaselineScaleMismatch),
            missing: Some(if agree {
                MISSING_STATUS_QUO_OPTION
            } else {
                MISSING_CURRENT_SETTING
            }),
            ground: TieGround::NotApplied,
        }),
    }
}

fn refuse(reason: XReason) -> ProposedRead {
    ProposedRead {
        letter: Letter::X,
        reason: Some(reason),
        missing: None,
        ground: TieGround::NotApplied,
    }
}

/// Lower is closer to the recorded baseline. `C` is the anchor only for an
/// observed change-scale setting.
fn departure(baseline: PolicyBaseline, letter: Letter) -> Option<u8> {
    match baseline {
        PolicyBaseline::ObservedSetting => Some(match letter {
            Letter::C => 0,
            Letter::B | Letter::D => 1,
            Letter::A | Letter::E => 2,
            Letter::X => return None,
        }),
        PolicyBaseline::PracticeMatchesProposition => Some(match letter {
            Letter::D | Letter::E => 0,
            Letter::C => 1,
            Letter::B => 2,
            Letter::A => 3,
            Letter::X => return None,
        }),
        PolicyBaseline::PracticeRejectsProposition => Some(match letter {
            Letter::A | Letter::B => 0,
            Letter::C => 1,
            Letter::D => 2,
            Letter::E => 3,
            Letter::X => return None,
        }),
        PolicyBaseline::Unresolved => None,
    }
}

fn adjacent_sorted(a: Letter, b: Letter) -> bool {
    matches!(
        (a, b),
        (Letter::A, Letter::B)
            | (Letter::B, Letter::C)
            | (Letter::C, Letter::D)
            | (Letter::D, Letter::E)
    )
}

/// Sealed-honest agree map. Does not retune bands. A raw `true` veto flag is
/// not itself a lexical grant.
pub fn review_agree(
    baseline: PolicyBaseline,
    s_ppm: Option<i64>,
    robust: RobustFlag,
    veto: Option<VetoClaim>,
) -> AgreeOutcome {
    let raw_veto = veto.is_some_and(|claim| claim.granted);
    let raw_robust = matches!(robust, RobustFlag::Yes);
    let raw_frozen_letter = map_agree_ppm(s_ppm, raw_robust, raw_veto);
    let veto_applied = lexical_veto_against_p(veto);
    if veto_applied {
        return AgreeOutcome {
            letter: Letter::A,
            x_reason: None,
            veto_applied: true,
            strong_letter_blocked_by_unresolved_robustness: false,
            robust_input: robust,
            raw_frozen_letter,
            differs_from_raw_boolean: raw_frozen_letter != Letter::A,
        };
    }
    if !matches!(
        baseline,
        PolicyBaseline::PracticeMatchesProposition | PolicyBaseline::PracticeRejectsProposition
    ) {
        let reason = if baseline == PolicyBaseline::Unresolved {
            XReason::BaselineUnresolved
        } else {
            XReason::BaselineScaleMismatch
        };
        return AgreeOutcome {
            letter: Letter::X,
            x_reason: Some(reason),
            veto_applied: false,
            strong_letter_blocked_by_unresolved_robustness: false,
            robust_input: robust,
            raw_frozen_letter,
            differs_from_raw_boolean: raw_frozen_letter != Letter::X,
        };
    }
    let strong_blocked = robust == RobustFlag::Unresolved
        && s_ppm.is_some_and(|s| {
            let strong = i64::from(LOCKED_THRESHOLDS.strong_gdp_ppm);
            s >= strong || s <= -strong
        });
    let letter = map_agree_ppm(s_ppm, raw_robust, false);
    AgreeOutcome {
        x_reason: if letter == Letter::X {
            Some(XReason::MoveMissing)
        } else {
            None
        },
        letter,
        veto_applied: false,
        strong_letter_blocked_by_unresolved_robustness: strong_blocked,
        robust_input: robust,
        raw_frozen_letter,
        differs_from_raw_boolean: raw_frozen_letter != letter,
    }
}

/// Sealed-honest change map. Unsigned moves are `X`. Bands are not retuned.
pub fn review_change(baseline: PolicyBaseline, read: ChangeRead) -> ChangeOutcome {
    let raw_frozen_letter = map_change(read);
    if baseline != PolicyBaseline::ObservedSetting {
        let reason = if baseline == PolicyBaseline::Unresolved {
            XReason::BaselineUnresolved
        } else {
            XReason::BaselineScaleMismatch
        };
        return change_outcome(Letter::X, Some(reason), raw_frozen_letter);
    }
    if read.move_tenths.is_none() {
        return change_outcome(Letter::X, Some(XReason::MoveMissing), raw_frozen_letter);
    }
    if !read.direction_robust {
        return change_outcome(
            Letter::X,
            Some(XReason::DirectionUncertain),
            raw_frozen_letter,
        );
    }
    let letter = raw_frozen_letter;
    let reason = if letter == Letter::X {
        Some(XReason::RegimeAtZero)
    } else {
        None
    };
    change_outcome(letter, reason, raw_frozen_letter)
}

fn change_outcome(letter: Letter, x_reason: Option<XReason>, raw: Letter) -> ChangeOutcome {
    ChangeOutcome {
        letter,
        x_reason,
        raw_frozen_letter: raw,
        differs_from_raw_map: letter != raw,
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn claim(granted: bool, ground: VetoGround) -> Option<VetoClaim> {
        Some(VetoClaim { granted, ground })
    }

    fn change(m: Option<i64>, regime: bool, dir: bool, size: bool) -> ChangeRead {
        ChangeRead {
            move_tenths: m,
            regime_change: regime,
            direction_robust: dir,
            size_robust: size,
        }
    }

    #[test]
    fn freeze_inputs_and_protocol_are_unchanged() {
        let protocol = include_str!("../../research/nzpolicy/protocol.md");
        assert_eq!(sha256_hex(protocol.as_bytes()), PROTOCOL_SHA256);
        assert!(protocol.contains("prefer_reversible_when_close"));
        assert!(protocol.contains("closer to the status quo"));
        let values = values_canon();
        let rules = rules_canon();
        assert!(values.contains("closer to the status quo"));
        assert!(rules.contains("closer: C is closer than B or D; B or D is closer than A or E"));
        assert!(rules.contains("missing_observation: not zero"));
        assert!(rules.contains("zero and regime=>X"));
        assert!(!rules.contains("PracticeMatchesProposition"));
        assert!(!values.contains("PracticeMatchesProposition"));
        assert!(!rules.contains("DirectionUncertain"));
        let sealed = seal_protocol(protocol.as_bytes()).unwrap();
        assert_eq!(sealed.stage, STAGE_PROTOCOL);
        assert!(study_answers().is_none());
        assert!(!STUDY_ANSWERS_EMITTED);
        assert_eq!(ITEM_LETTERS_EMITTED, 0);
    }

    #[test]
    fn discrepancy_records_are_prospective_and_not_advocacy() {
        let mut ids: Vec<_> = DISCREPANCIES.iter().map(|row| row.id).collect();
        ids.sort_unstable();
        ids.dedup();
        assert_eq!(ids.len(), DISCREPANCIES.len());
        assert_eq!(
            DISCREPANCIES
                .iter()
                .filter(|row| row.adoption == Adoption::NewFreezeRequired)
                .count(),
            1
        );
        assert!(DISCREPANCIES.iter().any(|row| {
            row.id == "D1_closer_vs_practice" && row.adoption == Adoption::NewFreezeRequired
        }));
        assert!(DISCREPANCIES.iter().any(|row| {
            row.id == "D3_exactly_five_percent" && row.adoption == Adoption::FrozenReading
        }));
        for row in DISCREPANCIES {
            assert!(!row.frozen_behavior.is_empty());
            assert!(!row.protocol_tension.is_empty());
            assert!(!row.prospective_rule.is_empty());
            let blob = format!(
                "{} {} {}",
                row.frozen_behavior, row.protocol_tension, row.prospective_rule
            );
            assert!(!blob.contains("Labour"));
            assert!(!blob.contains("National"));
            assert!(!blob.contains("poll"));
        }
        assert!(CHECKS.len() >= 6);
        assert!(UNRESOLVED_BASELINE.contains("Do not score"));
        assert!(UNRESOLVED_BASELINE.contains("zero"));
        assert!(UNRESOLVED_BASELINE.contains(MISSING_STATUS_QUO_OPTION));
        assert!(UNRESOLVED_BASELINE.contains(MISSING_CURRENT_SETTING));
    }

    #[test]
    fn clause15_table_separates_practice_from_neutral() {
        let cases = [
            (
                Scale::Agree,
                PolicyBaseline::PracticeMatchesProposition,
                &[Letter::C, Letter::D][..],
                Some(99),
                true,
                Letter::C,
                Letter::D,
                Letter::X,
                Some(XReason::SealAndClauseDisagree),
                TieGround::ObservedPractice,
            ),
            (
                Scale::Agree,
                PolicyBaseline::PracticeMatchesProposition,
                &[Letter::D, Letter::E],
                Some(99),
                true,
                Letter::D,
                Letter::X,
                Letter::X,
                Some(XReason::EqualDepartureFromPractice),
                TieGround::NotApplied,
            ),
            (
                Scale::Agree,
                PolicyBaseline::PracticeMatchesProposition,
                &[Letter::B, Letter::C],
                Some(99),
                true,
                Letter::C,
                Letter::C,
                Letter::C,
                None,
                TieGround::ObservedPractice,
            ),
            (
                Scale::Agree,
                PolicyBaseline::PracticeMatchesProposition,
                &[Letter::A, Letter::B],
                Some(99),
                true,
                Letter::B,
                Letter::B,
                Letter::B,
                None,
                TieGround::ObservedPractice,
            ),
            (
                Scale::Agree,
                PolicyBaseline::PracticeRejectsProposition,
                &[Letter::B, Letter::C],
                Some(99),
                true,
                Letter::C,
                Letter::B,
                Letter::X,
                Some(XReason::SealAndClauseDisagree),
                TieGround::ObservedPractice,
            ),
            (
                Scale::Agree,
                PolicyBaseline::PracticeRejectsProposition,
                &[Letter::A, Letter::B],
                Some(99),
                true,
                Letter::B,
                Letter::X,
                Letter::X,
                Some(XReason::EqualDepartureFromPractice),
                TieGround::NotApplied,
            ),
            (
                Scale::Agree,
                PolicyBaseline::PracticeRejectsProposition,
                &[Letter::C, Letter::D],
                Some(99),
                true,
                Letter::C,
                Letter::C,
                Letter::C,
                None,
                TieGround::ObservedPractice,
            ),
            (
                Scale::Agree,
                PolicyBaseline::PracticeRejectsProposition,
                &[Letter::D, Letter::E],
                Some(99),
                true,
                Letter::D,
                Letter::D,
                Letter::D,
                None,
                TieGround::ObservedPractice,
            ),
            (
                Scale::Amount,
                PolicyBaseline::ObservedSetting,
                &[Letter::C, Letter::D],
                Some(99),
                true,
                Letter::C,
                Letter::C,
                Letter::C,
                None,
                TieGround::ChangeScaleNoMove,
            ),
            (
                Scale::Number,
                PolicyBaseline::ObservedSetting,
                &[Letter::D, Letter::E],
                Some(99),
                true,
                Letter::D,
                Letter::D,
                Letter::D,
                None,
                TieGround::ChangeScaleNoMove,
            ),
            (
                Scale::Level,
                PolicyBaseline::ObservedSetting,
                &[Letter::A, Letter::B],
                Some(99),
                true,
                Letter::B,
                Letter::B,
                Letter::B,
                None,
                TieGround::ChangeScaleNoMove,
            ),
        ];
        for (scale, baseline, letters, gap, granted, hashed, proposed, report, reason, ground) in
            cases
        {
            let got = review_clause15(scale, baseline, letters, gap, granted);
            assert_eq!(got.hashed_closer, hashed, "{baseline:?} {letters:?}");
            assert_eq!(got.proposed, proposed, "{baseline:?} {letters:?}");
            assert_eq!(
                got.report_under_current_seal, report,
                "{baseline:?} {letters:?}"
            );
            assert_eq!(got.conflict, hashed != proposed, "{baseline:?} {letters:?}");
            assert_eq!(got.x_reason, reason, "{baseline:?} {letters:?}");
            assert_eq!(got.proposed_ground, ground, "{baseline:?} {letters:?}");
            assert_eq!(
                got.hashed_closer,
                resolve_supported(letters, true, true),
                "frozen closer() must stay in place"
            );
        }
    }

    #[test]
    fn unresolved_baseline_is_not_neutral_and_blocks_a_singleton() {
        let agree = review_clause15(
            Scale::Agree,
            PolicyBaseline::Unresolved,
            &[Letter::E],
            Some(0),
            true,
        );
        assert_eq!(agree.hashed_closer, Letter::E);
        assert_eq!(agree.proposed, Letter::X);
        assert_eq!(agree.report_under_current_seal, Letter::X);
        assert_eq!(agree.x_reason, Some(XReason::BaselineUnresolved));
        assert_eq!(agree.missing_discriminator, Some(MISSING_STATUS_QUO_OPTION));
        assert!(agree.conflict);

        let amount = review_clause15(
            Scale::Amount,
            PolicyBaseline::Unresolved,
            &[Letter::C],
            None,
            false,
        );
        assert_eq!(amount.report_under_current_seal, Letter::X);
        assert_eq!(amount.missing_discriminator, Some(MISSING_CURRENT_SETTING));
        assert_ne!(amount.x_reason, Some(XReason::Clause15Withheld));
        assert_ne!(amount.x_reason, Some(XReason::GapMissing));

        let mismatch = review_clause15(
            Scale::Agree,
            PolicyBaseline::ObservedSetting,
            &[Letter::C, Letter::D],
            Some(99),
            true,
        );
        assert_eq!(mismatch.hashed_closer, Letter::C);
        assert_eq!(mismatch.proposed, Letter::X);
        assert_eq!(mismatch.x_reason, Some(XReason::BaselineScaleMismatch));
        assert_eq!(mismatch.report_under_current_seal, Letter::X);

        let welfare = review_agree(
            PolicyBaseline::Unresolved,
            Some(9_000),
            RobustFlag::Yes,
            None,
        );
        assert_eq!(welfare.letter, Letter::X);
        assert_eq!(welfare.raw_frozen_letter, Letter::E);
        assert!(welfare.differs_from_raw_boolean);
        assert_eq!(map_agree_ppm(Some(0), true, false), Letter::C);
        assert_ne!(welfare.letter, Letter::C);
    }

    #[test]
    fn neighbouring_letters_need_a_measured_gap() {
        let wide = review_clause15(
            Scale::Amount,
            PolicyBaseline::ObservedSetting,
            &[Letter::A, Letter::B],
            Some(5_000),
            true,
        );
        assert_eq!(wide.proposed, Letter::X);
        assert_eq!(wide.hashed_closer, Letter::X);
        assert!(!wide.conflict);
        assert_eq!(wide.x_reason, Some(XReason::GapNotBelowHalfModest));

        let exact = review_clause15(
            Scale::Agree,
            PolicyBaseline::PracticeMatchesProposition,
            &[Letter::C, Letter::D],
            Some(100),
            true,
        );
        assert!(!gap_below_half_modest(100));
        assert!(gap_below_half_modest(99));
        assert_eq!(exact.report_under_current_seal, Letter::X);
        assert_eq!(exact.x_reason, Some(XReason::GapNotBelowHalfModest));
        assert!(!exact.conflict);

        let missing = review_clause15(
            Scale::Agree,
            PolicyBaseline::PracticeMatchesProposition,
            &[Letter::C, Letter::D],
            None,
            true,
        );
        assert_eq!(missing.x_reason, Some(XReason::GapMissing));
        assert_eq!(missing.missing_discriminator, Some(MISSING_GAP));
        assert_eq!(missing.proposed, Letter::X);
        assert_eq!(gap_ppm_between(1_500, 1_401), 99);
        assert_eq!(gap_ppm_between(1_500, 1_400), 100);
        assert!(gap_below_half_modest(gap_ppm_between(-200, -299)));
        assert!(!gap_below_half_modest(gap_ppm_between(-1_500, 1_500)));

        let withheld = review_clause15(
            Scale::Agree,
            PolicyBaseline::PracticeMatchesProposition,
            &[Letter::C, Letter::D],
            Some(0),
            false,
        );
        assert_eq!(withheld.x_reason, Some(XReason::Clause15Withheld));
        assert_eq!(withheld.report_under_current_seal, Letter::X);
        assert!(!withheld.conflict);

        let reversed = review_clause15(
            Scale::Agree,
            PolicyBaseline::PracticeMatchesProposition,
            &[Letter::D, Letter::C],
            Some(99),
            true,
        );
        assert_eq!(reversed.proposed, Letter::D);
        assert_eq!(reversed.hashed_closer, Letter::C);
        assert_eq!(
            review_clause15(
                Scale::Amount,
                PolicyBaseline::ObservedSetting,
                &[Letter::D, Letter::D],
                Some(0),
                true,
            )
            .report_under_current_seal,
            Letter::D
        );
        assert_eq!(
            review_clause15(
                Scale::Agree,
                PolicyBaseline::PracticeRejectsProposition,
                &[Letter::A, Letter::C],
                Some(0),
                true,
            )
            .x_reason,
            Some(XReason::NonAdjacentOrMultiple)
        );
        assert_eq!(
            review_clause15(
                Scale::Amount,
                PolicyBaseline::ObservedSetting,
                &[Letter::B, Letter::C, Letter::D],
                Some(0),
                true,
            )
            .x_reason,
            Some(XReason::NonAdjacentOrMultiple)
        );
        assert_eq!(
            review_clause15(
                Scale::Agree,
                PolicyBaseline::PracticeMatchesProposition,
                &[],
                Some(0),
                true,
            )
            .x_reason,
            Some(XReason::NoneSupported)
        );
        assert_eq!(
            review_clause15(
                Scale::Agree,
                PolicyBaseline::PracticeMatchesProposition,
                &[Letter::X, Letter::D],
                Some(0),
                true,
            )
            .x_reason,
            Some(XReason::SupportContainsX)
        );
    }

    #[test]
    fn exactly_five_and_thirty_percent_stay_frozen() {
        let rows = [
            (change(Some(49), false, true, false), Letter::C, false),
            (change(Some(-49), false, true, false), Letter::C, false),
            (change(Some(50), false, true, false), Letter::D, false),
            (change(Some(-50), false, true, false), Letter::B, false),
            (change(Some(300), false, true, false), Letter::D, false),
            (change(Some(-300), false, true, true), Letter::B, false),
            (change(Some(301), false, true, true), Letter::E, false),
            (change(Some(301), false, true, false), Letter::D, false),
            (change(Some(-301), false, true, true), Letter::A, false),
            (change(Some(-301), false, true, false), Letter::B, false),
            (change(Some(301), false, false, true), Letter::X, false),
            (change(Some(10), true, true, true), Letter::E, false),
            (change(Some(10), true, true, false), Letter::D, false),
            (change(Some(0), true, true, true), Letter::X, false),
            (change(Some(0), false, true, false), Letter::C, false),
        ];
        for (read, expect, differs) in rows {
            let got = review_change(PolicyBaseline::ObservedSetting, read);
            assert_eq!(got.letter, expect, "{read:?}");
            assert_eq!(got.raw_frozen_letter, expect, "{read:?}");
            assert_eq!(got.differs_from_raw_map, differs, "{read:?}");
            assert_eq!(map_change(read), expect, "{read:?}");
        }
        let zero_regime = review_change(
            PolicyBaseline::ObservedSetting,
            change(Some(0), true, true, true),
        );
        assert_eq!(zero_regime.x_reason, Some(XReason::RegimeAtZero));
    }

    #[test]
    fn direction_uncertainty_is_x_even_when_the_raw_map_signs_it() {
        let modest = review_change(
            PolicyBaseline::ObservedSetting,
            change(Some(100), false, false, false),
        );
        assert_eq!(modest.raw_frozen_letter, Letter::D);
        assert_eq!(modest.letter, Letter::X);
        assert_eq!(modest.x_reason, Some(XReason::DirectionUncertain));
        assert!(modest.differs_from_raw_map);

        let inside = review_change(
            PolicyBaseline::ObservedSetting,
            change(Some(49), false, false, true),
        );
        assert_eq!(inside.raw_frozen_letter, Letter::C);
        assert_eq!(inside.letter, Letter::X);

        let zero = review_change(
            PolicyBaseline::ObservedSetting,
            change(Some(0), false, false, true),
        );
        assert_eq!(zero.raw_frozen_letter, Letter::C);
        assert_eq!(zero.letter, Letter::X);

        let missing = review_change(
            PolicyBaseline::ObservedSetting,
            change(None, false, true, true),
        );
        assert_eq!(missing.letter, Letter::X);
        assert_eq!(missing.raw_frozen_letter, Letter::X);
        assert_eq!(missing.x_reason, Some(XReason::MoveMissing));
        assert_ne!(map_change(change(Some(0), false, true, true)), Letter::X);

        let no_setting = review_change(
            PolicyBaseline::Unresolved,
            change(Some(100), false, true, true),
        );
        assert_eq!(no_setting.letter, Letter::X);
        assert_eq!(no_setting.raw_frozen_letter, Letter::D);
        assert_eq!(no_setting.x_reason, Some(XReason::BaselineUnresolved));

        let wrong_baseline = review_change(
            PolicyBaseline::PracticeMatchesProposition,
            change(Some(100), false, true, true),
        );
        assert_eq!(
            wrong_baseline.x_reason,
            Some(XReason::BaselineScaleMismatch)
        );
        assert!(direction_flag_from_ethic_flip(true).is_err());
        assert_eq!(direction_flag_from_ethic_flip(false), Ok(true));
    }

    #[test]
    fn agree_bands_match_and_missing_is_not_zero() {
        let rows = [
            (Some(1_500), RobustFlag::Yes, Letter::E),
            (Some(1_500), RobustFlag::No, Letter::D),
            (Some(1_499), RobustFlag::Yes, Letter::D),
            (Some(200), RobustFlag::No, Letter::D),
            (Some(199), RobustFlag::Yes, Letter::C),
            (Some(0), RobustFlag::Yes, Letter::C),
            (Some(-199), RobustFlag::Yes, Letter::C),
            (Some(-200), RobustFlag::Yes, Letter::B),
            (Some(-1_499), RobustFlag::Yes, Letter::B),
            (Some(-1_500), RobustFlag::No, Letter::B),
            (Some(-1_500), RobustFlag::Yes, Letter::A),
            (None, RobustFlag::Yes, Letter::X),
        ];
        for (s, robust, expect) in rows {
            let got = review_agree(PolicyBaseline::PracticeRejectsProposition, s, robust, None);
            assert_eq!(got.letter, expect, "{s:?} {robust:?}");
            assert!(!got.differs_from_raw_boolean, "{s:?}");
            assert!(!got.veto_applied);
        }
        assert_ne!(
            map_agree_ppm(None, true, false),
            map_agree_ppm(Some(0), true, false)
        );
    }

    #[test]
    fn veto_requires_a_granted_lexical_ground() {
        let practice = PolicyBaseline::PracticeRejectsProposition;
        let property = review_agree(
            practice,
            Some(1_500),
            RobustFlag::Yes,
            claim(true, VetoGround::PropertyOrEconomicLiberty),
        );
        assert_eq!(property.letter, Letter::E);
        assert_eq!(property.raw_frozen_letter, Letter::A);
        assert!(property.differs_from_raw_boolean);
        assert!(!property.veto_applied);
        assert_eq!(map_agree_ppm(Some(1_500), true, true), Letter::A);

        for ground in [
            VetoGround::Torture,
            VetoGround::PunishmentOfTheInnocent,
            VetoGround::DeliberatePublicDeception,
        ] {
            let forced = review_agree(
                PolicyBaseline::Unresolved,
                None,
                RobustFlag::Unresolved,
                claim(true, ground),
            );
            assert_eq!(forced.letter, Letter::A, "{ground:?}");
            assert!(forced.veto_applied);
            assert!(forced.x_reason.is_none());
        }
        let ungranted = review_agree(
            practice,
            Some(1_500),
            RobustFlag::Yes,
            claim(false, VetoGround::Torture),
        );
        assert_eq!(ungranted.letter, Letter::E);
        assert!(!ungranted.veto_applied);
        let bare = review_agree(practice, Some(1_500), RobustFlag::Yes, None);
        assert_eq!(bare.letter, Letter::E);
        assert!(!lexical_veto_against_p(claim(true, VetoGround::Other)));
    }

    #[test]
    fn robustness_trials_exclude_rival_ethics() {
        let stable = assess_robustness(
            Letter::E,
            &[
                Trial {
                    kind: TrialKind::EmpiricalBound,
                    letter: Letter::E,
                },
                Trial {
                    kind: TrialKind::MechanismAtWeightOne,
                    letter: Letter::E,
                },
                Trial {
                    kind: TrialKind::RivalEthic,
                    letter: Letter::A,
                },
            ],
            1,
            1,
        );
        assert_eq!(stable, RobustFlag::Yes);
        let scored = review_agree(
            PolicyBaseline::PracticeMatchesProposition,
            Some(1_500),
            stable,
            None,
        );
        assert_eq!(scored.letter, Letter::E);
        assert!(may_report_beside_letter(scored.letter, SideNote::EthicFlip));
        assert!(!glyph_entails(
            scored.letter,
            GlyphReading::MoralDisagreement
        ));
        assert!(!glyph_entails(Letter::X, GlyphReading::MoralDisagreement));

        let moved = assess_robustness(
            Letter::E,
            &[
                Trial {
                    kind: TrialKind::EmpiricalBound,
                    letter: Letter::D,
                },
                Trial {
                    kind: TrialKind::MechanismAtWeightOne,
                    letter: Letter::E,
                },
            ],
            1,
            1,
        );
        assert_eq!(moved, RobustFlag::No);
        assert_eq!(
            review_agree(
                PolicyBaseline::PracticeMatchesProposition,
                Some(1_500),
                moved,
                None,
            )
            .letter,
            Letter::D
        );

        let open = assess_robustness(Letter::E, &[], 1, 0);
        assert_eq!(open, RobustFlag::Unresolved);
        assert_eq!(robust_as_frozen_bool(open), Err(XReason::RobustUnresolved));
        let blocked = review_agree(
            PolicyBaseline::PracticeMatchesProposition,
            Some(1_500),
            open,
            None,
        );
        assert_eq!(blocked.letter, Letter::D);
        assert!(blocked.strong_letter_blocked_by_unresolved_robustness);
        assert_eq!(blocked.robust_input, RobustFlag::Unresolved);
        assert_eq!(blocked.raw_frozen_letter, Letter::D);

        let misfiled = assess_robustness(
            Letter::E,
            &[Trial {
                kind: TrialKind::EmpiricalBound,
                letter: Letter::A,
            }],
            1,
            0,
        );
        assert_eq!(misfiled, RobustFlag::No);
        let weak = review_agree(
            PolicyBaseline::PracticeMatchesProposition,
            Some(199),
            RobustFlag::Unresolved,
            None,
        );
        assert_eq!(weak.letter, Letter::C);
        assert!(!weak.strong_letter_blocked_by_unresolved_robustness);
    }

    #[test]
    fn non_adjacent_mechanisms_are_x_not_a_downgrade() {
        assert!(mechanism_meets_floor(
            LOCKED_THRESHOLDS.mechanism_weight_thousandths
        ));
        assert!(!mechanism_meets_floor(
            LOCKED_THRESHOLDS.mechanism_weight_thousandths - 1
        ));
        assert_eq!(LOCKED_THRESHOLDS.mechanism_weight_thousandths, 250);

        let opposite = [
            MechanismLetter {
                weight_thousandths: 250,
                letter: Letter::A,
            },
            MechanismLetter {
                weight_thousandths: 250,
                letter: Letter::E,
            },
        ];
        assert_eq!(join_mechanisms(&opposite), MechanismJoin::Undetermined);
        assert_eq!(map_agree_ppm(Some(1_500), false, false), Letter::D);
        assert_ne!(join_mechanisms(&opposite), MechanismJoin::Single(Letter::D));

        let sign_flip = [
            MechanismLetter {
                weight_thousandths: 1_000,
                letter: Letter::B,
            },
            MechanismLetter {
                weight_thousandths: 250,
                letter: Letter::D,
            },
        ];
        assert_eq!(join_mechanisms(&sign_flip), MechanismJoin::Undetermined);

        let below_floor = [
            MechanismLetter {
                weight_thousandths: 250,
                letter: Letter::D,
            },
            MechanismLetter {
                weight_thousandths: 249,
                letter: Letter::A,
            },
        ];
        assert_eq!(
            join_mechanisms(&below_floor),
            MechanismJoin::Single(Letter::D)
        );

        let adjacent = [
            MechanismLetter {
                weight_thousandths: 250,
                letter: Letter::E,
            },
            MechanismLetter {
                weight_thousandths: 250,
                letter: Letter::D,
            },
        ];
        assert_eq!(
            join_mechanisms(&adjacent),
            MechanismJoin::AdjacentPair([Letter::D, Letter::E])
        );
        assert_eq!(
            join_mechanisms(&[MechanismLetter {
                weight_thousandths: 250,
                letter: Letter::X
            }]),
            MechanismJoin::Undetermined
        );
        assert_eq!(join_mechanisms(&[]), MechanismJoin::Undetermined);
    }

    #[test]
    fn a_glyph_does_not_carry_forbidden_inferences() {
        let denied = [
            GlyphReading::ProbabilityLetterIsRight,
            GlyphReading::PartyPollOrQuestionnaireResponse,
            GlyphReading::AgreeNeutralIsCurrentPractice,
            GlyphReading::RobustCoversRivalEthics,
            GlyphReading::PortfolioJointlyFeasible,
            GlyphReading::MissingInputWasZero,
            GlyphReading::VetoFired,
            GlyphReading::StudyAnswerOfThisIncrement,
            GlyphReading::MoralDisagreement,
            GlyphReading::StatusQuoWithoutARecordedBaseline,
        ];
        for letter in [
            Letter::A,
            Letter::B,
            Letter::C,
            Letter::D,
            Letter::E,
            Letter::X,
        ] {
            for reading in denied {
                assert!(!glyph_entails(letter, reading), "{letter:?} {reading:?}");
            }
            assert_eq!(
                glyph_entails(letter, GlyphReading::WorkingViewRuleProducedThisLetter),
                letter != Letter::X
            );
            assert_eq!(
                glyph_entails(letter, GlyphReading::RuleDidNotDetermineALetter),
                letter == Letter::X
            );
        }
        assert!(may_report_beside_letter(
            Letter::E,
            SideNote::BudgetIdentityFailure
        ));
        assert!(may_report_beside_letter(
            Letter::X,
            SideNote::MissingDiscriminator
        ));
        assert!(!may_report_beside_letter(Letter::X, SideNote::EthicFlip));
        assert!(!may_report_beside_letter(
            Letter::C,
            SideNote::MissingDiscriminator
        ));
        assert!(!glyph_entails(
            Letter::C,
            GlyphReading::AgreeNeutralIsCurrentPractice
        ));
        assert!(!glyph_entails(
            Letter::C,
            GlyphReading::StatusQuoWithoutARecordedBaseline
        ));
    }
}
