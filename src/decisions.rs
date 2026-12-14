//! Can we choose an acceptable action after hearing the replies?
//!
//! Each view is a possible state of the world. In a negotiation, keep
//! **all** the parties in each state. A reading can rule out a forecast.
//! It cannot remove a party whose consent is needed.
//!
//! Each offer names one claim, for example "both towns would agree to
//! this split". Use the same claim across states. Support in every state
//! still possible after a reply suffices. If one possible state refutes the
//! offer, we cannot safely choose it. An offer without a declared
//! opposite can never receive a veto. It can still lack support.
//!
//! [`check`] checks a fixed bundle regardless of price. [`Decisions::strategy`]
//! prices a fixed form and a conversation where the next question depends
//! on earlier replies. Neither requires an exact diagnosis. Three states
//! might allow {A, B}, {B, C} and {A, C}. Every pair shares an offer.
//! The three together share none.
//! To learn one particular claim's status, see [`crate::questions::plan`].
//!
//! The answer assumes that the real state is listed, all possible replies
//! were included and each state's replies can occur in any combination.
//! For tied replies, list whole tuples as labels of one stated question.
//! Expanding them to a product can introduce spurious counterexamples.
//! Omitting a possible reply can create a false guarantee even if the
//! reply is listed for another state.
mod announcement;
mod odds;
mod strategy;
pub use announcement::{Announcement, Likelihood, Lottery, announce};
pub use odds::{Band, Policy, announce_for_all_priors};
pub use strategy::{Form, Shortfall, Step, Strategy};

use crate::questions::{Question, aligned, validate};
use crate::support::{Comparison, Kind, Status};
use serde::Serialize;
use std::collections::BTreeMap;

#[derive(Clone, Copy, Debug, PartialEq, Eq, Serialize)]
#[serde(rename_all = "lowercase")]
pub enum Coverage {
    /// Every possible reply tuple leaves at least one supported choice.
    Covered,
    /// Some tuple lacks a supported choice. Every tuple leaves an offer
    /// with no veto. Check [`crate::support::Graph::missing`] for premises
    /// that might settle the open claims.
    Unresolved,
    /// After some tuple, each offer is refuted in at least one remaining
    /// state. With those vetoes fixed, consider another question or offer.
    Blocked,
}

/// A minimal group of states. Both lists use zero-based input positions.
#[derive(Debug, PartialEq, Eq, Serialize)]
pub struct Group {
    pub states: Vec<usize>,
    /// Each question here rules out a common reply to the whole group.
    /// Empty if all these states can give the same tuple.
    pub separated_by: Vec<usize>,
}

impl Group {
    /// Could these states still be possible after the same replies?
    pub fn can_share_replies(&self) -> bool {
        self.separated_by.is_empty()
    }
}

/// The choices after a possible set of replies. Each offer occurs on exactly one list.
#[derive(Debug, PartialEq, Eq, Serialize)]
pub struct Choices {
    pub states: Vec<usize>,
    /// Supported in every remaining state.
    pub supported: Vec<String>,
    /// Open in at least one state and refuted in none.
    pub unresolved: Vec<String>,
    /// Refuted in at least one state.
    pub vetoed: Vec<String>,
}

/// A replayable report. The comparison digest has the same scope as
/// [`crate::questions::Plan::comparison_sha256`]. It does not cover the
/// menu or stated questions. Keep the full report with the comparison.
#[derive(Debug, Serialize)]
pub struct Decisions {
    comparison_sha256: String,
    views: Vec<Vec<String>>,
    questions: Vec<Question>,
    offers: BTreeMap<String, Vec<Status>>,
    coverage: Coverage,
    gaps: Vec<Group>,
    vetoes: Vec<Group>,
    counterexample: Option<Vec<String>>,
}

impl Decisions {
    pub fn comparison_sha256(&self) -> &str {
        &self.comparison_sha256
    }

    pub fn views(&self) -> &[Vec<String>] {
        &self.views
    }

    pub fn questions(&self) -> &[Question] {
        &self.questions
    }

    /// Status of each offer in view order.
    pub fn offers(&self) -> &BTreeMap<String, Vec<Status>> {
        &self.offers
    }

    pub fn coverage(&self) -> Coverage {
        self.coverage
    }

    /// Minimal groups without a common supported offer. Includes groups
    /// the questions successfully separate.
    pub fn gaps(&self) -> &[Group] {
        &self.gaps
    }

