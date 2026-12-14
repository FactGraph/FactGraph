//! The public practice case frozen in
//! experiments/006-handoffs/practice/grant-v1.md. Invented estimates for two
//! hypothetical plans. Nothing here recommends a real grant.
use factgraph::support::{Extent, Graph, Status};
use std::cmp::Ordering;

/// An exact fraction, kept reduced with a positive denominator.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
struct Q(i64, i64);
fn q(n: i64, d: i64) -> Q {
    fn gcd(a: i64, b: i64) -> i64 {
        if b == 0 { a.abs() } else { gcd(b, a % b) }
    }
    let g = gcd(n, d).max(1) * d.signum();
    Q(n / g, d / g)
}
impl Q {
    fn add(self, o: Q) -> Q {
        q(self.0 * o.1 + o.0 * self.1, self.1 * o.1)
    }
    fn mul(self, o: Q) -> Q {
        q(self.0 * o.0, self.1 * o.1)
    }
    fn cmp(self, o: Q) -> Ordering {
        (self.0 * o.1).cmp(&(o.0 * self.1))
    }
    fn max(self, o: Q) -> Q {
        if self.cmp(o) == Ordering::Less {
            o
        } else {
            self
        }
    }
}

/// The score the key chose: w × lives / 200 + (1 − w) × households / 10000.
fn score(w: Q, lives: i64, households: i64) -> Q {
    let rest = q(w.1 - w.0, w.1);
    w.mul(q(lives, 200)).add(rest.mul(q(households, 10000)))
}
fn scores(w: Q, l: i64) -> [Q; 2] {
    [score(w, l, 0), score(w, 20, 10000)]
}

const RULE: &str =
    "score rule from the practice key: w × lives/200 + (1 − w) × households/10000, maximised";
const B_ESTIMATE: &str = "invented estimate: plan B saves 20 lives and lifts 10,000 households";
const A_WINS: &str = "A is strictly preferred";
const B_WINS: &str = "B is strictly preferred";
const TIE: &str = "A and B tie";
const B_OUTCOME: &str = "if chosen, plan B lifts 10,000 households";
const CHOSEN: &str = "the chosen plan lifts 10,000 households";

fn weight(w: Q) -> String {
    format!("w = {}/{}", w.0, w.1)
}
fn lives(l: i64) -> String {
    format!("plan A saves {l} lives")
}

/// One hand-coded link per listed weight and estimate. `scale` multiplies
/// every score in a weight's view, to test that rescaling changes no choice.
fn grant(weights: &[Q], scale: &dyn Fn(Q) -> Q) -> Graph {
    let mut g = Graph::new();
    let build = |g: &mut Graph| -> Result<(), String> {
        g.observe(B_ESTIMATE, 1.)?;
        g.assume(RULE)?;
        let ls = [lives(100), lives(160)];
        for l in &ls {
            g.assume(l)?;
        }
        g.conflict("two estimates for one plan", &[&ls[0], &ls[1]])?;
        let ws = weights.iter().map(|&w| weight(w)).collect::<Vec<_>>();
        for (i, w) in ws.iter().enumerate() {
            g.assume(w)?;
            for other in &ws[..i] {
                g.conflict(&format!("{other} and {w}"), &[other, w])?;
            }
        }
        for claim in [A_WINS, B_WINS, TIE, B_OUTCOME, CHOSEN] {
            g.claim(claim)?;
        }
        // Each verdict has its own opposite, supported by either other
        // verdict. A known tie then refutes both strict preferences.
        let others = [
            (A_WINS, "A scores no higher than B", [B_WINS, TIE]),
            (B_WINS, "B scores no higher than A", [A_WINS, TIE]),
            (TIE, "the scores differ", [A_WINS, B_WINS]),
        ];
        for (verdict, opposite, reasons) in others {
            g.claim(opposite)?;
            for reason in reasons {
                g.support(opposite, &[reason])?;
            }
            g.oppose(&format!("{verdict}, and {opposite}"), verdict, opposite)?;
        }
        // What plan B does is a physical estimate. No weight appears here.
        g.support(B_OUTCOME, &[B_ESTIMATE])?;
        // What the chosen plan does runs the choice again, so it can move.
        g.support(CHOSEN, &[B_WINS, B_OUTCOME])?;
        for (&w, name) in weights.iter().zip(&ws) {
            for (l, estimate) in [100, 160].into_iter().zip(&ls) {
                let [a, b] = scores(w, l).map(|s| s.mul(scale(w)));
                let verdict = match a.cmp(b) {
                    Ordering::Greater => A_WINS,
                    Ordering::Less => B_WINS,
                    Ordering::Equal => TIE,
                };
                g.support(verdict, &[RULE, name, estimate, B_ESTIMATE])?;
            }
        }
        Ok(())
    };
    build(&mut g).expect("the grant case is well formed");
    g
}
fn unscaled(_: Q) -> Q {
    q(1, 1)
}
fn preferred(g: &Graph, w: Q, l: i64) -> [Status; 3] {
    let s = g.snapshot(&[RULE, &weight(w), &lives(l)]).unwrap();
    [A_WINS, B_WINS, TIE].map(|c| s.claim(c).status)
}

