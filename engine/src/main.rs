//! poe-agent: engine CLI for the PoE build assistant skill. All output is JSON on stdout.

mod buildxml;
mod changelog;
mod cmd_core;
mod cmd_data;
mod cmd_state;
mod cmd_whatif;
mod cmd_analysis;
mod daemon;
mod lua_ext;
mod luafix;
mod market;
mod pob;
mod pobcode;
mod webui;

use anyhow::{Context, Result, anyhow, bail};
use clap::{Parser, Subcommand};
use serde_json::{Map, Value, json};

use pob::Game;

/// Shared HTTP agent using the OS trust store (works behind TLS-inspecting proxies).
pub fn http() -> &'static ureq::Agent {
    static AGENT: std::sync::OnceLock<ureq::Agent> = std::sync::OnceLock::new();
    AGENT.get_or_init(|| {
        use ureq::tls::{RootCerts, TlsConfig};
        ureq::Agent::config_builder()
            .tls_config(TlsConfig::builder().root_certs(RootCerts::PlatformVerifier).build())
            .timeout_global(Some(std::time::Duration::from_secs(30)))
            .build()
            .into()
    })
}

pub const USER_AGENT: &str = concat!("poe-builds-agent/", env!("CARGO_PKG_VERSION"), " (open-source build assistant)");

#[derive(Parser)]
#[command(name = "poe-agent", version, about = "Path of Exile 1/2 build engine: headless Path of Building, prices, trade links")]
struct Cli {
    #[command(subcommand)]
    cmd: Cmd,
}

#[derive(Subcommand)]
enum Cmd {
    /// Decode/encode PoB build codes
    Code {
        #[command(subcommand)]
        cmd: CodeCmd,
    },
    /// Offline build summary from a PoB code, link, file or XML (no engine needed)
    Summary { build: String },
    /// Headless Path of Building
    Pob {
        /// Named session (one loaded build per session)
        #[arg(long, short, global = true, default_value = "default")]
        session: String,
        #[command(subcommand)]
        cmd: PobCmd,
    },
    /// Prices (poe.ninja) and trade-site links
    Market {
        #[command(subcommand)]
        cmd: MarketCmd,
    },
    /// Compare pinned PoB versions and leagues with what's current
    VersionCheck,
    /// Transpile a PoB-dialect Lua file to standard Lua (debugging)
    Luafix { file: String },
    /// User-local research notes (survive skill reinstalls), tagged by source tier
    Notes {
        #[command(subcommand)]
        cmd: NotesCmd,
    },
    /// Print where poe-agent keeps data (PoB checkouts, cache, notes)
    Paths,
    /// Open the live build UI for a session in the browser (prints {url})
    Ui {
        #[arg(long, short, default_value = "default")]
        session: String,
        /// Only print the URL
        #[arg(long)]
        no_open: bool,
    },
    /// Background daemon that keeps PoB loaded between calls
    Daemon {
        #[command(subcommand)]
        cmd: DaemonCmd,
    },
}

#[derive(Subcommand)]
enum CodeCmd {
    /// Code, share link or file → XML
    Decode { build: String },
    /// XML file (or - for stdin) → code
    Encode { file: String },
}

#[derive(Subcommand)]
enum NotesCmd {
    /// Show notes for a game (newest last)
    Show {
        #[arg(long, value_enum)]
        game: Game,
        /// Only notes for this game version (e.g. 3.30)
        #[arg(long)]
        version: Option<String>,
    },
    /// Append a dated note
    Add {
        #[arg(long, value_enum)]
        game: Game,
        /// Game version the note applies to (e.g. 3.30, 0.5, 1.0)
        #[arg(long)]
        version: String,
        /// Source tier: 1 official/PoB-verified, 2 datamined/wiki, 3 curated guide, 4 community signal
        #[arg(long)]
        tier: u8,
        /// Source URL or description
        #[arg(long)]
        source: String,
        /// Topic keyword(s), e.g. "prices", "Winter Orb", "meta"
        #[arg(long)]
        topic: String,
        text: String,
    },
}

