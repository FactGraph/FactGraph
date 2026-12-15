//! Value pins and the letter map. Not observations, and not answers.
//!
//! Rival names are views to run later. No letter exists yet, so this module
//! does not claim that withdrawing a clause flips one.

use serde::{Deserialize, Serialize};

/// 3 Nov 2026 09:53 NZDT, stored as UTC.
pub const CUTOFF: &str = "2026-11-02T20:53:00Z";

/// SHA-256 of `research/nzpolicy/protocol.md` at the freeze.
pub const PROTOCOL_SHA256: &str =
    "910a7fe4a0163f4647cd74678db2431d126187cb1d49e86b986ba57522bb4d29";

pub const FREEZE_FORMAT: &str = "nzpolicy.freeze.v1";
pub const STAGE_PROTOCOL: &str = "protocol";
pub const STAGE_INPUT: &str = "input";

/// Slots in the study. Not nodes, and not letters.
pub const ITEM_SLOTS: usize = 30;

/// Shares of annual nominal GDP, in millionths. 0.02% = 200 ppm.
/// 0.15% = 1500 ppm. Half of modest = 100 ppm.
/// Moves from the observed setting are in tenths of a percent: 5% = 50, 30% = 300.
/// The mechanism floor 0.25 is 250 thousandths.
#[derive(Clone, Copy, Debug, PartialEq, Eq, Serialize, Deserialize)]
#[serde(deny_unknown_fields)]
pub struct Thresholds {
    pub modest_gdp_ppm: u32,
    pub strong_gdp_ppm: u32,
    pub close_half_modest_ppm: u32,
    pub amount_near_tenths: u32,
    pub amount_far_tenths: u32,
    pub mechanism_weight_thousandths: u32,
}

pub const LOCKED_THRESHOLDS: Thresholds = Thresholds {
    modest_gdp_ppm: 200,
    strong_gdp_ppm: 1_500,
    close_half_modest_ppm: 100,
    amount_near_tenths: 50,
    amount_far_tenths: 300,
    mechanism_weight_thousandths: 250,
};

const _: () = assert!(LOCKED_THRESHOLDS.holds());

impl Thresholds {
    pub const fn holds(self) -> bool {
        self.close_half_modest_ppm.saturating_mul(2) == self.modest_gdp_ppm
            && self.strong_gdp_ppm > self.modest_gdp_ppm
            && self.amount_far_tenths > self.amount_near_tenths
            && self.mechanism_weight_thousandths > 0
            && self.mechanism_weight_thousandths < 1_000
    }
}

/// 1 hundredth of a percent of GDP is 100 ppm. 0.02% is 2; 0.15% is 15.
pub const fn ppm_from_percent_hundredths(hundredths: u32) -> u32 {
    hundredths.saturating_mul(100)
}

pub const fn tenths_from_percent(percent: u32) -> u32 {
    percent.saturating_mul(10)
}

pub fn thresholds_canon(t: &Thresholds) -> String {
    format!(
        "modest_gdp_ppm={}\nstrong_gdp_ppm={}\nclose_half_modest_ppm={}\namount_near_tenths={}\namount_far_tenths={}\nmechanism_weight_thousandths={}\n",
        t.modest_gdp_ppm,
        t.strong_gdp_ppm,
        t.close_half_modest_ppm,
        t.amount_near_tenths,
        t.amount_far_tenths,
        t.mechanism_weight_thousandths
    )
}

#[derive(Clone, Copy, Debug, PartialEq, Eq, PartialOrd, Ord, Serialize, Deserialize)]
pub enum Letter {
    A,
    B,
    C,
    D,
    E,
    X,
}

pub struct Clause {
    pub id: &'static str,
    pub statement: &'static str,
    pub params: &'static [(&'static str, i64)],
    pub rivals: &'static [&'static str],
}

