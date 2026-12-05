//! A small local daemon that keeps Path of Building bridges alive between CLI calls.
//! Booting PoB takes several seconds; an agent may issue dozens of calls per task.
//!
//! Sessions are named (default "default"); each session is one bridge process with one
//! loaded build. The daemon listens on 127.0.0.1 with a random port and a token written to
//! `<home>/daemon.json`, and exits after an idle timeout.

use anyhow::{Context, Result, anyhow, bail};
use serde_json::{Value, json};
use std::collections::HashMap;
use std::io::{BufRead, BufReader, Write};
use std::net::{TcpListener, TcpStream};
use std::sync::{Arc, Mutex};
use std::time::{Duration, Instant, SystemTime, UNIX_EPOCH};

use crate::pob::{Bridge, Game, home};

struct Session {
    game: Game,
    bridge: Bridge,
    label: Option<String>,
}

fn info_path() -> std::path::PathBuf {
    home().join("daemon.json")
}

fn make_token() -> String {
    let nanos = SystemTime::now().duration_since(UNIX_EPOCH).map(|d| d.as_nanos()).unwrap_or(0);
    format!("{:x}{:x}", nanos, std::process::id())
}

pub fn run(idle_secs: u64) -> Result<()> {
    std::fs::create_dir_all(home())?;
    let listener = TcpListener::bind("127.0.0.1:0")?;
    let port = listener.local_addr()?.port();
    let token = make_token();
    std::fs::write(info_path(), json!({ "port": port, "token": token, "pid": std::process::id() }).to_string())?;
    eprintln!("poe-agent daemon on 127.0.0.1:{port}");

    let sessions: Arc<Mutex<HashMap<String, Session>>> = Arc::new(Mutex::new(HashMap::new()));
    let last = Arc::new(Mutex::new(Instant::now()));
    {
        let last = last.clone();
        std::thread::spawn(move || loop {
            std::thread::sleep(Duration::from_secs(15));
            if last.lock().unwrap().elapsed() > Duration::from_secs(idle_secs) {
                let _ = std::fs::remove_file(info_path());
                std::process::exit(0);
            }
        });
    }
    for stream in listener.incoming() {
        let Ok(stream) = stream else { continue };
        *last.lock().unwrap() = Instant::now();
        let sessions = sessions.clone();
        let token = token.clone();
        // One request per connection; serialised by the sessions mutex.
        if let Err(e) = handle(stream, &sessions, &token) {
            eprintln!("request error: {e:#}");
        }
        *last.lock().unwrap() = Instant::now();
    }
    Ok(())
}

fn handle(stream: TcpStream, sessions: &Mutex<HashMap<String, Session>>, token: &str) -> Result<()> {
    let mut reader = BufReader::new(stream.try_clone()?);
    let mut line = String::new();
    reader.read_line(&mut line)?;
    let req: Value = serde_json::from_str(line.trim())?;
    let resp = if req["token"].as_str() != Some(token) {
        json!({ "ok": false, "error": "bad token" })
    } else {
        match dispatch(&req, sessions) {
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

fn dispatch(req: &Value, sessions: &Mutex<HashMap<String, Session>>) -> Result<Value> {
    let cmd = req["cmd"].as_str().ok_or_else(|| anyhow!("cmd required"))?;
    let name = req["session"].as_str().unwrap_or("default").to_string();
    let mut map = sessions.lock().unwrap();
    match cmd {
        "sessions" => {
            return Ok(Value::Array(
                map.iter().map(|(k, s)| json!({ "session": k, "game": s.game.as_str(), "label": s.label })).collect(),
            ));
        }
        "close" => {
            map.remove(&name);
            return Ok(json!({ "closed": name }));
        }
        "shutdown" => {
            map.clear();
            return Ok(json!({ "shutdown": true }));
        }
        _ => {}
    }
    let game = req["game"].as_str().map(Game::parse).transpose()?;
    let needs_new = match (map.get(&name), game) {
        (None, _) => true,
        (Some(s), Some(g)) => s.game != g,
        (Some(_), None) => false,
    };
    if needs_new {
        let g = game.ok_or_else(|| anyhow!("session '{name}' does not exist; load a build first"))?;
        map.remove(&name);
        let bridge = Bridge::spawn(g)?;
        map.insert(name.clone(), Session { game: g, bridge, label: None });
    }
    let s = map.get_mut(&name).unwrap();
    if cmd == "load_xml" {
        s.label = req["args"]["name"].as_str().map(String::from);
    }
    let result = s.bridge.call(cmd, req["args"].clone());
    if result.is_err() && cmd == "load_xml" {
        map.remove(&name); // a failed load can leave PoB in a bad state
    }
    let mut v = result?;
    if let Value::Object(o) = &mut v {
        o.insert("_session".into(), json!(name));
        o.insert("_game".into(), json!(game.map(|g| g.as_str()).unwrap_or_else(|| map.get(&name).map(|s| s.game.as_str()).unwrap_or("?"))));
    }
    Ok(v)
}

fn read_info() -> Option<Value> {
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
