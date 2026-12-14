//! Which questions would tell the listed views apart?
//!
//! A comparison reads one target under several listed views. Where two
//! views give the target a different status, someone may want to know which
//! view they are in. This module takes candidate questions that a person
//! wrote down, each with a whole-number cost and the replies each view
//! allows, and finds the cheapest bundles that separate every such pair.
//!
//! A question separates two views only when they share no possible reply.
//! A view that withholds an assumption has not denied it, so it allows
//! either reply and is separated from nobody by that question.
//!
//! Open and contested are statuses of their own here. A view where the
//! target is open differs from one where it is supported.
//!
//! The rule is conservative. It looks at one question at a time. If two
//! views share a reply on every question, the rule calls them
//! indistinguishable. That is right only when each view's replies can occur
//! in any combination. If a view ties its replies together, so that two
//! answers always agree, a pair of questions can separate views that
//! neither separates alone, and this rule misses that. State such a tie as
//! one combined question.
//!
//! A cost is a whole number or unknown. Unknown is not zero. A question
//! with no known cost still counts towards whether two views can be told
//! apart, and it is never put in a priced bundle.
//!
//! What this does not do. It uses no probabilities and ranks nothing by
//! likelihood. It finds no question that nobody listed. The bundle is fixed
//! before any reply arrives, so it never plans a second question from the
//! first reply. The search is exact over every subset, which is why the
//! limits below are small.
use crate::support::{Comparison, Graph, Kind, Status};
use serde::Serialize;

/// The most views a plan will take. Sixteen views make 120 pairs.
pub const MAX_VIEWS: usize = 16;
/// The most candidate questions. Twenty make about a million subsets.
pub const MAX_QUESTIONS: usize = 20;
/// The most cheapest bundles listed before `truncated` is set.
pub const MAX_BUNDLES: usize = 64;

/// A candidate question. `replies[k]` lists every reply possible under
/// listed view `k`. A view that cannot predict the reply lists them all.
#[derive(Clone, Debug, PartialEq, Serialize)]
pub struct Question {
    pub name: String,
    /// None when nobody has priced the question.
    pub cost: Option<u32>,
    pub replies: Vec<Vec<String>>,
}

#[derive(Clone, Debug, PartialEq, Serialize)]
pub struct Plan {
    pub target: String,
    /// The target's status in each listed view, in the caller's order.
    pub statuses: Vec<Status>,
    /// Pairs of views, by position, whose target status differs.
    pub pairs: Vec<(usize, usize)>,
    /// The cost of a cheapest bundle. None when no bundle of priced
    /// questions separates every pair.
    pub cost: Option<u64>,
    /// Every cheapest bundle that has no cheaper or smaller part doing the
    /// same work. Ties are all listed, up to `MAX_BUNDLES`.
    pub bundles: Vec<Vec<String>>,
    /// Pairs that no listed question separates.
    pub indistinguishable: Vec<(usize, usize)>,
    /// Pairs that only a question of unknown cost separates.
    pub unpriced: Vec<(usize, usize)>,
    pub truncated: bool,
}

const YES: &str = "yes";
const NO: &str = "no";

/// The question "does this node hold?", with replies read from the graph.
/// A supported claim or a granted assumption answers yes. A refuted claim
/// answers no. An open or contested claim and a withheld assumption allow
/// either reply.
///
/// This models an ideal yes-or-no check: whenever a view predicts the
/// answer, the check returns that answer. A real witness or instrument can
/// be wrong, and a claim can be supported in a view and still false. Write
/// the replies by hand when the check is less than ideal.
pub fn about(comparison: &Comparison, node: &str, cost: Option<u32>) -> Result<Question, String> {
    let either = || vec![YES.to_string(), NO.to_string()];
    let replies = if let Some(row) = comparison.claims.iter().find(|r| r.name == node) {
        if row.kind != Kind::Claim {
            return Err(format!(
                "a question is about a claim or an assumption: {node}"
            ));
        }
        row.verdicts
            .iter()
            .map(|v| match v.status {
                Status::Supported => vec![YES.to_string()],
                Status::Refuted => vec![NO.to_string()],
                _ => either(),
            })
            .collect()
    } else {
        let mut replies = vec![];
        for snapshot in &comparison.snapshots {
            let leaf = snapshot
                .leaves
                .iter()
                .find(|l| l.name == node && l.kind == Kind::Assumption)
                .ok_or_else(|| format!("a question is about a claim or an assumption: {node}"))?;
            replies.push(if leaf.r#in {
                vec![YES.to_string()]
            } else {
                either()
            });
        }
        replies
    };
    Ok(Question {
        name: node.into(),
        cost,
        replies,
    })
}

