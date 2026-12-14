//! Which listed questions tell the listed views apart, and at what cost.
use factgraph::questions::{
    MAX_BUNDLES, MAX_QUESTIONS, MAX_VIEWS, Plan, Question, about, about_in, plan,
};
use factgraph::support::{Comparison, Graph, Status};

fn question(c: &Comparison, name: &str, cost: u32, replies: &[&[&str]]) -> Question {
    Question::stated(
        c,
        name,
        Some(cost),
        replies
            .iter()
            .map(|view| view.iter().map(|r| r.to_string()).collect())
            .collect(),
    )
}

// A door with two switches. It opens when exactly one switch is on. Each
// view grants a full setting of both switches.
const A_ON: &str = "switch A is on";
const A_OFF: &str = "switch A is off";
const B_ON: &str = "switch B is on";
const B_OFF: &str = "switch B is off";
const OPEN: &str = "the door is open";
const SHUT: &str = "the door is shut";
const BOTH: [&[&str]; 4] = [
    &[A_ON, B_ON],
    &[A_ON, B_OFF],
    &[A_OFF, B_ON],
    &[A_OFF, B_OFF],
];

fn door() -> Graph {
    let mut g = Graph::new();
    for a in [A_ON, A_OFF, B_ON, B_OFF] {
        g.assume(a).unwrap();
    }
    g.conflict("A is on or off", &[A_ON, A_OFF]).unwrap();
    g.conflict("B is on or off", &[B_ON, B_OFF]).unwrap();
    g.claim(OPEN).unwrap();
    g.claim(SHUT).unwrap();
    g.support(OPEN, &[A_ON, B_OFF]).unwrap();
    g.support(OPEN, &[A_OFF, B_ON]).unwrap();
    g.support(SHUT, &[A_ON, B_ON]).unwrap();
    g.support(SHUT, &[A_OFF, B_OFF]).unwrap();
    g.oppose("open or shut", OPEN, SHUT).unwrap();
    g
}

fn switches(cost_a: u32, cost_b: u32) -> [Question; 2] {
    let c = door().compare(&BOTH).unwrap();
    [
        question(
            &c,
            "look at switch A",
            cost_a,
            &[&["on"], &["on"], &["off"], &["off"]],
        ),
        question(
            &c,
            "look at switch B",
            cost_b,
            &[&["on"], &["off"], &["on"], &["off"]],
        ),
    ]
}

fn door_plan(questions: &[Question]) -> Plan {
    plan(&door().compare(&BOTH).unwrap(), OPEN, questions).unwrap()
}

#[test]
fn an_exclusive_or_needs_both_switches() {
    use Status::{Refuted as R, Supported as S};
    let [a, b] = switches(2, 2);
    let alone = door_plan(std::slice::from_ref(&a));
    assert_eq!(alone.statuses, [R, S, S, R]);
    assert_eq!(alone.pairs, [(0, 1), (0, 2), (1, 3), (2, 3)]);
    assert_eq!(alone.cost, None);
    assert!(alone.bundles.is_empty());
    // Switch A cannot split the two views where it is on, or the two where
    // it is off.
    assert_eq!(alone.indistinguishable, [(0, 1), (2, 3)]);
    let both = door_plan(&[a, b]);
    assert_eq!(both.cost, Some(4));
    assert_eq!(both.bundles, [["look at switch A", "look at switch B"]]);
    assert!(both.indistinguishable.is_empty());
}

#[test]
fn a_combined_question_can_be_cheaper_or_dearer() {
    let c = door().compare(&BOTH).unwrap();
    let agree = |cost| {
        question(
            &c,
            "do the switches agree?",
            cost,
            &[&["yes"], &["no"], &["no"], &["yes"]],
        )
    };
    let [a, b] = switches(2, 2);
    let cheap = door_plan(&[a.clone(), b.clone(), agree(3)]);
    assert_eq!(cheap.cost, Some(3));
    assert_eq!(cheap.bundles, [["do the switches agree?"]]);
    let dear = door_plan(&[a.clone(), b.clone(), agree(5)]);
    assert_eq!(dear.cost, Some(4));
    assert_eq!(dear.bundles, [["look at switch A", "look at switch B"]]);
    // At the same price both are listed, in the order the questions came.
    let tie = door_plan(&[a, b, agree(4)]);
    assert_eq!(tie.cost, Some(4));
    assert_eq!(
        tie.bundles,
        [
            vec!["look at switch A", "look at switch B"],
            vec!["do the switches agree?"]
        ]
    );
}

