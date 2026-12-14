//! How much must one public choice reveal about a binary fact?
//!
//! The sender knows the state and must make a choice. An observer knows
//! the weights and the rule the sender follows. The observer
//! learns only the chosen offer. A different observer, a second release
//! or a sender who prefers one outcome can change the answer.

use super::{aligned, offer_table, validate};
use crate::support::{Comparison, Kind, Status};
use petgraph::{algo::ford_fulkerson, graph::DiGraph};
use serde::Serialize;
use std::collections::{BTreeMap, BTreeSet};

/// One row of the public rule. Draw once, uniformly over the tickets.
/// Every supported offer has an entry, including those with no tickets.
#[derive(Debug, Serialize, PartialEq, Eq)]
pub struct Lottery {
    pub view: Vec<String>,
    pub holds: bool,
    pub weight: u32,
    pub tickets: BTreeMap<String, u64>,
}

/// Conditional chances of an announcement. Divide each number by
/// [`Announcement::scale`]. Their ratio multiplies the observer's prior odds.
#[derive(Debug, Default, Serialize, PartialEq, Eq)]
pub struct Likelihood {
    pub given_true: u64,
    pub given_false: u64,
}

/// One optimal rule and its certificate. There may be others. All rows are hypothetical.
/// Nothing in this report tells the sender which row to use.
#[derive(Debug, Serialize, PartialEq, Eq)]
pub struct Announcement {
    /// Identifies the comparison only. Retain the weights and menu too.
    pub comparison_sha256: String,
    pub fact: String,
    pub rows: Vec<Lottery>,
    /// Total tickets on each side of the fact. Within either side,
    /// row totals are proportional to the supplied weights.
    pub scale: u64,
    /// gap / scale is the least total variation distance between the
    /// two distributions of the announced offer conditional on the fact.
    /// Zero means identical distributions for these weights.
    pub gap: u64,
    /// Even if the sender changed the rule, the chance of announcing
    /// an offer in this set would be at least gap / scale higher given
    /// the fact than given its opposite. Empty when the gap is zero.
    pub event: Vec<String>,
    /// One entry per offer supported in at least one state.
    pub totals: BTreeMap<String, Likelihood>,
    /// These announcements settle the fact under the rule. Each maps to
    /// the value revealed. They occur only in states where *every* legal
    /// choice reveals the fact, though another rule could use other names.
    pub revealing: BTreeMap<String, bool>,
}

/// Find a rule for announcing **one** supported offer while revealing as
/// little as possible about `fact`, measured by total variation distance.
/// Random choices are allowed. A positive gap can coexist with replies
/// that settle the fact completely. The rule avoids such replies in
/// every state where some choice is supported on both sides of the fact.
/// A very unlikely outcome on one side can still be strong evidence.
///
/// Use the unmodified result of [`crate::support::Graph::compare`]. As in
/// [`super::check`], the states must cover the possibilities and each must
/// be conflict free. A state needs at least one supported offer. The fact
/// must be supported or refuted in every state, and both must occur.
///
/// Supply a positive integer weight for each view. Only ratios *within*
/// each side matter. Use `|_| 1` only to assume equal weight per state on
/// each side. The product of the two sums must fit in a `u64`.
///
/// The sender must know enough to implement the lottery for the true
/// state. The rule can depend on the fact itself. A single public choice
/// cannot in general protect a second fact or withstand side information.
pub fn announce(
    comparison: &Comparison,
    offers: &[&str],
    fact: &str,
    weight: impl Fn(&[String]) -> u32,
) -> Result<Announcement, String> {
    let (comparison_sha256, mut rows) = inputs(comparison, offers, fact, weight)?;
    let (yes, no) = weights(&rows);
    let scale = yes * no;
    let (gap, event) = distribute(&mut rows, yes, no);
    let mut totals = BTreeMap::<String, Likelihood>::new();
    for row in &rows {
        for (name, count) in &row.tickets {
            let out = totals.entry(name.clone()).or_default();
            if row.holds {
                out.given_true += *count;
            } else {
                out.given_false += *count;
            }
        }
    }
    let revealing = totals
        .iter()
        .filter_map(|(name, t)| match (t.given_true, t.given_false) {
            (0, 0) => None,
            (0, _) => Some((name.clone(), false)),
            (_, 0) => Some((name.clone(), true)),
            _ => None,
        })
        .collect();
    Ok(Announcement {
        comparison_sha256,
        fact: fact.to_owned(),
        rows,
        scale,
        gap,
        event,
        totals,
        revealing,
    })
}

pub(super) fn inputs(
    comparison: &Comparison,
    offers: &[&str],
    fact: &str,
    weight: impl Fn(&[String]) -> u32,
) -> Result<(String, Vec<Lottery>), String> {
    let comparison_sha256 = validate(comparison, &[])?;
    let menu = offer_table(comparison, offers)?;
    aligned(comparison, fact)?;
    let claim = comparison
        .claims
        .iter()
        .find(|row| row.kind == Kind::Claim && row.name == fact)
        .ok_or_else(|| format!("the fact must be a claim: {fact}"))?;
    let mut rows = Vec::new();
    for (i, verdict) in claim.verdicts.iter().enumerate() {
        let holds = match verdict.status {
            Status::Supported => true,
            Status::Refuted => false,
            _ => return Err(format!("undecided fact in state {i}: {fact}")),
        };
        let view = verdict.view.clone();
        let weight = weight(&view);
        if weight == 0 {
            return Err(format!("expected a positive weight in state {i}"));
        }
        let tickets: BTreeMap<_, _> = menu
            .iter()
            .filter(|(_, statuses)| statuses[i] == Status::Supported)
            .map(|(offer, _)| (offer.clone(), 0))
            .collect();
        if tickets.is_empty() {
            return Err(format!("no supported offer in state {i}"));
        }
        rows.push(Lottery {
            view,
            holds,
            weight,
            tickets,
        });
    }
    let (yes, no) = weights(&rows);
    let scale = yes.checked_mul(no).ok_or("weight product exceeds u64")?;
    if scale == 0 {
        return Err(format!("the fact needs states on both sides: {fact}"));
    }
    Ok((comparison_sha256, rows))
}