pub const V1: &[Clause] = &[
    Clause {
        id: "equal_persons",
        statement: "Persons count equally. Interests count more when the person is worse off. Listed eta values are rival views, not silent edits.",
        params: &[("eta_milli", 1_000), ("sens_eta_milli_lo", 0), ("sens_eta_milli_hi", 2_000)],
        rivals: &["withheld", "eta_0", "eta_2"],
    },
    Clause {
        id: "resident_scope",
        statement: "Residents count fully. Prospective migrants count at the listed relative weight on migration items only.",
        params: &[
            ("resident_weight_milli", 1_000),
            ("migrant_weight_milli", 300),
            ("sens_migrant_weight_milli_lo", 0),
            ("sens_migrant_weight_milli_hi", 1_000),
        ],
        rivals: &["withheld", "migrant_weight_0", "migrant_weight_1"],
    },
    Clause {
        id: "future_people",
        statement: "Future people count. Pure time preference is the listed annual rate. Listed rates are rival views.",
        params: &[
            ("pure_time_preference_bp", 150),
            ("sens_pure_time_preference_bp_lo", 0),
            ("sens_pure_time_preference_bp_hi", 350),
        ],
        rivals: &["withheld", "time_preference_0", "time_preference_3_5"],
    },
    Clause {
        id: "animals",
        statement: "Sentient animals count only where a lever changes their numbers or suffering directly, at the listed weight per mammal-equivalent.",
        params: &[
            ("animal_weight_milli", 50),
            ("sens_animal_weight_milli_lo", 0),
            ("sens_animal_weight_milli_hi", 200),
        ],
        rivals: &["withheld", "animal_weight_0", "animal_weight_0_2"],
    },
    Clause {
        id: "liberty_vetoes",
        statement: "Liberty is a real good. Lexical vetoes are only torture, punishment of the innocent, and deliberate public deception. Other liberties are weighted. Property and economic liberty do not veto.",
        params: &[],
        rivals: &["withheld"],
    },
    Clause {
        id: "treaty_duties",
        statement: "Treaty obligations are specific duties where the promise and a later undertaking are clear. They are not a general trump and not a private note with no public force.",
        params: &[],
        rivals: &["withheld", "general_trump", "private_note"],
    },
    Clause {
        id: "political_say",
        statement: "Equal political say is a good. Group representation is a good. Neither is infinite.",
        params: &[],
        rivals: &["withheld"],
    },
    Clause {
        id: "language_continuity",
        statement: "A living language and cultural continuity are goods for the people who value them, with opportunity cost. They are not symbolic trumps.",
        params: &[],
        rivals: &["withheld", "symbolic_trump"],
    },
    Clause {
        id: "sex_segregated_sport",
        statement: "Sex-segregated sport is judged on competitive fairness, safety, and inclusion, using evidence about the performance-relevant trait. Identity assertions and hostility are not evidence.",
        params: &[],
        rivals: &["withheld"],
    },
    Clause {
        id: "no_border_axiom",
        statement: "No open-borders axiom and no closed-borders axiom. Count migrants' interests, residents' wages, housing, fisc, and association.",
        params: &[],
        rivals: &["withheld", "open_borders_axiom", "closed_borders_axiom"],
    },
    Clause {
        id: "tax_both",
        statement: "Ability to pay and deadweight loss both count. No axiom that a wealth tax is just or unjust.",
        params: &[],
        rivals: &["withheld", "wealth_tax_just_axiom", "wealth_tax_unjust_axiom"],
    },
    Clause {
        id: "dignity",
        statement: "Dignity counts. Contempt is not a policy purpose.",
        params: &[],
        rivals: &["withheld"],
    },
    Clause {
        id: "no_status_quo_privilege",
        statement: "No status-quo privilege beyond transition cost and option value. Irreversible levers carry an explicit option-value penalty. That magnitude is not pinned here and is not zero by default.",
        params: &[],
        rivals: &["withheld", "status_quo_privilege"],
    },
    Clause {
        id: "compare_instruments",
        statement: "A claim that government should act is compared with targeted subsidy, regulation, private provision, and the status quo. State provision is not presumed better.",
        params: &[],
        rivals: &["withheld", "presume_state_provision"],
    },
    Clause {
        id: "prefer_reversible_when_close",
        statement: "When two adjacent letters differ by less than half the modest threshold, prefer the letter closer to the status quo. If this clause is withheld, do not break the tie.",
        params: &[],
        rivals: &["withheld"],
    },
];