/// Trying the door is a question about the target itself.
#[test]
fn about_reads_replies_from_the_graph() {
    let c = door().compare(&BOTH).unwrap();
    let try_door = about(&c, OPEN, Some(1)).unwrap();
    assert_eq!(try_door.replies(), [["no"], ["yes"], ["yes"], ["no"]]);
    let p = plan(&c, OPEN, &[try_door]).unwrap();
    assert_eq!((p.cost, p.bundles.len()), (Some(1), 1));
    assert!(about(&c, "no such node", Some(1)).is_err());
    assert!(about(&c, "open or shut", Some(1)).is_err());
}

// A parcel. One view says it was posted, one says it never was, and one
// takes no side.
const POSTED: &str = "the sender posted the parcel";
const KEPT: &str = "the sender kept the parcel";
const SENT: &str = "the parcel was sent";
const NOT_SENT: &str = "the parcel was not sent";

fn parcel() -> Comparison {
    let mut g = Graph::new();
    g.assume(POSTED).unwrap();
    g.assume(KEPT).unwrap();
    g.conflict("posted or kept", &[POSTED, KEPT]).unwrap();
    g.claim(SENT).unwrap();
    g.claim(NOT_SENT).unwrap();
    g.support(SENT, &[POSTED]).unwrap();
    g.support(NOT_SENT, &[KEPT]).unwrap();
    g.oppose("sent or not", SENT, NOT_SENT).unwrap();
    g.compare(&[&[POSTED], &[KEPT], &[]]).unwrap()
}

/// The third view withholds both assumptions. It has denied nothing, so it
/// allows either reply and no yes-or-no question separates it from the
/// others. Open is still a status of its own, so the pairs are owed.
#[test]
fn withholding_is_not_denial() {
    let c = parcel();
    let asked = about(&c, POSTED, Some(1)).unwrap();
    assert_eq!(
        asked.replies(),
        [vec!["yes"], vec!["yes", "no"], vec!["yes", "no"]]
    );
    let on_target = about(&c, SENT, Some(1)).unwrap();
    assert_eq!(
        on_target.replies(),
        [vec!["yes"], vec!["no"], vec!["yes", "no"]]
    );
    let p = plan(&c, SENT, &[asked, on_target]).unwrap();
    assert_eq!(
        p.statuses,
        [Status::Supported, Status::Refuted, Status::Open]
    );
    assert_eq!(p.pairs, [(0, 1), (0, 2), (1, 2)]);
    assert_eq!(p.cost, None);
    assert_eq!(p.indistinguishable, [(0, 2), (1, 2)]);
}

/// A view that grants both sides reads the target as contested. Contested
/// differs from supported, and no question about the target separates the
/// two, because a contested view predicts neither reply.
#[test]
fn contested_is_a_status_of_its_own() {
    let mut g = Graph::new();
    let (saw, denied) = ("the clerk is right", "the sender is right");
    g.observe("a clerk says it was posted", 1.).unwrap();
    g.observe("the sender says it was kept", 1.).unwrap();
    g.assume(saw).unwrap();
    g.assume(denied).unwrap();
    g.claim(SENT).unwrap();
    g.claim(NOT_SENT).unwrap();
    g.support(SENT, &["a clerk says it was posted", saw])
        .unwrap();
    g.support(NOT_SENT, &["the sender says it was kept", denied])
        .unwrap();
    g.oppose("sent or not", SENT, NOT_SENT).unwrap();
    let c = g.compare(&[&[saw], &[saw, denied]]).unwrap();
    let on_target = about(&c, SENT, Some(1)).unwrap();
    let p = plan(&c, SENT, std::slice::from_ref(&on_target)).unwrap();
    assert_eq!(p.statuses, [Status::Supported, Status::Contested]);
    assert_eq!(p.indistinguishable, [(0, 1)]);
    // A question with a reply the first view rules out does separate them.
    let receipt = question(&c, "is there a signed receipt?", 2, &[&["yes"], &["no"]]);
    let p = plan(&c, SENT, &[on_target, receipt]).unwrap();
    assert_eq!(p.cost, Some(2));
    assert_eq!(p.bundles, [["is there a signed receipt?"]]);
}

