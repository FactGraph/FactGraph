use Status::{Open as O, Refuted as R, Supported as S};
use factgraph::decisions::{Coverage, Decisions, Group, check};
use factgraph::questions::{MAX_QUESTIONS, MAX_VIEWS, Question, about, about_in, plan};
use factgraph::support::{Comparison, Graph, Status};

const MENU: [&str; 3] = ["A", "B", "C"];
const STATES: [&str; 3] = ["first", "second", "third"];

fn model<const N: usize>(rows: &[[Status; N]]) -> Comparison {
    let mut g = Graph::new();
    let views: Vec<_> = STATES[..rows.len()].iter().map(|s| [*s]).collect();
    for &[s] in &views {
        g.assume(s).unwrap();
    }
    for (j, &offer) in MENU[..N].iter().enumerate() {
        let no = &format!("no {offer}");
        g.claim(offer).unwrap();
        g.claim(no).unwrap();
        g.oppose(&format!("disputed {offer}"), offer, no).unwrap();
        for (row, &[s]) in rows.iter().zip(&views) {
            match row[j] {
                S => g.support(offer, &[s]).unwrap(),
                R => g.support(no, &[s]).unwrap(),
                O => (),
                _ => unreachable!(),
            }
        }
    }
    g.compare(&views.iter().map(|a| a.as_slice()).collect::<Vec<_>>())
        .unwrap()
}

fn ask(c: &Comparison, name: &str, rows: &[&[&str]]) -> Question {
    Question::stated(
        c,
        name,
        None,
        rows.iter()
            .map(|r| r.iter().map(|&s| s.into()).collect())
            .collect(),
    )
}

fn example(d: &Decisions) -> factgraph::decisions::Choices {
    let labels = d
        .counterexample()
        .unwrap()
        .iter()
        .map(String::as_str)
        .collect::<Vec<_>>();
    d.after(&labels).unwrap().unwrap()
}

#[test]
fn a_reading_can_choose_a_deal_without_separating_even_one_pair() {
    let c = model(&[[S, S, R], [R, S, S], [S, R, S]]);
    let q = ask(&c, "meter", &[&["x", "y"], &["y", "z"], &["x", "z"]]);
    for offer in MENU {
        let p = plan(&c, offer, std::slice::from_ref(&q)).unwrap();
        assert_eq!(p.indistinguishable, p.pairs);
        assert_eq!(p.pairs.len(), 2);
    }
    let d = check(&c, &MENU, &[q]).unwrap();
    assert_eq!(d.coverage(), Coverage::Covered);
    assert_eq!(d.counterexample(), None);
    assert_eq!(
        d.gaps(),
        [Group {
            states: vec![0, 1, 2],
            separated_by: vec![0]
        }]
    );
    assert_eq!(d.vetoes(), d.gaps());
    for (letter, expected, states) in [("x", "A", [0, 2]), ("y", "B", [0, 1]), ("z", "C", [1, 2])] {
        let branch = d.after(&[letter]).unwrap().unwrap();
        assert_eq!(branch.states, states);
        assert_eq!(branch.supported, [expected]);
        assert!(branch.unresolved.is_empty());
        assert_eq!(branch.vetoed.len(), 2);
    }

    // Still two replies per state and one shared reply per pair.
    let blank = ask(&c, "meter", &[&["x", "?"], &["y", "?"], &["z", "?"]]);
    let fail = check(&c, &MENU, &[blank]).unwrap();
    assert_eq!(fail.coverage(), Coverage::Blocked);
    assert_eq!(fail.counterexample().unwrap(), ["?"]);
    assert_eq!(example(&fail).vetoed, MENU);
    assert_eq!(
        fail.gaps(),
        [Group {
            states: vec![0, 1, 2],
            separated_by: vec![]
        }]
    );
}

