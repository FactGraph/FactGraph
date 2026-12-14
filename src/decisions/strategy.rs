//! A fixed form must separate every minimal group without a common offer.
//! A conversation can choose a different separator on each branch.

use super::{Choices, Coverage, Decisions, SUPPORTED, assess, narrow, positions, subset_table};
use serde::Serialize;

/// One set of replies to all priced questions that leaves no supported choice.
/// Compare with [`Decisions::coverage`] for the verdict using all questions.
/// An unpriced question can make the difference.
#[derive(Debug, PartialEq, Eq, Serialize)]
pub struct Shortfall {
    pub priced_coverage: Coverage,
    pub replies: Vec<(String, String)>,
    /// Every state matching the replies, including any outside the minimal group.
    pub choices: Choices,
}

/// One cheapest set to ask in advance. Use [`Decisions::given`] with the
/// completed form. The guarantee needs an answer to every question on it.
#[derive(Debug, PartialEq, Eq, Serialize)]
pub struct Form {
    pub cost: u64,
    pub questions: Vec<String>,
}

/// Ask the named question, or choose any supported offer when it is None.
/// A veto here comes from a state still possible. A later reply can rule
/// that state out and leave the same offer supported.
#[derive(Debug, PartialEq, Eq, Serialize)]
pub struct Step<'a> {
    pub choices: Choices,
    pub question: Option<&'a str>,
    /// Includes the cost of the next question. Zero may still require
    /// further replies to free questions.
    pub remaining_cost: u64,
}

/// One strategy minimizing the worst total cost over possible replies.
/// It borrows the original decision report, including its reply model
/// and prices. Rebuild it after any of those change.
#[derive(Debug)]
pub struct Strategy<'a> {
    report: &'a Decisions,
    plan: Vec<Move>,
    priced: Vec<(usize, u64)>,
}

// Compare paths by price and then by number of questions. The second
// component breaks ties on paths costing the most. A cheaper path may
// take more questions. At most 15 strict decreases, each costing a u32.
type Score = (u64, usize);

#[derive(Clone, Copy, Debug, Default)]
struct Move {
    score: Score,
    ask: Option<usize>,
}

impl Decisions {
    /// Use only questions with a known price (including zero).
    /// When this fails, even asking all of them cannot guarantee a choice.
    /// An unpriced question might help, or beat a successful strategy.
    ///
    /// Each reply filters the possible states. It does not add support
    /// within a state or update its predictions for other questions.
    /// List joint labels for replies tied together within a state.
    ///
    /// With n states and q priced questions the search after building the
    /// subset table takes O(n (q+1) 2^n) time and O((q+1) 2^n) space.
    pub fn strategy(&self) -> Result<Strategy<'_>, Box<Shortfall>> {
        let (priced_coverage, witness) = assess(&self.questions, &self.gaps, &self.vetoes, |q| {
            q.cost.is_some()
        });
        let priced: Vec<_> = self
            .questions
            .iter()
            .enumerate()
            .filter_map(|(i, q)| q.cost.map(|p| (i, u64::from(p))))
            .collect();
        if let Some(labels) = witness {
            let mut states = self.all_states();
            let replies = priced
                .iter()
                .zip(labels)
                .map(|(&(i, _), label)| {
                    let q = &self.questions[i];
                    states = narrow(states, q, &label);
                    (q.name().to_owned(), label)
                })
                .collect();
            return Err(Box::new(Shortfall {
                priced_coverage,
                replies,
                choices: self
                    .choices(states)
                    .expect("the witness fits a whole group"),
            }));
        }

