//! A small local daemon that keeps Path of Building bridges alive between CLI calls.
//! Booting PoB takes several seconds; an agent may issue dozens of calls per task.
//!
//! Sessions are named (default "default"); each session is one bridge process with one
//! loaded build. The daemon listens on 127.0.0.1 with a random port and a token written to
//! `<home>/daemon.json`, and exits after an idle timeout.
//!
//! One listener speaks two protocols, told apart by the first line of each connection:
//! - JSON-lines (the CLI): one `{"token", "session", "cmd", "args"}` line in, one reply line out.
//! - HTTP/1.1 (the build UI, see `webui.rs` and docs/ui.md).
//!
//! Each connection gets a thread; all session state sits behind one mutex, so bridge work is
//! still serial. Per session the daemon also keeps a change log, an undo stack and the agent's
//! findings; these live outside the bridge so they survive a bridge restart.

use anyhow::{Context, Result, anyhow, bail};
use serde_json::{Value, json};
use std::collections::{HashMap, VecDeque};
use std::io::{BufRead, BufReader, Read, Write};
use std::net::{TcpListener, TcpStream};
use std::path::PathBuf;
use std::sync::{Arc, Mutex, MutexGuard};
use std::time::{Duration, Instant};

use crate::changelog::{self, DELTA_STATS};
use crate::pob::{Bridge, Game, home};

/// Undo snapshots kept per session.
const UNDO_DEPTH: usize = 50;
/// Longest first line accepted (a JSON-lines `load_xml` carries a whole build).
const MAX_FIRST_LINE: u64 = 64 << 20;

pub struct Session {
    pub game: Game,
    bridge: Bridge,
    pub label: Option<String>,
}

/// Build XML from before an edit, for undo.
struct Snapshot {
    xml: String,
    label: Option<String>,
    /// Change that this snapshot undoes.
    seq: u64,
    summary: String,
}

/// Per-session history; kept apart from `Session` so a bridge restart doesn't wipe it.
#[derive(Default)]
struct Log {
    loaded: bool,
    seq: u64,
    changes: Vec<Value>,
    undo: VecDeque<Snapshot>,
    findings: Option<Value>,
    /// `view.build_rev`: seq of the last change that altered the build (not notes), so it keeps
    /// increasing across daemon restarts. Internal sessions (not logged) just count edits.
    rev: u64,
}

#[derive(Default)]
pub struct State {
    pub sessions: HashMap<String, Session>,
    logs: HashMap<String, Log>,
    /// Serialised `tree_layout` per (game, tree version): ~1 MB and slow to build.
    tree_cache: HashMap<(Game, String), Arc<String>>,
    /// Config var → PoB label, per game (for change summaries).
    config_labels: HashMap<Game, HashMap<String, String>>,
}

pub struct Daemon {
    pub port: u16,
    pub token: String,
    state: Mutex<State>,
}

impl Daemon {
    /// Lock the shared state, recovering from a panicked holder rather than wedging.
    pub fn state(&self) -> MutexGuard<'_, State> {
        self.state.lock().unwrap_or_else(|e| e.into_inner())
    }
}

/// Result of a mutating command.
pub struct Mutation {
    pub result: Value,
    /// Change-log sequence number (None for internal `_` sessions, which aren't logged).
    pub seq: Option<u64>,
    pub delta: Option<Value>,
}

fn info_path() -> PathBuf {
    home().join("daemon.json")
}

fn sessions_dir() -> PathBuf {
    home().join("sessions")
}

/// The session's build as of its last logged edit; restored when the daemon restarts.
fn autosave_path(name: &str) -> PathBuf {
    sessions_dir().join(format!("{name}.xml"))
}

/// 128 random bits from the OS RNG, hex-encoded.
fn make_token() -> Result<String> {
    let mut buf = [0u8; 16];
    getrandom::fill(&mut buf).map_err(|e| anyhow!("OS random number generator failed: {e}"))?;
    Ok(buf.iter().map(|b| format!("{b:02x}")).collect())
}

/// Session names end up in file names, so keep them to a safe charset.
pub fn valid_session(name: &str) -> bool {
    !name.is_empty()
        && name.len() <= 64
        && !name.starts_with('.')
        && name.chars().all(|c| c.is_ascii_alphanumeric() || matches!(c, '_' | '-' | '.'))
}

/// Internal sessions (`_cmp_a`, `_data_poe1`) are not logged or shown in the UI.
pub fn is_internal(name: &str) -> bool {
    name.starts_with('_')
}

