//! The build UI's HTTP side (contract: docs/ui.md). The daemon hands over connections whose
//! first line looks like an HTTP request line; everything else is its JSON-lines protocol.
//!
//! Minimal HTTP/1.1: one request per connection, `Content-Length` bodies only, every reply
//! sent with `Connection: close`. Security: the `Host` header must be `127.0.0.1:<port>` or
//! `localhost:<port>` (DNS rebinding), `/api/*` needs `X-Poe-Token`, the page itself is only
//! served at `/ui?t=<token>`, and no CORS headers are ever sent.
//!
//! Every reply body is `{ "ok": true, "result": ... }` or `{ "ok": false, "error": "..." }`.
//! Status codes: 200 for both success and command-level failures (bridge errors, bad args,
//! unknown cmd); 400 malformed HTTP/JSON, 403 bad host/token, 404 unknown path, 405 wrong
//! method, 411/413 body problems.

use anyhow::{Result, anyhow, bail};
use serde_json::{Value, json};
use std::collections::HashMap;
use std::io::{BufRead, Read, Write};
use std::net::TcpStream;

use crate::changelog::UI_COMMANDS;
use crate::daemon::{Daemon, is_internal, token_eq, valid_session};

/// The front end, embedded at build time.
pub const APP_HTML: &str = include_str!("../ui/app.html");
/// Literal the server replaces with the boot object.
pub const BOOT_PLACEHOLDER: &str = "/*POE_UI_BOOT*/null";

const MAX_HEADER_LINE: u64 = 16 << 10;
const MAX_HEADERS: usize = 100;
const MAX_BODY: usize = 64 << 20;

#[derive(Debug)]
pub struct Request {
    pub method: String,
    pub path: String,
    pub query: HashMap<String, String>,
    /// Header names lower-cased.
    pub headers: Vec<(String, String)>,
    pub body: Vec<u8>,
}

impl Request {
    pub fn header(&self, name: &str) -> Option<&str> {
        let name = name.to_ascii_lowercase();
        self.headers.iter().find(|(k, _)| *k == name).map(|(_, v)| v.as_str())
    }
}

/// An HTTP-level failure: status code + message.
#[derive(Debug, PartialEq)]
pub struct HttpError(pub u16, pub String);

fn err(status: u16, msg: impl Into<String>) -> HttpError {
    HttpError(status, msg.into())
}

/// "GET /x HTTP/1.1" style: an upper-case method token, a space, and an HTTP version at the end.
pub fn looks_like_http(first_line: &str) -> bool {
    let line = first_line.trim_end();
    let Some((method, rest)) = line.split_once(' ') else { return false };
    !method.is_empty() && method.len() <= 10 && method.bytes().all(|b| b.is_ascii_uppercase()) && rest.contains(" HTTP/1.")
}

fn parse_query(q: &str) -> HashMap<String, String> {
    q.split('&')
        .filter(|kv| !kv.is_empty())
        .map(|kv| {
            let (k, v) = kv.split_once('=').unwrap_or((kv, ""));
            let dec = |s: &str| urlencoding::decode(&s.replace('+', " ")).map(|c| c.into_owned()).unwrap_or_default();
            (dec(k), dec(v))
        })
        .collect()
}

