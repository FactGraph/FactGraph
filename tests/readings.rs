//! The public practice case frozen in
//! experiments/006-handoffs/practice/readings-v1.md.
use factgraph::support::{Extent, Graph, Row, Status};

const EACH: &str = "reading: each astronomer saw at least one planet";
const SHARED: &str = "reading: one planet was seen by every astronomer";
const TRUE: &str = "every astronomer saw a planet";
const FALSE: &str = "not every astronomer saw a planet";
const ALICE: &str = "Alice's sightings";
const BEN: &str = "Ben's sightings";

/// A complete list of planets seen, or `None` when the list was not recorded.
type Sightings = Option<&'static [&'static str]>;

/// Hand-written semantics for the two readings, standing in for a parser.
/// Each link names the smallest set of recorded lists that settles the
/// verdict, so one complete empty list refutes without help from the other.
fn world(alice: Sightings, ben: Sightings) -> Graph {
    let mut g = Graph::new();
    let build = |g: &mut Graph| -> Result<(), String> {
        g.observe(ALICE, 1.)?;
        g.observe(BEN, 1.)?;
        g.assume(EACH)?;
        g.assume(SHARED)?;
        g.claim(TRUE)?;
        g.claim(FALSE)?;
        g.oppose("the sentence is both true and false", TRUE, FALSE)?;
        g.conflict("one occurrence, two scopes", &[EACH, SHARED])?;
        let lists = [(ALICE, alice), (BEN, ben)];
        for (who, list) in lists {
            match list {
                // An unrecorded list is withheld and supports nothing.
                None => g.retract(who)?,
                Some([]) => {
                    g.support(FALSE, &[EACH, who])?;
                    g.support(FALSE, &[SHARED, who])?;
                }
                Some(_) => {}
            }
        }
        if let (Some(a), Some(b)) = (alice, ben)
            && !a.is_empty()
            && !b.is_empty()
        {
            g.support(TRUE, &[EACH, ALICE, BEN])?;
            let common = a.iter().any(|p| b.contains(p));
            g.support(if common { TRUE } else { FALSE }, &[SHARED, ALICE, BEN])?;
        }
        Ok(())
    };
    build(&mut g).expect("the world is well formed");
    g
}
fn sentence(g: &Graph, views: &[&[&str]]) -> Row {
    g.compare(views).unwrap().claims.remove(0)
}
fn statuses(row: &Row) -> Vec<Status> {
    row.verdicts.iter().map(|v| v.status).collect()
}

const BOTH: &[&[&str]] = &[&[EACH], &[SHARED]];
const MARS: Sightings = Some(&["Mars"]);
const VENUS: Sightings = Some(&["Venus"]);

#[test]
fn the_five_worlds() {
    use Status::{Open, Refuted, Supported};
    let table = [
        ("together", MARS, MARS, [Supported, Supported], Extent::All),
        ("apart", MARS, VENUS, [Supported, Refuted], Extent::Some),
        (
            "overlap",
            Some(&["Mars", "Venus"][..]),
            VENUS,
            [Supported, Supported],
            Extent::All,
        ),
        (
            "missing",
            MARS,
            Some(&[][..]),
            [Refuted, Refuted],
            Extent::None,
        ),
        ("unrecorded", MARS, None, [Open, Open], Extent::None),
    ];
    for (name, alice, ben, expected, supported_in) in table {
        let row = sentence(&world(alice, ben), BOTH);
        assert_eq!(statuses(&row), expected, "{name}");
        assert_eq!(row.supported_in, supported_in, "{name}");
    }
    // Missing and Unrecorded share a support count and differ in the row.
    let missing = sentence(&world(MARS, Some(&[])), BOTH);
    let unrecorded = sentence(&world(MARS, None), BOTH);
    assert_eq!(missing.supported_in, unrecorded.supported_in);
    assert_eq!(missing.refuted_in, Extent::All);
    assert_eq!(unrecorded.refuted_in, Extent::None);
}