/// Constant-time string comparison for tokens.
pub fn token_eq(a: &str, b: &str) -> bool {
    a.len() == b.len() && a.bytes().zip(b.bytes()).fold(0u8, |acc, (x, y)| acc | (x ^ y)) == 0
}

pub fn run(idle_secs: u64) -> Result<()> {
    std::fs::create_dir_all(home())?;
    let listener = TcpListener::bind("127.0.0.1:0")?;
    let port = listener.local_addr()?.port();
    let token = make_token()?;
    std::fs::write(info_path(), json!({ "port": port, "token": token, "pid": std::process::id() }).to_string())?;
    eprintln!("poe-agent daemon on 127.0.0.1:{port}");

    let daemon = Arc::new(Daemon { port, token, state: Mutex::new(State::default()) });
    let last = Arc::new(Mutex::new(Instant::now()));
    {
        let last = last.clone();
        std::thread::spawn(move || loop {
            std::thread::sleep(Duration::from_secs(15));
            if last.lock().unwrap_or_else(|e| e.into_inner()).elapsed() > Duration::from_secs(idle_secs) {
                let _ = std::fs::remove_file(info_path());
                std::process::exit(0);
            }
        });
    }
    for stream in listener.incoming() {
        let Ok(stream) = stream else { continue };
        *last.lock().unwrap_or_else(|e| e.into_inner()) = Instant::now();
        let daemon = daemon.clone();
        let last = last.clone();
        // A thread per connection: browsers open idle/parallel sockets that must not block
        // the CLI. Bridge work is still serialised by the state mutex.
        std::thread::spawn(move || {
            if let Err(e) = handle(stream, &daemon) {
                eprintln!("request error: {e:#}");
            }
            *last.lock().unwrap_or_else(|e| e.into_inner()) = Instant::now();
        });
    }
    Ok(())
}

fn handle(stream: TcpStream, daemon: &Daemon) -> Result<()> {
    // Bounds how long an idle or slow client can hold a thread; replies are not affected.
    stream.set_read_timeout(Some(Duration::from_secs(30)))?;
    let mut reader = BufReader::new(stream.try_clone()?);
    let mut line = String::new();
    reader.by_ref().take(MAX_FIRST_LINE).read_line(&mut line)?;
    if line.is_empty() {
        return Ok(()); // connection opened and closed (e.g. a browser preconnect)
    }
    if crate::webui::looks_like_http(&line) {
        return crate::webui::handle(&line, &mut reader, stream, daemon);
    }
    handle_json(&line, stream, daemon)
}

fn handle_json(line: &str, stream: TcpStream, daemon: &Daemon) -> Result<()> {
    let req: Value = serde_json::from_str(line.trim())?;
    let resp = if !req["token"].as_str().is_some_and(|t| token_eq(t, &daemon.token)) {
        json!({ "ok": false, "error": "bad token" })
    } else {
        match dispatch(&req, daemon) {
            Ok(v) => json!({ "ok": true, "result": v }),
            Err(e) => json!({ "ok": false, "error": format!("{e:#}") }),
        }
    };
    let mut w = stream;
    writeln!(w, "{resp}")?;
    w.flush()?;
    if req["cmd"] == "shutdown" && resp["ok"] == json!(true) {
        let _ = std::fs::remove_file(info_path());
        std::process::exit(0);
    }
    Ok(())
}

