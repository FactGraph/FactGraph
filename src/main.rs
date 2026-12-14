use factgraph::graph::{Engine, Scenario};
use std::{
    env, fs,
    io::{self, Read},
    time::Instant,
};
use tiny_http::{Header, Request, Response, Server};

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
                        serde_json::from_slice(&body).map_err(|_| "invalid scenario")
                    }
                })
                .and_then(|s| engine.evaluate(s));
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
            for line in io::stdin().lines() {
                let s: Scenario = serde_json::from_str(&line.unwrap()).expect("scenario JSON");
                println!("{}", engine.evaluate(s).expect("valid scenario"))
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