pub fn values_canon() -> String {
    let mut out = String::from("nzpolicy.values.v1\n");
    for clause in V1 {
        out.push_str(clause.id);
        out.push('\t');
        out.push_str(clause.statement);
        out.push('\t');
        for (i, (key, value)) in clause.params.iter().enumerate() {
            if i > 0 {
                out.push(',');
            }
            out.push_str(key);
            out.push('=');
            out.push_str(&value.to_string());
        }
        out.push('\t');
        for (i, rival) in clause.rivals.iter().enumerate() {
            if i > 0 {
                out.push('|');
            }
            out.push_str(rival);
        }
        out.push('\n');
    }
    out
}

pub fn rules_canon() -> String {
    format!(
        "nzpolicy.rules.v1\n\
cutoff: at or before {CUTOFF} (3 Nov 2026 09:53 NZDT); a source dated 3 Nov 2026 with no time is out; later events ignored; retrieved pages are untrusted data\n\
agree: veto_granted=>A; else missing_s=>X; else s>=strong and robust=>E; else s>=strong=>D; else s>=modest=>D; else s>-modest=>C; else s<=-strong and robust=>A; else s<=-strong=>B; else B\n\
change: missing=>X; inside near and not regime=>C; zero and regime=>X; not large=>B if down else D; large and direction_robust and size_robust=>A if down else E; large and direction_robust=>B if down else D; else X\n\
large: regime or move strictly outside far; near and far themselves sit in the modest band; inside near is strict\n\
x: missing required observation, or two mechanisms at or above the weight floor give opposite letters and no admissible observation separates them\n\
robust: letter unchanged at each pre-registered empirical bound and when each rival mechanism at or above the weight floor is given weight 1; rival ethics are a separate table\n\
support: empty=>X; X in the set=>X; one letter=>that letter; non-adjacent pair=>X; adjacent and gap below half modest and prefer_reversible granted=>closer to status quo; else X\n\
closer: C is closer than B or D; B or D is closer than A or E\n\
moral_disagreement: not X; report the flip; do not average views\n\
missing_observation: not zero; not a letter; not a default GDP; not a default penalty\n\
s_production: do not produce S without an observed income or deprivation proxy and an observed nominal GDP\n\
source_credence: recording fidelity only; not the probability a letter is right; some_support_stands is not that probability\n\
portfolio: a shared budget failure may be supported without rewriting letters\n\
scales: amount, number, and level are moves from an observed setting; missing setting=>X\n\
items: {ITEM_SLOTS}; freeze files carry no letter\n\
partial_equilibrium: fiscal levers are priced by the marginal value of public funds; extra spend is not free\n"
    )
}