    /// Minimal groups where each offer is refuted somewhere. A smaller
    /// group may already lack common support. Filtering gaps misses those
    /// larger groups of vetoes.
    pub fn vetoes(&self) -> &[Group] {
        &self.vetoes
    }

    /// One possible tuple witnessing the outcome. None for Covered.
    /// The tuple can match more states than the group that exposed it.
    /// With no questions a counterexample is the empty tuple.
    pub fn counterexample(&self) -> Option<&[String]> {
        self.counterexample.as_deref()
    }

    /// Supply one label per question in order. If no state allows this
    /// tuple, stop for review (`Ok(None)`). Never approve a choice on
    /// the strength of an empty set of states.
    pub fn after(&self, replies: &[&str]) -> Result<Option<Choices>, String> {
        if replies.len() != self.questions.len() {
            return Err("expected one reply per question".into());
        }
        let mut states = self.all_states();
        for (q, &label) in self.questions.iter().zip(replies) {
            states = narrow(states, q, label);
        }
        Ok(self.choices(states))
    }

    /// Read any subset of questions by name, for example a completed
    /// [`Form`]. Empty or incomplete forms are allowed. Unknown or repeated
    /// questions are errors. An impossible reply gives `Ok(None)`.
    /// For a planned sequence use [`Strategy::next`] to check the order too.
    pub fn given(&self, answers: &[(&str, &str)]) -> Result<Option<Choices>, String> {
        let mut states = self.all_states();
        let mut asked = 0u32;
        for &(name, label) in answers {
            let Some(i) = self.questions.iter().position(|q| q.name() == name) else {
                return Err(format!("unknown question: {name}"));
            };
            if asked & (1 << i) != 0 {
                return Err(format!("repeated question: {name}"));
            }
            asked |= 1 << i;
            states = narrow(states, &self.questions[i], label);
        }
        Ok(self.choices(states))
    }

    fn all_states(&self) -> usize {
        (1 << self.views.len()) - 1
    }

    fn choices(&self, mask: usize) -> Option<Choices> {
        if mask == 0 {
            return None;
        }
        let mut choices = Choices {
            states: positions(mask).collect(),
            supported: vec![],
            unresolved: vec![],
            vetoed: vec![],
        };
        for (name, row) in &self.offers {
            if choices.states.iter().any(|&i| row[i] == Status::Refuted) {
                choices.vetoed.push(name.clone());
            } else if choices.states.iter().all(|&i| row[i] == Status::Supported) {
                choices.supported.push(name.clone());
            } else {
                choices.unresolved.push(name.clone());
            }
        }
        Some(choices)
    }
}

fn narrow(states: usize, question: &Question, label: &str) -> usize {
    positions(states)
        .filter(|&i| question.replies()[i].iter().any(|r| r == label))
        .fold(0, |mask, i| mask | 1 << i)
}

// For each set of states keep one bit per question with a common reply,
// plus two bits for the existence of a common offer under each standard.
const SUPPORTED: u32 = 1 << 30;
const UNVETOED: u32 = 1 << 31;
const _: () = assert!(crate::questions::MAX_QUESTIONS <= 30);

fn positions(mask: usize) -> impl Iterator<Item = usize> {
    let mut bits = mask;
    std::iter::from_fn(move || {
        if bits == 0 {
            return None;
        }
        let i = bits.trailing_zeros() as usize;
        bits &= bits - 1;
        Some(i)
    })
}

fn minimal(table: &[u32], flag: u32, questions: usize) -> Vec<Group> {
    let mut groups = vec![];
    for (mask, &flags) in table.iter().enumerate().skip(1) {
        // A common choice survives in every subset. Checking all one-state
        // deletions therefore suffices for inclusion minimality.
        if flags & flag == 0 && positions(mask).all(|i| table[mask ^ (1 << i)] & flag != 0) {
            groups.push(Group {
                states: positions(mask).collect(),
                separated_by: (0..questions).filter(|k| flags & (1 << k) == 0).collect(),
            });
        }
    }
    groups
}

