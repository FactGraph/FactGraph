use factgraph::support::Graph;

fn main() -> Result<(), String> {
    let mut g = Graph::new();
    let mut sample = Vec::new();
    let mut batch = Vec::new();
    // Only the original certificate and direct checks qualify under the brief.
    for row in include_str!("../../../inputs/1/records.csv")
        .lines()
        .skip(1)
    {
        let r: Vec<_> = row.splitn(7, ',').collect();
        let (id, place, kind, value, unit) = (r[0], r[1], r[2], r[3], r[4]);
        let passes = match (kind, unit) {
            ("bolt_torque", "Nm") if place == "FB1" => value.parse::<i64>().unwrap() >= 80,
            ("tidal_submersion", "status") if place == "FB1" => value == "not_submerged",
            ("core_drill" | "ultrasonic_core", "mm") => {
                let ok = value.parse::<i64>().unwrap() >= 140;
                if ok {
                    sample.push((place, id));
                }
                ok
            }
            ("batch_certificate", "lot_id") if value == "Batch-K-2019" && id == "S01" => {
                batch = place.split(';').collect();
                true
            }
            ("bulletin_quote" | "memo_quote" | "newsletter_quote" | "diver_visual", _) => continue,
            _ => return Err(row.into()),
        };
        g.observe(id, 1.0)?;
        if !passes {
            g.retract(id)?;
        }
    }
    g.assume("W_batch")?;
    let mut grant = true;
    for arg in std::env::args().skip(1) {
        if arg == "W_batch" {
            grant = false;
        } else {
            g.retract(&arg)?;
        }
    }
    g.claim("approve_footbridge")?;
    g.support("approve_footbridge", &["R01", "R08"])?;
    g.task("inspect_FB1")?;
    g.support("inspect_FB1", &["approve_footbridge"])?;
    for pier in ["P1", "P2", "P3", "P4"] {
        let gate = format!("clear_{pier}");
        let task = format!("inspect_{pier}");
        g.claim(&gate)?;
        for &(source, id) in &sample {
            if source == pier {
                g.support(&gate, &[id])?;
            } else if batch.contains(&pier) && batch.contains(&source) {
                g.support(&gate, &[id, "S01", "W_batch"])?;
            }
        }
        g.task(&task)?;
        g.support(&task, &[&gate])?;
    }
    let view: &[&str] = if grant { &["W_batch"] } else { &[] };
    for row in g.snapshot(view)?.claims {
        println!("{} {:?} {:?}", row.name, row.status, row.support);
    }
    Ok(())
}
