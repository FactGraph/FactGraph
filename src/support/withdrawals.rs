//! Find test cases where two versions give different answers after a withdrawal.
use super::{Graph, Kind, Status, cuts, label, minimal, read};
use serde::Serialize;
use std::collections::{BTreeMap, BTreeSet};

/// A comparison of the target's status only. This does not compare the
/// identities of sources, the text of rules, probabilities or conflicts.
#[derive(Debug, PartialEq, Eq, Serialize)]
pub struct WithdrawalDiff {
    pub target: String,
    pub opposite: Option<String>,
    pub view: Vec<String>,
    pub withdrawable: Vec<String>,
    /// Fixed leaves in the minimal grounded supports of the claim or
    /// opposite. This includes retracted observations and assumptions
    /// the view did not grant. A rule with no grounded support is absent.
    pub fixed_before: Vec<FixedLeaf>,
    pub fixed_after: Vec<FixedLeaf>,
    /// With all the selected leaves still present.
    pub before: Status,
    pub after: Status,
    /// Empty exactly when every subset of the named withdrawals gives the
    /// same status in both graphs. Multiple cases can describe one test.
    pub differences: Vec<WithdrawalCase>,
}

/// The state of one premise outside the set of possible withdrawals.
#[derive(Debug, PartialEq, Eq, Serialize)]
pub struct FixedLeaf {
    pub name: String,
    pub kind: Kind,
    pub r#in: bool,
}

#[derive(Clone, Copy, Debug, PartialEq, Eq, Serialize)]
#[serde(rename_all = "lowercase")]
pub enum Survives {
    Before,
    After,
}

/// A sufficient and minimal pair of instructions. Within the chosen leaves,
/// withdraw everything in `without` and retain everything in `keep`. The
/// named side of the claim then has support in only one version. Other
/// withdrawals can change the opposite's support but cannot erase this
/// difference unless they take away something in `keep`.
#[derive(Debug, PartialEq, Eq, Serialize)]
pub struct WithdrawalCase {
    /// Either the target or its declared opposite.
    pub side: String,
    pub survives: Survives,
    pub without: Vec<String>,
    pub keep: Vec<String>,
    /// One set of fixed premises that completes the surviving support
    /// together with `keep`. Even an empty `keep` can need fixed premises.
    pub fixed_witness: Vec<String>,
    /// Status of the original target after withdrawing exactly `without`.
    /// Further withdrawals outside `keep` may change either status.
    /// The two will still differ on the named side.
    pub before: Status,
    pub after: Status,
}

// On each side a route is the set of selected leaves it needs. A surviving
// route through fixed premises alone projects to the empty set, which
// subsumes all other routes. An empty family means no route fires.
type Routes = Vec<Vec<usize>>;

#[derive(Default)]
struct Projection {
    routes: Routes,
    witness: BTreeMap<Vec<usize>, Vec<String>>,
}

struct Reading {
    sides: [Projection; 2],
    fixed: Vec<FixedLeaf>,
    opposite: Option<String>,
    roles: Vec<(Kind, bool, bool)>,
}

impl Reading {
    fn project(g: &Graph, target: &str, view: &[String], keys: &[String]) -> Result<Self, String> {
        let id = g.find(target)?;
        if g.meta[id].kind != Kind::Claim {
            return Err(format!("expected a claim: {target}"));
        }
        let other = g.meta[id].opposite;
        let mut active: Vec<_> = g
            .nodes
            .iter()
            .enumerate()
            .map(|(i, n)| g.meta[i].kind == Kind::Observation && n.stands(&g.db))
            .collect();
        for name in view {
            let i = g.find(name)?;
            if g.meta[i].kind != Kind::Assumption {
                return Err(format!("a view lists assumptions only: {name}"));
            }
            active[i] = true;
        }
        let mut selected = vec![None; active.len()];
        let mut roles = vec![];
        for (k, name) in keys.iter().enumerate() {
            let i = g.find(name)?;
            if !active[i] {
                return Err(format!(
                    "expected a standing leaf: {name}. Leave retracted or ungranted premises off the withdrawal list"
                ));
            }
            selected[i] = Some(k);
            roles.push((g.meta[i].kind, g.meta[i].record, g.independence == Some(i)));
        }
        let mut background = BTreeSet::new();
        let mut project = |id: usize| {
            let mut witness = BTreeMap::new();
            for route in label(&g.db, g.nodes[id]) {
                let mut keep = vec![];
                let mut fixed = vec![];
                for x in route {
                    if let Some(k) = selected[x.0] {
                        keep.push(k);
                    } else {
                        background.insert(x.0);
                        fixed.push(g.meta[x.0].name.clone());
                    }
                }
                if route.iter().all(|x| active[x.0]) {
                    keep.sort_unstable();
                    fixed.sort();
                    // Several routes can project to the same instructions.
                    // Show a shortest fixed completion, breaking ties by name.
                    let entry = witness.entry(keep).or_insert_with(|| fixed.clone());
                    if (fixed.len(), &fixed) < (entry.len(), entry) {
                        *entry = fixed;
                    }
                }
            }
            let routes = minimal(witness.keys().cloned().collect());
            Projection { routes, witness }
        };
        let sides = [project(id), other.map(project).unwrap_or_default()];
        let mut fixed: Vec<_> = background
            .into_iter()
            .map(|i| FixedLeaf {
                name: g.meta[i].name.clone(),
                kind: g.meta[i].kind,
                r#in: active[i],
            })
            .collect();
        fixed.sort_by(|a, b| a.name.cmp(&b.name));
        Ok(Self {
            sides,
            fixed,
            opposite: other.map(|i| g.meta[i].name.clone()),
            roles,
        })
    }

