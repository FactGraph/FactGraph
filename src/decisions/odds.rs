//! One public choice for observers who disagree on the odds of a fact.
//!
//! Everyone uses the same relative weights *within* each side. They
//! hear one announcement. The sender knows the state. See 024-odds.

use super::announcement::{Lottery, distribute, inputs, weights};
use crate::support::Comparison;
use serde::Serialize;
use std::collections::BTreeSet;

/// Every offer used here has the same likelihood ratio. Given the
/// fact, the probability of hearing any of these offers as a group is
/// `true_weight / rule.true_weight`. The other side uses the false totals.
#[derive(Debug, Serialize, PartialEq, Eq)]
pub struct Band {
    pub true_weight: u64,
    pub false_weight: u64,
    /// Only offers with positive tickets, in no other band.
    pub offers: Vec<String>,
    /// Find the true state by view, then draw uniformly from that row.
    /// Ticket totals are local to a row. Never pool them across bands.
    pub rows: Vec<Lottery>,
}

/// A lottery for each state and its consequences for a listener.
#[derive(Debug, Serialize, PartialEq, Eq)]
pub struct Policy {
    pub comparison_sha256: String,
    pub fact: String,
    pub true_weight: u64,
    pub false_weight: u64,
    /// In order from strongest evidence for the fact to strongest against.
    pub bands: Vec<Band>,
}

impl Policy {
    /// Probability of a correct guess by the best observer at the given
    /// prior odds, as an unreduced fraction. Both inputs zero gives None.
    pub fn best_guess(&self, prior_true: u32, prior_false: u32) -> Option<(u128, u128)> {
        let (a, b) = (u128::from(prior_true), u128::from(prior_false));
        if a + b == 0 {
            return None;
        }
        let (p, q) = (u128::from(self.true_weight), u128::from(self.false_weight));
        let correct = self
            .bands
            .iter()
            .map(|band| {
                (a * u128::from(band.true_weight) * q).max(b * u128::from(band.false_weight) * p)
            })
            .sum();
        Some((correct, (a + b) * p * q))
    }
}

/// Choose one supported offer to minimize an observer's chance of
/// guessing `fact` correctly, simultaneously at every prior probability.
///
/// Same inputs and limits as [`super::announce`]. A different prior
/// changes only the relative weight of the two sides. Other background
/// knowledge, a second announcement or a visible random draw could
/// change the answer. This offers no protection for any other fact.
///
/// The simpler [`super::announce`] has a common ticket scale and gives
/// one lower bound for equal priors. Here each split uses the same
/// calculation on fewer states. There are at most 2n - 1 calls for n states.
pub fn announce_for_all_priors(
    comparison: &Comparison,
    offers: &[&str],
    fact: &str,
    weight: impl Fn(&[String]) -> u32,
) -> Result<Policy, String> {
    let (comparison_sha256, rows) = inputs(comparison, offers, fact, weight)?;
    let (true_weight, false_weight) = weights(&rows);
    let mut bands = vec![];
    separate(rows, &mut bands);
    Ok(Policy {
        comparison_sha256,
        fact: fact.to_owned(),
        true_weight,
        false_weight,
        bands,
    })
}

fn separate(mut rows: Vec<Lottery>, bands: &mut Vec<Band>) {
    let (yes, no) = weights(&rows);
    if yes == 0 || no == 0 {
        // Every choice identifies the side.
        for row in &mut rows {
            *row.tickets.values_mut().next().unwrap() = 1;
        }
    } else {
        let (gap, event) = distribute(&mut rows, yes, no);
        if gap != 0 {
            // At the current odds, take the event with greatest excess.
            // Split into rows forced into the event on the true side
            // and rows able to enter it on the false side vs the rest.
            let (high, low): (Vec<_>, Vec<_>) = rows
                .into_iter()
                .map(|mut row| {
                    row.tickets.values_mut().for_each(|n| *n = 0);
                    row
                })
                .partition(|row| {
                    if row.holds {
                        row.tickets.keys().all(|offer| event.contains(offer))
                    } else {
                        row.tickets.keys().any(|offer| event.contains(offer))
                    }
                });
            // A positive gap forces some true mass in and some false mass out.
            assert!(!high.is_empty() && !low.is_empty());
            separate(high, bands);
            separate(low, bands);
            return;
        }
    }
    let offers: BTreeSet<_> = rows
        .iter()
        .flat_map(|row| {
            row.tickets
                .iter()
                .filter(|(_, n)| **n != 0)
                .map(|(k, _)| k.clone())
        })
        .collect();
    bands.push(Band {
        true_weight: yes,
        false_weight: no,
        offers: offers.into_iter().collect(),
        rows,
    });
}