/// Parse the rest of a request (headers + body) after `first_line` was read from `reader`.
pub fn parse_request(first_line: &str, reader: &mut impl BufRead) -> Result<Request, HttpError> {
    let mut parts = first_line.trim_end().split(' ');
    let (Some(method), Some(target), Some(version)) = (parts.next(), parts.next(), parts.next()) else {
        return Err(err(400, "malformed request line"));
    };
    if !version.starts_with("HTTP/1.") || parts.next().is_some() {
        return Err(err(400, "malformed request line"));
    }
    let (path, query) = target.split_once('?').unwrap_or((target, ""));
    let mut headers = Vec::new();
    loop {
        let mut line = String::new();
        let n = reader.by_ref().take(MAX_HEADER_LINE).read_line(&mut line).map_err(|e| err(400, format!("reading headers: {e}")))?;
        if n == 0 {
            return Err(err(400, "connection closed before end of headers"));
        }
        if !line.ends_with('\n') {
            return Err(err(431, "header line too long"));
        }
        let line = line.trim_end_matches(['\r', '\n']);
        if line.is_empty() {
            break;
        }
        let (k, v) = line.split_once(':').ok_or_else(|| err(400, "malformed header"))?;
        headers.push((k.trim().to_ascii_lowercase(), v.trim().to_string()));
        if headers.len() > MAX_HEADERS {
            return Err(err(431, "too many headers"));
        }
    }
    let mut req = Request { method: method.to_string(), path: path.to_string(), query: parse_query(query), headers, body: Vec::new() };
    if req.header("transfer-encoding").is_some() {
        return Err(err(411, "chunked bodies are not supported; send Content-Length"));
    }
    if let Some(len) = req.header("content-length") {
        let len: usize = len.parse().map_err(|_| err(400, "bad Content-Length"))?;
        if len > MAX_BODY {
            return Err(err(413, "body too large"));
        }
        let mut body = vec![0u8; len];
        reader.read_exact(&mut body).map_err(|e| err(400, format!("reading body: {e}")))?;
        req.body = body;
    }
    Ok(req)
}

/// DNS-rebinding guard: only our own loopback origin, with the exact port.
pub fn host_ok(host: Option<&str>, port: u16) -> bool {
    let Some(h) = host else { return false };
    let h = h.trim().to_ascii_lowercase();
    h == format!("127.0.0.1:{port}") || h == format!("localhost:{port}")
}

/// Serialise the boot object so it is safe inside an inline `<script>`: `</` → `<\/`, `<!--`
/// → `<!--` (would otherwise change how the HTML parser ends the script), and the JS
/// line terminators U+2028/U+2029 escaped. The result is still valid JSON.
pub fn boot_json(boot: &Value) -> String {
    serde_json::to_string(boot)
        .unwrap_or_else(|_| "null".into())
        .replace("</", "<\\/")
        .replace("<!--", "\\u003c!--")
        .replace('\u{2028}', "\\u2028")
        .replace('\u{2029}', "\\u2029")
}

/// Put the boot object into the page. Fails if the placeholder is missing.
pub fn inject_boot(html: &str, boot: &Value) -> Result<String> {
    if !html.contains(BOOT_PLACEHOLDER) {
        bail!("app.html has no {BOOT_PLACEHOLDER} placeholder");
    }
    Ok(html.replacen(BOOT_PLACEHOLDER, &boot_json(boot), 1))
}

fn reason(status: u16) -> &'static str {
    match status {
        200 => "OK",
        400 => "Bad Request",
        403 => "Forbidden",
        404 => "Not Found",
        405 => "Method Not Allowed",
        411 => "Length Required",
        413 => "Payload Too Large",
        431 => "Request Header Fields Too Large",
        _ => "Error",
    }
}

fn write_response(mut stream: TcpStream, status: u16, content_type: &str, body: &[u8], extra: &[(&str, &str)]) -> Result<()> {
    let mut head = format!(
        "HTTP/1.1 {status} {}\r\nContent-Type: {content_type}\r\nContent-Length: {}\r\nConnection: close\r\n\
         Cache-Control: no-store\r\nX-Content-Type-Options: nosniff\r\nReferrer-Policy: no-referrer\r\n",
        reason(status),
        body.len()
    );
    for (k, v) in extra {
        head.push_str(&format!("{k}: {v}\r\n"));
    }
    head.push_str("\r\n");
    stream.write_all(head.as_bytes())?;
    stream.write_all(body)?;
    stream.flush()?;
    let _ = stream.shutdown(std::net::Shutdown::Write);
    Ok(())
}

const JSON_TYPE: &str = "application/json; charset=utf-8";

fn error_body(msg: &str) -> Vec<u8> {
    json!({ "ok": false, "error": msg }).to_string().into_bytes()
}