pub(super) fn weights(rows: &[Lottery]) -> (u64, u64) {
    let total = |holds| {
        rows.iter()
            .filter(|r| r.holds == holds)
            .map(|r| u64::from(r.weight))
            .sum::<u64>()
    };
    (total(true), total(false))
}

pub(super) fn distribute(rows: &mut [Lottery], yes: u64, no: u64) -> (u64, Vec<String>) {
    let scale = yes * no;
    // Reduce the two sets of weights separately. The one-ticket moves
    // in cover must mean the same thing if a user changes units.
    let divisor = |holds| {
        rows.iter()
            .filter(|r| r.holds == holds)
            .map(|r| u64::from(r.weight))
            .fold(0, gcd)
    };
    let unit = divisor(true) * divisor(false);
    let mut left: Vec<_> = rows
        .iter()
        .map(|r| (u64::from(r.weight) * if r.holds { no } else { yes }) / unit)
        .collect();
    let (unpaired, event) = allocate(rows, &mut left, scale / unit);
    let gap = unpaired * unit;
    for row in rows {
        for count in row.tickets.values_mut() {
            *count *= unit;
        }
    }
    (gap, event)
}

fn gcd(mut a: u64, mut b: u64) -> u64 {
    while b != 0 {
        (a, b) = (b, a % b);
    }
    a
}

// Give each state that has a neighbour at least one matched ticket.
// If a state has no match, every neighbour is full (else the flow
// could grow). That neighbour has at least one ticket per opposite
// state because all weights are positive integers. Some incident edge
// therefore carries at least two. Redirect one ticket, leaving the old
// pair in use. This preserves the maximum and the other matches.
fn cover(edges: &[(usize, usize, String, usize)], flows: &mut [u64], states: usize) {
    let mut adjacent = vec![vec![]; states];
    for &(i, j, _, edge) in edges {
        adjacent[i].push((j, edge));
        adjacent[j].push((i, edge));
    }
    for links in &adjacent {
        let Some(&(other, edge)) = links.first() else {
            continue;
        };
        if links.iter().all(|&(_, e)| flows[e] == 0) {
            let &(_, donor) = adjacent[other]
                .iter()
                .find(|&&(_, e)| flows[e] >= 2)
                .expect("a full neighbour has a spare ticket");
            flows[donor] -= 1;
            flows[edge] += 1;
        }
    }
}

// Pair tickets across the fact whenever both states can announce the
// same offer. A matched pair gives the same outcome on either side.
fn allocate(rows: &mut [Lottery], left: &mut [u64], scale: u64) -> (u64, Vec<String>) {
    let mut graph = DiGraph::new();
    let source = graph.add_node(());
    let sink = graph.add_node(());
    let mut nodes = Vec::new();
    for (row, &mass) in rows.iter().zip(left.iter()) {
        let node = graph.add_node(());
        nodes.push(node);
        if row.holds {
            graph.add_edge(source, node, mass);
        } else {
            graph.add_edge(node, sink, mass);
        }
    }
    let mut edges = Vec::new();
    for (i, a) in rows.iter().enumerate().filter(|(_, r)| r.holds) {
        for (j, b) in rows.iter().enumerate().filter(|(_, r)| !r.holds) {
            if let Some(name) = a.tickets.keys().find(|k| b.tickets.contains_key(*k)) {
                let e = graph.add_edge(nodes[i], nodes[j], scale);
                edges.push((i, j, name.clone(), e.index()));
            }
        }
    }
    let (matched, mut flows) = ford_fulkerson(&graph, source, sink);
    cover(&edges, &mut flows, rows.len());
    for (i, j, name, edge) in &edges {
        for &k in [i, j] {
            let n = flows[*edge];
            *rows[k].tickets.get_mut(name).unwrap() += n;
            left[k] -= n;
        }
    }
    // Reuse an offer that already runs on both sides. Only isolated
    // states have no such offer. All their choices reveal the fact.
    for (row, &rest) in rows.iter_mut().zip(left.iter()) {
        if let Some(paired) = row.tickets.values_mut().find(|n| **n > 0) {
            *paired += rest;
        } else {
            *row.tickets.values_mut().next().unwrap() = rest;
        }
    }

    // Find the states reachable from the unpaired positive tickets in
    // the residual graph. Every offer supported by a reached positive
    // state can occur on the other side only in a reached negative state.
    let mut reached: Vec<_> = rows
        .iter()
        .zip(left.iter())
        .map(|(row, &n)| row.holds && n > 0)
        .collect();
    loop {
        let mut changed = false;
        for &(i, j, _, edge) in &edges {
            if reached[i] && !reached[j] && flows[edge] < scale {
                reached[j] = true;
                changed = true;
            }
            if reached[j] && !reached[i] && flows[edge] > 0 {
                reached[i] = true;
                changed = true;
            }
        }
        if !changed {
            break;
        }
    }
    let event: BTreeSet<_> = rows
        .iter()
        .zip(reached)
        .filter(|(row, seen)| row.holds && *seen)
        .flat_map(|(row, _)| row.tickets.keys().cloned())
        .collect();
    (scale - matched, event.into_iter().collect())
}
