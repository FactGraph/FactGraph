//! Alternative, ordinal decision operator on the same support graph.
//! Numeric observations can change in value without withdrawing their source.
use super::{BTreeMap, BTreeSet, Case, Model, Write, fs};

#[derive(Clone)]
struct Reason {
    side: char,
    priority: char,
    mode: char,
    slot: usize,
    gate: String,
    tests: Vec<String>,
}
struct Law {
    name: String,
    terms: Vec<String>,
}
#[derive(Default)]
struct Book {
    facts: BTreeMap<String, (f64, f64)>,
    laws: Vec<Law>,
    shared: BTreeMap<String, f64>,
    reasons: Vec<Vec<Reason>>,
}
fn eval(terms: &[String], values: &BTreeMap<String, f64>) -> f64 {
    let mut stack: Vec<f64> = vec![];
    for t in terms {
        let z = match t.as_str() {
            "sqrt" => stack.pop().unwrap().sqrt(),
            "ln" => stack.pop().unwrap().ln(),
            op @ ("+" | "-" | "*" | "/" | ">" | "<" | "max" | "min") => {
                let y = stack.pop().unwrap();
                let x = stack.pop().unwrap();
                match op {
                    "+" => x + y,
                    "-" => x - y,
                    "*" => x * y,
                    "/" => x / y,
                    ">" => (x > y) as u8 as f64,
                    "<" => (x < y) as u8 as f64,
                    "max" => x.max(y),
                    "min" => x.min(y),
                    _ => unreachable!(),
                }
            }
            _ => values.get(t).copied().unwrap_or_else(|| t.parse().unwrap()),
        };
        assert!(z.is_finite(), "bad operation {terms:?}");
        stack.push(z)
    }
    assert_eq!(stack.len(), 1);
    stack[0]
}
impl Book {
    fn load(m: &mut Model) -> Self {
        let mut b = Self::default();
        let mut env = BTreeMap::<String, String>::new();
        let mut values = BTreeMap::new();
        let prior = "prior.precision";
        m.add(prior, "assume", 1., &[]);
        b.shared.insert(prior.to_string(), 1.);
        values.insert(prior.to_string(), 1.);
        env.insert("precision".to_string(), prior.to_string());
        let mut i = 0;
        let mut shared = BTreeMap::new();
        let mut home = false;
        for l in fs::read_to_string("study/claims").unwrap().lines() {
            let mut it = l.split_whitespace();
            let tok = it.next().unwrap();
            let name = if home {
                format!("home.{}", &tok[1..])
            } else {
                format!("case{i}.{}", &tok[1..])
            };
            match &tok[..1] {
                "&" => home = true,
                "#" => {
                    if home {
                        shared = env.clone();
                        home = false;
                    }
                    i = it.next().unwrap().parse().unwrap();
                    assert_eq!(i, b.reasons.len());
                    env = shared.clone();
                    b.reasons.push(vec![]);
                }
                "$" => {
                    let src = m.source(it.next().unwrap());
                    let id = format!("obs.{src}.{}", &tok[1..]);
                    let pair = (
                        it.next().unwrap().parse().unwrap(),
                        it.next().unwrap().parse().unwrap(),
                    );
                    if let Some(prior) = b.facts.insert(id.clone(), pair) {
                        assert_eq!(prior, pair);
                    } else {
                        m.add(&id, "datum", pair.0, &[src, "transcription".into()]);
                        values.insert(id.clone(), pair.0);
                    }
                    assert!(env.insert(tok[1..].into(), id).is_none());
                }
                ":" => {
                    let mut deps = BTreeSet::new();
                    let terms = it
                        .map(|s| {
                            if let Some(k) = env.get(s) {
                                deps.insert(k.clone());
                                k.clone()
                            } else {
                                s.to_string()
                            }
                        })
                        .collect::<Vec<_>>();
                    let v = eval(&terms, &values);
                    // Pure mathematical bounds with no observational parent are conditional on the model form.
                    if deps.is_empty() {
                        deps.insert("form".into());
                    }
                    m.add(
                        &name,
                        if home { "screen" } else { "effect" },
                        v,
                        &deps.into_iter().collect::<Vec<_>>(),
                    );
                    assert!(env.insert(tok[1..].into(), name.clone()).is_none());
                    values.insert(name.clone(), v);
                    b.laws.push(Law { name, terms });
                }
                "+" | "-" => {
                    let mut tags = tok.chars();
                    let (side, priority, mode) = (
                        tags.next().unwrap(),
                        tags.next().unwrap(),
                        tags.next().unwrap(),
                    );
                    let label = format!("case{i}.argument{}", b.reasons[i].len());
                    let gate = format!("{label}.passes");
                    let mut tests = vec![];
                    let mut deps = vec![gate.clone(), format!("principle.{priority}")];

                    let bridge = format!("{label}.bridge");
                    m.add(&bridge, "assume", 1., &[]);
                    deps.push(bridge);
                    for s in it {
                        if let Some(k) = env.get(s) {
                            tests.push(k.clone());
                            deps.push(k.clone());
                        } else {
                            deps.push(m.source(s));
                        }
                    }
                    let passes = tests.iter().all(|k| values[k] > 0.);
                    m.add(&gate, "raw", passes as u8 as f64, &[]);
                    let slot = m.add(
                        &label,
                        "argument",
                        if side == '+' { 1. } else { -1. },
                        &deps,
                    );
                    b.reasons[i].push(Reason {
                        side,
                        priority,
                        mode,
                        slot,
                        gate,
                        tests,
                    });
                }
                _ => panic!("unknown rule {tok}"),
            }
        }
        assert_eq!(b.reasons.len(), 30);
        // Connect household and budget constraints to the same measurements.
        for line in fs::read_to_string("study/perturb")
            .unwrap()
            .lines()
            .filter(|l| l.starts_with(':'))
        {
            let mut tokens = line.split_whitespace();
            let name = format!("joint.{}", &tokens.next().unwrap()[1..]);
            let terms = tokens.map(String::from).collect::<Vec<_>>();
            let mut deps = BTreeSet::new();
            for k in &terms {
                if k.starts_with("p.") {
                    values.insert(k.clone(), m.numbers[k]);
                    b.shared.insert(k.clone(), m.numbers[k]);
                }
                if values.contains_key(k) {
                    deps.insert(k.clone());
                }
            }
            let v = eval(&terms, &values);
            m.add(&name, "joint", v, &deps.into_iter().collect::<Vec<_>>());
            values.insert(name.clone(), v);
            b.laws.push(Law { name, terms });
        }
        b
    }

