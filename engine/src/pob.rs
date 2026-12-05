//! Path of Building checkouts: setup (clone pinned version + transpile overlay) and
//! launching the Lua bridge.

use anyhow::{Context, Result, anyhow, bail};
use serde::{Deserialize, Serialize};
use serde_json::{Value, json};
use std::io::{BufRead, BufReader, Write};
use std::path::{Path, PathBuf};
use std::process::{Child, ChildStdin, ChildStdout, Command, Stdio};

use crate::luafix;

pub const BRIDGE_LUA: &str = include_str!("../lua/bridge.lua");
const PINS_JSON: &str = include_str!("../pob-versions.json");

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash, Serialize, Deserialize, clap::ValueEnum)]
#[serde(rename_all = "lowercase")]
pub enum Game {
    Poe1,
    Poe2,
}

impl Game {
    pub fn as_str(self) -> &'static str {
        match self {
            Game::Poe1 => "poe1",
            Game::Poe2 => "poe2",
        }
    }
    pub fn parse(s: &str) -> Result<Game> {
        match s {
            "poe1" | "1" => Ok(Game::Poe1),
            "poe2" | "2" => Ok(Game::Poe2),
            _ => bail!("unknown game '{s}' (use poe1 or poe2)"),
        }
    }
}

#[derive(Debug, Deserialize)]
pub struct Pin {
    pub repo: String,
    #[serde(rename = "ref")]
    pub git_ref: String,
    pub game_version: String,
    pub notes: Option<String>,
}

pub fn pin(game: Game) -> Result<Pin> {
    let mut all: serde_json::Map<String, Value> = serde_json::from_str(PINS_JSON)?;
    let v = all.remove(game.as_str()).ok_or_else(|| anyhow!("no pin for {}", game.as_str()))?;
    Ok(serde_json::from_value(v)?)
}

/// Root for everything poe-agent keeps on disk. Override with POE_AGENT_HOME.
pub fn home() -> PathBuf {
    if let Ok(h) = std::env::var("POE_AGENT_HOME") {
        return PathBuf::from(h);
    }
    dirs::data_dir().unwrap_or_else(|| PathBuf::from(".")).join("poe-agent")
}

pub fn checkout_dir(game: Game) -> PathBuf {
    if let Ok(p) = std::env::var(format!("POE_AGENT_POB_{}", game.as_str().to_uppercase())) {
        return PathBuf::from(p);
    }
    home().join("pob").join(game.as_str())
}

fn overlay_dir(checkout: &Path) -> PathBuf {
    checkout.join(".poe-agent-overlay")
}

fn meta_path(checkout: &Path) -> PathBuf {
    checkout.join(".poe-agent.json")
}

fn run(cmd: &mut Command) -> Result<String> {
    let out = cmd.output().with_context(|| format!("running {cmd:?}"))?;
    if !out.status.success() {
        bail!("{cmd:?} failed: {}", String::from_utf8_lossy(&out.stderr));
    }
    Ok(String::from_utf8_lossy(&out.stdout).trim().to_string())
}

fn pob_version(checkout: &Path) -> Option<String> {
    let manifest = std::fs::read_to_string(checkout.join("manifest.xml")).ok()?;
    let doc = roxmltree::Document::parse(&manifest).ok()?;
    doc.descendants().find(|n| n.has_tag_name("Version")).and_then(|n| n.attribute("number")).map(String::from)
}

/// Transpile every PoB-dialect Lua file under src/ and runtime/lua into the overlay dir.
pub fn build_overlay(checkout: &Path) -> Result<usize> {
    let overlay = overlay_dir(checkout);
    if overlay.exists() {
        std::fs::remove_dir_all(&overlay)?;
    }
    let mut count = 0;
    for sub in ["src", "runtime/lua"] {
        let root = checkout.join(sub);
        if !root.exists() {
            continue;
        }
        let mut stack = vec![root];
        while let Some(dir) = stack.pop() {
            for entry in std::fs::read_dir(&dir)? {
                let path = entry?.path();
                if path.is_dir() {
                    stack.push(path);
                } else if path.extension().is_some_and(|e| e == "lua") {
                    let Ok(src) = std::fs::read_to_string(&path) else { continue };
                    if !luafix::needs_transpile(&src) {
                        continue;
                    }
                    let out = luafix::transpile(&src);
                    if out != src {
                        let rel = path.strip_prefix(checkout)?;
                        let dest = overlay.join(rel);
                        std::fs::create_dir_all(dest.parent().unwrap())?;
                        std::fs::write(&dest, out)?;
                        count += 1;
                    }
                }
            }
        }
    }
    Ok(count)
}