fn two_views() -> Comparison {
    let c = parcel();
    Comparison {
        views: c.views[..2].to_vec(),
        claims: c
            .claims
            .iter()
            .map(|row| {
                let mut row = row.clone();
                row.verdicts.truncate(2);
                row
            })
            .collect(),
        snapshots: c.snapshots[..2].to_vec(),
        scope: c.scope,
    }
}

/// A reply both views allow tells them apart in no case, however many
/// other replies differ.
#[test]
fn a_shared_possible_reply_does_not_separate() {
    let c = two_views();
    let weigh =
        |second: &[&str]| question(&c, "weigh the shelf", 1, &[&["light", "medium"], second]);
    let p = plan(&c, SENT, &[weigh(&["medium", "heavy"])]).unwrap();
    assert_eq!(p.indistinguishable, [(0, 1)]);
    let p = plan(&c, SENT, &[weigh(&["heavy"])]).unwrap();
    assert_eq!(p.cost, Some(1));
}

/// The rule looks at one question at a time. Here the first view says the
/// two clerks always agree and the second says they always differ. Each
/// clerk alone could say yes or no under either view, so the rule reports
/// the pair as indistinguishable, though asking both would settle it. The
/// tie has to be written as one combined question.
#[test]
fn tied_replies_are_missed_unless_combined() {
    let c = two_views();
    let either: &[&str] = &["yes", "no"];
    let clerks = [
        question(&c, "ask the first clerk", 1, &[either, either]),
        question(&c, "ask the second clerk", 1, &[either, either]),
    ];
    let p = plan(&c, SENT, &clerks).unwrap();
    assert_eq!(p.cost, None);
    assert_eq!(p.indistinguishable, [(0, 1)]);
    let mut all = clerks.to_vec();
    all.push(question(
        &c,
        "ask both clerks and compare",
        2,
        &[&["they agree"], &["they differ"]],
    ));
    let p = plan(&c, SENT, &all).unwrap();
    assert_eq!(p.cost, Some(2));
    assert_eq!(p.bundles, [["ask both clerks and compare"]]);
}

#[test]
fn free_questions_count_and_never_pad_a_bundle() {
    let c = two_views();
    let free = question(&c, "read the label", 0, &[&["posted"], &["kept"]]);
    let idle = question(&c, "check the weather", 0, &[&["dry"], &["dry"]]);
    let paid = question(&c, "call the depot", 5, &[&["yes"], &["no"]]);
    let p = plan(&c, SENT, &[paid, idle, free]).unwrap();
    assert_eq!(p.cost, Some(0));
    assert_eq!(p.bundles, [["read the label"]]);
    // Two free questions that each do the job are two bundles, not one of
    // both.
    let other = question(&c, "read the stamp", 0, &[&["inked"], &["blank"]]);
    let free = question(&c, "read the label", 0, &[&["posted"], &["kept"]]);
    let p = plan(&c, SENT, &[free, other]).unwrap();
    assert_eq!(p.bundles, [["read the label"], ["read the stamp"]]);
}

/// Unknown is not zero. An unpriced question still shows that two views
/// can be told apart, and it is kept out of every priced bundle.
#[test]
fn an_unknown_cost_is_not_free() {
    let c = two_views();
    let mut unpriced = question(&c, "search the archive", 0, &[&["found"], &["missing"]]);
    unpriced.cost = None;
    let p = plan(&c, SENT, std::slice::from_ref(&unpriced)).unwrap();
    assert_eq!(p.cost, None);
    assert!(p.bundles.is_empty());
    assert!(p.indistinguishable.is_empty());
    assert_eq!(p.unpriced, [(0, 1)]);
    let paid = question(&c, "call the depot", 5, &[&["yes"], &["no"]]);
    let p = plan(&c, SENT, &[unpriced, paid]).unwrap();
    assert_eq!(p.cost, Some(5));
    assert_eq!(p.bundles, [["call the depot"]]);
    assert!(p.unpriced.is_empty());
}