    fn compute(&self, edits: &[(&str, f64)]) -> BTreeMap<String, f64> {
        let mut values = self.shared.clone();
        for (k, (x, _)) in &self.facts {
            values.insert(k.clone(), *x);
        }
        for &(name, v) in edits {
            assert!(self.facts.contains_key(name) || name == "prior.precision");
            values.insert(name.into(), v);
        }
        for Law { name, terms } in &self.laws {
            let v = eval(terms, &values);
            values.insert(name.clone(), v);
        }
        values
    }

    fn apply(&self, m: &mut Model, values: &BTreeMap<String, f64>) {
        for r in self.reasons.iter().flatten() {
            if r.tests.iter().all(|k| values[k] > 0.) {
                m.g.restore(&r.gate).unwrap();
            } else {
                m.g.retract(&r.gate).unwrap();
            }
        }
    }
}

#[cfg(test)]
fn choose(rs: &[Reason], mask: &[bool], order: &str, mode: char) -> (char, String) {
    resolve(rs, mask, order, mode, "central")
}
fn resolve(rs: &[Reason], mask: &[bool], order: &str, mode: char, rule: &str) -> (char, String) {
    let active = rs
        .iter()
        .enumerate()
        .filter(|(_, r)| mask[r.slot] && (r.mode == '!' || r.mode == mode))
        .collect::<Vec<_>>();
    let basis = active
        .iter()
        .map(|(j, _)| j.to_string())
        .collect::<Vec<_>>()
        .join(",");
    let mut split = false;
    for k in order.chars() {
        let mut sides = BTreeSet::new();
        let mut contingent = true;
        for (_, r) in &active {
            if r.priority == k {
                sides.insert(r.side);
                contingent &= r.mode != '!';
            }
        }
        if sides.len() == 1 {
            return (if sides.contains(&'+') { 'D' } else { 'B' }, basis);
        }
        if sides.len() == 2 {
            if rule == "defer" || (contingent && rule != "offset") {
                return ('X', basis);
            }
            split = true;
        }
    }
    (if split { 'C' } else { 'X' }, basis)
}