#[test]
fn one_empty_list_refutes_alone() {
    use Status::{Open, Refuted};
    let mut g = world(Some(&[]), MARS);
    assert_eq!(statuses(&sentence(&g, BOTH)), [Refuted, Refuted]);
    // Taking Ben's list away changes nothing. Alice's was enough.
    g.retract(BEN).unwrap();
    assert_eq!(statuses(&sentence(&g, BOTH)), [Refuted, Refuted]);
    g.retract(ALICE).unwrap();
    assert_eq!(statuses(&sentence(&g, BOTH)), [Open, Open]);
    // With neither list recorded, nothing is in the view at all.
    let blank = world(None, None).snapshot(&[EACH]).unwrap();
    assert!(blank.leaves.iter().all(|l| l.credence.is_none() || !l.r#in));
}

#[test]
fn swapping_the_reading_alone_changes_the_answer() {
    let g = world(MARS, VENUS);
    let forward = g.compare(BOTH).unwrap();
    let row = &forward.claims[0];
    assert_eq!(row.verdicts[0].view, [EACH]);
    assert_eq!(row.verdicts[1].view, [SHARED]);
    assert_ne!(row.verdicts[0].status, row.verdicts[1].status);
    assert_eq!(forward.scope, "listed views");
    // The inputs are the same in both views. Only the reading differs.
    let inputs = |k: usize| {
        let leaves = &forward.snapshots[k].leaves;
        leaves
            .iter()
            .filter(|l| l.credence.is_some())
            .cloned()
            .collect::<Vec<_>>()
    };
    assert_eq!(inputs(0), inputs(1));
    // Listing the views in the other order gives each view the same verdict.
    let mut backward = sentence(&g, &[&[SHARED], &[EACH]]).verdicts;
    backward.reverse();
    assert_eq!(backward, row.verdicts);
}

#[test]
fn what_the_comparison_refuses() {
    let mut g = world(MARS, VENUS);
    assert!(g.compare(&[]).is_err());
    // A second copy of a view is not a second vote.
    assert!(g.compare(&[&[EACH], &[EACH]]).is_err());
    // One occurrence cannot take both scopes.
    assert!(g.compare(&[&[EACH, SHARED]]).is_err());
    assert!(g.compare(&[&[ALICE]]).is_err());

    // A reading added later leaves an earlier result as it was.
    let earlier = g.compare(BOTH).unwrap();
    let kept = earlier.claims.clone();
    g.assume("reading: every astronomer saw every planet")
        .unwrap();
    g.support(
        FALSE,
        &["reading: every astronomer saw every planet", ALICE, BEN],
    )
    .unwrap();
    assert_eq!(earlier.claims, kept);
    assert_eq!(earlier.snapshots.len(), 2);
    let later = sentence(
        &g,
        &[
            &[EACH],
            &[SHARED],
            &["reading: every astronomer saw every planet"],
        ],
    );
    assert_eq!(later.verdicts[..2], kept[0].verdicts[..]);
    assert_eq!(later.verdicts[2].status, Status::Refuted);
}

#[test]
fn all_sixteen_complete_tables() {
    let lists: [&[&str]; 4] = [&[], &["Mars"], &["Venus"], &["Mars", "Venus"]];
    let mut tally = [0; 4];
    for alice in lists {
        for ben in lists {
            let s = statuses(&sentence(&world(Some(alice), Some(ben)), BOTH));
            let (each, shared) = (s[0] == Status::Supported, s[1] == Status::Supported);
            assert!(
                s.iter()
                    .all(|x| matches!(x, Status::Supported | Status::Refuted))
            );
            tally[usize::from(each) * 2 + usize::from(shared)] += 1;
        }
    }
    // Neither, shared alone, each alone, both.
    assert_eq!(tally, [7, 0, 2, 7]);
}

#[test]
fn a_pun_keeps_both_senses() {
    let finance = "reader notices the financial sense of 'interest'";
    let keen = "reader notices the enthusiasm sense of 'interest'";
    let line = "speaker's line: I meant both readings";
    let sincere = "the speaker accurately recalls and reports what they meant";
    let noticed = "both senses work for this reader";
    let reports = "the speaker reports intending both";
    let intended = "the speaker intended both";
    let mut g = Graph::new();
    for o in [finance, keen, line] {
        g.observe(o, 1.).unwrap();
    }
    g.retract(line).unwrap();
    g.assume(sincere).unwrap();
    for c in [
        noticed,
        reports,
        intended,
        "the speaker lost money",
        "the speaker left banking",
    ] {
        g.claim(c).unwrap();
    }
    g.support(noticed, &[finance, keen]).unwrap();
    g.support(reports, &[line]).unwrap();
    g.support(intended, &[reports, sincere]).unwrap();

    let first = g.snapshot(&[]).unwrap();
    assert_eq!(first.claim(noticed).status, Status::Supported);
    assert_eq!(first.claim(intended).status, Status::Open);
    g.restore(line).unwrap();
    let told = g.snapshot(&[]).unwrap();
    assert_eq!(told.claim(reports).support, [[line]]);
    // A report of intent is not yet the intent.
    assert_eq!(told.claim(intended).status, Status::Open);
    assert_eq!(
        g.snapshot(&[sincere]).unwrap().claim(intended).status,
        Status::Supported
    );
    // Both senses stand in one view, with no conflict and no winner.
    assert!(told.conflicts.is_empty());
    assert!(g.catalogue().iter().all(|n| !n.id.starts_with('x')));
    for unverified in ["the speaker lost money", "the speaker left banking"] {
        assert_eq!(told.claim(unverified).status, Status::Open);
    }
    g.retract(line).unwrap();
    assert_eq!(
        g.snapshot(&[]).unwrap().claim(noticed),
        first.claim(noticed)
    );
}
