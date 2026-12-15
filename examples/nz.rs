//! Run from the repo root after study/prepare.py. See study/README.md.
#[path = "nz/arguments.rs"]
mod arguments;
use factgraph::support::Graph;
use std::{
    collections::{BTreeMap, BTreeSet},
    fmt::Write,
    fs,
};

#[derive(Default)]
struct Model {
    g: Graph,
    ids: BTreeMap<String, usize>,
    numbers: BTreeMap<String, f64>,
    assumptions: Vec<String>,
    sources: BTreeSet<String>,
    trace: String,
}
impl Model {
    fn add(&mut self, name: &str, kind: &str, x: f64, parents: &[String]) -> usize {
        assert!(x.is_finite());
        let j = self.ids.len();
        self.numbers.insert(name.to_owned(), x);
        assert!(
            self.ids.insert(name.into(), j).is_none(),
            "duplicate {name}"
        );
        if parents.is_empty() {
            if kind == "report" || kind == "raw" {
                // No independence declaration in this model. Credences are unused.
                self.g.observe(name, 1.).unwrap();
                if kind == "report" {
                    self.sources.insert(name.into());
                }
            } else {
                assert_eq!(kind, "assume");
                self.g.assume(name).unwrap();
                self.assumptions.push(name.into());
            }
        } else {
            self.g.claim(name).unwrap();
            self.g
                .support(
                    name,
                    &parents.iter().map(String::as_str).collect::<Vec<_>>(),
                )
                .unwrap();
        }
        writeln!(
            self.trace,
            "N\t{name}\t{kind}\t{x:.9}\t{}",
            parents.join(",")
        )
        .unwrap();
        j
    }
    fn source(&mut self, k: &str) -> String {
        if !self.ids.contains_key(k) {
            self.add(k, "report", 1., &[]);
        }
        k.into()
    }
    fn mask(&self, skip: &str) -> Vec<bool> {
        self.g
            .supported_mask(
                &self
                    .assumptions
                    .iter()
                    .filter(|k| *k != skip)
                    .map(String::as_str)
                    .collect::<Vec<_>>(),
            )
            .unwrap()
    }
}

// Compare two conditional laws for crossing a planning threshold.
// Both condition on the first observation. Beta(a,a) priors in each row.
fn predict(seq: &[bool], a: f64) -> [f64; 4] {
    assert!(seq.len() >= 2 && a > 0.);
    let mut counts = [[a; 2]; 3];
    let mut log = [0.; 2];
    for pair in seq.windows(2) {
        for (j, i) in [2, pair[0] as usize].into_iter().enumerate() {
            let row = &mut counts[i];
            let y = pair[1] as usize;
            log[j] += (row[y] / (row[0] + row[1])).ln();
            row[y] += 1.;
        }
    }
    let p = |i: usize| counts[i][1] / (counts[i][0] + counts[i][1]);
    let flat = p(2);
    let state = p(*seq.last().unwrap() as usize);
    let mass = factgraph::infer::normalize(&log).1[1];
    [flat, state, mass, (1. - mass) * flat + mass * state]
}