const BASE: &str = "HSCWF";

fn run(
    b: &Book,
    cases: &[Case],
    mask: &[bool],
    tag: &str,
    order: &str,
    mode: char,
    out: &mut String,
) {
    for (i, rs) in b.reasons.iter().enumerate() {
        let (mut a, basis) = resolve(rs, mask, order, mode, tag);
        // A strong agreement response must also survive dropping all tentative bridges
        // and giving both personal standing and relationships first refusal.
        if cases[i].agree
            && matches!(a, 'B' | 'D')
            && rs.iter().any(|r| {
                mask[r.slot]
                    && r.mode == '!'
                    && matches!(r.priority, 'H' | 'S')
                    && r.side == if a == 'D' { '+' } else { '-' }
            })
            && [
                ("SHCWF", mode),
                ("CHSWF", mode),
                (order, '!'),
                ("SHCWF", '!'),
                ("CHSWF", '!'),
            ]
            .iter()
            .all(|&(o, v)| resolve(rs, mask, o, v, tag).0 == a)
        {
            a = if a == 'D' { 'E' } else { 'A' };
        }
        writeln!(out, "P\t{tag}\t{i}\t{a}\t{basis}").unwrap();
    }
}

pub(super) fn study(m: &mut Model, cases: &[Case], out: &mut String) {
    for k in BASE.chars() {
        m.add(&format!("principle.{k}"), "assume", 1., &[]);
    }
    m.add("form", "assume", 1., &[]);
    let b = Book::load(m);
    let base = b.compute(&[]);
    b.apply(m, &base);
    let mask = m.mask("");
    for (tag, order, mode) in [
        ("central", BASE, '~'),
        ("defer", BASE, '~'),
        ("offset", BASE, '~'),
        ("rival", BASE, '?'),
        ("direct", BASE, '!'),
        ("standing", "SHCWF", '~'),
        ("care", "CHSWF", '~'),
        ("benefit", "WHSCF", '~'),
        ("fiscal", "FWCHS", '~'),
    ] {
        run(&b, cases, &mask, tag, order, mode, out);
    }
    // Sensitivity to every strict ethical ordering. Frequencies are not probabilities.
    fn permute(prefix: &str, out: &mut Vec<String>) {
        if prefix.len() == BASE.len() {
            out.push(prefix.to_owned());
            return;
        }
        for c in BASE.chars() {
            if !prefix.contains(c) {
                permute(&format!("{prefix}{c}"), out)
            }
        }
    }
    let mut orders = vec![];
    permute("", &mut orders);
    assert_eq!(orders.len(), 120);
    for o in orders {
        run(&b, cases, &mask, &format!("rank.{o}"), &o, '~', out);
    }
    for line in fs::read_to_string("study/perturb")
        .unwrap()
        .lines()
        .filter(|l| !l.starts_with(':'))
    {
        let mut parts = line.split_whitespace();
        let mode = parts.next().unwrap();
        let label = parts.next().unwrap();
        let terms = parts.collect::<Vec<_>>();
        match mode {
            "V" => {
                assert_eq!(terms.len() % 2, 0);
                let pairs = terms
                    .chunks_exact(2)
                    .map(|p| (p[0], p[1].parse().unwrap()))
                    .collect::<Vec<(&str, f64)>>();
                let alt = b.compute(&pairs);
                for (k, v) in &alt {
                    if (*v - base[k]).abs() > 1e-10 {
                        writeln!(out, "V\t{label}\t{k}\t{v:.9}").unwrap();
                    }
                }
                b.apply(m, &alt);
                run(
                    &b,
                    cases,
                    &m.mask(""),
                    &format!("probe.{label}"),
                    BASE,
                    '~',
                    out,
                );
            }
            "L" => {
                b.apply(m, &base);
                assert!(terms.iter().all(|k| m.assumptions.iter().any(|x| x == k)));
                let grants = m
                    .assumptions
                    .iter()
                    .map(String::as_str)
                    .filter(|k| !terms.contains(k))
                    .collect::<Vec<_>>();
                let flags = m.g.supported_mask(&grants).unwrap();
                run(
                    &b,
                    cases,
                    &flags,
                    &format!("bundle.{label}"),
                    BASE,
                    '~',
                    out,
                );
            }
            _ => panic!(),
        }
    }
    for (k, (_, v)) in &b.facts {
        let alt = b.compute(&[(k, *v)]);
        for (n, x) in &alt {
            if (*x - base[n]).abs() > 1e-10 {
                writeln!(out, "E\t{k}\t{n}\t{v}\t{x:.9}").unwrap();
            }
        }
        b.apply(m, &alt);
        run(&b, cases, &m.mask(""), &format!("edit.{k}"), BASE, '~', out);
    }
    b.apply(m, &base);
    assert_eq!(m.mask(""), mask);
    for src in &m.sources {
        m.g.retract(src).unwrap();
        run(
            &b,
            cases,
            &m.mask(""),
            &format!("drop.{src}"),
            BASE,
            '~',
            out,
        );
        m.g.restore(src).unwrap();
    }
    for name in m.assumptions.iter().filter(|k| {
        (k.starts_with("case") && k.contains(".bridge"))
            || k.starts_with("principle.")
            || k.starts_with("prior.")
    }) {
        run(
            &b,
            cases,
            &m.mask(name),
            &format!("without.{name}"),
            BASE,
            '~',
            out,
        );
    }
    for (tag, ids) in [
        (
            "labour",
            vec![
                "unionmargin0",
                "unionmargin1",
                "deal0",
                "voice0",
                "unionstudy0",
            ],
        ),
        (
            "defence",
            vec!["defencebudget0", "vote26", "risk0", "rotation2", "def0"],
        ),
        ("health", vec!["healthdata0", "soda0", "smoke0"]),
        (
            "hils",
            vec!["annual0", "empirical0", "floor0", "singleweight0"],
        ),
        ("payroll", vec!["wagee1", "wagecut0", "employer2", "wage0"]),
        ("orders", vec!["outreach2", "msp0", "move0"]),
        ("habitat", vec!["minecase0", "minecase1", "biodiv0"]),
        (
            "housing",
            vec!["rehouse0", "rehouse1", "socialage0", "supply0", "houses0"],
        ),
        (
            "agency",
            vec!["backlog1", "staff0", "staff1", "stafftiming0"],
        ),
        ("climate", vec!["cf0", "path0"]),
        ("migration", vec!["mig0", "mig2"]),
        ("tuition", vec!["uni0", "nzc0"]),
        ("justice", vec!["yso0", "yso1"]),
        ("cash", vec!["cash2", "pay5"]),
        ("ban", vec!["ban1", "tobac1", "banmodel0"]),
        ("sf", vec!["controlsf0", "supplyr0"]),
        (
            "transport",
            vec!["trip0", "free0", "nzfare0", "bus0", "halfprice0"],
        ),
        ("local", vec!["rcap0", "localt0", "capnz1", "period0"]),
    ] {
        for k in &ids {
            m.g.retract(k).unwrap();
        }
        run(
            &b,
            cases,
            &m.mask(""),
            &format!("family.{tag}"),
            BASE,
            '~',
            out,
        );
        for k in &ids {
            m.g.restore(k).unwrap();
        }
    }
    assert_eq!(m.mask(""), mask);
}

