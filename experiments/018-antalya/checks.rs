use super::*;
use factgraph::support::Status::{self, Contested, Open, Refuted, Supported};

#[test]
fn every_subset_of_the_thirteen_sources_under_each_reading() -> Result<(), String> {
    let mut g = dossier()?;
    for mask in 0..(1 << SOURCES.len()) {
        let kept = |key| mask & (1 << SOURCES.iter().position(|(id, _)| *id == key).unwrap()) != 0;
        for (key, _) in SOURCES {
            if kept(key) {
                g.restore(key)?;
            } else {
                g.retract(key)?;
            }
        }
        let mut unchanged = None;
        for reading in [LITERAL, SHORT] {
            let view = [BASE.as_slice(), &[reading]].concat();
            let snapshot = g.snapshot(&view)?;
            let check = |claim, condition: bool, verdict: Status| {
                assert_eq!(
                    snapshot.claim(claim).status,
                    if condition { verdict } else { Open },
                    "{claim} in {mask:#015b} under {reading}"
                );
            };
            let other: Vec<_> = snapshot
                .claims
                .iter()
                .filter(|c| c.name != MOVED && c.name != SAME)
                .map(|c| c.status)
                .collect();
            if let Some(previous) = unchanged.replace(other.clone()) {
                assert_eq!(previous, other);
            }
            check(EARLY, kept("consultation"), Supported);
            check(DENIED, kept("seafood"), Supported);
            check(ANNUAL, kept("glasgow"), Supported);
            check(BEFORE, kept("glasgow") && kept("sharm"), Supported);
            check(NAMED, kept("chair"), Supported);
            check(PLAN, kept("cma"), Supported);
            check(NOTES, kept("cop") && kept("cma"), Supported);
            check(TIE, kept("dawn") && kept("cma"), Supported);
            check(REUSED, kept("dawn") && kept("cma"), Refuted);
            check(ADOPT, kept("un") || kept("enb"), Refuted);
            check(REQUEST, kept("michael") || kept("enb"), Supported);
            check(SHARED, kept("enb"), Supported);
            check(BLANKET, kept("enb"), Refuted);
            check(TEN, kept("ditoka"), Supported);
            check(ORIGINAL, kept("fiji"), Supported);
            check(
                MOVED,
                kept("fiji") && kept("seafood"),
                if reading == LITERAL {
                    Supported
                } else {
                    Refuted
                },
            );
            for claim in [QUIET, WILLING, IDENTIFY, RULING] {
                assert_eq!(snapshot.claim(claim).status, Open);
            }
        }
    }
    Ok(())
}

#[test]
fn a_missing_paragraph_cannot_refute_a_reference() -> Result<(), String> {
    let mut texts = drafts()?;
    let mut early = texts.remove("dawn").unwrap();
    let late = &texts["cma"];
    early.paragraphs.remove(&75);
    let partial = build(&early, late)?;
    assert_eq!(partial.check(&BASE, REUSED)?.status, Open);
    // A duplicate of the later text would pass a topical lookup.
    assert_eq!(build(late, late)?.check(&BASE, REUSED)?.status, Supported);
    assert_eq!(dossier()?.check(&BASE, REUSED)?.status, Refuted);
    Ok(())
}

#[test]
fn matching_counts_and_unequal_locators_require_the_same_two_sources() -> Result<(), String> {
    let g = dossier()?;
    let s = g.snapshot(&BASE)?;
    assert_eq!(s.claim(TIE).support, s.claim(SWAP).support);
    assert_eq!(s.claim(TIE).support, [vec!["dawn", "cma", INDEX]]);
    let without = BASE.into_iter().filter(|&a| a != INDEX).collect::<Vec<_>>();
    for name in [PLAN, NOTES, TIE, SWAP] {
        assert_eq!(g.check(&without, name)?.status, Open);
    }
    assert_eq!(g.check(&without, ADOPT)?.status, Refuted);
    Ok(())
}

#[test]
fn two_speakers_in_one_report_are_one_source() -> Result<(), String> {
    let s = dossier()?.snapshot(&BASE)?;
    assert_eq!(s.claim(REQUEST).disjoint_supports, 2);
    assert_eq!(s.claim(SHARED).disjoint_supports, 1);
    assert_eq!(s.claim(SHARED).origins, ["enb"]);
    assert_eq!(s.claim(SHARED).cuts, [vec!["enb"]]);
    Ok(())
}

#[test]
fn absence_of_a_rule_differs_from_a_missing_record() -> Result<(), String> {
    let g = dossier()?;
    let identify = g.missing(&BASE, IDENTIFY, &EXTRA)?;
    assert_eq!(identify.support.declared, 0);
    assert!(identify.opposite.is_none());
    let actual = read(&g, LITERAL)?.hypothetical;
    assert_eq!(actual.support.additions.len(), 2);
    let negative = actual.opposite.unwrap().additions;
    assert_eq!(negative.len(), 1);
    assert_eq!(negative[0].observations, [BLOCK]);
    assert_eq!(negative[0].assumptions, [CREDIBLE]);
    assert_eq!(negative[0].status, Refuted);
    assert!(g.compare(&[&[LITERAL, SHORT]]).is_err());
    Ok(())
}

#[test]
fn all_completions_of_the_hypothetical_record() -> Result<(), String> {
    for reading in [LITERAL, SHORT] {
        let mut g = dossier()?;
        let missing = read(&g, reading)?.hypothetical;
        let offered = &missing.support.additions;
        assert_eq!(offered.len(), if reading == LITERAL { 2 } else { 1 });
        for bits in 0..256 {
            let [
                trust,
                every,
                speaks,
                chance,
                complete,
                objected,
                block,
                credible,
            ] = std::array::from_fn(|i| bits & (1 << i) != 0);
            let mut view = vec![reading];
            for (name, yes) in [
                (TRUST, trust),
                (EVERY, every),
                (SPOKEN, speaks),
                (CREDIBLE, credible),
            ] {
                if yes {
                    view.push(name);
                }
            }
            for (name, yes) in [
                (CHANCE, chance),
                (COMPLETE, complete),
                (OBJECTED, objected),
                (BLOCK, block),
            ] {
                if yes {
                    g.restore(name)?;
                } else {
                    g.retract(name)?;
                }
            }
            let quiet = complete || (reading == LITERAL && trust && every);
            let yes = chance && speaks && quiet;
            let no = block && credible;
            let verdict = |a, b| match (a, b) {
                (true, true) => Contested,
                (true, false) => Supported,
                (false, true) => Refuted,
                (false, false) => Open,
            };
            assert_eq!(g.check(&view, QUIET)?.status, verdict(quiet, objected));
            // Contested steps can still support a claim in the engine.
            assert_eq!(g.check(&view, WILLING)?.status, verdict(yes, no));
            let completes =
                |s: &String| bits & (1 << EXTRA.iter().position(|x| x == s).unwrap()) != 0;
            assert_eq!(
                offered
                    .iter()
                    .any(|a| a.assumptions.iter().chain(&a.observations).all(completes)),
                yes
            );
        }
    }
    Ok(())
}