#[derive(Subcommand)]
enum DaemonCmd {
    Run {
        #[arg(long, default_value_t = 1800)]
        idle_secs: u64,
    },
    Status,
    Stop,
}

#[derive(Subcommand)]
enum MarketCmd {
    /// Leagues known to poe.ninja (current challenge league first)
    Leagues {
        #[arg(long, value_enum, default_value = "poe1")]
        game: Game,
    },
    /// Search poe.ninja prices by name
    Price {
        query: String,
        #[arg(long, value_enum, default_value = "poe1")]
        game: Game,
        #[arg(long)]
        league: Option<String>,
        #[arg(long, default_value_t = 15)]
        limit: usize,
    },
    /// Fetch a documented poe.ninja economy path, e.g. poe1/api/economy/stash/current/item/overview?league=Covens&type=UniqueJewel
    Raw { path: String },
    /// Build a trade-site search URL for the user to open
    TradeUrl {
        #[arg(long, value_enum, default_value = "poe1")]
        game: Game,
        #[arg(long)]
        league: Option<String>,
        /// Unique name
        #[arg(long)]
        name: Option<String>,
        /// Base type
        #[arg(long)]
        base: Option<String>,
        #[arg(long)]
        max_price: Option<f64>,
        #[arg(long, default_value = "divine")]
        currency: String,
        /// Full trade query JSON (overrides the simple flags)
        #[arg(long)]
        query: Option<String>,
    },
}