/// The cheapest bundle is found exactly. Taking the question that splits
/// the most pairs first would pay 6 here.
#[test]
fn the_search_is_exact_not_greedy() {
    let mut g = Graph::new();
    let names = ["red", "green", "blue", "white"];
    for name in names {
        g.assume(name).unwrap();
        g.claim(&format!("the lamp is {name}")).unwrap();
        g.support(&format!("the lamp is {name}"), &[name]).unwrap();
    }
    g.claim("the lamp is warm").unwrap();
    g.support("the lamp is warm", &["red"]).unwrap();
    g.claim("the lamp is cold").unwrap();
    g.support("the lamp is cold", &["blue"]).unwrap();
    g.support("the lamp is cold", &["white"]).unwrap();
    g.oppose("warm or cold", "the lamp is warm", "the lamp is cold")
        .unwrap();
    let c = g
        .compare(&[&["red"], &["green"], &["blue"], &["white"]])
        .unwrap();
    // Statuses: supported, open, refuted, refuted. Five pairs differ.
    let wide = question(&c, "a spectrometer", 5, &[&["r"], &["g"], &["b"], &["w"]]);
    let first = question(
        &c,
        "a red filter",
        1,
        &[&["pass"], &["stop"], &["stop"], &["stop"]],
    );
    let second = question(
        &c,
        "a green filter",
        1,
        &[&["stop"], &["pass"], &["stop"], &["stop"]],
    );
    let extra = question(
        &c,
        "a blue filter",
        1,
        &[&["stop"], &["stop"], &["pass"], &["stop"]],
    );
    let p = plan(&c, "the lamp is warm", &[wide, extra, first, second]).unwrap();
    assert_eq!(p.pairs.len(), 5);
    assert_eq!(p.cost, Some(2));
    assert_eq!(p.bundles, [["a red filter", "a green filter"]]);
}

#[test]
fn nothing_to_separate_costs_nothing() {
    let c = two_views();
    let p = plan(&c, "posted or kept", &[]);
    assert!(p.is_err(), "a conflict that never holds is not listed");
    let same = Comparison {
        claims: c
            .claims
            .iter()
            .map(|row| {
                let mut row = row.clone();
                row.verdicts[1].status = row.verdicts[0].status;
                row
            })
            .collect(),
        ..c
    };
    let p = plan(&same, SENT, &[]).unwrap();
    assert!(p.pairs.is_empty());
    assert_eq!(p.cost, Some(0));
    assert_eq!(p.bundles, [Vec::<String>::new()]);
}

#[test]
fn large_costs_add_without_overflow() {
    let c = parcel();
    let big = u32::MAX;
    let first = question(&c, "first", big, &[&["a"], &["b"], &["a"]]);
    let second = question(&c, "second", big, &[&["a"], &["a"], &["b"]]);
    let p = plan(&c, SENT, &[first, second]).unwrap();
    assert_eq!(p.cost, Some(2 * u64::from(big)));
}

#[test]
fn malformed_input_and_limits_are_refused() {
    let c = two_views();
    let good = question(&c, "call the depot", 5, &[&["yes"], &["no"]]);
    let err = |questions: &[Question]| plan(&c, SENT, questions).unwrap_err();
    assert!(
        plan(&c, "no such target", &[])
            .unwrap_err()
            .contains("unknown target")
    );
    assert!(err(&[good.clone(), good.clone()]).contains("empty or taken"));
    assert!(err(&[question(&c, "", 1, &[&["a"], &["b"]])]).contains("empty or taken"));
    assert!(err(&[question(&c, "short", 1, &[&["a"]])]).contains("replies for every view"));
    assert!(err(&[question(&c, "silent", 1, &[&["a"], &[]])]).contains("at least one reply"));
    let many = (0..=MAX_QUESTIONS)
        .map(|k| question(&c, &format!("q{k}"), 1, &[&["a"], &["b"]]))
        .collect::<Vec<_>>();
    assert!(err(&many).contains("at most 20 questions"));
    assert!(plan(&c, SENT, &many[..MAX_QUESTIONS]).is_ok());
    assert!(err(&[question(&c, "blank", 1, &[&["a"], &[""]])]).contains("a reply needs a label"));
    let mut none = c.clone();
    none.views.clear();
    assert!(
        plan(&none, SENT, &[])
            .unwrap_err()
            .contains("no views listed")
    );
    let mut ragged = c.clone();
    ragged
        .claims
        .iter_mut()
        .for_each(|row| row.verdicts.truncate(1));
    assert!(
        plan(&ragged, SENT, &[])
            .unwrap_err()
            .contains("no status for some view")
    );
    let mut wide = c.clone();
    while wide.views.len() <= MAX_VIEWS {
        wide.views.push(vec![]);
    }
    assert!(
        plan(&wide, SENT, &[])
            .unwrap_err()
            .contains("at most 16 views")
    );
}

