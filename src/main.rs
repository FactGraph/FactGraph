use factgraph::graph::{Edition, Engine, Scenario};
use std::{
    env, fs,
    io::{self, Read},
    time::Instant,
};
use tiny_http::{Header, Request, Response, Server};

/// Existing scenario lines always mean the original Pantheon+ release.
/// A replay must specify both its edition and its scenario.
#[derive(serde::Deserialize)]
#[serde(untagged, deny_unknown_fields)]
enum Input {
    Replay {
        edition: Edition,
        scenario: Scenario,
    },
    Original(Scenario),
}

fn run(engine: &mut Engine, bytes: &[u8]) -> Result<serde_json::Value, &'static str> {
    match serde_json::from_slice::<Input>(bytes).map_err(|_| "invalid scenario")? {
        Input::Original(s) => engine.evaluate(s),
        Input::Replay { edition, scenario } => engine.replay(edition, scenario),
    }
}

fn reply(req: Request, status: u16, kind: &str, body: Vec<u8>) {
    let mut res = Response::from_data(body).with_status_code(status);
    for (k, v) in [
        ("Content-Type", kind),
        ("Cache-Control", "no-store"),
        ("X-Content-Type-Options", "nosniff"),
        (
            "Content-Security-Policy",
            "default-src 'self'; style-src 'self' 'unsafe-inline'; object-src 'none'; base-uri 'none'; frame-ancestors 'none'",
        ),
    ] {
        res.add_header(Header::from_bytes(k, v).unwrap());
    }
    let _ = req.respond(res);
}

fn serve(mut engine: Engine) {
    let address = "127.0.0.1:48318";
    let server = Server::http(address).expect("listen");
    let catalog = serde_json::to_vec(&engine.catalog).unwrap();
    eprintln!("http://{address}/");
    for mut req in server.incoming_requests() {
        const TEXT: &str = "text/plain; charset=utf-8";
        const JSON: &str = "application/json";
        if !req
            .headers()
            .iter()
            .any(|h| h.field.equiv("Host") && h.value.as_str() == address)
        {
            reply(req, 403, TEXT, vec![]);
            continue;
        }
        let path = req.url().split('?').next().unwrap().to_owned();
        if path == "/api/run" && req.method().as_str() == "POST" {
            let mut body = vec![];
            let result = req
                .as_reader()
                .take(65537)
                .read_to_end(&mut body)
                .map_err(|_| "bad request")
                .and_then(|_| {
                    if body.len() > 65536 {
                        Err("too large")
                    } else {
                        run(&mut engine, &body)
                    }
                });
            match result {
                Ok(v) => reply(req, 200, JSON, serde_json::to_vec(&v).unwrap()),
                Err(e) => reply(req, 400, TEXT, e.as_bytes().to_vec()),
            }
            continue;
        }
        if req.method().as_str() != "GET" {
            reply(req, 405, TEXT, vec![]);
            continue;
        }
        if path == "/api/catalog" {
            reply(req, 200, JSON, catalog.clone());
            continue;
        }
        let (file, mime) = match path.as_str() {
            "/" => ("web/index.html", "text/html; charset=utf-8"),
            "/app.js" => ("web/app.js", "text/javascript"),
            "/map.js" => ("web/map.js", "text/javascript"),
            "/style.css" => ("web/style.css", "text/css"),
            "/proof" => ("proof/Twin.lean", TEXT),
            "/favicon.ico" => {
                reply(req, 204, TEXT, vec![]);
                continue;
            }
            _ => {
                reply(req, 404, TEXT, vec![]);
                continue;
            }
        };
        match fs::read(file) {
            Ok(b) => reply(req, 200, mime, b),
            Err(_) => reply(req, 404, TEXT, vec![]),
        }
    }
}
fn main() {
    let t = Instant::now();
    let mut engine = Engine::new();
    eprintln!("Loaded in {:.2?}", t.elapsed());
    match env::args().nth(1).as_deref() {
        Some("serve") => serve(engine),
        Some("batch") => {
            for (index, line) in io::stdin().lines().enumerate() {
                let response = line
                    .map_err(|e| e.to_string())
                    .and_then(|s| run(&mut engine, s.as_bytes()).map_err(String::from));
                match response {
                    Ok(value) => println!("{value}"),
                    Err(error) => {
                        eprintln!("Line {} failed. {error}", index + 1);
                        std::process::exit(1);
                    }
                }
            }
        }
        _ => {
            for (fraction, width, mask, omit) in [
                (0, 0, 0, vec![]),
                (100, 0, 0, vec![]),
                (100, 0, 127, vec![]),
                (100, 0, 127, vec![14]),
                (100, 0, 127, vec![14]),
                (100, 25, 0, vec![]),
            ] {
                let v = engine
                    .evaluate(Scenario {
                        fraction,
                        width,
                        mask,
                        omit,
                        split: false,
                    })
                    .unwrap();
                let o = &v["out"];
                eprintln!(
                    "{} → Ωm {:.5} ± {:.5}, log10 BF {:.5}, {:.2}ms {}",
                    v["scenario"],
                    o["joint"]["mean"].as_f64().unwrap(),
                    o["joint"]["sd"].as_f64().unwrap(),
                    o["log_bf"].as_f64().unwrap(),
                    v["ms"].as_f64().unwrap(),
                    v["calls"]
                );
                if mask == 127 && v["scenario"]["omit"].as_array().unwrap().is_empty() {
                    eprintln!(
                        "gain {}\nShapley {}\nswitches {}",
                        v["gain"], o["partial"], o["switches"]
                    );
                }
            }
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn edition_requests_are_explicit() {
        let original = r#"{"fraction":100,"width":0,"mask":0,"omit":[]}"#;
        let parse = |s: &str| serde_json::from_str::<Input>(s);
        assert!(matches!(parse(original), Ok(Input::Original(_))));
        for edition in ["original", "hoyt"] {
            let line = format!(r#"{{"edition":"{edition}","scenario":{original}}}"#);
            assert!(matches!(parse(&line), Ok(Input::Replay { .. })));
            assert!(parse(&line.replace(edition, "unknown")).is_err());
            assert!(parse(&line.replace("scenario", "old")).is_err());
            assert!(parse(&line.replace("scenario\":", "scenario\":0,\"unexpected\":")).is_err());
            assert!(
                parse(&line.replace("edition\":", "edition\":\"original\",\"extra\":")).is_err()
            );
        }
        assert!(parse(&original.replace("omit\":", "edition\":\"hoyt\",\"omit\":")).is_err());
    }
}