#[derive(Subcommand)]
enum PobCmd {
    /// Clone the pinned Path of Building version and prepare it for headless use
    Setup {
        #[arg(long, value_enum)]
        game: Game,
        /// Git tag/branch to use instead of the pin
        #[arg(long = "ref")]
        git_ref: Option<String>,
        #[arg(long)]
        force: bool,
    },
    /// Installation status for both games
    Status,
    /// Load a build (code, link, file, XML) into the session
    Load {
        build: String,
        /// Defaults to auto-detect from the XML root
        #[arg(long, value_enum)]
        game: Option<Game>,
        #[arg(long)]
        name: Option<String>,
    },
    /// Start an empty build (optionally with class/ascendancy)
    New {
        #[arg(long, value_enum)]
        game: Game,
        #[arg(long)]
        class: Option<String>,
        #[arg(long)]
        ascendancy: Option<String>,
    },
    /// Build overview: class, skills, items, non-default config, calc validity
    Info,
    /// Calculated stats (key stats by default)
    Stats {
        /// Comma-separated stat names
        #[arg(long)]
        fields: Option<String>,
        #[arg(long)]
        all: bool,
    },
    /// List non-default config, or set values: key=value (true/false/number/string; key=null resets)
    Config { set: Vec<String> },
    /// Reality check: per-assumption DPS/EHP effects, flasks, boss presets, Full DPS makeup, unsupported lines
    Audit,
    /// Validity check: resists, attributes, reservation, mana sustain, PoB warnings, unsupported lines
    Validate,
    /// Choose the main skill group (1-based)
    MainSkill {
        group: usize,
        #[arg(long)]
        active: Option<usize>,
    },
    /// Search passive nodes by name or stat text
    FindNodes {
        query: String,
        #[arg(long, default_value_t = 25)]
        limit: usize,
    },
    /// Allocate nodes (ids or exact names), pathing through the shortest route
    Alloc {
        nodes: Vec<String>,
        /// Mastery effect id for the (single) mastery in the list (see `pob mastery <node>`)
        #[arg(long)]
        effect: Option<u32>,
        /// PoE2: allocate to weapon set 1 or 2
        #[arg(long)]
        weapon_set: Option<u8>,
    },
    /// Deallocate nodes (ids or exact names)
    Dealloc { nodes: Vec<String> },
    /// Add an item from in-game item text (file or - for stdin)
    AddItem {
        file: String,
        #[arg(long)]
        slot: Option<String>,
    },
    /// Empty an item slot
    Unequip { slot: String },
    /// Add a skill group from text: one "Gem Name 20/20 1" per line (file or -)
    AddSkill {
        file: String,
        #[arg(long)]
        main: bool,
    },
    /// Remove a skill group (1-based)
    RemoveSkill { group: usize },
    /// Set class and/or ascendancy
    Class {
        #[arg(long)]
        class: Option<String>,
        #[arg(long)]
        ascendancy: Option<String>,
    },
    /// Set character level
    Level { level: u32 },
    /// Search game data bundled with PoB: uniques, gems, bases
    Data {
        query: String,
        #[arg(long, default_value = "any")]
        kind: String,
        #[arg(long, value_enum)]
        game: Option<Game>,
        #[arg(long)]
        full: bool,
    },
    /// Export the current build
    Save {
        /// Output a PoB code instead of XML
        #[arg(long)]
        code: bool,
        #[arg(long)]
        out: Option<String>,
    },
    /// Compare two builds' key stats (uses temporary sessions)
    Compare {
        a: String,
        b: String,
        #[arg(long)]
        fields: Option<String>,
    },
    /// Run a Lua snippet inside PoB with `build` in scope (advanced)
    Lua { code: String },
    /// Everything a build UI shows in one call (stats, skills, items with mods, allocated nodes, config)
    View,
    /// Static passive tree geometry for the loaded build's tree version
    TreeLayout,
    /// Every PoB config option with current value, default and choices
    ConfigOptions,
    /// Edit a gem: level, quality, enabled, or swap it (--name)
    SetGem {
        /// Socket group index (from `pob info`/`pob view`)
        #[arg(long)]
        group: u32,
        /// Gem index within the group (1-based)
        #[arg(long)]
        gem: u32,
        #[arg(long)]
        level: Option<u32>,
        #[arg(long)]
        quality: Option<u32>,
        #[arg(long)]
        enabled: Option<bool>,
        /// Swap the gem for another one (e.g. --name "Elemental Focus"), keeping its socket
        #[arg(long)]
        name: Option<String>,
    },
    /// Enable/disable a socket group, or include/exclude it from Full DPS
    SetGroup {
        #[arg(long)]
        group: u32,
        #[arg(long)]
        enabled: Option<bool>,
        #[arg(long)]
        full_dps: Option<bool>,
    },
    /// Change log of the session (edits from the UI and the CLI, notes from the person)
    Changes {
        /// Only changes with seq greater than this
        #[arg(long, default_value_t = 0)]
        since: u64,
    },
    /// The agent's review shown in the build UI (verdict, findings, upgrades)
    Findings {
        #[command(subcommand)]
        cmd: FindingsCmd,
    },
    /// Write a self-contained static build page (the UI with embedded data)
    Report {
        #[arg(long)]
        out: String,
        /// Findings JSON file to embed (default: the findings stored for the session)
        #[arg(long)]
        findings: Option<String>,
        /// Skip the (slow) reality-check audit
        #[arg(long)]
        no_audit: bool,
        /// Also embed the top-10 node power list (read-only; adds a few seconds)
        #[arg(long)]
        power: bool,
    },
    /// List daemon sessions
    Sessions,
    // ---- Feature modules (src/cmd_*.rs): one flatten line each ----
    #[command(flatten)]
    Core(cmd_core::Cmd),
    #[command(flatten)]
    GameData(cmd_data::Cmd),
    #[command(flatten)]
    State(cmd_state::Cmd),
    #[command(flatten)]
    Whatif(cmd_whatif::Cmd),
    #[command(flatten)]
    Analysis(cmd_analysis::Cmd),
    /// Close the session
    Close,
}

#[derive(Subcommand)]
enum FindingsCmd {
    /// Store findings from a JSON file (or - for stdin)
    Set { file: String },
    /// Print the stored findings (null if none)
    Show,
}

fn main() {
    let cli = Cli::parse();
    match run(cli) {
        Ok(v) => match v {
            Value::String(s) => println!("{s}"),
            other => println!("{}", serde_json::to_string_pretty(&other).unwrap()),
        },
        Err(e) => {
            println!("{}", serde_json::to_string_pretty(&json!({ "error": format!("{e:#}") })).unwrap());
            std::process::exit(1);
        }
    }
}

fn read_input(file: &str) -> Result<String> {
    if file == "-" {
        let mut s = String::new();
        std::io::Read::read_to_string(&mut std::io::stdin(), &mut s)?;
        Ok(s)
    } else {
        std::fs::read_to_string(file).with_context(|| format!("reading {file}"))
    }
}