        let table = subset_table(self.views.len(), &self.offers, &self.questions);
        let mut plan = vec![Move::default(); table.len()];
        let width = priced.len();
        let mut worst = vec![(0, 0); table.len() * width];
        for (s, &flags) in table.iter().enumerate().skip(1) {
            if flags & SUPPORTED != 0 {
                // Every subset has the same safe choice. All costs stay zero.
                continue;
            }
            // Skip questions with a reply common to all of s. Its subtree
            // would already solve s without paying for that question.
            // This also skips every previously answered question.
            let mut best = None;
            for (k, &(i, price)) in priced.iter().enumerate() {
                if flags & (1 << i) != 0 {
                    continue;
                }
                // worst[s,k] is the maximum value of a nonempty subset
                // of s sharing some reply to k. Each such subset lies
                // inside an actual reply branch. Restricting a strategy
                // can only help, and every branch is itself such a subset.
                // Here every branch omits at least one state.
                let branch = positions(s)
                    .map(|j| worst[(s ^ (1 << j)) * width + k])
                    .max()
                    .unwrap();
                worst[s * width + k] = branch;
                let candidate = ((price + branch.0, 1 + branch.1), i);
                if best.is_none_or(|b| candidate < b) {
                    best = Some(candidate);
                }
            }
            // Coverage of the whole menu implies coverage on every
            // subset. Any gap has a priced separator, also splitting s.
            let (score, ask) = best.expect("every remaining gap has a priced separator");
            plan[s] = Move {
                score,
                ask: Some(ask),
            };
            for (k, &(i, _)) in priced.iter().enumerate() {
                if flags & (1 << i) != 0 {
                    worst[s * width + k] = score;
                }
            }
        }
        Ok(Strategy {
            report: self,
            plan,
            priced,
        })
    }
}

impl<'a> Strategy<'a> {
    pub fn worst_cost(&self) -> u64 {
        self.plan[self.report.all_states()].score.0
    }

    /// Start with an empty list. Append (question name, reply label) after
    /// each answer. An out-of-order or extra question is an error. Stop for
    /// review on a reply that fits no remaining state (`Ok(None)`).
    /// Labels must match exactly. If a possible state or reply is missing,
    /// a label may still match the wrong states and give a false guarantee.
    pub fn next(&self, replies: &[(&str, &str)]) -> Result<Option<Step<'a>>, String> {
        let mut states = self.report.all_states();
        for &(name, label) in replies {
            let Some(i) = self.plan[states].ask else {
                return Err(format!("already have a supported choice before {name}"));
            };
            let q = &self.report.questions[i];
            if name != q.name() {
                return Err(format!("expected question {}, got {name}", q.name()));
            }
            states = narrow(states, q, label);
            if states == 0 {
                return Ok(None);
            }
        }
        let entry = self.plan[states];
        Ok(self.report.choices(states).map(|choices| Step {
            choices,
            question: entry.ask.map(|i| self.report.questions[i].name()),
            remaining_cost: entry.score.0,
        }))
    }

    /// Price the alternative where the questions must be chosen up front.
    /// Break ties by the number of questions, then the input bit mask.
    /// At most 2^20 subsets. This search runs only on request.
    pub fn fixed(&self) -> Form {
        let priced = &self.priced;
        if self.plan[self.report.all_states()].ask.is_none() {
            return Form {
                cost: 0,
                questions: vec![],
            };
        }
        let mut fails = vec![false; 1 << priced.len()];
        for group in &self.report.gaps {
            // The largest form that misses this particular group. Every
            // smaller form inside it also fails, and this covers all failures.
            let misses = priced
                .iter()
                .enumerate()
                .filter(|(_, (i, _))| !group.separated_by.contains(i))
                .fold(0usize, |set, (k, _)| set | 1 << k);
            fails[misses] = true;
        }
        let mut best = None;
        for set in (0..fails.len()).rev() {
            if fails[set] {
                for k in positions(set) {
                    fails[set ^ (1 << k)] = true;
                }
            } else {
                let cost: u64 = positions(set).map(|k| priced[k].1).sum();
                let candidate = (cost, set.count_ones(), set);
                if best.is_none_or(|b| candidate < b) {
                    best = Some(candidate);
                }
            }
        }
        let (cost, _, set) = best.expect("the full priced form works");
        let questions = positions(set)
            .map(|k| self.report.questions[priced[k].0].name().to_owned())
            .collect();
        Form { cost, questions }
    }
}
