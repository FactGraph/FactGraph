#[path = "../experiments/012-logarithms/pencil.rs"]
mod pencil;
use pencil::{Page, Tally};
#[path = "../experiments/012-logarithms/sweep.rs"]
mod sweep;
use std::sync::OnceLock;
use sweep::{Detection, FIRST, LAST, detection, digest, flags, hits, seven};

fn values() -> &'static [u32] {
    static TABLE: OnceLock<Vec<u32>> = OnceLock::new();
    TABLE.get_or_init(|| (FIRST..=LAST).map(|n| seven(n).unwrap()).collect())
}

#[test]
fn agrees_with_the_series_at_all_190001_entries() {
    // series.py computes this independently, using no integer powering.
    assert_eq!(
        digest(values()),
        "85e718212c2a277665dbe696dc5f44296da89574fdff443253131e703718ebbd"
    );
    assert!(seven(FIRST - 1).is_err());
    assert!(seven(LAST + 1).is_err());
    assert_eq!(seven(10_000).unwrap(), 40_000_000);
    assert_eq!(seven(100_000).unwrap(), 50_000_000);
    assert_eq!(seven(200_000).unwrap(), 53_010_300);
}

#[test]
fn one_exception_on_a_correct_table_including_the_carry() {
    assert_eq!(hits(values(), FIRST), [12736]);
    assert_eq!(&values()[2735..=2737], [41_049_989, 41_050_331, 41_050_671]);
    assert!(!flags(1, 2, 3));
    assert!(!flags(1, 20, 2));
    assert!(flags(1, 3, 3));
    assert!(!flags(u32::MAX, u32::MAX, u32::MAX));
}

#[test]
fn one_error_can_flag_a_correct_neighbour_alone() {
    for (n, expected) in [
        (52943, vec![12736, 52943, 52944]),
        (24626, vec![12736, 24625]),
    ] {
        let mut table = values().to_vec();
        table[(n - FIRST) as usize] += 1;
        assert_eq!(hits(&table, FIRST), expected);
    }
}

#[test]
fn all_signs_and_interior_locations_count_once() {
    assert_eq!(
        detection(values()),
        Detection {
            edits: 379998,
            at_edit: 191168,
            nearby_only: 94404,
            none: 94426,
        }
    );
    assert_eq!(detection(&[]), Detection::default());
}

#[test]
fn fast_count_matches_whole_rescans_even_on_an_existing_alarm() {
    for table in [
        &values()[2731..2742],
        &values()[0..5],
        &values()[14621..14631],
        &values()[42939..42946],
    ] {
        let before = hits(table, 0);
        let mut reference = Detection::default();
        for i in 1..table.len() - 1 {
            for step in [-1, 1] {
                let mut edited = table.to_vec();
                edited[i] = edited[i].checked_add_signed(step).unwrap();
                let mut new = hits(&edited, 0);
                new.retain(|n| !before.contains(n));
                reference.edits += 1;
                if new.contains(&(i as u32)) {
                    reference.at_edit += 1;
                } else if new.is_empty() {
                    reference.none += 1;
                } else {
                    reference.nearby_only += 1;
                }
            }
        }
        assert_eq!(detection(table), reference);
    }
}

#[test]
fn printed_rows_have_different_answers_to_the_repair_question() {
    let [mut left, mut right] = pencil::bombay();
    let p35 = left.diagnose(4);
    assert_eq!(p35.failures.len(), 6);
    assert_eq!(p35.suspects, [24626]);
    assert_eq!(p35.repairs, [(24626, 43_913_939)]);
    let p91 = right.diagnose(4);
    assert_eq!(p91.failures.len(), 1);
    assert_eq!(p91.suspects, [52943, 52944, 52945]);
    assert_eq!(p91.repairs, [(52943, 47_238_085), (52944, 47_238_168)]);
    // Knowing a cell and knowing a correction are distinct.
    let short = left.diagnose(2);
    assert_eq!(short.suspects, [24626]);
    assert_eq!(short.repairs, [(24626, 43_913_938), (24626, 43_913_939)]);
}

#[test]
fn two_slips_can_produce_one_confidently_wrong_repair() {
    let mut page = Page {
        first: 10060,
        values: values()[60..90].to_vec(),
    };
    page.values[12] += 1;
    page.values[13] += 1;
    let one = page.diagnose(4);
    assert_eq!(one.repairs, [(10074, seven(10074).unwrap() + 1)]);
    page.values[14] += 1;
    assert!(page.diagnose(4).failures.is_empty());
    assert_eq!(
        page.values
            .iter()
            .zip(&values()[60..90])
            .filter(|(a, b)| a != b)
            .count(),
        3
    );
}

#[test]
fn trials_on_clean_tables_partition_all_edits_and_restore_the_input() {
    let mut page = Page {
        first: FIRST,
        values: values().to_vec(),
    };
    assert_eq!(
        page.trial(1),
        Tally {
            silent: 158802,
            one_repair: 0,
            several_repairs: 221196,
            unique_intersection: 15405
        }
    );
    assert_eq!(
        page.trial(4),
        Tally {
            silent: 66905,
            one_repair: 201902,
            several_repairs: 111191,
            unique_intersection: 261308
        }
    );
    assert_eq!(page.values, values());
}

// An independent oracle. At small sizes we can try changing every entry and
// then scan all triples afresh. A table with at least one violation can only
// be repaired by changing one of that violation's entries. The largest
// possible absolute second difference on values in 0..=3 is 6, so checking
// replacement values through 11 more than suffices.
#[test]
fn exhaustive_replacement_on_all_short_strings() {
    let ok = |v: &[u32]| {
        (1..=4).all(|step| {
            v.windows(2 * step + 1).all(|w| {
                let outer = w[0] + w[2 * step];
                let middle = 2 * w[step];
                outer <= middle + 1 && middle <= outer + 2
            })
        })
    };
    for mut code in 0..4_u32.pow(9) {
        let mut page = Page {
            first: FIRST,
            values: (0..9)
                .map(|_| {
                    let x = code % 4;
                    code /= 4;
                    x
                })
                .collect(),
        };
        let before = page.values.clone();
        let result = page.diagnose(4);
        assert_eq!(page.values, before);
        assert_eq!(result.failures.is_empty(), ok(&before));
        let mut oracle = vec![];
        if !ok(&before) {
            for i in 0..before.len() {
                let mut trial = before.clone();
                for r in 0..=11 {
                    trial[i] = r;
                    if ok(&trial) {
                        oracle.push((FIRST + i as u32, r));
                    }
                }
            }
        }
        assert_eq!(result.repairs, oracle, "{before:?}");
    }
}
