use factgraph::support::Graph;

// Source fields are tenths of a degree. Keep both ends exact.
fn tenths(s: &str) -> i64 {
    let (a, b) = s.split_once('.').unwrap();
    assert_eq!(b.len(), 1);
    a.parse::<i64>().unwrap() * 10 + b.parse::<i64>().unwrap()
}

fn main() -> Result<(), String> {
    let mut g = Graph::new();
    let summary = include_str!("../../../inputs/2/summary.csv");
    let raw = include_str!("../../../inputs/2/raw_logs.csv");
    let mut means = vec![];
    for (site, limit, pass, jobs) in [
        (
            "North",
            100,
            "ship_seedlings",
            &["inspect_north_sensors"][..],
        ),
        (
            "South",
            120,
            "check_south_mean",
            &["inspect_south_thermostat", "calibrate_SB"][..],
        ),
    ] {
        let mut ids = vec![];
        let (mut total, mut err) = (0, 0);
        for line in raw.lines().skip(1) {
            let r: Vec<_> = line.split(',').collect();
            if r[1] != site {
                continue;
            }
            let x = tenths(r[4]);
            let e = match r[5] {
                "yes" => 0,
                "no" => tenths(r[6]),
                _ => return Err(line.to_string()),
            };
            println!(
                "{} {} {} [{}..{}] tenths, heater {}",
                r[0],
                r[2],
                r[3],
                x - e,
                x + e,
                r[7]
            );
            total += x;
            err += e;
            g.observe(r[0], 1.)?;
            ids.push(r[0]);
        }
        assert_eq!(ids.len(), 5);
        let s: Vec<_> = summary
            .lines()
            .skip(1)
            .find(|l| l.split(',').next() == Some(site))
            .unwrap()
            .split(',')
            .collect();
        assert_eq!(s[1], "5");
        assert_eq!(tenths(s[2]) * 5, total);
        assert_eq!(tenths(s[3]) * 5, total - err);
        println!("{site} mean [{}/50..{}/50] C", total - err, total + err);
        let no = format!("fails {pass}");
        let rule = format!("{site} five-hour mean >= {limit}/10 C");
        g.assume(&rule)?;
        means.push(rule);
        g.claim(pass)?;
        g.claim(&no)?;
        g.oppose(&format!("disputed {pass}"), pass, &no)?;
        ids.push(means.last().unwrap().as_str());
        if total - err >= 5 * limit {
            g.support(pass, &ids)?;
        }
        if total + err < 5 * limit {
            g.support(&no, &ids)?;
        }
        for &job in jobs {
            g.task(job)?;
            g.support(job, &[pass])?;
            g.support(job, &[&no])?;
        }
    }
    for id in std::env::args().skip(1) {
        g.retract(&id)?;
    }
    let view = means.iter().map(String::as_str).collect::<Vec<_>>();
    for c in g.snapshot(&view)?.claims {
        println!("{} {:?} {:?}", c.name, c.status, c.support);
    }
    Ok(())
}