struct Exposure {
    name: String,
    cat: String,
    group: String,
    observed: f64,
    forecast: [f64; 3],
}
fn panel(m: &mut Model) -> Vec<Exposure> {
    let mut rows = vec![];
    m.source("hlpi0");
    m.source("weights0");
    m.add("fixedBasket", "assume", 1., &[]);
    m.add("exchangeableYears", "assume", 1., &[]);
    for l in fs::read_to_string("study/panel.tsv").unwrap().lines() {
        let r = l.split_whitespace().collect::<Vec<_>>();
        assert_eq!(r.len(), 16);
        let v = r[2..]
            .iter()
            .map(|s| s.parse::<f64>().unwrap())
            .collect::<Vec<_>>();
        let (weight, weekly, income, ix) = (v[0], v[1], v[2], &v[3..]);
        assert!(weekly >= 0. && income > 0. && weight >= 0. && ix.iter().all(|&x| x > 0.));
        let name = format!("p.{}.{}", r[0], r[1]);
        let key = |s: &str| format!("{name}.{s}");
        let seq = ix
            .windows(2)
            .map(|x| x[1] * 100. > 103. * x[0])
            .collect::<Vec<_>>();
        let train = predict(&seq[..9], 1.);
        let update = [0.5, 1., 2.].map(|a| predict(&seq, a)[3]);
        let diff = weekly * 52. * (ix[10] - ix[9]) / ix[8];
        let hit = if seq[9] { 1. } else { 0. };
        m.add(&key("series"), "raw", ix[10], &[]);
        m.add(&key("basket"), "raw", weekly, &[]);
        let mut node = |s: &str, x: f64, parents: &[&str]| {
            let deps = parents
                .iter()
                .map(|p| {
                    if let Some(id) = p.strip_prefix('@') {
                        id.into()
                    } else {
                        key(p)
                    }
                })
                .collect::<Vec<_>>();
            m.add(&key(s), "estimate", x, &deps);
        };
        node(
            "inflation",
            100. * (ix[10] / ix[9] - 1.),
            &["series", "@hlpi0"],
        );
        node(
            "cost",
            diff,
            &["inflation", "basket", "@weights0", "@fixedBasket"],
        );
        node("incomePoints", 100. * diff / income, &["cost"]);
        node(
            "fivePointStress",
            weekly * 52. * ix[10] / ix[8] * 0.05,
            &["cost", "basket"],
        );
        node(
            "flat",
            train[0],
            &["series", "@hlpi0", "@exchangeableYears"],
        );
        node(
            "markov",
            train[1],
            &["series", "@hlpi0", "@exchangeableYears"],
        );
        node("stateWeight", train[2], &["flat", "markov"]);
        node("forecast", train[3], &["stateWeight", "flat", "markov"]);
        node(
            "brierAdvantage",
            (hit - train[0]).powi(2) - (hit - train[3]).powi(2),
            &["forecast", "inflation", "flat"],
        );
        node("next", update[1], &["forecast", "inflation"]);
        // Expected exposure under a two-point shock size assumption, not expected inflation.
        node(
            "stressDollars",
            update[1] * weekly * 52. * ix[10] / ix[8] * 0.05,
            &["next", "fivePointStress"],
        );
        rows.push(Exposure {
            name,
            cat: r[1].into(),
            group: r[0].into(),
            observed: 100. * diff / income,
            forecast: update.map(|p| p * weekly * 52. * ix[10] / ix[8] * 5. / income),
        });
    }
    assert_eq!(rows.len(), 169);
    rows
}
#[derive(Clone)]
struct Route {
    values: [f64; 3],
    indices: [usize; 3],
}
struct Case {
    id: usize,
    metric: f64,
    agree: bool,
    open: bool,
    links: Vec<String>,
    paths: Vec<Route>,
    price: Option<(usize, [f64; 3])>,
}
fn calculate(op: &str, x: f64, y: f64) -> f64 {
    let z = match op {
        "pct" => 100. * (x / y - 1.),
        "ratio" => x / y,
        "mul" => x * y,
        "sub" => x - y,
        _ => panic!("unknown op"),
    };
    assert!(z.is_finite());
    z
}
fn load_case(m: &mut Model, rows: &[Exposure], line: &str) -> Case {
    let t = line.split_whitespace().collect::<Vec<_>>();
    assert_eq!(t.len(), 35);
    let id = t[0].parse().unwrap();
    let key = |s: &str| format!("q{id}.{s}");
    let mut facts = vec![];
    for (j, src) in t[3].split(',').enumerate() {
        let rec = m.source(src);
        let k = key(&format!("reading{j}"));
        m.add(&k, "reading", 1., &[rec, "transcription".into()]);
        facts.push(k);
    }
    let refs = |s: &str| {
        s.trim_end_matches('*')
            .bytes()
            .map(|c| facts[(c - b'a') as usize].clone())
            .collect::<Vec<_>>()
    };
    let metric = calculate(t[6], t[7].parse().unwrap(), t[8].parse().unwrap());
    let cut = t[10].parse().unwrap();
    let pass = match t[9] {
        ">" => metric > cut,
        "<" => metric < cut,
        _ => panic!(),
    };
    m.add(&key("metric"), "calculation", metric, &refs(t[5]));
    m.add(
        &key("contrast"),
        "inference",
        pass as i32 as f64,
        &[key("metric")],
    );
    let links = t[4].split(',').map(String::from).collect::<Vec<_>>();
    let mut paths = vec![];
    for (j, chunk) in t[11..].chunks_exact(4).enumerate() {
        let mut parents = refs(chunk[0]);
        if chunk[0].ends_with('*') {
            parents.push(key("contrast"));
            if !pass {
                if !m.ids.contains_key("contradicted") {
                    m.add("contradicted", "assume", 0., &[]);
                    m.assumptions.pop();
                }
                parents.push("contradicted".into());
            }
        }
        let mech = key(&format!("bridge{j}"));
        m.add(&mech, "assume", 1., &[]);
        parents.push(mech);
        parents.push(format!("value{j}"));
        if j == 4 {
            parents.push("scarcity".into());
        }
        let values = std::array::from_fn(|k| chunk[k + 1].parse::<f64>().unwrap());
        let indices = std::array::from_fn(|k| {
            assert!(values[k].abs() <= 2.);
            m.add(
                &key(&format!("{}{}", ["near", "later", "rival"][k], j)),
                "forecast",
                values[k],
                &parents,
            )
        });
        paths.push(Route { values, indices });
    }
    let price = if matches!(t[2], "?" | "-") {
        None
    } else {
        let mut deps = vec![];
        let mut pressure = [0.; 3];
        for group in ["benef", "disq1", "maori"] {
            let mut z = [0.; 3];
            for cat in t[2].split(',') {
                let row = rows
                    .iter()
                    .find(|r| r.cat == cat && r.group == group)
                    .unwrap();
                for (i, x) in z.iter_mut().enumerate() {
                    *x += row.observed.max(0.) + row.forecast[i];
                }
                deps.extend([
                    format!("{}.incomePoints", row.name),
                    format!("{}.stressDollars", row.name),
                ]);
            }
            for (p, x) in pressure.iter_mut().zip(z) {
                *p = f64::max(*p, x);
            }
        }
        Some((
            m.add(&key("pressure"), "exposure", pressure[1], &deps),
            pressure,
        ))
    };
    Case {
        id,
        metric,
        agree: t[1] == "agree",
        open: t[2] == "?",
        links,
        paths,
        price,
    }
}
const WEIGHTS: [f64; 6] = [3., 3., 2., 2., 2., 1.];
fn grade(s: f64, agree: bool) -> char {
    if s.abs() < 2. {
        'C'
    } else if agree && s.abs() >= 12. {
        if s > 0. { 'E' } else { 'A' }
    } else if s > 0. {
        'D'
    } else {
        'B'
    }
}
fn decide(c: &Case, on: &[bool], scenario: &str) -> (char, f64, f64, f64) {
    let mut w = match scenario {
        "equal" => [2.; 6],
        "rights" => [2., 6., 2., 1., 1., 1.],
        "outcomes" => [6., 1., 2., 2., 1., 1.],
        "tight" => [2., 2., 1., 1., 5., 2.],
        "priority" => [2., 2., 5., 2., 1., 1.],
        _ => WEIGHTS,
    };
    let mut pressure = 0.;
    if let Some((i, p)) = c.price {
        if on[i] && scenario != "noPrice" {
            pressure = p[match scenario {
                "jeffreys" => 0,
                "shrink" => 2,
                _ => 1,
            }];
            if pressure >= 0.5 {
                w[2] += 1.;
            }
        }
    }
    let mut s = 0.;
    let mut radius = 0.;
    let mut mix = match scenario {
        "rival" => 1.,
        "quarter" => 0.25,
        "half" => 0.5,
        _ => 0.,
    };
    if let Some(link) = scenario.strip_prefix("shock.") {
        if c.links.iter().any(|l| l == link) {
            mix = 1.;
        }
    }
    let later = match scenario {
        "now" => 0.,
        "future" => 1.,
        _ => 0.5,
    };
    for (j, path) in c.paths.iter().enumerate() {
        let [x, y, z] = path.values;
        let alpha = if scenario == format!("swap{j}") {
            1.
        } else {
            mix
        };
        if path.indices.iter().all(|&i| on[i]) {
            s += w[j] * ((1. - alpha) * (x * (1. - later) + y * later) + alpha * z);
        } else {
            radius += 2. * w[j];
        }
    }
    let low = grade(s - radius, c.agree);
    let high = grade(s + radius, c.agree);
    let answer = if c.open && !matches!(scenario, "grantProxy" | "rival") {
        'X'
    } else if low == high {
        low
    } else {
        'X'
    };
    (answer, s, radius, pressure)
}
fn emit(cases: &[Case], on: &[bool], scenario: &str, out: &mut String) {
    for c in cases {
        let (a, s, r, p) = decide(c, on, scenario);
        writeln!(
            out,
            "D\t{scenario}\t{}\t{a}\t{s:.5}\t{r:.5}\t{p:.8}\t{:.8}",
            c.id, c.metric
        )
        .unwrap();
    }
}
fn main() {
    let mut m = Model::default();
    let rows = panel(&mut m);
    for (j, x) in WEIGHTS.iter().enumerate() {
        m.add(&format!("value{j}"), "assume", *x, &[]);
    }
    m.add("transcription", "assume", 1., &[]);
    m.source("budget0");
    m.source("gdp0");
    m.add("tradeoffs", "assume", 1., &[]);
    m.add(
        "scarcity",
        "inference",
        1.,
        &["budget0".into(), "gdp0".into(), "tradeoffs".into()],
    );
    let input = fs::read_to_string("study/rules").unwrap();
    let cases = input
        .lines()
        .map(|l| load_case(&mut m, &rows, l))
        .collect::<Vec<_>>();
    assert_eq!(cases.len(), 30);
    for (i, c) in cases.iter().enumerate() {
        assert_eq!(i, c.id);
    }
    let on = m.mask("");
    assert_eq!(on.len(), m.ids.len());
    let mut out = String::new();
    for scenario in [
        "base",
        "equal",
        "rights",
        "outcomes",
        "tight",
        "priority",
        "now",
        "future",
        "rival",
        "quarter",
        "half",
        "grantProxy",
        "noPrice",
        "jeffreys",
        "shrink",
        "swap0",
        "swap1",
        "swap2",
        "swap3",
        "swap4",
        "swap5",
    ] {
        emit(&cases, &on, scenario, &mut out);
    }
    for link in cases.iter().flat_map(|c| &c.links).collect::<BTreeSet<_>>() {
        emit(&cases, &on, &format!("shock.{link}"), &mut out);
    }
    for src in &m.sources {
        m.g.retract(src).unwrap();
        emit(&cases, &m.mask(""), &format!("drop.{src}"), &mut out);
        m.g.restore(src).unwrap();
    }
    assert_eq!(m.mask(""), on);
    for name in &m.assumptions {
        emit(&cases, &m.mask(name), &format!("without.{name}"), &mut out);
    }
    // Related releases must be withdrawable as a family.
    for (tag, ids) in [
        ("health", vec!["healthdata0", "soda0", "smoke0"]),
        ("migration", vec!["mig0", "mig2"]),
        ("tuition", vec!["uni0", "nzc0"]),
        ("justice", vec!["yso0", "yso1"]),
        ("local", vec!["rcap0", "localt0"]),
    ] {
        for k in &ids {
            m.g.retract(k).unwrap();
        }
        emit(&cases, &m.mask(""), &format!("family.{tag}"), &mut out);
        for k in &ids {
            m.g.restore(k).unwrap();
        }
    }
    assert_eq!(m.mask(""), on);
    arguments::study(&mut m, &cases, &mut out);
    println!("{}{}", m.trace, out);
}
#[cfg(test)]
mod tests {
    use super::*;
    #[test]
    fn conditional_beta() {
        let p = predict(&[true, true, true], 1.);
        assert_eq!(p, [0.75, 0.75, 0.5, 0.75]);
        let q = predict(&[true, false, true], 1.);
        assert!((q[2] - 0.6).abs() < 1e-9);
        assert!((q[3] - 0.4).abs() < 1e-9);
    }
    #[test]
    fn scales() {
        assert_eq!(grade(-12., true), 'A');
        assert_eq!(grade(12., false), 'D');
        assert_eq!(grade(-1.99, true), 'C');
        assert_eq!(grade(2., false), 'D');
    }
    #[test]
    #[should_panic]
    fn invalid_denominator() {
        calculate("ratio", 0., 0.);
    }
}
