//! Plain-text support graphs shared by the command line and browser.
//!
//! A line describes one node, rule, conflict, or withdrawal. References
//! must already exist. Withdrawals belong to this copy of the document.
//! Loading the original text again restores the starting view.

use crate::support::{Graph, Kind, Snapshot};
use serde::Serialize;
use std::collections::BTreeMap;

pub struct Document {
    graph: Graph,
    leaves: BTreeMap<String, Kind>,
    assumptions: Vec<String>,
    opposites: BTreeMap<String, String>,
    withdrawals: Vec<String>,
}

/// Opposites remain named even when neither side currently has support.
#[derive(Serialize)]
pub struct Reading<'a> {
    pub snapshot: Snapshot,
    pub opposites: &'a BTreeMap<String, String>,
}

fn list(names: &str) -> Vec<&str> {
    names.split(';').map(str::trim).collect()
}

impl Document {
    pub fn parse(text: &str) -> Result<Self, String> {
        let mut doc = Self {
            graph: Graph::new(),
            leaves: BTreeMap::new(),
            assumptions: vec![],
            opposites: BTreeMap::new(),
            withdrawals: vec![],
        };
        for (n, line) in text.lines().enumerate() {
            let line = line.trim();
            if line.is_empty() || line.starts_with('#') {
                continue;
            }
            let parts = line.split('|').map(str::trim).collect::<Vec<_>>();
            let g = &mut doc.graph;
            let done = match parts[..] {
                ["observation", name] => {
                    doc.leaves.insert(name.to_string(), Kind::Observation);
                    g.observe(name, 1.)
                }
                ["assumption", name] => {
                    doc.leaves.insert(name.to_string(), Kind::Assumption);
                    doc.assumptions.push(name.to_string());
                    g.assume(name)
                }
                ["claim", name] => g.claim(name),
                ["task", name] => g.task(name),
                ["support", claim, from] => g.support(claim, &list(from)),
                ["oppose", name, a, b] => {
                    doc.opposites.insert(a.to_string(), b.to_string());
                    doc.opposites.insert(b.to_string(), a.to_string());
                    g.oppose(name, a, b)
                }
                ["conflict", name, members] => g.conflict(name, &list(members)),
                ["without", name] => doc.withdraw(name),
                _ => Err("not a statement".into()),
            };
            done.map_err(|e| format!("{}: {e}", n + 1))?;
        }
        Ok(doc)
    }

    pub fn withdraw(&mut self, name: &str) -> Result<(), String> {
        match self.leaves.get(name) {
            Some(Kind::Assumption) => self.assumptions.retain(|a| a != name),
            Some(_) => self.graph.retract(name)?,
            None => return Err(format!("no observation or assumption named: {name}")),
        }
        if !self.withdrawals.iter().any(|n| n == name) {
            self.withdrawals.push(name.to_owned());
        }
        Ok(())
    }

    pub fn withdrawals(&self) -> &[String] {
        &self.withdrawals
    }

    /// A withdrawal comparison starts with all observations and only
    /// the granted assumptions. Reject a contradictory starting point.
    pub fn check_comparison(&self, grants: &[String]) -> Result<(), String> {
        for name in self.withdrawals() {
            match self.leaves[name] {
                Kind::Observation => {
                    return Err(format!(
                        "comparison needs the observation set aside in the file: {name}"
                    ));
                }
                _ if grants.contains(name) => {
                    return Err(format!(
                        "cannot grant an assumption set aside in the file: {name}"
                    ));
                }
                _ => (),
            }
        }
        Ok(())
    }

    pub fn graph(&self) -> &Graph {
        &self.graph
    }

    pub fn view(&self) -> Vec<&str> {
        self.assumptions.iter().map(String::as_str).collect()
    }

    pub fn reading(&self) -> Result<Reading<'_>, String> {
        Ok(Reading {
            snapshot: self.graph.snapshot(&self.view())?,
            opposites: &self.opposites,
        })
    }

    pub fn leaf_count(&self) -> usize {
        self.leaves.len()
    }
}