#[test]
fn every_veto_matters_even_if_a_smaller_group_lacks_support() {
    let c = model(&[[O, R], [R, S]]);
    let none = check(&c, &MENU[..2], &[]).unwrap();
    assert_eq!(
        none.gaps(),
        [Group {
            states: vec![0],
            separated_by: vec![]
        }]
    );
    assert_eq!(
        none.vetoes(),
        [Group {
            states: vec![0, 1],
            separated_by: vec![]
        }]
    );
    assert_eq!(none.coverage(), Coverage::Blocked);
    assert!(none.counterexample().unwrap().is_empty());
    assert_eq!(example(&none).vetoed, ["A", "B"]);

    let q = ask(&c, "read", &[&["x"], &["y"]]);
    let d = check(&c, &MENU[..2], &[q]).unwrap();
    assert_eq!(d.coverage(), Coverage::Unresolved);
    assert_eq!(d.counterexample().unwrap(), ["x"]);
    assert_eq!(example(&d).unresolved, ["A"]);
    assert_eq!(example(&d).vetoed, ["B"]);
    assert_eq!(d.vetoes()[0].separated_by, [0]);
    assert_eq!(d.after(&["y"]).unwrap().unwrap().supported, ["B"]);
}

#[test]
fn unlisted_combinations_stop_even_when_each_label_can_occur() {
    let c = model(&[[S], [S]]);
    let qs = ["q1", "q2"].map(|name| ask(&c, name, &[&["x", "x"], &["y"]]));
    let d = check(&c, &["A"], &qs).unwrap();
    assert_eq!(d.coverage(), Coverage::Covered);
    assert_eq!(d.after(&["x", "x"]).unwrap().unwrap().states, [0]);
    assert_eq!(d.after(&["x", "y"]).unwrap(), None);
    assert_eq!(d.after(&["x", "unknown"]).unwrap(), None);
    assert!(d.after(&["x"]).is_err());
    assert!(d.after(&["x", "x", "x"]).is_err());
}

#[test]
fn two_coupled_replies_need_one_joint_row() {
    let c = model(&[[S, R], [R, S]]);
    let qs = ["first lamp", "second lamp"].map(|n| ask(&c, n, &[&["0", "1"], &["0", "1"]]));
    let d = check(&c, &MENU[..2], &qs).unwrap();
    assert_eq!(d.coverage(), Coverage::Blocked);
    assert_eq!(example(&d).states, [0, 1]);
    let lamps = ask(&c, "both lamps", &[&["00", "11"], &["01", "10"]]);
    let joint = check(&c, &MENU[..2], &[lamps]).unwrap();
    assert_eq!(joint.coverage(), Coverage::Covered);
    assert_eq!(joint.after(&["10"]).unwrap().unwrap().supported, ["B"]);
}

#[test]
fn active_conflicts_are_never_silently_resolved_or_dropped() {
    let mut g = Graph::new();
    g.assume("use log").unwrap();
    g.observe("log", 1.).unwrap();
    g.observe("report", 1.).unwrap();
    for k in ["high", "low", "safe", "always"] {
        g.claim(k).unwrap();
    }
    g.support("high", &["use log", "log"]).unwrap();
    g.support("low", &["report"]).unwrap();
    g.oppose("conflict", "high", "low").unwrap();
    g.support("safe", &["high"]).unwrap();
    g.support("always", &["use log"]).unwrap();
    let c = g.compare(&[&[], &["use log"]]).unwrap();
    assert_eq!(c.snapshots[1].claim("safe").status, S);
    assert_eq!(c.snapshots[1].claim("high").status, Status::Contested);
    for k in ["high", "safe", "always"] {
        assert!(
            check(&c, &[k], &[])
                .unwrap_err()
                .contains("active conflict in state 1")
        );
    }
    g.retract("report").unwrap();
    let clear = g.compare(&[&["use log"]]).unwrap();
    assert_eq!(
        check(&clear, &["safe"], &[]).unwrap().coverage(),
        Coverage::Covered
    );
}