/// A routed reply.
enum Reply {
    Json(Value),
    /// Already-serialised `result` (the cached tree).
    RawResult(std::sync::Arc<String>),
    Html(String),
}

pub fn handle(first_line: &str, reader: &mut impl BufRead, stream: TcpStream, daemon: &Daemon) -> Result<()> {
    let req = match parse_request(first_line, reader) {
        Ok(r) => r,
        Err(HttpError(status, msg)) => return write_response(stream, status, JSON_TYPE, &error_body(&msg), &[]),
    };
    match route(&req, daemon) {
        Ok(Reply::Json(v)) => write_response(stream, 200, JSON_TYPE, json!({ "ok": true, "result": v }).to_string().as_bytes(), &[]),
        Ok(Reply::RawResult(s)) => {
            let body = format!("{{\"ok\":true,\"result\":{s}}}");
            write_response(stream, 200, JSON_TYPE, body.as_bytes(), &[])
        }
        Ok(Reply::Html(html)) => write_response(
            stream,
            200,
            "text/html; charset=utf-8",
            html.as_bytes(),
            &[("X-Frame-Options", "DENY"), ("Content-Security-Policy", "frame-ancestors 'none'")],
        ),
        Err(Routed::Http(HttpError(status, msg))) => write_response(stream, status, JSON_TYPE, &error_body(&msg), &[]),
        Err(Routed::App(e)) => write_response(stream, 200, JSON_TYPE, &error_body(&format!("{e:#}")), &[]),
    }
}

/// Routing failures: HTTP-level (status code) vs. application-level (200 + ok:false).
enum Routed {
    Http(HttpError),
    App(anyhow::Error),
}

impl From<anyhow::Error> for Routed {
    fn from(e: anyhow::Error) -> Self {
        Routed::App(e)
    }
}

fn http(status: u16, msg: &str) -> Routed {
    Routed::Http(err(status, msg))
}

fn body_json(req: &Request) -> Result<Value, Routed> {
    if req.body.is_empty() {
        return Ok(json!({}));
    }
    let v: Value = serde_json::from_slice(&req.body).map_err(|e| http(400, &format!("body is not JSON: {e}")))?;
    if !v.is_object() {
        return Err(http(400, "body must be a JSON object"));
    }
    Ok(v)
}