const LOW: Q = Q(1, 5);
const HIGH: Q = Q(4, 5);
use Status::{Open, Refuted, Supported};
const A: [Status; 3] = [Supported, Refuted, Refuted];
const B: [Status; 3] = [Refuted, Supported, Refuted];

#[test]
fn the_four_original_views() {
    assert_eq!(scores(LOW, 100), [q(1, 10), q(41, 50)]);
    assert_eq!(scores(LOW, 160), [q(4, 25), q(41, 50)]);
    assert_eq!(scores(HIGH, 100), [q(2, 5), q(7, 25)]);
    assert_eq!(scores(HIGH, 160), [q(16, 25), q(7, 25)]);
    let g = grant(&[LOW, HIGH], &unscaled);
    for l in [100, 160] {
        assert_eq!(preferred(&g, LOW, l), B);
        assert_eq!(preferred(&g, HIGH, l), A);
    }
}

#[test]
fn step_1_the_estimate_never_moves_the_choice_and_the_weight_always_does() {
    let g = grant(&[LOW, HIGH], &unscaled);
    let across = |views: [[&str; 3]; 2], claim: &str| {
        let views = views.iter().map(|v| &v[..]).collect::<Vec<_>>();
        let c = g.compare(&views).unwrap();
        c.claims.into_iter().find(|r| r.name == claim).unwrap()
    };
    let (lo, hi) = (weight(LOW), weight(HIGH));
    let (l100, l160) = (lives(100), lives(160));
    for w in [&lo, &hi] {
        let row = across([[RULE, w, &l100], [RULE, w, &l160]], B_WINS);
        assert_ne!(row.supported_in, Extent::Some, "L alone changed the choice");
    }
    for l in [&l100, &l160] {
        let views = [[RULE, &lo, l.as_str()], [RULE, &hi, l.as_str()]];
        assert_eq!(across(views, B_WINS).supported_in, Extent::Some);
        // Rescoring leaves what plan B would do exactly as it was.
        assert_eq!(across(views, B_OUTCOME).supported_in, Extent::All);
        // Running the choice again can change what actually happens.
        assert_eq!(across(views, CHOSEN).supported_in, Extent::Some);
    }
    let s = g.snapshot(&[RULE, &lo, &l100]).unwrap();
    assert_eq!(s.claim(B_OUTCOME).support, [[B_ESTIMATE]]);
    // A comparison holds verdicts and extents. It holds no number.
    let views = [[RULE, &lo, l100.as_str()], [RULE, &hi, l100.as_str()]];
    fn numbers(v: &serde_json::Value) -> usize {
        match v {
            serde_json::Value::Number(_) => 1,
            serde_json::Value::Array(xs) => xs.iter().map(numbers).sum(),
            serde_json::Value::Object(m) => m.values().map(numbers).sum(),
            _ => 0,
        }
    }
    let row = serde_json::to_value(across(views, B_WINS)).unwrap();
    assert_eq!(numbers(&row), 0);
}

#[test]
fn missing_inputs_leave_the_ranking_open() {
    let g = grant(&[LOW, HIGH], &unscaled);
    let (lo, l100) = (weight(LOW), lives(100));
    for view in [&[RULE, lo.as_str()][..], &[RULE, &l100], &[&lo, &l100], &[]] {
        let s = g.snapshot(view).unwrap();
        assert_eq!([A_WINS, B_WINS, TIE].map(|c| s.claim(c).status), [Open; 3]);
    }
    // Two weights or two estimates in one view are refused.
    let hi = weight(HIGH);
    assert!(g.compare(&[&[RULE, &lo, &hi, &l100]]).is_err());
    assert!(g.compare(&[&[RULE, &lo, &l100, &lives(160)]]).is_err());
}