fn offer_table(
    comparison: &Comparison,
    offers: &[&str],
) -> Result<BTreeMap<String, Vec<Status>>, String> {
    if offers.is_empty() {
        return Err("no offers listed".into());
    }
    let mut menu = BTreeMap::new();
    let conflicts: Vec<_> = comparison
        .snapshots
        .iter()
        .enumerate()
        .filter_map(|(i, s)| {
            s.nogoods
                .first()
                .map(|clash| format!("active conflict in state {i}: {clash:?}"))
        })
        .collect();
    if !conflicts.is_empty() {
        return Err(conflicts.join("\n"));
    }
    for &offer in offers {
        if offer.is_empty() || menu.contains_key(offer) {
            return Err(format!("offer name is empty or taken: {offer}"));
        }
        aligned(comparison, offer)?;
        let row = comparison
            .claims
            .iter()
            .find(|r| r.name == offer && r.kind == Kind::Claim)
            .ok_or_else(|| format!("an offer must be a claim: {offer}"))?;
        let statuses: Vec<_> = row.verdicts.iter().map(|v| v.status).collect();
        for (i, status) in statuses.iter().enumerate() {
            if !matches!(status, Status::Supported | Status::Open | Status::Refuted) {
                return Err(format!("invalid offer status in state {i}: {offer}"));
            }
        }
        menu.insert(offer.to_owned(), statuses);
    }
    Ok(menu)
}

fn subset_table(
    views: usize,
    menu: &BTreeMap<String, Vec<Status>>,
    questions: &[Question],
) -> Vec<u32> {
    let mut table = vec![0u32; 1 << views];
    for statuses in menu.values() {
        let (mut supported, mut open) = (0usize, 0usize);
        for (i, &status) in statuses.iter().enumerate() {
            match status {
                Status::Supported => supported |= 1 << i,
                Status::Open => open |= 1 << i,
                _ => (),
            }
        }
        table[supported] |= SUPPORTED;
        table[supported | open] |= UNVETOED;
    }
    for (k, q) in questions.iter().enumerate() {
        let mut by_label = BTreeMap::new();
        for (i, row) in q.replies().iter().enumerate() {
            for label in row {
                *by_label.entry(label).or_insert(0usize) |= 1 << i;
            }
        }
        for mask in by_label.into_values() {
            table[mask] |= 1 << k;
        }
    }
    // Propagate each fact to every subset, largest masks first.
    for mask in (1..table.len()).rev() {
        for i in positions(mask) {
            table[mask ^ (1 << i)] |= table[mask];
        }
    }
    table
}

fn assess(
    questions: &[Question],
    gaps: &[Group],
    vetoes: &[Group],
    include: impl Fn(&Question) -> bool,
) -> (Coverage, Option<Vec<String>>) {
    // Every bad reply leaves a minimal bad group. Conversely a tuple
    // shared by such a group can only leave that group or a larger one.
    let shared = |g: &&Group| g.separated_by.iter().all(|&i| !include(&questions[i]));
    let (coverage, witness) = if let Some(group) = vetoes.iter().find(shared) {
        (Coverage::Blocked, Some(group))
    } else if let Some(group) = gaps.iter().find(shared) {
        (Coverage::Unresolved, Some(group))
    } else {
        (Coverage::Covered, None)
    };
    let counterexample = witness.map(|g| {
        questions
            .iter()
            .filter(|q| include(q))
            .map(|q| {
                q.replies()[g.states[0]]
                    .iter()
                    .find(|r| g.states.iter().all(|&i| q.replies()[i].contains(r)))
                    .expect("a common reply in this group")
                    .clone()
            })
            .collect()
    });
    (coverage, counterexample)
}

/// Check the listed offers after asking all the questions, possibly none.
/// Pass the unedited result of [`crate::support::Graph::compare`]. Rebuild
/// after changing the evidence or assumptions. To see what all the
/// states have in common, use no questions and call `after(&[])`.
///
/// Every state must be free of active conflicts, even unrelated ones.
/// Support in this engine can pass through a contested step. We neither
/// drop such a state nor choose which of its premises to withdraw.
///
/// At most 16 views and 20 questions. The check visits subsets of states
/// (at most 65,536), without enumerating the product of reply lists.
pub fn check(
    comparison: &Comparison,
    offers: &[&str],
    questions: &[Question],
) -> Result<Decisions, String> {
    let comparison_sha256 = validate(comparison, questions)?;
    let menu = offer_table(comparison, offers)?;
    let table = subset_table(comparison.views.len(), &menu, questions);
    let gaps = minimal(&table, SUPPORTED, questions.len());
    let vetoes = minimal(&table, UNVETOED, questions.len());
    let (coverage, counterexample) = assess(questions, &gaps, &vetoes, |_| true);
    Ok(Decisions {
        comparison_sha256,
        views: comparison.views.clone(),
        questions: questions.to_vec(),
        offers: menu,
        coverage,
        gaps,
        vetoes,
        counterexample,
    })
}
