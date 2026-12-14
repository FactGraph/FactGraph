// Symbolic replay of a fixed fictional table. Only leaves and labels.
use factgraph::support::Graph;

fn main() -> Result<(), String> {
    let mut g = Graph::new();
    let omit = std::env::args().skip(1).collect::<Vec<_>>();
    // K08 and K09 are downstream of K02. K04 supplies an additional
    // profile for West. K07 already includes the same category.
    for k in ["K01", "K02", "K03", "K04", "K05", "K06", "K07"] {
        g.observe(k, 1.)?;
    }
    let mut view = vec![];
    for a in ["W_band_dry", "W_band_humid"] {
        g.assume(a)?;
        if !omit.iter().any(|k| k == a) {
            view.push(a);
        }
    }
    for k in &omit {
        match k.as_str() {
            "W_band_dry" | "W_band_humid" | "K08" | "K09" => {}
            _ => g.retract(k)?,
        }
    }
    for (c, t) in [
        ("release_controls", "check_saline_lot"),
        ("deploy_East", "validate_East"),
        ("deploy_Central", "validate_Central"),
        ("deploy_West", "validate_West"),
    ] {
        g.claim(c)?;
        g.task(t)?;
        g.support(t, &[c])?;
    }
    g.support("release_controls", &["K01"])?;
    for (c, req, direct, other) in [
        ("deploy_East", "K05", "K02", "K03"),
        ("deploy_Central", "K06", "K03", "K02"),
    ] {
        g.support(c, &[req, direct])?;
        g.support(c, &[req, other, "W_band_dry"])?;
    }
    for source in ["K02", "K03"] {
        g.support("deploy_West", &["K07", source, "W_band_humid"])?;
    }
    for c in g.snapshot(&view)?.claims {
        println!("{} {:?} {:?}", c.name, c.status, c.support);
    }
    Ok(())
}