/// Twenty questions that each do the job alone are twenty cheapest bundles.
/// More than the cap sets the flag.
#[test]
fn ties_are_all_listed_up_to_the_cap() {
    let c = two_views();
    let many = (0..MAX_QUESTIONS)
        .map(|k| question(&c, &format!("q{k}"), 1, &[&["a"], &["b"]]))
        .collect::<Vec<_>>();
    let p = plan(&c, SENT, &many).unwrap();
    assert_eq!(p.bundles.len(), MAX_QUESTIONS);
    assert!(!p.truncated);
    const { assert!(MAX_QUESTIONS < MAX_BUNDLES) };
    // Pairs of questions, each half of the job, tie in many ways.
    let mut g = Graph::new();
    for a in ["x", "y", "z"] {
        g.assume(a).unwrap();
    }
    g.claim("t").unwrap();
    g.claim("u").unwrap();
    g.support("t", &["x"]).unwrap();
    g.support("u", &["y"]).unwrap();
    g.oppose("t or u", "t", "u").unwrap();
    let c = g.compare(&[&["x"], &["y"], &["z"]]).unwrap();
    let mut halves = vec![];
    for k in 0..10 {
        halves.push(question(
            &c,
            &format!("left{k}"),
            1,
            &[&["a"], &["b"], &["b"]],
        ));
        halves.push(question(
            &c,
            &format!("right{k}"),
            1,
            &[&["a"], &["a"], &["b"]],
        ));
    }
    let p = plan(&c, "t", &halves).unwrap();
    assert_eq!(p.cost, Some(2));
    assert_eq!(p.bundles.len(), MAX_BUNDLES);
    assert!(p.truncated);
}

/// Twenty free questions that each do the job alone make about a million
/// cheapest subsets. Only the ones with no idle question are kept, and the
/// run stays quick.
#[test]
fn many_free_questions_stay_quick() {
    let c = two_views();
    let free = (0..MAX_QUESTIONS)
        .map(|k| question(&c, &format!("free{k}"), 0, &[&["a"], &["b"]]))
        .collect::<Vec<_>>();
    let started = std::time::Instant::now();
    let p = plan(&c, SENT, &free).unwrap();
    assert_eq!(p.cost, Some(0));
    assert_eq!(p.bundles.len(), MAX_QUESTIONS);
    assert!(p.bundles.iter().all(|b| b.len() == 1));
    assert!(!p.truncated);
    assert!(started.elapsed().as_secs() < 10);
}

/// A dearer tie seen first must not leave the flag set once a cheaper
/// bundle turns up.
#[test]
fn a_cheaper_bundle_clears_the_truncation_flag() {
    let mut g = Graph::new();
    for a in ["x", "y", "z"] {
        g.assume(a).unwrap();
    }
    g.claim("t").unwrap();
    g.claim("u").unwrap();
    g.support("t", &["x"]).unwrap();
    g.support("u", &["y"]).unwrap();
    g.oppose("t or u", "t", "u").unwrap();
    let c = g.compare(&[&["x"], &["y"], &["z"]]).unwrap();
    let mut listed = vec![];
    for k in 0..9 {
        listed.push(question(
            &c,
            &format!("left{k}"),
            1,
            &[&["a"], &["b"], &["b"]],
        ));
        listed.push(question(
            &c,
            &format!("right{k}"),
            1,
            &[&["a"], &["a"], &["b"]],
        ));
    }
    listed.push(question(&c, "whole", 1, &[&["a"], &["b"], &["c"]]));
    let p = plan(&c, "t", &listed).unwrap();
    assert_eq!(p.cost, Some(1));
    assert_eq!(p.bundles, [["whole"]]);
    assert!(!p.truncated);
}