use pobcode::detect_game;

fn parse_value(s: &str) -> Value {
    match s {
        "true" => json!(true),
        "false" => json!(false),
        "null" => Value::Null,
        _ => s.parse::<f64>().map(|f| json!(f)).unwrap_or_else(|_| json!(s)),
    }
}

fn fields_arg(f: &Option<String>) -> Value {
    match f {
        Some(s) => json!({ "fields": s.split(',').map(str::trim).collect::<Vec<_>>() }),
        None => json!({}),
    }
}

/// Note whether PoB's numbers can be trusted for the loaded build.
fn calc_validity(game: Game, info: &Value) -> Value {
    let pin = pob::pin(game).ok();
    let build_tree = info["tree_version"].as_str().unwrap_or("");
    let latest = info["pob_latest_tree"].as_str().unwrap_or("");
    let mut notes = Vec::new();
    if !build_tree.is_empty() && !latest.is_empty() && build_tree != latest {
        notes.push(format!("build uses tree {build_tree}, PoB's latest is {latest}: an old tree version, numbers may not reflect the current patch"));
    }
    let unsupported: usize = info["items"].as_array().map(|a| a.iter().filter_map(|i| i["ignored_lines"].as_u64()).sum::<u64>() as usize).unwrap_or(0);
    if unsupported > 0 {
        notes.push(format!("{unsupported} item mod line(s) not understood by PoB; run `pob audit`"));
    }
    if let Some(p) = &pin {
        if let Some(n) = &p.notes {
            notes.push(format!("pinned PoB targets game version {}: {n}", p.game_version));
        }
    }
    json!({ "pob_targets_game_version": pin.map(|p| p.game_version), "build_tree": build_tree, "pob_latest_tree": latest, "notes": notes,
        "reminder": "Run `poe-agent version-check` to confirm the live game version matches." })
}

fn run(cli: Cli) -> Result<Value> {
    match cli.cmd {
        Cmd::Code { cmd } => match cmd {
            CodeCmd::Decode { build } => Ok(Value::String(pobcode::resolve(&build)?)),
            CodeCmd::Encode { file } => Ok(Value::String(pobcode::encode(&read_input(&file)?)?)),
        },
        Cmd::Summary { build } => {
            let xml = pobcode::resolve(&build)?;
            pobcode::check_xml(&xml)?;
            let mut v = buildxml::summarize(&xml)?;
            v["game"] = json!(detect_game(&xml).as_str());
            Ok(v)
        }
        Cmd::Luafix { file } => Ok(Value::String(luafix::transpile(&read_input(&file)?))),
        Cmd::Daemon { cmd } => match cmd {
            DaemonCmd::Run { idle_secs } => {
                daemon::run(idle_secs)?;
                Ok(Value::Null)
            }
            DaemonCmd::Status => Ok(daemon::status()),
            DaemonCmd::Stop => daemon::stop(),
        },
        Cmd::VersionCheck => version_check(),
        Cmd::Paths => Ok(json!({ "home": pob::home(), "poe1_pob": pob::checkout_dir(Game::Poe1), "poe2_pob": pob::checkout_dir(Game::Poe2),
            "cache": pob::home().join("cache"), "notes": pob::home().join("notes") })),
        Cmd::Notes { cmd } => notes_cmd(cmd),
        Cmd::Market { cmd } => market_cmd(cmd),
        Cmd::Pob { session, cmd } => pob_cmd(&session, cmd),
        Cmd::Ui { session, no_open } => ui_cmd(&session, no_open),
    }
}