    fn status(&self, out: &[usize]) -> Status {
        let holds = |routes: &Routes| {
            routes
                .iter()
                .any(|s| s.iter().all(|x| out.binary_search(x).is_err()))
        };
        read(
            Kind::Claim,
            holds(&self.sides[0].routes),
            holds(&self.sides[1].routes),
        )
    }
}

// Hit every route in the losing version without touching the witness.
// A route inside the witness makes this impossible. If there is no route
// to hit, there is one minimal instruction, to withdraw nothing.
fn cuts_avoiding(routes: &Routes, keep: &[usize]) -> Routes {
    if routes.is_empty() {
        return vec![vec![]];
    }
    let mut remaining = vec![];
    for route in routes {
        let available: Vec<_> = route
            .iter()
            .copied()
            .filter(|x| keep.binary_search(x).is_err())
            .collect();
        if available.is_empty() {
            return vec![];
        }
        remaining.push(available);
    }
    cuts(&minimal(remaining))
}

impl Graph {
    /// Compare the same claim in two graphs under every subset of further
    /// withdrawals from a supplied list. Each listed name must stand in
    /// both graphs as the same kind of observation or granted assumption.
    /// All other leaves stay as they are in each graph. The view grants
    /// only the named assumptions. A new observation stands unless retracted
    /// in its graph. An assumption unique to either graph stays ungranted.
    ///
    /// As in [Graph::check], conflicts do not prune support. Changes to
    /// conflicts alone never produce a case. Only claims and their
    /// opposites are compared.
    ///
    /// The caller vouches for the identity of the claim, its opposite and
    /// the listed leaves. Same names are required but do not prove that a
    /// reading, its source or the question still means the same thing.
    ///
    /// Uses grounded labels before the observation-only reduction in a
    /// snapshot. Labels, cuts and the answer can all grow exponentially.
    /// Equal projected labels need no enumeration of cuts.
    pub fn withdrawal_diff(
        &self,
        next: &Graph,
        view: &[&str],
        target: &str,
        withdrawable: &[&str],
    ) -> Result<WithdrawalDiff, String> {
        let sorted = |names: &[&str]| {
            let mut names: Vec<_> = names.iter().map(|s| s.to_string()).collect();
            names.sort();
            names.dedup();
            names
        };
        let view = sorted(view);
        let keys = sorted(withdrawable);
        let before = Reading::project(self, target, &view, &keys)?;
        let after = Reading::project(next, target, &view, &keys)?;
        if before.opposite != after.opposite {
            return Err(format!("different opposites for {target}"));
        }
        if let Some(i) = before
            .roles
            .iter()
            .zip(&after.roles)
            .position(|(a, b)| a != b)
        {
            return Err(format!("different leaf roles for {}", keys[i]));
        }

        let names = |s: &[usize]| s.iter().map(|&k| keys[k].clone()).collect();
        let mut differences = vec![];
        for (k, side) in std::iter::once(target)
            .chain(before.opposite.as_deref())
            .enumerate()
        {
            let left = &before.sides[k];
            let right = &after.sides[k];
            if left.routes == right.routes {
                continue;
            }
            for (survives, winning, losing) in [
                (Survives::Before, left, right),
                (Survives::After, right, left),
            ] {
                for keep in &winning.routes {
                    for out in cuts_avoiding(&losing.routes, keep) {
                        differences.push(WithdrawalCase {
                            side: side.into(),
                            survives,
                            without: names(&out),
                            keep: names(keep),
                            fixed_witness: winning.witness[keep].clone(),
                            before: before.status(&out),
                            after: after.status(&out),
                        });
                    }
                }
            }
        }
        Ok(WithdrawalDiff {
            target: target.into(),
            view,
            withdrawable: keys,
            before: before.status(&[]),
            after: after.status(&[]),
            opposite: before.opposite,
            fixed_before: before.fixed,
            fixed_after: after.fixed,
            differences,
        })
    }
}