#[cfg(test)]
mod tests {
    use super::*;
    #[test]
    fn ratio() {
        assert_eq!(
            eval(&["4".into(), "2".into(), "/".into()], &BTreeMap::new()),
            2.
        );
    }
    #[test]
    #[should_panic]
    fn divide_zero() {
        eval(&["4".into(), "0".into(), "/".into()], &BTreeMap::new());
    }
    #[test]
    fn disagreement() {
        let one = Reason {
            side: '+',
            priority: 'C',
            mode: '~',
            slot: 0,
            gate: String::new(),
            tests: vec![],
        };
        let two = Reason {
            side: '-',
            slot: 1,
            ..one.clone()
        };
        let rs = [one, two];
        assert_eq!(choose(&rs, &[true, true], BASE, '~').0, 'X');
        assert_eq!(resolve(&rs, &[true, true], BASE, '~', "offset").0, 'C');
        assert_eq!(choose(&rs, &[false, true], BASE, '~').0, 'B');
        assert_eq!(choose(&rs, &[true, true], BASE, '!').0, 'X');
    }

    #[test]
    fn arithmetic_boundary() {
        let terms = |s: &str| {
            eval(
                &s.split_whitespace().map(String::from).collect::<Vec<_>>(),
                &BTreeMap::new(),
            )
        };
        assert_eq!(terms("0 0 >"), 0.);
        assert_eq!(terms("0.0001 0 >"), 1.);
        assert!((terms("2.46 ln") - 0.9001613499442714).abs() < 1e-12);
        assert!((terms("14.95 10.39 - 100 14.95 - / 3.46 *") - 4.56 * 3.46 / 85.05).abs() < 1e-12);
    }
    #[test]
    fn priority_and_history() {
        let left = Reason {
            side: '+',
            priority: 'C',
            mode: '!',
            slot: 0,
            gate: String::new(),
            tests: vec![],
        };
        let right = Reason {
            side: '-',
            priority: 'H',
            mode: '~',
            slot: 1,
            ..left.clone()
        };
        let group = [left.clone(), right];
        assert_eq!(choose(&group, &[true, true], BASE, '~').0, 'B');
        assert_eq!(choose(&group, &[true, true], "CHSWF", '~').0, 'D');
        assert_eq!(choose(&group, &[true, true], BASE, '!').0, 'D');
        assert_eq!(
            choose(&group, &[false, false], BASE, '~'),
            ('X', String::new())
        );
        let tie = [
            left.clone(),
            Reason {
                side: '-',
                slot: 1,
                ..left
            },
        ];
        assert_eq!(choose(&tie, &[true, true], BASE, '~').0, 'C');
        assert_eq!(resolve(&tie, &[true, true], BASE, '~', "defer").0, 'X');
    }
    #[test]
    fn future_coverage_is_not_historical_count() {
        let mut m = Model::default();
        m.add("transcription", "assume", 1., &[]);
        m.add("form", "assume", 1., &[]);
        for c in BASE.chars() {
            m.add(&format!("principle.{c}"), "assume", 1., &[]);
        }
        super::super::panel(&mut m);
        let b = Book::load(&mut m);
        for (name, val, expected) in [
            ("obs.citz0.grants", 0., 'B'),
            ("obs.citz0.grants", 1., 'B'),
            ("obs.cit0.scope", 0., 'X'),
        ] {
            b.apply(&mut m, &b.compute(&[(name, val)]));
            let on = m.mask("");
            if name == "obs.cit0.scope" {
                assert!(b.reasons[1].iter().all(|r| !on[r.slot]));
            }
            assert_eq!(choose(&b.reasons[1], &on, BASE, '~').0, expected);
        }
    }
}