#[test]
fn reusing_a_question_keeps_the_comparison_checks_and_the_source() {
    let mut g = Graph::new();
    g.assume("day").unwrap();
    g.assume("night").unwrap();
    g.observe("alarm", 0.8).unwrap();
    g.claim("open").unwrap();
    g.support("open", &["alarm", "day"]).unwrap();
    let c = g.compare(&[&["day"], &["night"]]).unwrap();
    let qs = [
        about(&c, "open", None).unwrap(),
        about_in(&g, &c, "day", None).unwrap(),
        ask(&c, "watch", &[&["am"], &["pm"]]),
    ];
    let d = check(&c, &["open"], &qs).unwrap();
    assert_eq!(d.views(), c.views);
    assert_eq!(d.offers()["open"], [S, O]);
    assert_eq!(
        d.comparison_sha256(),
        plan(&c, "open", &qs).unwrap().comparison_sha256
    );
    assert_eq!(
        d.questions()
            .iter()
            .map(Question::is_stated)
            .collect::<Vec<_>>(),
        [false, false, true]
    );
    let j = serde_json::to_value(&d).unwrap();
    assert_eq!(j["coverage"], "unresolved");
    assert_eq!(
        j["questions"][0]["comparison_sha256"],
        d.comparison_sha256()
    );
    assert!(j["questions"][2].get("comparison_sha256").is_none());
    let reversed = g.compare(&[&["night"], &["day"]]).unwrap();
    g.retract("alarm").unwrap();
    let changed = g.compare(&[&["day"], &["night"]]).unwrap();
    for q in &qs {
        assert!(check(&reversed, &["open"], std::slice::from_ref(q)).is_err());
        assert_eq!(
            check(&changed, &["open"], std::slice::from_ref(q)).is_ok(),
            q.is_stated()
        );
    }
    assert_ne!(
        d.comparison_sha256(),
        check(&changed, &["open"], &qs[2..])
            .unwrap()
            .comparison_sha256()
    );
}

#[test]
fn invalid_input_is_rejected_before_claiming_coverage() {
    let mut g = Graph::new();
    g.claim("deal").unwrap();
    g.task("work").unwrap();
    g.assume("day").unwrap();
    let mut c = g.compare(&[&[], &["day"]]).unwrap();
    for menu in [
        vec![],
        vec!["deal", "deal"],
        vec!["unknown"],
        vec!["day"],
        vec!["work"],
    ] {
        assert!(check(&c, &menu, &[]).is_err());
    }
    for rows in [&[&["x"][..]][..], &[&["x"], &[]], &[&["x"], &[""]]] {
        assert!(check(&c, &["deal"], &[ask(&c, "ask", rows)]).is_err());
    }
    let q = ask(&c, "ask", &[&["x"], &["y"]]);
    assert!(check(&c, &["deal"], &[q.clone(), q]).is_err());
    c.claims[0].verdicts.reverse();
    assert!(check(&c, &["deal"], &[]).is_err());
    c.claims[0].verdicts.reverse();
    c.snapshots.pop();
    assert!(check(&c, &["deal"], &[]).is_err());
}

#[test]
fn the_product_of_twenty_large_reply_lists_is_never_built() {
    let mut g = Graph::new();
    let names: Vec<_> = (0..=MAX_VIEWS).map(|i| format!("s{i}")).collect();
    g.claim("deal").unwrap();
    for name in &names {
        g.assume(name).unwrap();
    }
    g.support("deal", &[&names[0]]).unwrap();
    let views: Vec<_> = names.iter().map(|s| [s.as_str()]).collect();
    let all = views.iter().map(|v| v.as_slice()).collect::<Vec<_>>();
    let c = g.compare(&all[..MAX_VIEWS]).unwrap();
    let rows = vec![names.clone(); MAX_VIEWS];
    let questions = (0..=MAX_QUESTIONS)
        .map(|i| Question::stated(&c, &format!("q{i}"), None, rows.clone()))
        .collect::<Vec<_>>();
    let d = check(&c, &["deal"], &questions[..MAX_QUESTIONS]).unwrap();
    assert_eq!(d.gaps().len(), MAX_VIEWS - 1);
    assert_eq!(example(&d).states.len(), MAX_VIEWS);
    assert!(check(&c, &["deal"], &questions).is_err());
    assert!(check(&g.compare(&all).unwrap(), &["deal"], &[]).is_err());
}