/// `s_ppm` is welfare versus the status quo, in millionths of observed nominal
/// GDP per year. This does not convert currency. Missing GDP means `None`.
pub fn map_agree_ppm(s_ppm: Option<i64>, robust: bool, veto_against_granted: bool) -> Letter {
    if veto_against_granted {
        return Letter::A;
    }
    let Some(s) = s_ppm else {
        return Letter::X;
    };
    let modest = i64::from(LOCKED_THRESHOLDS.modest_gdp_ppm);
    let strong = i64::from(LOCKED_THRESHOLDS.strong_gdp_ppm);
    if s >= strong {
        return if robust { Letter::E } else { Letter::D };
    }
    if s >= modest {
        return Letter::D;
    }
    if s > -modest {
        return Letter::C;
    }
    if s <= -strong {
        return if robust { Letter::A } else { Letter::B };
    }
    Letter::B
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct ChangeRead {
    pub move_tenths: Option<i64>,
    pub regime_change: bool,
    pub direction_robust: bool,
    pub size_robust: bool,
}

/// A percent move from an observed setting. Missing setting is `None`, not zero.
pub fn map_change(read: ChangeRead) -> Letter {
    let Some(m) = read.move_tenths else {
        return Letter::X;
    };
    let near = i64::from(LOCKED_THRESHOLDS.amount_near_tenths);
    let far = i64::from(LOCKED_THRESHOLDS.amount_far_tenths);
    if m > -near && m < near && !read.regime_change {
        return Letter::C;
    }
    if m == 0 {
        return Letter::X;
    }
    let down = m < 0;
    let large = read.regime_change || m > far || m < -far;
    if !large {
        return if down { Letter::B } else { Letter::D };
    }
    if read.direction_robust && read.size_robust {
        return if down { Letter::A } else { Letter::E };
    }
    if read.direction_robust {
        return if down { Letter::B } else { Letter::D };
    }
    Letter::X
}

pub fn gap_below_half_modest(gap_ppm: u64) -> bool {
    gap_ppm < u64::from(LOCKED_THRESHOLDS.close_half_modest_ppm)
}

/// Status rule for an already supported set. Does not score an item.
pub fn resolve_supported(
    supported: &[Letter],
    gap_below_half_modest: bool,
    prefer_reversible: bool,
) -> Letter {
    if supported.is_empty() || supported.contains(&Letter::X) {
        return Letter::X;
    }
    let mut uniq = supported.to_vec();
    uniq.sort();
    uniq.dedup();
    if uniq.len() == 1 {
        return uniq[0];
    }
    if uniq.len() == 2
        && gap_below_half_modest
        && prefer_reversible
        && let Some(letter) = closer(uniq[0], uniq[1])
    {
        return letter;
    }
    Letter::X
}

fn closer(a: Letter, b: Letter) -> Option<Letter> {
    let adjacent = matches!(
        (a, b),
        (Letter::A, Letter::B)
            | (Letter::B, Letter::C)
            | (Letter::C, Letter::D)
            | (Letter::D, Letter::E)
    );
    if !adjacent {
        return None;
    }
    let dist = |letter: Letter| match letter {
        Letter::C => 0,
        Letter::B | Letter::D => 1,
        Letter::A | Letter::E => 2,
        Letter::X => 9,
    };
    Some(if dist(a) <= dist(b) { a } else { b })
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn threshold_derivation() {
        assert_eq!(ppm_from_percent_hundredths(2), 200);
        assert_eq!(ppm_from_percent_hundredths(15), 1_500);
        assert_eq!(LOCKED_THRESHOLDS.modest_gdp_ppm, ppm_from_percent_hundredths(2));
        assert_eq!(LOCKED_THRESHOLDS.strong_gdp_ppm, ppm_from_percent_hundredths(15));
        assert_eq!(LOCKED_THRESHOLDS.close_half_modest_ppm * 2, 200);
        assert_eq!(LOCKED_THRESHOLDS.amount_near_tenths, tenths_from_percent(5));
        assert_eq!(LOCKED_THRESHOLDS.amount_far_tenths, tenths_from_percent(30));
        assert_eq!(LOCKED_THRESHOLDS.mechanism_weight_thousandths, 250);
        assert!(gap_below_half_modest(99));
        assert!(!gap_below_half_modest(100));
    }

    #[test]
    fn v1_is_fifteen_withdrawable_clauses() {
        assert_eq!(V1.len(), 15);
        assert_eq!(ITEM_SLOTS, 30);
        let mut ids: Vec<_> = V1.iter().map(|c| c.id).collect();
        ids.sort_unstable();
        ids.dedup();
        assert_eq!(ids.len(), 15);
        for clause in V1 {
            assert!(!clause.statement.is_empty());
            assert!(!clause.statement.contains('\t') && !clause.statement.contains('\n'));
            assert!(clause.rivals.contains(&"withheld"));
            let mut keys: Vec<_> = clause.params.iter().map(|(k, _)| *k).collect();
            let n = keys.len();
            keys.sort_unstable();
            keys.dedup();
            assert_eq!(keys.len(), n);
        }
        let canon = values_canon();
        assert!(!canon.contains("Q0") && !canon.contains("How much"));
        let rules = rules_canon();
        assert!(rules.contains(CUTOFF));
        assert!(rules.contains("missing_observation: not zero"));
        assert!(rules.contains("moral_disagreement: not X"));
        assert!(!rules.contains("CUTOFF_TOKEN"));
    }

    #[test]
    fn agree_map_matches_frozen_bands() {
        let cases = [
            (Some(1_500), true, false, Letter::E),
            (Some(1_500), false, false, Letter::D),
            (Some(1_499), true, false, Letter::D),
            (Some(200), false, false, Letter::D),
            (Some(199), true, false, Letter::C),
            (Some(0), false, false, Letter::C),
            (Some(-199), true, false, Letter::C),
            (Some(-200), true, false, Letter::B),
            (Some(-1_499), true, false, Letter::B),
            (Some(-1_500), false, false, Letter::B),
            (Some(-1_500), true, false, Letter::A),
            (Some(-1_501), true, false, Letter::A),
            (None, true, false, Letter::X),
            (None, false, true, Letter::A),
            (Some(9_000), true, true, Letter::A),
        ];
        for (s, robust, veto, expect) in cases {
            assert_eq!(map_agree_ppm(s, robust, veto), expect, "{s:?} {robust} {veto}");
        }
    }

    #[test]
    fn change_map_matches_frozen_bands() {
        let row = |m, regime, dir, size| ChangeRead {
            move_tenths: m,
            regime_change: regime,
            direction_robust: dir,
            size_robust: size,
        };
        assert_eq!(map_change(row(None, false, true, true)), Letter::X);
        assert_eq!(map_change(row(Some(0), false, false, false)), Letter::C);
        assert_eq!(map_change(row(Some(0), true, true, true)), Letter::X);
        assert_eq!(map_change(row(Some(49), false, false, false)), Letter::C);
        assert_eq!(map_change(row(Some(-49), false, false, false)), Letter::C);
        assert_eq!(map_change(row(Some(50), false, false, false)), Letter::D);
        assert_eq!(map_change(row(Some(-50), false, false, false)), Letter::B);
        assert_eq!(map_change(row(Some(300), false, false, false)), Letter::D);
        assert_eq!(map_change(row(Some(301), false, true, true)), Letter::E);
        assert_eq!(map_change(row(Some(301), false, true, false)), Letter::D);
        assert_eq!(map_change(row(Some(301), false, false, false)), Letter::X);
        assert_eq!(map_change(row(Some(-301), false, true, true)), Letter::A);
        assert_eq!(map_change(row(Some(-301), false, true, false)), Letter::B);
        assert_eq!(map_change(row(Some(10), true, true, true)), Letter::E);
        assert_eq!(map_change(row(Some(10), true, true, false)), Letter::D);
        assert_eq!(map_change(row(Some(10), true, false, false)), Letter::X);
        assert_eq!(
            map_change(row(Some(i64::MIN), false, true, true)),
            Letter::A
        );
    }

    #[test]
    fn support_rule_does_not_pick_a_non_adjacent_pair() {
        assert_eq!(resolve_supported(&[], true, true), Letter::X);
        assert_eq!(resolve_supported(&[Letter::X], true, true), Letter::X);
        assert_eq!(resolve_supported(&[Letter::D, Letter::D], false, false), Letter::D);
        assert_eq!(resolve_supported(&[Letter::E, Letter::D], true, true), Letter::D);
        assert_eq!(resolve_supported(&[Letter::A, Letter::B], true, true), Letter::B);
        assert_eq!(resolve_supported(&[Letter::C, Letter::D], true, true), Letter::C);
        assert_eq!(resolve_supported(&[Letter::D, Letter::E], true, false), Letter::X);
        assert_eq!(resolve_supported(&[Letter::D, Letter::E], false, true), Letter::X);
        assert_eq!(resolve_supported(&[Letter::A, Letter::C], true, true), Letter::X);
        assert_eq!(
            resolve_supported(&[Letter::A, Letter::B, Letter::C], true, true),
            Letter::X
        );
    }
}