/// JSON-lines request handler. Edits from this path are logged with source "cli" unless the
/// request names another (`"source": "agent"`).
fn dispatch(req: &Value, daemon: &Daemon) -> Result<Value> {
    let cmd = req["cmd"].as_str().ok_or_else(|| anyhow!("cmd required"))?;
    let name = req["session"].as_str().unwrap_or("default").to_string();
    if !valid_session(&name) {
        bail!("invalid session name '{name}' (letters, digits, '_', '-', '.'; max 64)");
    }
    let source = match req["source"].as_str() {
        Some(s @ ("cli" | "agent")) => s,
        _ => "cli",
    };
    let args = if req["args"].is_null() { json!({}) } else { req["args"].clone() };
    let game = req["game"].as_str().map(Game::parse).transpose()?;
    let mut st = daemon.state();
    let mut v = match cmd {
        "sessions" => {
            let mut list: Vec<Value> =
                st.sessions.iter().map(|(k, s)| json!({ "session": k, "game": s.game.as_str(), "label": s.label })).collect();
            list.sort_by(|a, b| a["session"].as_str().cmp(&b["session"].as_str()));
            return Ok(Value::Array(list));
        }
        "close" => {
            st.sessions.remove(&name);
            let _ = std::fs::remove_file(autosave_path(&name));
            return Ok(json!({ "closed": name }));
        }
        "shutdown" => {
            st.sessions.clear();
            return Ok(json!({ "shutdown": true }));
        }
        "changes" => return Ok(st.changes(&name, args["since"].as_u64().unwrap_or(0))),
        "findings_get" => return Ok(st.findings(&name)),
        "findings_set" => {
            st.set_findings(&name, args["findings"].clone())?;
            return Ok(json!({ "stored": true, "session": name }));
        }
        "note" => {
            let seq = st.note(&name, args["text"].as_str().unwrap_or(""), source)?;
            return Ok(json!({ "seq": seq }));
        }
        "undo" => {
            let (seq, delta) = st.undo(&name, source)?;
            return Ok(json!({ "seq": seq, "delta": delta }));
        }
        "tree_layout" => serde_json::from_str(&st.tree_json(&name)?)?,
        c if changelog::is_mutating(c) => st.mutate(&name, game, c, args, source)?.result,
        _ => st.call(&name, game, cmd, args)?,
    };
    if let Value::Object(o) = &mut v {
        let g = game.or_else(|| st.sessions.get(&name).map(|s| s.game));
        o.insert("_session".into(), json!(name));
        o.insert("_game".into(), json!(g.map(|g| g.as_str()).unwrap_or("?")));
    }
    Ok(v)
}

impl State {
    /// Get the session, (re)starting its bridge if it doesn't exist or `game` differs.
    /// Returns whether a new bridge was started.
    fn ensure_session(&mut self, name: &str, game: Option<Game>) -> Result<bool> {
        let needs_new = match (self.sessions.get(name), game) {
            (None, _) => true,
            (Some(s), Some(g)) => s.game != g,
            (Some(_), None) => false,
        };
        if needs_new && game.is_none() && !self.sessions.contains_key(name) {
            // The daemon restarted (idle exit, `daemon stop`): bring back the autosaved build so
            // the change log and the build stay in step.
            if let Some(xml) = (!is_internal(name)).then(|| std::fs::read_to_string(autosave_path(name)).ok()).flatten() {
                let g = crate::pobcode::detect_game(&xml);
                let mut bridge = Bridge::spawn(g)?;
                bridge.call("load_xml", json!({ "xml": xml }))?;
                self.sessions.insert(name.to_string(), Session { game: g, bridge, label: None });
                if let Some(log) = self.logs.get_mut(name) {
                    log.undo.clear();
                }
                self.record(name, json!({ "source": "engine", "kind": "restore", "cmd": "restore", "args": {},
                    "summary": "Engine restarted: restored the last saved build (undo history was reset)", "delta": null }));
                return Ok(true);
            }
        }
        if needs_new {
            let g = game.ok_or_else(|| anyhow!("session '{name}' does not exist; load a build first (poe-agent pob load <build> --session {name})"))?;
            self.sessions.remove(name);
            let bridge = Bridge::spawn(g)?;
            self.sessions.insert(name.to_string(), Session { game: g, bridge, label: None });
            // Snapshots from another bridge/game cannot be restored here.
            if let Some(log) = self.logs.get_mut(name) {
                log.undo.clear();
            }
        }
        Ok(needs_new)
    }

    fn bridge(&mut self, name: &str) -> Result<&mut Session> {
        self.sessions.get_mut(name).ok_or_else(|| anyhow!("session '{name}' does not exist; load a build first (poe-agent pob load <build> --session {name})"))
    }

    /// Plain bridge call (no logging). `view` gets `build_rev` (see `Log::rev`).
    pub fn call(&mut self, name: &str, game: Option<Game>, cmd: &str, args: Value) -> Result<Value> {
        self.ensure_session(name, game)?;
        let mut v = self.bridge(name)?.bridge.call(cmd, args)?;
        if cmd == "view" {
            if let Value::Object(o) = &mut v {
                o.insert("build_rev".into(), json!(self.log(name).rev));
            }
        }
        Ok(v)
    }

    pub fn session_game(&self, name: &str) -> Option<Game> {
        self.sessions.get(name).map(|s| s.game)
    }