// Independent oracle. Enumerate every reply tuple and look at the whole
// surviving column for each offer. No search over groups of states.
#[test]
fn all_three_state_two_offer_tables_against_explicit_replies() {
    for mut code in 0..3usize.pow(6) {
        let rows: [[Status; 2]; 3] = std::array::from_fn(|_| {
            std::array::from_fn(|_| {
                let s = [S, O, R][code % 3];
                code /= 3;
                s
            })
        });
        let c = model(&rows);
        let binary: [&[&str]; 3] = [&["0"], &["1"], &["0", "1"]];
        // All 27 nonempty binary reply tables, alone and with a second
        // question whose answer is ambiguous in the third state.
        for mut answers in 0..27 {
            let replies: [_; 3] = std::array::from_fn(|_| {
                let r = binary[answers % 3];
                answers /= 3;
                r
            });
            let qs = [ask(&c, "one", &replies), ask(&c, "two", &binary)];
            for n in 1..=2 {
                let d = check(&c, &MENU[..2], &qs[..n]).unwrap();
                let mut expected = Coverage::Covered;
                let mut witnesses = vec![];
                for a in ["0", "1"] {
                    for &b in if n == 1 { &["0"][..] } else { &["0", "1"][..] } {
                        let answers = [a, b];
                        let labels = &answers[..n];
                        let states: Vec<_> = (0..3)
                            .filter(|&i| {
                                replies[i].contains(&a) && (n == 1 || binary[i].contains(&b))
                            })
                            .collect();
                        let branch = d.after(labels).unwrap();
                        if states.is_empty() {
                            assert!(branch.is_none());
                            continue;
                        }
                        let branch = branch.unwrap();
                        assert_eq!(branch.states, states);
                        let mut ok = false;
                        let mut blocked = true;
                        for (j, name) in MENU[..2].iter().enumerate() {
                            let any_no = states.iter().any(|&i| rows[i][j] == R);
                            let all_yes = states.iter().all(|&i| rows[i][j] == S);
                            ok |= all_yes;
                            blocked &= any_no;
                            assert_eq!(branch.supported.iter().any(|s| s == name), all_yes);
                            assert_eq!(branch.vetoed.iter().any(|s| s == name), any_no);
                            assert_eq!(
                                branch.unresolved.iter().any(|s| s == name),
                                !all_yes && !any_no
                            );
                        }
                        if !ok {
                            if blocked {
                                expected = Coverage::Blocked;
                            } else if expected == Coverage::Covered {
                                expected = Coverage::Unresolved;
                            }
                            witnesses.push((labels.to_vec(), blocked));
                        }
                    }
                }
                assert_eq!(d.coverage(), expected);
                match d.counterexample() {
                    Some(tuple) => {
                        assert!(witnesses.iter().any(|(r, blocked)| r == tuple
                            && *blocked == (expected == Coverage::Blocked)))
                    }
                    None => assert!(witnesses.is_empty()),
                }
            }
        }
    }
}

#[test]
fn a_reply_can_match_more_states_than_the_gap_that_exposed_it() {
    for (first, outcome) in [(O, Coverage::Unresolved), (R, Coverage::Blocked)] {
        let c = model(&[[first], [S], [S]]);
        let q = ask(&c, "meter", &[&["blank"], &["green", "blank"], &["blank"]]);
        let d = check(&c, &["A"], &[q]).unwrap();
        assert_eq!(d.coverage(), outcome);
        assert_eq!(d.gaps()[0].states, [0]);
        assert!(d.gaps()[0].can_share_replies());
        let branch = example(&d);
        assert_eq!(branch.states, [0, 1, 2]);
        assert_eq!(branch.vetoed.is_empty(), first == O);
        assert_eq!(branch.unresolved.is_empty(), first == R);
        assert_eq!(d.after(&["green"]).unwrap().unwrap().supported, ["A"]);
    }
}

#[test]
fn unrelated_disputes_are_reported_in_every_affected_state() {
    let mut g = Graph::new();
    g.observe("memo", 1.).unwrap();
    g.observe("minutes", 1.).unwrap();
    g.assume("sun").unwrap();
    g.conflict("clerks disagree", &["memo", "minutes"]).unwrap();
    g.claim("deal").unwrap();
    g.support("deal", &["sun"]).unwrap();
    let c = g.compare(&[&[], &["sun"]]).unwrap();
    let error = check(&c, &["deal"], &[]).unwrap_err();
    assert!(error.contains("state 0") && error.contains("state 1"));
    g.retract("memo").unwrap();
    let c = g.compare(&[&[], &["sun"]]).unwrap();
    let d = check(&c, &["deal"], &[]).unwrap();
    assert_eq!(d.coverage(), Coverage::Unresolved);
    assert_eq!(d.after(&[]).unwrap().unwrap().unresolved, ["deal"]);
}