#[test]
fn a_view_that_rules_an_assumption_out_answers_no() {
    // Two readings. Each grants a warrant the other cannot take.
    let mut g = Graph::new();
    for name in ["nationality is necessary", "a home suffices", "unrelated"] {
        g.assume(name).unwrap();
    }
    g.observe("lifelong home, no nationality", 1.).unwrap();
    g.claim("covered").unwrap();
    g.claim("not covered").unwrap();
    g.oppose("coverage", "covered", "not covered").unwrap();
    g.support(
        "covered",
        &["a home suffices", "lifelong home, no nationality"],
    )
    .unwrap();
    g.support(
        "not covered",
        &["nationality is necessary", "lifelong home, no nationality"],
    )
    .unwrap();
    g.conflict("readings", &["nationality is necessary", "a home suffices"])
        .unwrap();
    let views: [&[&str]; 3] = [&["nationality is necessary"], &["a home suffices"], &[]];
    let c = g.compare(&views).unwrap();

    // Read from the comparison alone, the dividing warrant separates nothing.
    let plain = about(&c, "a home suffices", Some(1)).unwrap();
    assert_eq!(plain.replies()[0], ["yes", "no"]);
    let asked = about_in(&g, &c, "a home suffices", Some(1)).unwrap();
    assert_eq!(asked.replies()[0], ["no"]);
    assert_eq!(asked.replies()[1], ["yes"]);
    // The empty view has ruled nothing out.
    assert_eq!(asked.replies()[2], ["yes", "no"]);

    // Between the two readings, the corrected question does the work.
    let two = g.compare(&views[..2]).unwrap();
    let plain = about(&two, "a home suffices", Some(1)).unwrap();
    assert!(plan(&two, "covered", &[plain]).unwrap().bundles.is_empty());
    let asked = about_in(&g, &two, "a home suffices", Some(1)).unwrap();
    let p = plan(&two, "covered", &[asked]).unwrap();
    assert_eq!(p.bundles, [vec!["a home suffices".to_string()]]);
    assert!(p.indistinguishable.is_empty());

    // An assumption in no conflict is untouched, and so is a claim.
    assert_eq!(
        about_in(&g, &c, "unrelated", None).unwrap().replies(),
        about(&c, "unrelated", None).unwrap().replies()
    );
    assert_eq!(
        about_in(&g, &c, "covered", None).unwrap().replies(),
        about(&c, "covered", None).unwrap().replies()
    );
    assert!(about_in(&g, &c, "no such node", None).is_err());
}

#[test]
fn a_conflict_that_rests_on_a_record_rules_nothing_out() {
    let mut g = Graph::new();
    g.assume("a").unwrap();
    g.assume("b").unwrap();
    g.observe("a record", 1.).unwrap();
    g.conflict("clash", &["a", "b", "a record"]).unwrap();
    let views: [&[&str]; 2] = [&["a"], &["b"]];
    let c = g.compare(&views).unwrap();
    // compare would accept the view [a, b] and report the conflict.
    assert!(g.compare(&[&["a", "b"]]).is_ok());
    assert_eq!(
        about_in(&g, &c, "b", None).unwrap().replies()[0],
        ["yes", "no"]
    );
}

#[test]
fn a_comparison_from_before_a_change_is_refused() {
    let mut g = Graph::new();
    g.assume("a").unwrap();
    g.assume("b").unwrap();
    g.observe("a record", 1.).unwrap();
    g.claim("c").unwrap();
    g.support("c", &["a", "a record"]).unwrap();
    let views: [&[&str]; 2] = [&["a"], &["b"]];
    let before = g.compare(&views).unwrap();
    assert_eq!(
        about_in(&g, &before, "b", None).unwrap().replies()[0],
        ["yes", "no"]
    );

    // The conflict is inactive in both views. It still changes a reply
    // when we try to grant b alongside a, so the comparison is stale.
    g.conflict("clash", &["a", "b"]).unwrap();
    assert!(about_in(&g, &before, "b", None).is_err());
    let after = g.compare(&views).unwrap();
    assert_eq!(
        about_in(&g, &after, "b", None).unwrap().replies()[0],
        ["no"]
    );

    // A retraction changes what the views support. The old comparison no
    // longer describes this graph and is refused.
    g.retract("a record").unwrap();
    assert_eq!(
        about_in(&g, &after, "b", None).unwrap_err(),
        "the comparison does not match this graph"
    );
    g.restore("a record").unwrap();
    assert!(about_in(&g, &after, "b", None).is_ok());
}