    /// The session's log, loading it from `<home>/sessions/<name>.*` on first use so `seq`
    /// keeps increasing across daemon restarts.
    fn log(&mut self, name: &str) -> &mut Log {
        let log = self.logs.entry(name.to_string()).or_default();
        if !log.loaded {
            log.loaded = true;
            if let Ok(text) = std::fs::read_to_string(sessions_dir().join(format!("{name}.changes.jsonl"))) {
                log.changes = text.lines().filter_map(|l| serde_json::from_str::<Value>(l).ok()).collect();
                log.seq = log.changes.iter().filter_map(|c| c["seq"].as_u64()).max().unwrap_or(0);
                log.rev = changelog::build_rev(&log.changes);
            }
            log.findings = std::fs::read_to_string(sessions_dir().join(format!("{name}.findings.json")))
                .ok()
                .and_then(|s| serde_json::from_str::<Value>(&s).ok())
                .filter(Value::is_object);
        }
        log
    }

    /// Save the session's current build so a daemon restart can restore it.
    fn autosave(&mut self, name: &str) {
        if is_internal(name) {
            return;
        }
        let Ok(s) = self.bridge(name) else { return };
        let res = s.bridge.call("save_xml", json!({})).and_then(|v| {
            let xml = v["xml"].as_str().ok_or_else(|| anyhow!("save_xml returned no xml"))?.to_string();
            std::fs::create_dir_all(sessions_dir())?;
            std::fs::write(autosave_path(name), xml)?;
            Ok(())
        });
        if let Err(e) = res {
            eprintln!("could not autosave '{name}': {e:#}");
        }
    }

    /// Append a change (assigning seq and ts) in memory and to the session's jsonl file.
    fn record(&mut self, name: &str, mut change: Value) -> u64 {
        let log = self.log(name);
        log.seq += 1;
        let seq = log.seq;
        change["seq"] = json!(seq);
        change["ts"] = json!(changelog::now_iso());
        if changelog::changes_build(&change) {
            log.rev = seq;
        }
        log.changes.push(change.clone());
        let write = || -> Result<()> {
            std::fs::create_dir_all(sessions_dir())?;
            let mut f = std::fs::OpenOptions::new().create(true).append(true).open(sessions_dir().join(format!("{name}.changes.jsonl")))?;
            writeln!(f, "{change}")?;
            Ok(())
        };
        if let Err(e) = write() {
            eprintln!("could not write change log for '{name}': {e:#}");
        }
        seq
    }

    pub fn changes(&mut self, name: &str, since: u64) -> Value {
        let log = self.log(name);
        let changes: Vec<&Value> = log.changes.iter().filter(|c| c["seq"].as_u64().unwrap_or(0) > since).collect();
        json!({ "seq": log.seq, "changes": changes })
    }

    pub fn findings(&mut self, name: &str) -> Value {
        self.log(name).findings.clone().unwrap_or(Value::Null)
    }

    pub fn set_findings(&mut self, name: &str, findings: Value) -> Result<()> {
        if !findings.is_object() {
            bail!("findings must be a JSON object (see docs: verdict, summary, findings, upgrades)");
        }
        std::fs::create_dir_all(sessions_dir())?;
        std::fs::write(sessions_dir().join(format!("{name}.findings.json")), serde_json::to_string_pretty(&findings)?)?;
        self.log(name).findings = Some(findings);
        Ok(())
    }

    pub fn note(&mut self, name: &str, text: &str, source: &str) -> Result<u64> {
        let text = text.trim();
        if text.is_empty() {
            bail!("note text required");
        }
        if text.chars().count() > 4000 {
            bail!("note too long (max 4000 characters)");
        }
        let summary: String = text.chars().take(120).collect();
        Ok(self.record(name, json!({ "source": source, "kind": "note", "summary": format!("Note: {summary}"), "text": text })))
    }

    fn delta_stats(&mut self, name: &str) -> Option<Value> {
        self.bridge(name).ok()?.bridge.call("stats", json!({ "fields": DELTA_STATS, "minion": false })).ok()
    }

    /// Config var → label for this game, fetched once from `config_options`.
    fn labels(&mut self, name: &str) -> HashMap<String, String> {
        let Some(game) = self.session_game(name) else { return HashMap::new() };
        if !self.config_labels.contains_key(&game) {
            let opts = self.bridge(name).ok().and_then(|s| s.bridge.call("config_options", json!({})).ok());
            let map: HashMap<String, String> = opts
                .as_ref()
                .and_then(Value::as_array)
                .map(|a| a.iter().filter_map(|o| Some((o["var"].as_str()?.to_string(), o["label"].as_str()?.to_string()))).collect())
                .unwrap_or_default();
            if map.is_empty() {
                return map; // don't cache a failure
            }
            self.config_labels.insert(game, map);
        }
        self.config_labels[&game].clone()
    }