fn priced(c: &Comparison, name: &str, cost: u32, rows: &[&[&str]]) -> Question {
    let mut q = ask(c, name, rows);
    q.cost = Some(cost);
    q
}

#[test]
fn the_first_reply_decides_which_match_to_check() {
    // One team beats both others. The match between the two losing
    // teams may go either way. Every fixed pair can leave a tie.
    let c = model(&[[S, R, R], [R, S, R], [R, R, S]]);
    for price in [0, 1, u32::MAX] {
        let qs = [
            priced(&c, "AC", price, &[&["A"], &["A", "C"], &["C"]]),
            priced(&c, "AB", price, &[&["A"], &["B"], &["A", "B"]]),
            priced(&c, "BC", price, &[&["B", "C"], &["B"], &["C"]]),
        ];
        let d = check(&c, &MENU, &qs).unwrap();
        let strategy = d.strategy().unwrap();
        assert_eq!(strategy.worst_cost(), 2 * u64::from(price));
        let form = strategy.fixed();
        assert_eq!(form.questions, ["AC", "AB", "BC"]);
        assert_eq!(form.cost, 3 * u64::from(price));
        let start = strategy.next(&[]).unwrap().unwrap();
        assert_eq!(start.question, Some("AC"));
        assert_eq!(start.remaining_cost, strategy.worst_cost());
        assert_eq!(start.choices.vetoed, MENU);
        for (first, second) in [("A", "AB"), ("C", "BC")] {
            let step = strategy.next(&[("AC", first)]).unwrap().unwrap();
            assert_eq!(step.remaining_cost, u64::from(price));
            assert_eq!(step.question, Some(second));
            assert!(step.choices.supported.is_empty());
            for winner in [first, "B"] {
                let path = [("AC", first), (second, winner)];
                let done = strategy.next(&path).unwrap().unwrap();
                assert_eq!(done.question, None);
                assert_eq!(done.remaining_cost, 0);
                assert_eq!(done.choices.supported, [winner]);
                assert_eq!(d.given(&[path[1], path[0]]).unwrap(), Some(done.choices));
                assert!(strategy.next(&[path[0], path[1], ("BC", "C")]).is_err());
            }
        }
        assert!(strategy.next(&[("AB", "A")]).is_err());
        assert!(strategy.next(&[("AC", "C"), ("AB", "B")]).is_err());
        assert!(strategy.next(&[("AC", "a")]).unwrap().is_none());
        assert!(d.given(&[("AB", "A"), ("AB", "A")]).is_err());
        assert!(d.given(&[("unknown", "C")]).is_err());
        let cycle = [("AB", "A"), ("BC", "B"), ("AC", "C")];
        assert!(d.given(&cycle).unwrap().is_none());
    }
}

#[test]
fn a_shortfall_explains_the_priced_questions_even_when_unpriced_ones_help() {
    for (status, all) in [(O, Coverage::Unresolved), (S, Coverage::Covered)] {
        let c = model(&[[S, R], [status, R], [R, S]]);
        let mut qs = [
            ask(&c, "new", &[&["yes"], &["yes"], &["no"]]),
            priced(&c, "old", 1, &[&["yes"], &["no"], &["yes", "no"]]),
        ];
        let d = check(&c, &MENU[..2], &qs).unwrap();
        assert_eq!(d.coverage(), all);
        let problem = d.strategy().unwrap_err();
        assert_eq!(problem.priced_coverage, Coverage::Blocked);
        assert_eq!(problem.replies.len(), 1);
        let (name, reply) = &problem.replies[0];
        assert_eq!(name, "old");
        assert_eq!(problem.choices.vetoed, ["A", "B"]);
        assert_eq!(d.given(&[(name, reply)]).unwrap().unwrap(), problem.choices);
        qs[0].cost = Some(0);
        let repriced = check(&c, &MENU[..2], &qs).unwrap();
        if status == S {
            let s = repriced.strategy().unwrap();
            assert_eq!(s.fixed().questions, ["new"]);
            assert_eq!(s.worst_cost(), 0);
        } else {
            let unresolved = repriced.strategy().unwrap_err();
            assert_eq!(unresolved.priced_coverage, Coverage::Unresolved);
            assert_eq!(unresolved.choices.unresolved, ["A"]);
        }
    }
}