#[test]
fn exclusions_follow_the_whole_view_and_require_an_intact_comparison() {
    let mut g = Graph::new();
    for name in ["A", "B", "C"] {
        g.assume(name).unwrap();
    }
    g.conflict("only all three clash", &["A", "B", "C"])
        .unwrap();
    let c = g.compare(&[&["A"], &["B", "A"], &["C"]]).unwrap();
    let q = about_in(&g, &c, "C", None).unwrap();
    assert_eq!(q.replies()[0], ["yes", "no"]);
    assert_eq!(q.replies()[1], ["no"]);
    assert_eq!(q.replies()[2], ["yes"]);
    let mut missing = c.clone();
    missing.snapshots.pop();
    assert!(about_in(&g, &missing, "C", None).is_err());
    let mut mixed = c;
    mixed.snapshots[0].view = vec!["C".into()];
    assert!(about_in(&g, &mixed, "C", None).is_err());
}

/// Sorting a report cannot make one switch tell us the state of the other.
#[test]
fn reordering_the_views_after_asking_does_not_buy_a_solution() {
    let graph = door();
    let original = graph.compare(&BOTH).unwrap();
    let ask_a = about_in(&graph, &original, A_ON, Some(1)).unwrap();
    assert_eq!(
        plan(&original, OPEN, std::slice::from_ref(&ask_a))
            .unwrap()
            .cost,
        None
    );
    let sorted = graph
        .compare(&[BOTH[0], BOTH[3], BOTH[1], BOTH[2]])
        .unwrap();
    let rebuilt = about_in(&graph, &sorted, A_ON, Some(1)).unwrap();
    assert_eq!(plan(&sorted, OPEN, &[rebuilt]).unwrap().cost, None);
    let stale = plan(&sorted, OPEN, &[ask_a]);
    assert!(
        stale.is_err(),
        "reused replies with a different order: {stale:?}"
    );
}

/// Sort all 24 ways. Old answers must never gain explanatory power.
/// A fresh copy of the same comparison is fine even on a cache hit.
#[test]
fn switch_answers_survive_replay_but_cannot_move_to_a_different_row() {
    let graph = door();
    let original = graph.compare(&BOTH).unwrap();
    let question = about_in(&graph, &original, A_ON, Some(1)).unwrap();
    let [given, _] = switches(1, 1);
    let mut permutations = 0;
    for a in 0..4 {
        for b in 0..4 {
            for c in 0..4 {
                if a == b || b == c || a == c {
                    continue;
                }
                let order = [a, b, c, 6 - a - b - c];
                let updated = graph.compare(&order.map(|i| BOTH[i])).unwrap();
                for old in [&given, &question] {
                    let result = plan(&updated, OPEN, std::slice::from_ref(old));
                    if updated.views == original.views {
                        assert_eq!(result.unwrap().cost, None);
                    } else {
                        assert!(result.unwrap_err().contains("different order"));
                    }
                }
                let both = [A_ON, B_ON].map(|k| about_in(&graph, &updated, k, Some(1)).unwrap());
                assert_eq!(plan(&updated, OPEN, &both[..1]).unwrap().cost, None);
                let p = plan(&updated, OPEN, &both).unwrap();
                assert_eq!(p.cost, Some(2));
                assert_eq!(p.views, updated.views);
                permutations += 1;
            }
        }
    }
    assert_eq!(permutations, 24);
}