    /// Run a mutating command: snapshot the XML (undo), take a `view` (summary and delta),
    /// run it, then log it. Shared by the CLI path and `POST /api/cmd`/`/api/load`.
    pub fn mutate(&mut self, name: &str, game: Option<Game>, cmd: &str, args: Value, source: &str) -> Result<Mutation> {
        let internal = is_internal(name);
        let is_load = changelog::kind_for(cmd) == "load";
        // "Before" state only when the existing bridge will run the command.
        let same_bridge = self.sessions.get(name).is_some_and(|s| game.is_none_or(|g| g == s.game));
        let (snapshot, before) = if same_bridge && !internal {
            let s = self.bridge(name)?;
            let xml = s.bridge.call("save_xml", json!({})).ok().and_then(|v| v["xml"].as_str().map(String::from));
            let view = if is_load { None } else { s.bridge.call("view", json!({})).ok() };
            (xml, view)
        } else {
            (None, None)
        };
        let label_before = self.sessions.get(name).and_then(|s| s.label.clone());

        self.ensure_session(name, game)?;
        let s = self.bridge(name)?;
        if cmd == "load_xml" {
            s.label = args["name"].as_str().map(String::from);
        }
        let result = s.bridge.call(cmd, changelog::bridge_args(cmd, &args));
        if result.is_err() && cmd == "load_xml" {
            self.sessions.remove(name); // a failed load can leave PoB in a bad state
            if let Some(log) = self.logs.get_mut(name) {
                log.undo.clear();
            }
        }
        let result = result?;
        if internal {
            self.log(name).rev += 1;
            return Ok(Mutation { result, seq: None, delta: None });
        }

        let delta = match (&before, is_load) {
            (Some(b), false) => self.delta_stats(name).map(|after| changelog::compute_delta(&b["stats"], &after)),
            _ => None,
        };
        let labels = if cmd == "set_config" { self.labels(name) } else { HashMap::new() };
        // Loads have no useful "before"; describe what was loaded instead.
        let after = if is_load { self.bridge(name)?.bridge.call("view", json!({})).ok() } else { None };
        let summary = changelog::summarize(cmd, &args, &result, before.as_ref(), after.as_ref(), &labels);
        let seq = self.record(
            name,
            json!({ "source": source, "kind": changelog::kind_for(cmd), "cmd": cmd,
                    "args": changelog::logged_args(cmd, &args), "summary": summary, "delta": delta }),
        );
        self.autosave(name);
        if let Some(xml) = snapshot {
            let undo = &mut self.log(name).undo;
            undo.push_back(Snapshot { xml, label: label_before, seq, summary });
            while undo.len() > UNDO_DEPTH {
                undo.pop_front();
            }
        }
        Ok(Mutation { result, seq: Some(seq), delta })
    }

    /// Restore the XML from before the last logged edit. Returns (seq, delta).
    pub fn undo(&mut self, name: &str, source: &str) -> Result<(u64, Value)> {
        self.bridge(name)?;
        let snap = self.log(name).undo.pop_back().ok_or_else(|| anyhow!("nothing to undo in session '{name}'"))?;
        let before = self.delta_stats(name);
        let s = self.bridge(name)?;
        if let Err(e) = s.bridge.call("load_xml", json!({ "xml": snap.xml, "name": snap.label })) {
            self.log(name).undo.push_back(snap);
            return Err(e.context("undo failed while reloading the previous build"));
        }
        s.label = snap.label.clone();
        let after = self.delta_stats(name);
        let delta = match (before, after) {
            (Some(b), Some(a)) => changelog::compute_delta(&b, &a),
            _ => json!({}),
        };
        let seq = self.record(
            name,
            json!({ "source": source, "kind": "undo", "cmd": "undo", "args": { "undid": snap.seq },
                    "summary": format!("Undo #{}: {}", snap.seq, snap.summary), "delta": delta }),
        );
        self.autosave(name);
        Ok((seq, delta))
    }