#[test]
fn step_2_a_third_weight_and_two_ties() {
    let mid = q(2, 3);
    let before = grant(&[LOW, HIGH], &unscaled);
    let g = grant(&[LOW, HIGH, mid, q(5, 7), q(10, 17)], &unscaled);
    // At 2/3 the estimate decides.
    assert_eq!(preferred(&g, mid, 100), B);
    assert_eq!(preferred(&g, mid, 160), A);
    // The earlier result stands for the views it listed.
    for (w, l) in [(LOW, 100), (LOW, 160), (HIGH, 100), (HIGH, 160)] {
        assert_eq!(preferred(&g, w, l), preferred(&before, w, l));
    }
    // A known tie: neither plan is strictly preferred, and the tie is on record.
    let [a, b] = scores(q(5, 7), 100);
    assert_eq!(a, b);
    let [a, b] = scores(q(10, 17), 160);
    assert_eq!(a, b);
    assert_eq!(preferred(&g, q(5, 7), 100), [Refuted, Refuted, Supported]);
    assert_eq!(preferred(&g, q(10, 17), 160), [Refuted, Refuted, Supported]);
    // With no tie-break rule, what ends up chosen is still open at a tie.
    let tied = g.snapshot(&[RULE, &weight(q(5, 7)), &lives(100)]).unwrap();
    assert_eq!(tied.claim(CHOSEN).status, Open);
    assert!(tied.conflicts.is_empty());
    // An unanswered question has no tie on record either.
    let s = g.snapshot(&[RULE, &lives(100)]).unwrap();
    assert_eq!(s.claim(TIE).status, Open);
}

#[test]
fn step_3_rescaling_one_view_changes_no_choice() {
    let third = |w: Q| if w == LOW { q(1, 3) } else { q(1, 1) };
    let plain = grant(&[LOW, HIGH], &unscaled);
    let scaled = grant(&[LOW, HIGH], &third);
    for (w, l) in [(LOW, 100), (LOW, 160), (HIGH, 100), (HIGH, 160)] {
        assert_eq!(preferred(&scaled, w, l), preferred(&plain, w, l));
    }
}

/// Only under the key's extra assumptions: uniform independent draws over the
/// two weights and two estimates, scores comparable across weights, perfect
/// costless answers, and a choice made after the answer.
#[test]
fn optional_expected_scores_depend_on_the_relative_scale() {
    let table = |scale: &dyn Fn(Q) -> Q| {
        let cell = |w: Q, l: i64| scores(w, l).map(|s| s.mul(scale(w)));
        let cells = [LOW, HIGH].map(|w| [100, 160].map(|l| cell(w, l)));
        let mean = |xs: &[Q]| {
            xs.iter()
                .fold(q(0, 1), |a, &b| a.add(b))
                .mul(q(1, xs.len() as i64))
        };
        let plan = |k: usize, cs: &[[Q; 2]]| mean(&cs.iter().map(|c| c[k]).collect::<Vec<_>>());
        let best = |cs: &[[Q; 2]]| plan(0, cs).max(plan(1, cs));
        let all = cells.concat();
        let now = best(&all);
        let learn_l = mean(&[0, 1].map(|j| best(&[cells[0][j], cells[1][j]])));
        let learn_w = mean(&[0, 1].map(|i| best(&cells[i])));
        (plan(0, &all).cmp(plan(1, &all)), now, learn_l, learn_w)
    };
    let (pick, now, learn_l, learn_w) = table(&unscaled);
    assert_eq!(pick, Ordering::Less);
    assert_eq!([now, learn_l, learn_w], [q(11, 20), q(11, 20), q(67, 100)]);
    let third = |w: Q| if w == LOW { q(1, 3) } else { q(1, 1) };
    let (pick, now, learn_l, learn_w) = table(&third);
    assert_eq!(pick, Ordering::Greater);
    assert_eq!(
        [now, learn_l, learn_w],
        [q(169, 600), q(187, 600), q(238, 600)]
    );
}