/// Make sure the daemon runs and has the session, then print (and open) the UI URL.
fn ui_cmd(session: &str, no_open: bool) -> Result<Value> {
    let sessions = daemon::call(session, None, "sessions", json!({}))?;
    let names: Vec<&str> = sessions.as_array().map(|a| a.iter().filter_map(|s| s["session"].as_str()).filter(|s| !s.starts_with('_')).collect()).unwrap_or_default();
    if !names.contains(&session) {
        let open = if names.is_empty() { "none".to_string() } else { names.join(", ") };
        bail!("session '{session}' has no build loaded (open sessions: {open}). Load one first: poe-agent pob load <code|link|file> --session {session}");
    }
    let info = daemon::read_info().ok_or_else(|| anyhow!("daemon info missing"))?;
    let url = format!("http://127.0.0.1:{}/ui?t={}&session={}", info["port"], info["token"].as_str().unwrap_or(""), urlencoding::encode(session));
    let opened = !no_open && open_browser(&url);
    Ok(json!({ "url": url, "session": session, "opened": opened }))
}

/// Best effort: hand the URL to the desktop's opener. Never fails the command.
fn open_browser(url: &str) -> bool {
    use std::process::{Command, Stdio};
    let mut cmd = if cfg!(target_os = "macos") {
        let mut c = Command::new("open");
        c.arg(url);
        c
    } else if cfg!(windows) {
        let mut c = Command::new("cmd");
        c.args(["/C", "start", ""]).arg(url);
        c
    } else {
        let mut c = Command::new("xdg-open");
        c.arg(url);
        c
    };
    cmd.stdin(Stdio::null()).stdout(Stdio::null()).stderr(Stdio::null()).spawn().is_ok()
}

fn read_findings(file: &str) -> Result<Value> {
    let v: Value = serde_json::from_str(&read_input(file)?).context("findings must be valid JSON")?;
    if !v.is_object() {
        bail!("findings must be a JSON object (verdict, confidence, summary, findings, upgrades, realistic)");
    }
    Ok(v)
}

/// Drop the daemon's `_session`/`_game` bookkeeping keys from a result.
fn strip_meta(mut v: Value) -> Value {
    if let Value::Object(o) = &mut v {
        o.remove("_session");
        o.remove("_game");
    }
    v
}

fn market_cmd(cmd: MarketCmd) -> Result<Value> {
    match cmd {
        MarketCmd::Leagues { game } => market::leagues(game),
        MarketCmd::Price { query, game, league, limit } => market::price(game, league.as_deref(), &query, limit),
        MarketCmd::Raw { path } => market::raw(&path),
        MarketCmd::TradeUrl { game, league, name, base, max_price, currency, query } => {
            let league = market::resolve_league(game, league.as_deref())?;
            let q = match query {
                Some(q) => serde_json::from_str(&q).context("--query must be JSON")?,
                None => {
                    if name.is_none() && base.is_none() {
                        bail!("give --name, --base or --query");
                    }
                    market::simple_query(game, name.as_deref(), base.as_deref(), max_price, &currency)
                }
            };
            let url = market::trade_url(game, &league, q.clone())?;
            Ok(json!({ "url": url, "league": league, "query": q,
                "note": "Open in a browser. poe-agent does not query the trade API itself." }))
        }
    }
}