#[test]
fn a_withdrawn_report_changes_a_prediction_even_when_the_target_does_not_move() {
    let mut g = Graph::new();
    g.assume(POSTED).unwrap();
    g.assume(KEPT).unwrap();
    g.observe("report", 1.0).unwrap();
    for name in [SENT, "label present", "label absent"] {
        g.claim(name).unwrap();
    }
    g.support(SENT, &[POSTED]).unwrap();
    g.support("label present", &[POSTED, "report"]).unwrap();
    g.support("label absent", &[KEPT]).unwrap();
    g.oppose("one label", "label present", "label absent")
        .unwrap();
    let views: [&[&str]; 2] = [&[POSTED], &[KEPT]];
    let before = g.compare(&views).unwrap();
    let old = about(&before, "label present", Some(1)).unwrap();
    assert_eq!(old.replies(), [["yes"], ["no"]]);
    let external = question(&before, "external receipt", 3, &[&["yes"], &["no"]]);
    let was = plan(&before, SENT, std::slice::from_ref(&old)).unwrap();
    assert_eq!(was.cost, Some(1));

    g.retract("report").unwrap();
    let after = g.compare(&views).unwrap();
    assert_eq!(after.views, before.views);
    assert!(
        plan(&after, SENT, std::slice::from_ref(&old))
            .unwrap_err()
            .contains("rebuild")
    );
    let new = about(&after, "label present", Some(1)).unwrap();
    assert_eq!(new.replies()[0], ["yes", "no"]);
    let now = plan(&after, SENT, &[new]).unwrap();
    assert_eq!(now.statuses, was.statuses);
    assert_eq!(now.cost, None);
    assert_ne!(now.comparison_sha256, was.comparison_sha256);
    // Only the label relied on the report. The stated receipt model stands.
    assert_eq!(plan(&after, SENT, &[external]).unwrap().cost, Some(3));
    // A frozen comparison can still answer the original question.
    assert_eq!(
        plan(&before, SENT, std::slice::from_ref(&old)).unwrap(),
        was
    );
    g.restore("report").unwrap();
    assert_eq!(
        plan(&g.compare(&views).unwrap(), SENT, &[old]).unwrap(),
        was
    );
}

#[test]
fn an_inactive_conflict_can_change_the_only_way_to_separate_two_views() {
    let mut g = Graph::new();
    g.assume("a").unwrap();
    g.assume("b").unwrap();
    g.claim("target").unwrap();
    g.support("target", &["a"]).unwrap();
    let views: [&[&str]; 2] = [&["a"], &["b"]];
    let before = g.compare(&views).unwrap();
    let either = about_in(&g, &before, "b", Some(1)).unwrap();
    g.conflict("either a or b", &["a", "b"]).unwrap();
    let after = g.compare(&views).unwrap();
    let sharp = about_in(&g, &after, "b", Some(1)).unwrap();
    assert_eq!(after.claims, before.claims);
    assert_eq!(after.views, before.views);
    assert_eq!(
        plan(&before, "target", std::slice::from_ref(&either))
            .unwrap()
            .cost,
        None
    );
    assert_eq!(
        plan(&after, "target", std::slice::from_ref(&sharp))
            .unwrap()
            .cost,
        Some(1)
    );
    assert!(plan(&before, "target", &[sharp]).is_err());
    assert!(plan(&after, "target", &[either]).is_err());
}

#[test]
fn exported_pairs_have_view_labels_and_the_receipt_ignores_query_counters() {
    let mut c = parcel();
    let ask = about(&c, SENT, Some(1)).unwrap();
    for s in &mut c.snapshots {
        s.calls.insert("test", 999);
    }
    let p = plan(&c, SENT, std::slice::from_ref(&ask)).unwrap();
    let (question, report) = (serde_json::json!(ask), serde_json::json!(p));
    assert_eq!(question["views"], report["views"]);
    assert_eq!(report["views"], serde_json::json!(c.views));
    assert_eq!(question["comparison_sha256"], report["comparison_sha256"]);
    assert_eq!(p.comparison_sha256.len(), 64);

    let mut bad = c.clone();
    bad.snapshots.swap(0, 1);
    assert!(plan(&bad, SENT, &[]).is_err());
    assert!(about(&bad, SENT, None).is_err());
    let row = c.claims.iter_mut().find(|q| q.name == SENT).unwrap();
    row.verdicts.swap(0, 1);
    assert!(plan(&c, SENT, &[]).is_err());
    assert!(about(&c, SENT, None).is_err());
}

#[test]
fn a_graph_answer_requires_fresh_evidence_even_when_the_change_is_unrelated() {
    let mut graph = door();
    graph.observe("weather report", 0.9).unwrap();
    let clear = graph.compare(&BOTH).unwrap();
    let old = about(&clear, OPEN, Some(1)).unwrap();
    graph.retract("weather report").unwrap();
    let updated = graph.compare(&BOTH).unwrap();
    let new = about(&updated, OPEN, Some(1)).unwrap();
    assert_eq!(old.replies(), new.replies());
    assert_eq!(old.views(), new.views());
    assert!(plan(&updated, OPEN, &[old]).is_err());
    assert_eq!(plan(&updated, OPEN, &[new]).unwrap().cost, Some(1));
}