/// Clone (or update) the pinned PoB version and build the overlay.
pub fn setup(game: Game, git_ref: Option<String>, force: bool) -> Result<Value> {
    let p = pin(game)?;
    let git_ref = git_ref.unwrap_or(p.git_ref.clone());
    let dir = checkout_dir(game);
    let have_checkout = dir.join("src").join("HeadlessWrapper.lua").exists();
    let current = if have_checkout { run(Command::new("git").arg("-C").arg(&dir).args(["describe", "--tags", "--always"])).ok() } else { None };
    if !have_checkout {
        std::fs::create_dir_all(dir.parent().unwrap())?;
        eprintln!("cloning {} @ {} into {}", p.repo, git_ref, dir.display());
        run(Command::new("git").args(["clone", "--depth", "1", "--branch", &git_ref, &p.repo]).arg(&dir))?;
    } else if force || current.as_deref() != Some(git_ref.as_str()) {
        eprintln!("updating {} to {}", dir.display(), git_ref);
        run(Command::new("git").arg("-C").arg(&dir).args(["fetch", "--depth", "1", "origin", "tag", &git_ref]))
            .or_else(|_| run(Command::new("git").arg("-C").arg(&dir).args(["fetch", "--depth", "1", "origin", &git_ref])))?;
        run(Command::new("git").arg("-C").arg(&dir).args(["checkout", "-q", "FETCH_HEAD"]))?;
    }
    let commit = run(Command::new("git").arg("-C").arg(&dir).args(["rev-parse", "HEAD"])).unwrap_or_default();
    let transpiled = build_overlay(&dir)?;
    let meta = json!({
        "game": game.as_str(), "ref": git_ref, "commit": commit, "pob_version": pob_version(&dir),
        "pinned_game_version": p.game_version, "transpiled_files": transpiled,
    });
    std::fs::write(meta_path(&dir), serde_json::to_string_pretty(&meta)?)?;
    Ok(meta)
}

pub fn status(game: Game) -> Value {
    let dir = checkout_dir(game);
    let meta: Value = std::fs::read_to_string(meta_path(&dir))
        .ok()
        .and_then(|s| serde_json::from_str(&s).ok())
        .unwrap_or(Value::Null);
    let pin = pin(game).ok();
    json!({
        "game": game.as_str(),
        "checkout": dir,
        "installed": dir.join("src/HeadlessWrapper.lua").exists(),
        "meta": meta,
        "pinned_ref": pin.as_ref().map(|p| p.git_ref.clone()),
        "pinned_game_version": pin.as_ref().map(|p| p.game_version.clone()),
        "luajit": which("luajit"),
    })
}

fn which(bin: &str) -> Option<String> {
    let path = std::env::var_os("PATH")?;
    std::env::split_paths(&path).map(|d| d.join(bin)).find(|p| p.is_file()).map(|p| p.display().to_string())
}

/// A running bridge process for one game.
pub struct Bridge {
    child: Child,
    stdin: ChildStdin,
    stdout: BufReader<ChildStdout>,
    next_id: u64,
    #[allow(dead_code)]
    pub ready: Value,
}

impl Bridge {
    pub fn spawn(game: Game) -> Result<Bridge> {
        let dir = checkout_dir(game);
        let src = dir.join("src");
        if !src.join("HeadlessWrapper.lua").exists() {
            bail!("Path of Building for {} is not installed; run `poe-agent pob setup --game {}`", game.as_str(), game.as_str());
        }
        let bridge_path = home().join("bridge.lua");
        std::fs::create_dir_all(home())?;
        if std::fs::read_to_string(&bridge_path).ok().as_deref() != Some(BRIDGE_LUA) {
            std::fs::write(&bridge_path, BRIDGE_LUA)?;
        }
        // Feature extensions (engine/lua/ext/*.lua), written next to the bridge.
        let ext_dir = home().join("ext");
        std::fs::create_dir_all(&ext_dir)?;
        let mut ext_paths = Vec::new();
        for (name, code) in crate::lua_ext::EXT {
            let p = ext_dir.join(format!("{name}.lua"));
            if std::fs::read_to_string(&p).ok().as_deref() != Some(*code) {
                std::fs::write(&p, code)?;
            }
            ext_paths.push(p.to_string_lossy().into_owned());
        }
        let luajit = std::env::var("POE_AGENT_LUAJIT").unwrap_or_else(|_| "luajit".into());
        let mut child = Command::new(luajit)
            .arg(&bridge_path)
            .current_dir(&src)
            .env("POE_AGENT_OVERLAY", overlay_dir(&dir))
            .env("POE_AGENT_EXT", ext_paths.join(";"))
            .stdin(Stdio::piped())
            .stdout(Stdio::piped())
            .stderr(if std::env::var("POE_AGENT_DEBUG").is_ok() { Stdio::inherit() } else { Stdio::null() })
            .spawn()
            .context("starting luajit (is LuaJIT installed and on PATH?)")?;
        let stdin = child.stdin.take().unwrap();
        let mut stdout = BufReader::new(child.stdout.take().unwrap());
        let mut line = String::new();
        stdout.read_line(&mut line)?;
        let ready: Value = serde_json::from_str(line.trim()).map_err(|_| anyhow!("bridge did not start: {line}"))?;
        if ready["ok"] != json!(true) {
            bail!("bridge failed to boot: {}", ready["error"]);
        }
        Ok(Bridge { child, stdin, stdout, next_id: 1, ready: ready["result"].clone() })
    }

    pub fn call(&mut self, cmd: &str, args: Value) -> Result<Value> {
        let id = self.next_id;
        self.next_id += 1;
        let req = json!({ "id": id, "cmd": cmd, "args": args });
        writeln!(self.stdin, "{req}")?;
        self.stdin.flush()?;
        let mut line = String::new();
        if self.stdout.read_line(&mut line)? == 0 {
            bail!("bridge exited unexpectedly");
        }
        let resp: Value = serde_json::from_str(line.trim())?;
        if resp["ok"] == json!(true) {
            Ok(resp["result"].clone())
        } else {
            Err(anyhow!("{}", resp["error"].as_str().unwrap_or("bridge error")))
        }
    }
}

impl Drop for Bridge {
    fn drop(&mut self) {
        let _ = self.child.kill();
        let _ = self.child.wait();
    }
}