fn pob_cmd(session: &str, cmd: PobCmd) -> Result<Value> {
    let call = |cmd: &str, args: Value| daemon::call(session, None, cmd, args);
    match cmd {
        PobCmd::Setup { game, git_ref, force } => pob::setup(game, git_ref, force),
        PobCmd::Status => Ok(json!({ "poe1": pob::status(Game::Poe1), "poe2": pob::status(Game::Poe2), "daemon": daemon::status() })),
        PobCmd::Load { build, game, name } => {
            let xml = pobcode::resolve(&build)?;
            pobcode::check_xml(&xml)?;
            let game = game.unwrap_or_else(|| detect_game(&xml));
            let loaded = daemon::call(session, Some(game), "load_xml", json!({ "xml": xml, "name": name }))?;
            let info = call("info", json!({}))?;
            Ok(json!({ "loaded": loaded, "game": game.as_str(), "calc_validity": calc_validity(game, &info), "info": info }))
        }
        PobCmd::New { game, class, ascendancy } => {
            daemon::call(session, Some(game), "new_build", json!({ "class": class, "ascendancy": ascendancy }))
        }
        PobCmd::Info => {
            let info = call("info", json!({}))?;
            let game = info["_game"].as_str().map(Game::parse).transpose()?.unwrap_or(Game::Poe1);
            Ok(json!({ "calc_validity": calc_validity(game, &info), "info": info }))
        }
        PobCmd::Stats { fields, all } => {
            let mut args = fields_arg(&fields);
            if all {
                args["all"] = json!(true);
            }
            call("stats", args)
        }
        PobCmd::Config { set } => {
            if set.is_empty() {
                return call("config_list", json!({}));
            }
            let mut values = Map::new();
            for kv in set {
                let (k, v) = kv.split_once('=').ok_or_else(|| anyhow!("expected key=value, got {kv}"))?;
                values.insert(k.to_string(), parse_value(v));
            }
            call("set_config", json!({ "values": values }))?;
            call("stats", json!({}))
        }
        PobCmd::Audit => call("audit", json!({})),
        PobCmd::Validate => call("validate", json!({})),
        PobCmd::MainSkill { group, active } => call("set_main_skill", json!({ "group_index": group, "active_index": active })),
        PobCmd::FindNodes { query, limit } => call("find_nodes", json!({ "query": query, "limit": limit })),
        PobCmd::Alloc { nodes, effect, weapon_set } => {
            let mut args = json!({ "nodes": nodes });
            if let Some(e) = effect {
                args["effect"] = json!(e);
            }
            if let Some(w) = weapon_set {
                args["weapon_set"] = json!(w);
            }
            call("alloc_nodes", args)
        }
        PobCmd::Dealloc { nodes } => call("dealloc_nodes", json!({ "nodes": nodes })),
        PobCmd::AddItem { file, slot } => call("add_item", json!({ "text": read_input(&file)?, "slot": slot })),
        PobCmd::Unequip { slot } => call("unequip", json!({ "slot": slot })),
        PobCmd::AddSkill { file, main } => call("add_skill_group", json!({ "text": read_input(&file)?, "main": main })),
        PobCmd::RemoveSkill { group } => call("remove_skill_group", json!({ "group_index": group })),
        PobCmd::Class { class, ascendancy } => call("set_class", json!({ "class": class, "ascendancy": ascendancy })),
        PobCmd::Level { level } => call("set_level", json!({ "level": level })),
        PobCmd::Data { query, kind, game, full } => {
            // Data search works without a loaded build; spin up a session for the game if needed.
            let args = json!({ "query": query, "kind": kind, "full": full });
            match game {
                Some(g) => daemon::call(&format!("_data_{}", g.as_str()), Some(g), "search_data", args),
                None => call("search_data", args),
            }
        }
        PobCmd::Save { code, out } => {
            let xml = call("save_xml", json!({}))?["xml"].as_str().unwrap_or("").to_string();
            let text = if code { pobcode::encode(&xml)? } else { xml };
            match out {
                Some(path) => {
                    std::fs::write(&path, &text)?;
                    Ok(json!({ "written": path, "bytes": text.len() }))
                }
                None => Ok(Value::String(text)),
            }
        }
        PobCmd::Compare { a, b, fields } => {
            let mut res = Map::new();
            let mut stats = Vec::new();
            for (label, input) in [("a", &a), ("b", &b)] {
                let xml = pobcode::resolve(input)?;
                let game = detect_game(&xml);
                let s = format!("_cmp_{label}");
                daemon::call(&s, Some(game), "load_xml", json!({ "xml": xml }))?;
                stats.push(daemon::call(&s, None, "stats", fields_arg(&fields))?);
                res.insert(label.into(), buildxml::summarize(&xml).map(|v| json!({ "class": v["className"], "ascendancy": v["ascendClassName"], "level": v["level"] })).unwrap_or(Value::Null));
            }
            let mut diff = Map::new();
            if let (Value::Object(sa), Value::Object(sb)) = (&stats[0], &stats[1]) {
                for (k, va) in sa {
                    if k.starts_with('_') {
                        continue;
                    }
                    let vb = sb.get(k).cloned().unwrap_or(Value::Null);
                    if let (Some(x), Some(y)) = (va.as_f64(), vb.as_f64()) {
                        if (x - y).abs() > 1e-9 {
                            let pct = if x.abs() > 1e-9 { ((y - x) / x.abs() * 1000.0).round() / 10.0 } else { 0.0 };
                            diff.insert(k.clone(), json!({ "a": x, "b": y, "pct": pct }));
                        }
                    }
                }
            }
            res.insert("stat_diff".into(), Value::Object(diff));
            Ok(Value::Object(res))
        }
        PobCmd::Lua { code } => call("lua", json!({ "code": code })),
        PobCmd::View => call("view", json!({})),
        PobCmd::TreeLayout => call("tree_layout", json!({})),
        PobCmd::ConfigOptions => call("config_options", json!({})),
        PobCmd::SetGem { group, gem, level, quality, enabled, name } => call(
            "set_gem",
            json!({ "group_index": group, "gem_index": gem, "level": level, "quality": quality, "enabled": enabled, "name": name }),
        ),
        PobCmd::SetGroup { group, enabled, full_dps } => call(
            "set_group",
            json!({ "group_index": group, "enabled": enabled, "include_full_dps": full_dps }),
        ),
        PobCmd::Changes { since } => call("changes", json!({ "since": since })),
        PobCmd::Findings { cmd } => match cmd {
            FindingsCmd::Set { file } => call("findings_set", json!({ "findings": read_findings(&file)? })),
            FindingsCmd::Show => call("findings_get", json!({})),
        },
        PobCmd::Report { out, findings, no_audit, power } => {
            let view = strip_meta(call("view", json!({}))?);
            let tree = strip_meta(call("tree_layout", json!({}))?);
            let config = call("config_options", json!({}))?;
            let mut boot = json!({ "mode": "static", "generated": changelog::now_iso(), "view": view, "tree": tree, "config": config });
            if !no_audit {
                match call("audit", json!({})) {
                    Ok(a) => boot["audit"] = strip_meta(a),
                    Err(e) => eprintln!("audit failed, report has no reality check: {e:#}"),
                }
            }
            match call("validate", json!({})) {
                Ok(v) => boot["validate"] = strip_meta(v),
                Err(e) => eprintln!("validate failed, report has no build checks: {e:#}"),
            }
            if power {
                use cmd_whatif::{Kind, Metric, Sort};
                let cmd = cmd_whatif::Cmd::Power { metric: Metric::Both, top: 10, max_cost: None, kind: Kind::Major, sort: Sort::PerPoint, verify: 0 };
                match cmd_whatif::run(cmd, session) {
                    Ok(p) => boot["power"] = p,
                    Err(e) => eprintln!("node power failed, report has no power list: {e:#}"),
                }
            }
            let findings = match findings {
                Some(f) => read_findings(&f)?,
                None => call("findings_get", json!({}))?,
            };
            if !findings.is_null() {
                boot["findings"] = findings;
            }
            let xml = call("save_xml", json!({}))?["xml"].as_str().unwrap_or("").to_string();
            boot["code"] = json!(pobcode::encode(&xml)?);
            boot["changes"] = call("changes", json!({}))?["changes"].clone();
            let html = webui::inject_boot(webui::APP_HTML, &boot)?;
            std::fs::write(&out, &html).with_context(|| format!("writing {out}"))?;
            Ok(json!({ "written": out, "bytes": html.len(), "audit": boot.get("audit").is_some(), "findings": boot.get("findings").is_some(),
                "validate": boot.get("validate").is_some(), "power": boot.get("power").is_some(),
                "changes": boot["changes"].as_array().map(|a| a.len()).unwrap_or(0) }))
        }
        PobCmd::Sessions => daemon::call(session, None, "sessions", json!({})),
        // ---- Feature modules: one arm each ----
        PobCmd::Core(c) => cmd_core::run(c, session),
        PobCmd::GameData(c) => cmd_data::run(c, session),
        PobCmd::State(c) => cmd_state::run(c, session),
        PobCmd::Whatif(c) => cmd_whatif::run(c, session),
        PobCmd::Analysis(c) => cmd_analysis::run(c, session),
        PobCmd::Close => daemon::call(session, None, "close", json!({})),
    }
}