fn route(req: &Request, d: &Daemon) -> Result<Reply, Routed> {
    if !host_ok(req.header("host"), d.port) {
        return Err(http(403, "bad Host header"));
    }
    let session = req.query.get("session").map(String::as_str).unwrap_or("default").to_string();
    if !valid_session(&session) {
        return Err(http(400, "invalid session name"));
    }

    if req.path == "/ui" {
        if req.method != "GET" {
            return Err(http(405, "use GET"));
        }
        if !req.query.get("t").is_some_and(|t| token_eq(t, &d.token)) {
            return Err(http(403, "missing or bad token; open the URL printed by `poe-agent ui`"));
        }
        let sessions: Vec<String> = {
            let st = d.state();
            let mut v: Vec<String> = st.sessions.keys().filter(|k| !is_internal(k)).cloned().collect();
            v.sort();
            v
        };
        let boot = json!({ "mode": "live", "session": session, "token": d.token, "sessions": sessions });
        return Ok(Reply::Html(inject_boot(APP_HTML, &boot)?));
    }

    let Some(endpoint) = req.path.strip_prefix("/api/") else {
        return Err(http(404, "not found"));
    };
    if !req.header("x-poe-token").is_some_and(|t| token_eq(t, &d.token)) {
        return Err(http(403, "missing or bad X-Poe-Token"));
    }
    let get = req.method == "GET";
    let post = req.method == "POST";
    let s = session.as_str();
    let wrong_method = |want: &str| http(405, &format!("use {want}"));

    match endpoint {
        "sessions" | "view" | "tree" | "config" | "audit" | "validate" | "export" | "changes" | "findings" if !get => {
            Err(wrong_method("GET"))
        }
        "cmd" | "undo" | "note" | "load" if !post => Err(wrong_method("POST")),
        "sessions" => {
            let st = d.state();
            let mut list: Vec<Value> = st
                .sessions
                .iter()
                .filter(|(k, _)| !is_internal(k))
                .map(|(k, s)| json!({ "name": k, "game": s.game.as_str(), "label": s.label }))
                .collect();
            list.sort_by(|a, b| a["name"].as_str().cmp(&b["name"].as_str()));
            Ok(Reply::Json(Value::Array(list)))
        }
        "view" => Ok(Reply::Json(d.state().call(s, None, "view", json!({}))?)),
        "tree" => Ok(Reply::RawResult(d.state().tree_json(s)?)),
        "config" => Ok(Reply::Json(d.state().call(s, None, "config_options", json!({}))?)),
        "audit" => Ok(Reply::Json(d.state().call(s, None, "audit", json!({}))?)),
        "validate" => Ok(Reply::Json(d.state().call(s, None, "validate", json!({}))?)),
        "export" => {
            let xml = d.state().call(s, None, "save_xml", json!({}))?["xml"].as_str().unwrap_or("").to_string();
            let code = crate::pobcode::encode(&xml)?;
            Ok(Reply::Json(json!({ "code": code, "xml": xml })))
        }
        "changes" => {
            let since = match req.query.get("since") {
                Some(v) => v.parse::<u64>().map_err(|_| http(400, "since must be a non-negative integer"))?,
                None => 0,
            };
            Ok(Reply::Json(d.state().changes(s, since)))
        }
        "findings" => Ok(Reply::Json(d.state().findings(s))),
        "cmd" => {
            let body = body_json(req)?;
            let cmd = body["cmd"].as_str().ok_or_else(|| anyhow!("cmd required"))?;
            if !UI_COMMANDS.contains(&cmd) {
                return Err(anyhow!("command '{cmd}' is not allowed from the UI (allowed: {})", UI_COMMANDS.join(", ")).into());
            }
            let args = match &body["args"] {
                Value::Null => json!({}),
                a @ Value::Object(_) => a.clone(),
                _ => return Err(anyhow!("args must be an object").into()),
            };
            let mut st = d.state();
            let m = st.mutate(s, None, cmd, args, "ui")?;
            let view = st.call(s, None, "view", json!({}))?;
            Ok(Reply::Json(json!({ "result": m.result, "seq": m.seq, "delta": m.delta, "view": view })))
        }
        "undo" => {
            let mut st = d.state();
            let (seq, delta) = st.undo(s, "ui")?;
            let view = st.call(s, None, "view", json!({}))?;
            Ok(Reply::Json(json!({ "seq": seq, "delta": delta, "view": view })))
        }
        "note" => {
            let body = body_json(req)?;
            let seq = d.state().note(s, body["text"].as_str().unwrap_or(""), "ui")?;
            Ok(Reply::Json(json!({ "seq": seq })))
        }
        "load" => {
            let body = body_json(req)?;
            let input = body["input"].as_str().ok_or_else(|| anyhow!("input required (PoB code, share link or XML)"))?;
            // Resolve (possibly a network fetch) before taking the lock; never reads local files.
            let xml = crate::pobcode::resolve_text(input)?;
            crate::pobcode::check_xml(&xml)?;
            let game = crate::pobcode::detect_game(&xml);
            let mut st = d.state();
            let m = st.mutate(s, Some(game), "load_xml", json!({ "xml": xml, "name": body["name"] }), "ui")?;
            let view = st.call(s, None, "view", json!({}))?;
            Ok(Reply::Json(json!({ "seq": m.seq, "view": view })))
        }
        _ => Err(http(404, "unknown API endpoint")),
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use std::io::Cursor;

    fn parse(raw: &str) -> Result<Request, HttpError> {
        let mut r = Cursor::new(raw.as_bytes().to_vec());
        let mut first = String::new();
        r.read_line(&mut first).unwrap();
        parse_request(&first, &mut r)
    }

    #[test]
    fn detects_http() {
        assert!(looks_like_http("GET /ui?t=x HTTP/1.1\r\n"));
        assert!(looks_like_http("POST /api/cmd HTTP/1.0\n"));
        assert!(looks_like_http("OPTIONS * HTTP/1.1\r\n"));
        assert!(!looks_like_http("{\"cmd\":\"view\",\"token\":\"GET / HTTP/1.1\"}\n"));
        assert!(!looks_like_http(""));
    }

    #[test]
    fn parses_requests() {
        let body = r#"{"cmd":"set_gem"}"#;
        let raw = format!(
            "POST /api/cmd?session=my%20b&since=3 HTTP/1.1\r\nHost: 127.0.0.1:5000\r\nX-Poe-Token: abc\r\nContent-Length: {}\r\n\r\n{body}EXTRA",
            body.len()
        );
        let r = parse(&raw).unwrap();
        assert_eq!(r.method, "POST");
        assert_eq!(r.path, "/api/cmd");
        assert_eq!(r.query["session"], "my b");
        assert_eq!(r.query["since"], "3");
        assert_eq!(r.header("x-poe-token"), Some("abc"));
        assert_eq!(r.header("HOST"), Some("127.0.0.1:5000"));
        assert_eq!(r.body, body.as_bytes());

        let r = parse("GET /ui HTTP/1.1\nHost: localhost:1\n\n").unwrap();
        assert!(r.body.is_empty() && r.query.is_empty());

        assert_eq!(parse("GET /x HTTP/1.1\r\nTransfer-Encoding: chunked\r\n\r\n").unwrap_err().0, 411);
        assert_eq!(parse("GET /x HTTP/1.1\r\nContent-Length: 99999999999\r\n\r\n").unwrap_err().0, 413);
        assert_eq!(parse("GET /x HTTP/1.1\r\nContent-Length: 10\r\n\r\nshort").unwrap_err().0, 400);
        assert_eq!(parse("GET /x HTTP/1.1\r\nHost: a\r\n").unwrap_err().0, 400);
        assert_eq!(parse("GET /x\r\n\r\n").unwrap_err().0, 400);
        assert_eq!(parse("GET /x HTTP/1.1\r\nbadheader\r\n\r\n").unwrap_err().0, 400);
    }

    #[test]
    fn host_check() {
        assert!(host_ok(Some("127.0.0.1:4242"), 4242));
        assert!(host_ok(Some("localhost:4242"), 4242));
        assert!(host_ok(Some("LOCALHOST:4242"), 4242));
        assert!(!host_ok(Some("127.0.0.1:4243"), 4242));
        assert!(!host_ok(Some("127.0.0.1"), 4242));
        assert!(!host_ok(Some("evil.test:4242"), 4242));
        assert!(!host_ok(Some("localhost.evil.test:4242"), 4242));
        assert!(!host_ok(None, 4242));
    }

    #[test]
    fn boot_escaping() {
        let boot = json!({ "x": "</script><script>alert(1)</script>", "c": "<!--<script>", "ls": "a\u{2028}b\u{2029}c" });
        let s = boot_json(&boot);
        assert!(!s.contains("</") && !s.contains("<!--"));
        assert!(!s.contains('\u{2028}') && !s.contains('\u{2029}'));
        assert!(s.contains("<\\/script>") && s.contains("\\u2028"));
        // Still valid JSON that round-trips to the same value.
        assert_eq!(serde_json::from_str::<Value>(&s).unwrap(), boot);

        let html = inject_boot("<script>const BOOT = /*POE_UI_BOOT*/null;</script>", &json!({ "mode": "static" })).unwrap();
        assert_eq!(html, "<script>const BOOT = {\"mode\":\"static\"};</script>");
        assert!(inject_boot("<html></html>", &json!({})).is_err());
    }

    #[test]
    fn embedded_app_has_placeholder() {
        assert!(APP_HTML.contains(BOOT_PLACEHOLDER), "engine/ui/app.html must contain {BOOT_PLACEHOLDER}");
    }
}