    /// `tree_layout` JSON for the session's tree version, cached per game + version.
    pub fn tree_json(&mut self, name: &str) -> Result<Arc<String>> {
        self.ensure_session(name, None)?; // restores the autosave after a daemon restart
        let s = self.bridge(name)?;
        let game = s.game;
        let version = s.bridge.call("lua", json!({ "code": "return build and build.spec and build.spec.treeVersion" })).ok();
        let key = version.filter(|v| !v.is_null()).map(|v| (game, v.as_str().map(String::from).unwrap_or_else(|| v.to_string())));
        if let Some(hit) = key.as_ref().and_then(|k| self.tree_cache.get(k)) {
            return Ok(hit.clone());
        }
        let tree = Arc::new(self.bridge(name)?.bridge.call("tree_layout", json!({}))?.to_string());
        if let Some(k) = key {
            self.tree_cache.insert(k, tree.clone());
        }
        Ok(tree)
    }
}

// ---------------------------------------------------------------------------
// Client side (the CLI)
// ---------------------------------------------------------------------------

pub fn read_info() -> Option<Value> {
    std::fs::read_to_string(info_path()).ok().and_then(|s| serde_json::from_str(&s).ok())
}

fn try_send(info: &Value, req: &mut Value) -> Result<Value> {
    let port = info["port"].as_u64().ok_or_else(|| anyhow!("bad daemon.json"))?;
    req["token"] = info["token"].clone();
    let mut stream = TcpStream::connect(("127.0.0.1", port as u16))?;
    stream.set_read_timeout(Some(Duration::from_secs(600)))?;
    writeln!(stream, "{req}")?;
    stream.flush()?;
    let mut line = String::new();
    BufReader::new(stream).read_line(&mut line)?;
    Ok(serde_json::from_str(line.trim())?)
}

fn spawn_daemon() -> Result<()> {
    let exe = std::env::current_exe()?;
    let _ = std::fs::remove_file(info_path());
    std::process::Command::new(exe)
        .args(["daemon", "run"])
        .stdin(std::process::Stdio::null())
        .stdout(std::process::Stdio::null())
        .stderr(std::process::Stdio::null())
        .spawn()
        .context("starting daemon")?;
    let start = Instant::now();
    while start.elapsed() < Duration::from_secs(10) {
        if read_info().is_some() {
            return Ok(());
        }
        std::thread::sleep(Duration::from_millis(100));
    }
    bail!("daemon did not start")
}

/// Send a request to the daemon, starting it if needed.
pub fn call(session: &str, game: Option<Game>, cmd: &str, args: Value) -> Result<Value> {
    let mut req = json!({ "session": session, "cmd": cmd, "args": args });
    if let Some(g) = game {
        req["game"] = json!(g.as_str());
    }
    let resp = match read_info().map(|i| try_send(&i, &mut req)) {
        Some(Ok(r)) => r,
        _ => {
            spawn_daemon()?;
            try_send(&read_info().ok_or_else(|| anyhow!("daemon info missing"))?, &mut req)?
        }
    };
    if resp["ok"] == json!(true) {
        Ok(resp["result"].clone())
    } else {
        Err(anyhow!("{}", resp["error"].as_str().unwrap_or("daemon error")))
    }
}

pub fn status() -> Value {
    match read_info() {
        Some(info) => {
            let mut req = json!({ "cmd": "sessions" });
            match try_send(&info, &mut req) {
                Ok(r) => json!({ "running": true, "port": info["port"], "pid": info["pid"], "sessions": r["result"] }),
                Err(_) => json!({ "running": false, "stale_info": true }),
            }
        }
        None => json!({ "running": false }),
    }
}

pub fn stop() -> Result<Value> {
    match read_info() {
        Some(info) => {
            let mut req = json!({ "cmd": "shutdown" });
            let _ = try_send(&info, &mut req);
            let _ = std::fs::remove_file(info_path());
            Ok(json!({ "stopped": true }))
        }
        None => Ok(json!({ "stopped": false, "reason": "not running" })),
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn tokens_and_names() {
        let t = make_token().unwrap();
        assert_eq!(t.len(), 32);
        assert!(t.chars().all(|c| c.is_ascii_hexdigit()));
        assert_ne!(t, make_token().unwrap());
        assert!(token_eq("abc", "abc") && !token_eq("abc", "abd") && !token_eq("abc", "abcd"));
        assert!(valid_session("default") && valid_session("_cmp_a") && valid_session("my-build.2"));
        assert!(!valid_session("../x") && !valid_session("") && !valid_session(".hidden") && !valid_session("a/b"));
    }
}