fn version_check() -> Result<Value> {
    let mut out = Map::new();
    for game in [Game::Poe1, Game::Poe2] {
        let pin = pob::pin(game)?;
        let repo = pin.repo.trim_end_matches(".git").replace("https://github.com/", "");
        let _ = &repo;
        let latest = latest_tag(&pin.repo, &pin.git_ref)
            .map(|t| json!({ "tag": t, "source": "git ls-remote" }))
            .unwrap_or_else(|e| json!({ "error": format!("{e:#}") }));
        let leagues = market::leagues(game).unwrap_or_else(|e| json!({ "error": format!("{e:#}") }));
        let installed = pob::status(game);
        let stale = latest["tag"].as_str().is_some_and(|t| t != pin.git_ref);
        out.insert(
            game.as_str().into(),
            json!({ "pinned": { "ref": pin.git_ref, "game_version": pin.game_version, "notes": pin.notes },
                    "installed": installed["meta"], "latest_release": latest, "pin_is_behind_latest": stale,
                    "leagues_poe_ninja": leagues }),
        );
    }
    out.insert("advice".into(), json!("If a newer PoB release exists, follow workflows/patch-sync.md. If the game patched but PoB did not, treat PoB numbers as approximate and say so."));
    Ok(Value::Object(out))
}