#[test]
fn a_fixed_form_must_separate_groups_even_if_no_pair_needs_separation() {
    let c = model(&[[S, S, R], [R, S, S], [S, R, S]]);
    let triplet = |name, cost| priced(&c, name, cost, &[&["x", "y"], &["y", "z"], &["x", "z"]]);
    let free = priced(&c, "echo", 0, &[&["x"], &["x", "x"], &["x", "y"]]);
    let d = check(
        &c,
        &MENU,
        &[free, triplet("expensive", 9), triplet("cheap", 2)],
    )
    .unwrap();
    let strategy = d.strategy().unwrap();
    assert_eq!(strategy.worst_cost(), 2);
    assert_eq!(strategy.fixed().questions, ["cheap"]);
    let step = strategy.next(&[("cheap", "z")]).unwrap().unwrap();
    assert_eq!(step.choices.states, [1, 2]);
    assert_eq!(step.choices.supported, ["C"]);
}

#[test]
fn stop_immediately_or_explain_a_failure_without_priced_questions() {
    let c = model(&[[S], [S]]);
    let d = check(&c, &["A"], &[]).unwrap();
    let s = d.strategy().unwrap();
    assert_eq!(s.worst_cost(), 0);
    assert!(s.fixed().questions.is_empty());
    assert_eq!(s.next(&[]).unwrap().unwrap().choices.supported, ["A"]);
    let c = model(&[[O]]);
    let d = check(&c, &["A"], &[]).unwrap();
    let problem = d.strategy().unwrap_err();
    assert!(problem.replies.is_empty());
    assert_eq!(problem.choices.states, [0]);
    assert_eq!(problem.priced_coverage, Coverage::Unresolved);
    let bad = priced(&c, "impossible", 1, &[&[]]);
    assert!(check(&c, &["A"], &[bad]).is_err());
}

#[test]
fn limits_include_fifteen_expensive_checks_and_many_irrelevant_replies() {
    // A yes identifies one state. All noes leave the last state.
    let mut g = Graph::new();
    let states = (0..MAX_VIEWS).map(|i| format!("s{i}")).collect::<Vec<_>>();
    let choices = (0..MAX_VIEWS)
        .map(|i| format!("offer{i}"))
        .collect::<Vec<_>>();
    for (state, offer) in states.iter().zip(&choices) {
        g.assume(state).unwrap();
        g.claim(offer).unwrap();
        g.support(offer, &[state]).unwrap();
    }
    let views = states.iter().map(|s| [s.as_str()]).collect::<Vec<_>>();
    let c = g
        .compare(&views.iter().map(|v| v.as_slice()).collect::<Vec<_>>())
        .unwrap();
    let qs = (0..MAX_QUESTIONS)
        .map(|i| {
            let rows = (0..MAX_VIEWS)
                .map(|j| {
                    if i >= MAX_VIEWS - 1 {
                        states.clone()
                    } else {
                        vec![if i == j { "yes" } else { "no" }.into()]
                    }
                })
                .collect();
            Question::stated(&c, &format!("q{i}"), Some(u32::MAX), rows)
        })
        .collect::<Vec<_>>();
    let menu = choices.iter().map(String::as_str).collect::<Vec<_>>();
    let d = check(&c, &menu, &qs).unwrap();
    let s = d.strategy().unwrap();
    assert_eq!(s.worst_cost(), 15 * u64::from(u32::MAX));
    let form = s.fixed();
    assert_eq!(form.cost, s.worst_cost());
    assert_eq!(form.questions.len(), 15);
    let path = form
        .questions
        .iter()
        .map(|q| (q.as_str(), "no"))
        .collect::<Vec<_>>();
    let last = s.next(&path).unwrap().unwrap();
    assert_eq!(last.choices.supported, ["offer15"]);
    assert_eq!(last.question, None);
}