/// Like `about`, but a view that cannot take an assumption answers no.
///
/// `about` reads a withheld assumption as "either reply". That is wrong
/// when the view already rules the assumption out: granting it beside the
/// view's own assumptions would make a declared conflict hold. `compare`
/// refuses such a view, so here the reply is no.
///
/// The comparison must be the one this graph gives for the same views.
/// A graph changed since the comparison was made is refused.
///
/// A conflict that also rests on an observation does not count. `compare`
/// accepts that view and reports the conflict, because the record may be
/// the member that gives way.
pub fn about_in(
    graph: &Graph,
    comparison: &Comparison,
    node: &str,
    cost: Option<u32>,
) -> Result<Question, String> {
    // The replies come from `comparison` and the exclusions from `graph`.
    // Refuse a comparison this graph would not produce now, so a conflict
    // added or a record retracted in between cannot be mixed in.
    let views: Vec<Vec<&str>> = comparison
        .views
        .iter()
        .map(|v| v.iter().map(String::as_str).collect())
        .collect();
    let views: Vec<&[&str]> = views.iter().map(Vec::as_slice).collect();
    // Snapshots also carry cache counters, which differ between runs, so
    // compare what the replies rest on: statuses, leaves and nogoods.
    let basis = |c: &Comparison| {
        let parts: Vec<_> = c
            .snapshots
            .iter()
            .map(|s| (&s.leaves, &s.nogoods))
            .collect();
        serde_json::to_value((&c.claims, parts)).map_err(|e| e.to_string())
    };
    if basis(&graph.compare(&views)?)? != basis(comparison)? {
        return Err("the comparison does not match this graph".into());
    }
    let mut question = about(comparison, node, cost)?;
    if comparison.claims.iter().any(|r| r.name == node) {
        return Ok(question);
    }
    for (view, replies) in comparison.views.iter().zip(&mut question.replies) {
        if replies.len() == 1 {
            continue;
        }
        let mut wider: Vec<&str> = view.iter().map(String::as_str).collect();
        wider.push(node);
        let granted = |name: &String| wider.contains(&name.as_str());
        if graph
            .snapshot(&wider)?
            .nogoods
            .iter()
            .any(|n| n.iter().all(granted))
        {
            *replies = vec![NO.to_string()];
        }
    }
    Ok(question)
}

/// The cheapest bundles of `questions` that separate every pair of listed
/// views whose status for `target` differs.
pub fn plan(comparison: &Comparison, target: &str, questions: &[Question]) -> Result<Plan, String> {
    let views = comparison.views.len();
    if views == 0 {
        return Err("no views listed".into());
    }
    if views > MAX_VIEWS {
        return Err(format!("at most {MAX_VIEWS} views, got {views}"));
    }
    if questions.len() > MAX_QUESTIONS {
        return Err(format!(
            "at most {MAX_QUESTIONS} questions, got {}",
            questions.len()
        ));
    }
    let row = comparison
        .claims
        .iter()
        .find(|r| r.name == target)
        .ok_or_else(|| format!("unknown target: {target}"))?;
    if row.verdicts.len() != views {
        return Err(format!("the target has no status for some view: {target}"));
    }
    for (k, question) in questions.iter().enumerate() {
        let name = &question.name;
        if name.is_empty() || questions[..k].iter().any(|q| &q.name == name) {
            return Err(format!("question name is empty or taken: {name}"));
        }
        if question.replies.len() != views {
            return Err(format!("a question needs replies for every view: {name}"));
        }
        if question.replies.iter().any(Vec::is_empty) {
            return Err(format!("every view allows at least one reply: {name}"));
        }
        if question.replies.iter().flatten().any(String::is_empty) {
            return Err(format!("a reply needs a label: {name}"));
        }
    }
    let statuses = row.verdicts.iter().map(|v| v.status).collect::<Vec<_>>();
    let mut pairs = vec![];
    for i in 0..views {
        for j in i + 1..views {
            if statuses[i] != statuses[j] {
                pairs.push((i, j));
            }
        }
    }
    // One bit per pair. Sixteen views make at most 120 pairs.
    let all = pairs
        .iter()
        .enumerate()
        .fold(0u128, |mask, (p, _)| mask | 1 << p);
    let covers = questions
        .iter()
        .map(|q| {
            pairs.iter().enumerate().fold(0u128, |mask, (p, &(i, j))| {
                let shared = q.replies[i].iter().any(|r| q.replies[j].contains(r));
                if shared { mask } else { mask | 1 << p }
            })
        })
        .collect::<Vec<_>>();
    let reachable = covers.iter().fold(0u128, |a, b| a | b);
    let priced = questions
        .iter()
        .zip(&covers)
        .filter(|(q, _)| q.cost.is_some())
        .fold(0u128, |a, (_, b)| a | b);
    let listed = |mask: u128| {
        pairs
            .iter()
            .enumerate()
            .filter(|(p, _)| mask & 1 << p != 0)
            .map(|(_, &pair)| pair)
            .collect::<Vec<_>>()
    };
    let mut plan = Plan {
        target: target.into(),
        statuses,
        indistinguishable: listed(all & !reachable),
        unpriced: listed(reachable & !priced),
        pairs,
        cost: None,
        bundles: vec![],
        truncated: false,
    };
    if priced != all {
        return Ok(plan);
    }
    // Every subset of the questions, as a bit mask. A subset is kept when
    // it covers every pair at the lowest cost seen and no question in it is
    // idle. A question is idle when every pair it covers is covered twice.
    // A free question that adds nothing is idle, so it never pads a bundle.
    let mut best: Option<u64> = None;
    let mut kept: Vec<u32> = vec![];
    'subsets: for subset in 0u32..1 << questions.len() {
        let (mut cover, mut twice, mut cost) = (0u128, 0u128, 0u64);
        for (k, question) in questions.iter().enumerate() {
            if subset & 1 << k != 0 {
                let Some(price) = question.cost else {
                    continue 'subsets;
                };
                twice |= cover & covers[k];
                cover |= covers[k];
                cost += u64::from(price);
            }
        }
        if cover != all || best.is_some_and(|b| cost > b) {
            continue;
        }
        let idle = (0..questions.len()).any(|k| subset & 1 << k != 0 && covers[k] & !twice == 0);
        if idle {
            continue;
        }
        if best != Some(cost) {
            best = Some(cost);
            kept.clear();
            plan.truncated = false;
        }
        if kept.len() < MAX_BUNDLES {
            kept.push(subset);
        } else {
            plan.truncated = true;
        }
    }
    plan.cost = best;
    plan.bundles = kept
        .iter()
        .map(|&subset| {
            questions
                .iter()
                .enumerate()
                .filter(|(k, _)| subset & 1 << k != 0)
                .map(|(_, q)| q.name.clone())
                .collect()
        })
        .collect();
    Ok(plan)
}