/// Highest vX.Y.Z tag of a git remote with the same major version as the pin
/// (no GitHub API, no rate limits; the PoE2 repo also carries old v2.x PoE1 tags).
fn latest_tag(repo: &str, pinned: &str) -> Result<String> {
    let major = pinned.trim_start_matches('v').split('.').next().and_then(|m| m.parse::<u64>().ok());
    let out = std::process::Command::new("git").args(["ls-remote", "--tags", "--refs", repo]).output()?;
    if !out.status.success() {
        bail!("git ls-remote failed: {}", String::from_utf8_lossy(&out.stderr));
    }
    let text = String::from_utf8_lossy(&out.stdout);
    let mut best: Option<(Vec<u64>, String)> = None;
    for line in text.lines() {
        let Some(tag) = line.split("refs/tags/").nth(1) else { continue };
        let Some(ver) = tag.strip_prefix('v') else { continue };
        let parts: Option<Vec<u64>> = ver.split('.').map(|p| p.parse().ok()).collect();
        if let Some(parts) = parts {
            if major.is_some_and(|m| parts.first() != Some(&m)) {
                continue;
            }
            if best.as_ref().is_none_or(|(b, _)| parts > *b) {
                best = Some((parts, tag.to_string()));
            }
        }
    }
    best.map(|(_, t)| t).ok_or_else(|| anyhow!("no version tags found"))
}

fn notes_path(game: Game) -> std::path::PathBuf {
    pob::home().join("notes").join(format!("{}.jsonl", game.as_str()))
}

fn notes_cmd(cmd: NotesCmd) -> Result<Value> {
    match cmd {
        NotesCmd::Add { game, version, tier, source, topic, text } => {
            if !(1..=4).contains(&tier) {
                bail!("tier must be 1-4");
            }
            let path = notes_path(game);
            std::fs::create_dir_all(path.parent().unwrap())?;
            let date = std::process::Command::new("date").arg("+%Y-%m-%d").output().ok()
                .map(|o| String::from_utf8_lossy(&o.stdout).trim().to_string()).unwrap_or_default();
            let entry = json!({ "date": date, "game_version": version, "tier": tier, "source": source, "topic": topic, "text": text,
                "verified": tier <= 2 });
            let mut f = std::fs::OpenOptions::new().create(true).append(true).open(&path)?;
            use std::io::Write;
            writeln!(f, "{entry}")?;
            Ok(json!({ "added": entry, "file": path }))
        }
        NotesCmd::Show { game, version } => {
            let path = notes_path(game);
            let text = std::fs::read_to_string(&path).unwrap_or_default();
            let notes: Vec<Value> = text
                .lines()
                .filter_map(|l| serde_json::from_str::<Value>(l).ok())
                .filter(|n| version.as_deref().is_none_or(|v| n["game_version"].as_str() == Some(v)))
                .collect();
            Ok(json!({ "file": path, "count": notes.len(), "notes": notes,
                "reminder": "Tier 3-4 notes are unverified signal; re-check before stating them as fact." }))
        }
    }
}
