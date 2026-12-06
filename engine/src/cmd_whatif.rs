//! What-if analysis, passive node power and weighted trade-search URLs.
//!
//! All commands here are READ-ONLY (not in `changelog::UI_COMMANDS`): the bridge side
//! (`lua/ext/whatif.lua`) evaluates changes with PoB's misc calculator and restores anything it
//! touched. On top of that this module checks the session's full stat output before and after
//! every call (`build_unchanged`), and `--verify` repeats the change for real in a scratch session
//! to compare PoB's real numbers with the what-if prediction.

use anyhow::{Result, anyhow, bail};
use base64::Engine;
use clap::{Subcommand, ValueEnum};
use flate2::Compression;
use flate2::write::GzEncoder;
use serde_json::{Map, Value, json};
use std::io::Write;

use crate::daemon;
use crate::market;
use crate::pob::Game;

const VERIFY_SESSION: &str = "_whatif_verify";

#[derive(Clone, Copy, ValueEnum, PartialEq, Debug)]
pub enum Metric {
    Dps,
    Ehp,
    Both,
}

#[derive(Clone, Copy, ValueEnum, PartialEq, Debug)]
pub enum Kind {
    /// Notables only
    Notable,
    /// Keystones only
    Keystone,
    /// Notables and keystones
    Major,
    /// Every passive (notables, keystones, small nodes); slower
    All,
}

#[derive(Clone, Copy, ValueEnum, PartialEq, Debug)]
pub enum Sort {
    /// Gain divided by points spent (path cost)
    PerPoint,
    /// Total gain
    Total,
}

#[derive(Subcommand)]
pub enum Cmd {
    /// Rank unallocated passives by the gain of allocating each with its path (PoB's fast calculator; read-only)
    Power {
        /// dps: % DPS gain; ehp: % TotalEHP gain; both: sum of the two percentages
        #[arg(long, value_enum, default_value = "both")]
        metric: Metric,
        #[arg(long, default_value_t = 15)]
        top: usize,
        /// Only nodes reachable with at most this many points (default: 6 for --kind all, unbounded otherwise)
        #[arg(long)]
        max_cost: Option<u32>,
        #[arg(long, value_enum, default_value = "major")]
        kind: Kind,
        #[arg(long, value_enum, default_value = "per-point")]
        sort: Sort,
        /// Re-check the top N results with a real allocation in a scratch session (e.g. 3)
        #[arg(long, default_value_t = 0)]
        verify: usize,
    },
    /// Evaluate a change without applying it: before / after / delta of key stats
    WhatIf {
        #[command(subcommand)]
        cmd: WhatIfCmd,
    },
    /// Weighted trade-site search URL for an upgrade in a slot, with PoB's stat weights (URL only; never contacts the trade site)
    TradeQuery {
        /// Item slot, e.g. "Helmet", "Ring 1", "Weapon 1", "Body Armour"
        #[arg(long)]
        slot: String,
        #[arg(long)]
        max_price: Option<f64>,
        #[arg(long, default_value = "divine")]
        currency: String,
        /// League (default: current challenge league from poe.ninja)
        #[arg(long)]
        league: Option<String>,
        /// Stat weights as Stat=weight pairs (PoB default: FullDPS=1,TotalEHP=0.5)
        #[arg(long)]
        weights: Option<String>,
        /// securable (instant buyout), available, onlineleague, online, any
        #[arg(long, default_value = "securable")]
        status: String,
        #[arg(long)]
        include_corrupted: bool,
        /// Jewel slots: Base, Abyss or Any (PoE1); Base or Radius (PoE2)
        #[arg(long)]
        jewel_type: Option<String>,
        /// How many weights to list in the output (the URL always carries PoB's full selection)
        #[arg(long, default_value_t = 15)]
        show: usize,
    },
}

#[derive(Subcommand)]
pub enum WhatIfCmd {
    /// Equip an item (in-game item text from a file, or - for stdin) in a slot
    Item {
        file: String,
        /// Default: the first slot the item fits
        #[arg(long)]
        slot: Option<String>,
        /// Also apply it for real in a scratch session and compare
        #[arg(long)]
        verify: bool,
    },
    /// Allocate nodes (ids or exact names) with their paths
    Alloc {
        nodes: Vec<String>,
        #[arg(long)]
        verify: bool,
    },
    /// Deallocate nodes (ids or exact names) and everything depending on them
    Dealloc {
        nodes: Vec<String>,
        #[arg(long)]
        verify: bool,
    },
    /// Change a gem: level, quality, enabled, or swap it for another gem by name
    Gem {
        #[arg(long)]
        group: u32,
        #[arg(long)]
        gem: u32,
        #[arg(long)]
        level: Option<u32>,
        #[arg(long)]
        quality: Option<u32>,
        #[arg(long)]
        enabled: Option<bool>,
        /// Replace the gem with this one
        #[arg(long)]
        name: Option<String>,
        #[arg(long)]
        verify: bool,
    },
    /// Change config options: key=value (true/false/number/string; key=null resets)
    Config {
        set: Vec<String>,
        #[arg(long)]
        verify: bool,
    },
}

pub fn run(cmd: Cmd, session: &str) -> Result<Value> {
    match cmd {
        Cmd::Power { metric, top, max_cost, kind, sort, verify } => power(session, metric, top, max_cost, kind, sort, verify),
        Cmd::WhatIf { cmd } => what_if(session, cmd),
        Cmd::TradeQuery { slot, max_price, currency, league, weights, status, include_corrupted, jewel_type, show } => {
            let weights = parse_weights(weights.as_deref())?;
            let args = json!({ "slot": slot, "max_price": max_price, "currency": currency, "weights": weights, "status": status,
                "include_corrupted": include_corrupted, "jewel_type": jewel_type });
            let mut res = guarded(session, "whatif_trade_weights", args)?;
            let game = Game::parse(res["game"].as_str().unwrap_or("poe1"))?;
            let league = market::resolve_league(game, league.as_deref())?;
            let url = trade_search_url(game, &league, &res["query"])?;
            if let Some(w) = res["weights"].as_array_mut() {
                let total = w.len();
                w.truncate(show);
                res["weights_total"] = json!(total);
            }
            let inner = res["query"].get("query").unwrap_or(&res["query"]).clone();
            let in_url: Vec<String> = inner["stats"][0]["filters"].as_array().into_iter().flatten()
                .filter_map(|f| f["id"].as_str().map(String::from)).collect();
            res["url_weight_filters"] = json!(in_url.len());
            res["url_min_weight"] = inner["stats"][0]["value"]["min"].clone();
            res["url"] = json!(url);
            res["league"] = json!(league);
            res["network"] = json!("none: the URL is built locally from PoB's bundled data; the trade site was not contacted");
            res["url_format"] = json!(match game {
                Game::Poe1 => "PoB 2.69 TradeQuery: /trade/search/<league>/<base64url(gzip(query JSON))>",
                Game::Poe2 => "PoB-PoE2 TradeQuery: /trade2/search/poe2/<league>?q=<url-encoded {query, sort, engine} JSON>",
            });
            Ok(res)
        }
    }
}

// ---------------------------------------------------------------------------
// Bridge calls with a before/after check of the whole stat output
// ---------------------------------------------------------------------------

fn all_stats(session: &str) -> Result<Value> {
    let mut v = daemon::call(session, None, "stats", json!({ "all": true }))?;
    strip_meta(&mut v);
    Ok(v)
}

fn strip_meta(v: &mut Value) {
    if let Value::Object(o) = v {
        o.retain(|k, _| !k.starts_with('_'));
    }
}

/// Run a read-only bridge command and prove the session's build did not change: identical saved
/// XML and full stat output before and after, and every `restored` proof from the bridge true.
pub fn guarded(session: &str, cmd: &str, args: Value) -> Result<Value> {
    let xml = |s: &str| -> Result<Value> { Ok(daemon::call(s, None, "save_xml", json!({}))?["xml"].clone()) };
    let (xml_before, before) = (xml(session)?, all_stats(session)?);
    let mut res = daemon::call(session, None, cmd, args).map_err(|e| anyhow!(clean_error(&format!("{e:#}"))))?;
    strip_meta(&mut res);
    let unchanged = before == all_stats(session)? && xml_before == xml(session)?;
    let proofs_ok = res["restored"].as_object().is_none_or(|o| o.values().all(|v| v == &json!(true)));
    if !unchanged || !proofs_ok {
        bail!("internal error: {cmd} did not leave the build as found (restored: {}); please report this", res["restored"]);
    }
    res["build_unchanged"] = json!(true);
    Ok(res)
}

fn what_if(session: &str, cmd: WhatIfCmd) -> Result<Value> {
    let (bridge_cmd, args, real_cmd, verify) = match cmd {
        WhatIfCmd::Item { file, slot, verify } => {
            let text = crate::read_input(&file)?;
            let args = json!({ "text": text, "slot": slot });
            ("whatif_item", args.clone(), Some(("add_item", args)), verify)
        }
        WhatIfCmd::Alloc { nodes, verify } => {
            let args = json!({ "nodes": nodes });
            ("whatif_alloc", args.clone(), Some(("alloc_nodes", args)), verify)
        }
        WhatIfCmd::Dealloc { nodes, verify } => {
            let args = json!({ "nodes": nodes });
            ("whatif_dealloc", args.clone(), Some(("dealloc_nodes", args)), verify)
        }
        WhatIfCmd::Gem { group, gem, level, quality, enabled, name, verify } => {
            let args = json!({ "group_index": group, "gem_index": gem, "level": level, "quality": quality, "enabled": enabled, "name": name });
            ("whatif_gem", args.clone(), Some(("set_gem", args)), verify)
        }
        WhatIfCmd::Config { set, verify } => {
            let (values, reset) = parse_config(&set)?;
            let mut real_values = values.clone();
            for k in &reset {
                real_values.insert(k.clone(), Value::Null);
            }
            let args = json!({ "values": values, "reset": reset });
            ("whatif_config", args, Some(("set_config", json!({ "values": real_values }))), verify)
        }
    };
    let mut res = guarded(session, bridge_cmd, args)?;
    res["delta"] = stat_delta(&res["before"], &res["after"]);
    if verify {
        res["verification"] = match real_cmd {
            // equip in the slot the what-if picked (add_item without a slot only adds to the list)
            Some(("add_item", mut args)) => {
                args["slot"] = res["slot"].clone();
                verify_real(session, vec![("add_item", args)], &res["before"], &res["after"])?
            }
            // a swap: set the gem id the way PoB's gem picker does, then set_gem re-processes the
            // group (ProcessSocketGroup resolves gemData from gemId) and recalculates
            Some(("set_gem", mut args)) if res["gem_after"]["gem_id"].is_string() => {
                let a = &res["gem_after"];
                let code = format!(
                    "local g = build.skillsTab.socketGroupList[{}].gemList[{}]; g.gemId = {}; g.skillId = nil; g.nameSpec = {}",
                    args["group_index"], args["gem_index"], lua_str(a["gem_id"].as_str().unwrap_or("")), lua_str(a["name"].as_str().unwrap_or("")));
                args["level"] = a["level"].clone();
                args["quality"] = a["quality"].clone();
                verify_real(session, vec![("lua", json!({ "code": code })), ("set_gem", args)], &res["before"], &res["after"])?
            }
            Some((cmd, args)) => verify_real(session, vec![(cmd, args)], &res["before"], &res["after"])?,
            None => Value::Null,
        };
    }
    Ok(res)
}

// ---------------------------------------------------------------------------
// Verification in a scratch session: apply for real, compare deltas
// ---------------------------------------------------------------------------

fn load_scratch(session: &str) -> Result<Value> {
    let saved = daemon::call(session, None, "save_xml", json!({}))?;
    let game = Game::parse(saved["_game"].as_str().unwrap_or("poe1"))?;
    let xml = saved["xml"].as_str().ok_or_else(|| anyhow!("save_xml returned no xml"))?;
    daemon::call(VERIFY_SESSION, Some(game), "load_xml", json!({ "xml": xml, "name": "whatif-verify" }))?;
    Ok(json!(xml))
}

pub fn stats_for(session: &str, keys: &[String]) -> Result<Value> {
    let mut v = daemon::call(session, None, "stats", json!({ "fields": keys }))?;
    if let Some(m) = v.get("Minion").and_then(|m| m.get("CombinedDPS")).cloned() {
        v["MinionDPS"] = m;
    }
    strip_meta(&mut v);
    Ok(v)
}

fn stat_keys(v: &Value) -> Vec<String> {
    v.as_object().map(|o| o.keys().cloned().collect()).unwrap_or_default()
}

/// Compare predicted (calcFunc) and real (applied) deltas per stat.
pub fn compare_deltas(pred_before: &Value, pred_after: &Value, real_before: &Value, real_after: &Value) -> Value {
    let mut stats = Map::new();
    let mut max_err: f64 = 0.0;
    let mut compared = 0;
    for k in stat_keys(pred_after).into_iter().chain(stat_keys(real_after)) {
        if stats.contains_key(&k) {
            continue;
        }
        let f = |v: &Value| v.get(&k).and_then(Value::as_f64);
        let (Some(pb), Some(pa), Some(rb), Some(ra)) = (f(pred_before), f(pred_after), f(real_before), f(real_after)) else { continue };
        let (pd, rd) = (pa - pb, ra - rb);
        compared += 1;
        // relative to the stat's magnitude: float noise between two PoB passes is ~1e-12 (in
        // practice the fixtures match bit for bit)
        let err = (pd - rd).abs() / pb.abs().max(ra.abs()).max(1.0);
        max_err = max_err.max(err);
        if pd.abs() > 1e-9 || rd.abs() > 1e-9 {
            stats.insert(k, json!({ "predicted": pd, "real": rd }));
        }
    }
    json!({ "max_relative_error": max_err, "match": compared > 0 && max_err < 1e-9, "compared": compared, "deltas": stats })
}

fn lua_str(s: &str) -> String {
    format!("{:?}", s) // Rust debug quoting is a valid Lua string literal for plain names
}

fn verify_real(session: &str, steps: Vec<(&str, Value)>, pred_before: &Value, pred_after: &Value) -> Result<Value> {
    load_scratch(session)?;
    let keys = stat_keys(pred_after);
    let res = (|| -> Result<Value> {
        let real_before = stats_for(VERIFY_SESSION, &keys)?;
        let mut failed = None;
        let mut cmds = Vec::new();
        for (cmd, args) in steps {
            let applied = daemon::call(VERIFY_SESSION, None, cmd, args)?;
            if let Some(f) = applied.get("failed").filter(|f| f.as_array().is_some_and(|a| !a.is_empty())) {
                failed = Some(f.clone());
            }
            cmds.push(cmd);
        }
        let real_after = stats_for(VERIFY_SESSION, &keys)?;
        let mut cmp = compare_deltas(pred_before, pred_after, &real_before, &real_after);
        cmp["real_command"] = json!(cmds.join(" + "));
        if let Some(f) = failed {
            cmp["real_failed"] = f;
        }
        Ok(cmp)
    })();
    let _ = daemon::call(VERIFY_SESSION, None, "close", json!({}));
    res
}

/// Real alloc -> stats -> dealloc (restore) for each node in a scratch session.
fn verify_power(session: &str, picks: &[Value], base: &Value) -> Result<Value> {
    load_scratch(session)?;
    let keys = stat_keys(base);
    let res = (|| -> Result<Vec<Value>> {
        let real_base = stats_for(VERIFY_SESSION, &keys)?;
        let mut out = Vec::new();
        let allocated = || -> Result<Vec<i64>> {
            let v = daemon::call(VERIFY_SESSION, None, "view", json!({}))?;
            Ok(v["allocated"].as_array().into_iter().flatten().filter_map(Value::as_i64).collect())
        };
        for p in picks {
            let id = p["id"].clone();
            let before_ids = allocated()?;
            let alloc = daemon::call(VERIFY_SESSION, None, "alloc_nodes", json!({ "nodes": [id.to_string()] }))?;
            let real_after = stats_for(VERIFY_SESSION, &keys)?;
            let mut cmp = compare_deltas(base, &p["after"], &real_base, &real_after);
            // dealloc exactly what the real alloc added (PoB may break a path tie differently), target first
            let mut added: Vec<i64> = allocated()?.into_iter().filter(|n| !before_ids.contains(n)).collect();
            added.sort_by_key(|n| Some(*n) != id.as_i64());
            let mut predicted: Vec<i64> = p["path"].as_array().into_iter().flatten().filter_map(Value::as_i64).collect();
            predicted.sort();
            let mut real_path = added.clone();
            real_path.sort();
            cmp["real_path"] = json!(added);
            cmp["same_path"] = json!(real_path == predicted);
            let refs: Vec<String> = added.iter().map(|n| n.to_string()).collect();
            daemon::call(VERIFY_SESSION, None, "dealloc_nodes", json!({ "nodes": refs }))?;
            let restored = stats_for(VERIFY_SESSION, &keys)?;
            cmp["id"] = id;
            cmp["name"] = p["name"].clone();
            cmp["real_points_used"] = alloc["points_used"].clone();
            cmp["restored_after_dealloc"] = json!(restored == real_base);
            if restored != real_base {
                cmp["not_restored"] = stat_delta(&real_base, &restored);
            }
            out.push(cmp);
        }
        Ok(out)
    })();
    let _ = daemon::call(VERIFY_SESSION, None, "close", json!({}));
    Ok(json!({ "method": "scratch session: real alloc_nodes -> stats -> dealloc_nodes (the nodes it added) -> stats", "results": res? }))
}

// ---------------------------------------------------------------------------
// power
// ---------------------------------------------------------------------------

fn power(session: &str, metric: Metric, top: usize, max_cost: Option<u32>, kind: Kind, sort: Sort, verify: usize) -> Result<Value> {
    let kind_s = kind.to_possible_value().map(|v| v.get_name().to_string()).unwrap_or_default();
    let max_cost = max_cost.or(if kind == Kind::All { Some(6) } else { None });
    let started = std::time::Instant::now();
    let raw = guarded(session, "whatif_power", json!({ "kind": kind_s, "max_cost": max_cost }))?;
    let full = raw["dps_stat"].as_str().is_some_and(|s| s == "FullDPS");
    let ranked = rank(&raw["base"], raw["candidates"].as_array().map(Vec::as_slice).unwrap_or(&[]), metric, sort, full, top);
    let mut res = json!({
        "metric": format!("{metric:?}").to_lowercase(),
        "score": match metric {
            Metric::Dps => "DPS gain in %",
            Metric::Ehp => "TotalEHP gain in %",
            Metric::Both => "DPS gain % + TotalEHP gain %",
        },
        "dps_stat": raw["dps_stat"], "sort": format!("{sort:?}"), "kind": kind_s, "max_cost": max_cost,
        "base": raw["base"], "results": ranked, "evaluated": raw["evaluated"], "skipped": raw["skipped"],
        "calc_seconds": raw["seconds"], "method": raw["method"], "build_unchanged": raw["build_unchanged"],
    });
    if verify > 0 {
        let picks: Vec<Value> = res["results"].as_array().unwrap().iter().take(verify).cloned().collect();
        res["verification"] = verify_power(session, &picks, &raw["base"])?;
    }
    res["seconds"] = json!(started.elapsed().as_secs_f64());
    // per-candidate predicted stats are internal; the delta is what matters
    if let Some(a) = res["results"].as_array_mut() {
        for r in a {
            if let Value::Object(o) = r {
                o.remove("after");
            }
        }
    }
    Ok(res)
}

fn num(v: &Value, k: &str) -> f64 {
    v.get(k).and_then(Value::as_f64).unwrap_or(0.0)
}

fn dps_of(v: &Value, full: bool) -> f64 {
    if full { num(v, "FullDPS") } else { num(v, "CombinedDPS") + num(v, "MinionDPS") }
}

fn pct(from: f64, to: f64) -> f64 {
    if from.abs() < 1e-12 { 0.0 } else { (to - from) / from.abs() * 100.0 }
}

fn round(x: f64, places: i32) -> f64 {
    let m = 10f64.powi(places);
    (x * m).round() / m
}

/// Score and sort candidates; keeps `after` for verification (removed before printing).
pub fn rank(base: &Value, cands: &[Value], metric: Metric, sort: Sort, full: bool, top: usize) -> Vec<Value> {
    let mut scored: Vec<(f64, f64, Value)> = cands
        .iter()
        .map(|c| {
            let after = &c["after"];
            let dps = pct(dps_of(base, full), dps_of(after, full));
            let ehp = pct(num(base, "TotalEHP"), num(after, "TotalEHP"));
            let score = match metric {
                Metric::Dps => dps,
                Metric::Ehp => ehp,
                Metric::Both => dps + ehp,
            };
            let cost = c["cost"].as_f64().unwrap_or(1.0).max(1.0);
            let key = match sort {
                Sort::PerPoint => score / cost,
                Sort::Total => score,
            };
            let entry = json!({
                "id": c["id"], "name": c["name"], "type": c["type"], "cost": c["cost"], "path": c["path"],
                "gain": round(score, 3), "gain_per_point": round(score / cost, 3),
                "dps_pct": round(dps, 3), "ehp_pct": round(ehp, 3),
                "delta": stat_delta(base, after), "node_stats": c["stats"], "after": after,
            });
            (key, score, entry)
        })
        .collect();
    scored.sort_by(|a, b| {
        b.0.partial_cmp(&a.0)
            .unwrap_or(std::cmp::Ordering::Equal)
            .then(b.1.partial_cmp(&a.1).unwrap_or(std::cmp::Ordering::Equal))
            .then(a.2["id"].as_i64().cmp(&b.2["id"].as_i64()))
    });
    scored.into_iter().take(top).map(|(_, _, e)| e).collect()
}

// ---------------------------------------------------------------------------
// Pure helpers (unit-tested)
// ---------------------------------------------------------------------------

/// Bridge errors carry a Lua traceback and a `file:line:` prefix; keep the message.
pub fn clean_error(e: &str) -> String {
    let msg = e.split("\nstack traceback:").next().unwrap_or(e);
    match msg.find("whatif.lua:") {
        Some(i) => msg[i..].splitn(3, ':').nth(2).unwrap_or(msg).trim().to_string(),
        None => msg.trim().to_string(),
    }
}

/// `{ stat: { before, after, change, pct } }` for every stat that changed (float noise ignored).
pub fn stat_delta(before: &Value, after: &Value) -> Value {
    let mut out = Map::new();
    let mut keys = stat_keys(before);
    for k in stat_keys(after) {
        if !keys.contains(&k) {
            keys.push(k);
        }
    }
    keys.sort();
    for k in keys {
        let b = before.get(&k).and_then(Value::as_f64);
        let a = after.get(&k).and_then(Value::as_f64);
        match (b, a) {
            (Some(x), Some(y)) if (x - y).abs() > 1e-9 * x.abs().max(1.0) => {
                let p = if x.abs() > 1e-12 { json!(round((y - x) / x.abs() * 100.0, 2)) } else { Value::Null };
                out.insert(k, json!({ "before": x, "after": y, "change": y - x, "pct": p }));
            }
            (Some(x), None) => {
                out.insert(k, json!({ "before": x, "after": null }));
            }
            (None, Some(y)) => {
                out.insert(k, json!({ "before": null, "after": y }));
            }
            _ => {}
        }
    }
    Value::Object(out)
}

/// `key=value` pairs → (values, keys to reset). Values: true/false/number/string; null resets.
pub fn parse_config(pairs: &[String]) -> Result<(Map<String, Value>, Vec<String>)> {
    if pairs.is_empty() {
        bail!("give at least one key=value");
    }
    let mut values = Map::new();
    let mut reset = Vec::new();
    for kv in pairs {
        let (k, v) = kv.split_once('=').ok_or_else(|| anyhow!("expected key=value, got {kv}"))?;
        match crate::parse_value(v) {
            Value::Null => reset.push(k.to_string()),
            val => {
                values.insert(k.to_string(), val);
            }
        }
    }
    Ok((values, reset))
}

/// "FullDPS=1,TotalEHP=0.5" → [{stat, weight}]. None → [] (PoB's default weights).
pub fn parse_weights(s: Option<&str>) -> Result<Value> {
    let mut out = Vec::new();
    for part in s.unwrap_or("").split(',').map(str::trim).filter(|p| !p.is_empty()) {
        let (k, v) = part.split_once('=').ok_or_else(|| anyhow!("expected Stat=weight, got {part}"))?;
        let w: f64 = v.trim().parse().map_err(|_| anyhow!("bad weight in {part}"))?;
        out.push(json!({ "stat": k.trim(), "weight": w }));
    }
    Ok(Value::Array(out))
}

fn b64gzip(s: &str) -> Result<String> {
    let mut enc = GzEncoder::new(Vec::new(), Compression::default());
    enc.write_all(s.as_bytes())?;
    Ok(base64::engine::general_purpose::STANDARD.encode(enc.finish()?).replace('+', "-").replace('/', "_"))
}

/// Trade search URL in the format each PoB fork itself produces for unauthenticated users.
/// PoE1 (PoB 2.69): the bare query object, gzip + base64url in the path.
/// PoE2 (PoB-PoE2 0.23): `?q=` with the `{query, sort, engine}` JSON.
pub fn trade_search_url(game: Game, league: &str, query: &Value) -> Result<String> {
    let league = urlencoding::encode(league);
    match game {
        Game::Poe1 => {
            let inner = query.get("query").unwrap_or(query);
            Ok(format!("https://www.pathofexile.com/trade/search/{league}/{}", b64gzip(&inner.to_string())?))
        }
        Game::Poe2 => {
            let full = if query.get("query").is_some() {
                query.clone()
            } else {
                json!({ "query": query, "sort": { "statgroup.0": "desc" }, "engine": "new" })
            };
            Ok(format!("https://www.pathofexile.com/trade2/search/poe2/{league}?q={}", urlencoding::encode(&full.to_string())))
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use flate2::read::GzDecoder;
    use std::io::Read;

    #[test]
    fn delta_reports_changes_only() {
        let d = stat_delta(&json!({ "Life": 1000.0, "Mana": 50.0, "X": 0.0 }), &json!({ "Life": 1100.0, "Mana": 50.0, "X": 3.0, "New": 1.0 }));
        assert_eq!(d["Life"]["change"], json!(100.0));
        assert_eq!(d["Life"]["pct"], json!(10.0));
        assert!(d.get("Mana").is_none());
        assert_eq!(d["X"]["pct"], Value::Null);
        assert_eq!(d["New"]["before"], Value::Null);
    }

    #[test]
    fn rank_per_point_and_total() {
        let base = json!({ "CombinedDPS": 1000.0, "TotalEHP": 10000.0 });
        let c = |id: i64, cost: i64, dps: f64, ehp: f64| json!({ "id": id, "name": format!("n{id}"), "cost": cost, "path": [id],
            "after": { "CombinedDPS": dps, "TotalEHP": ehp } });
        let cands = vec![c(1, 1, 1050.0, 10000.0), c(2, 4, 1120.0, 10000.0), c(3, 2, 1000.0, 11000.0)];
        let r = rank(&base, &cands, Metric::Dps, Sort::PerPoint, false, 10);
        assert_eq!(r[0]["id"], 1); // 5%/1 beats 12%/4
        assert_eq!(r[0]["gain"], json!(5.0));
        let r = rank(&base, &cands, Metric::Dps, Sort::Total, false, 2);
        assert_eq!(r.len(), 2);
        assert_eq!(r[0]["id"], 2);
        let r = rank(&base, &cands, Metric::Both, Sort::PerPoint, false, 10);
        assert_eq!(r[0]["id"], 3); // 10% EHP / 2 points
        assert_eq!(r[0]["gain_per_point"], json!(5.0));
        // minion DPS counts when FullDPS is not used
        let mb = json!({ "CombinedDPS": 0.0, "MinionDPS": 100.0, "TotalEHP": 1.0 });
        let m = vec![json!({ "id": 9, "cost": 1, "after": { "CombinedDPS": 0.0, "MinionDPS": 110.0, "TotalEHP": 1.0 } })];
        assert_eq!(rank(&mb, &m, Metric::Dps, Sort::Total, false, 1)[0]["dps_pct"], json!(10.0));
    }

    #[test]
    fn compare_detects_mismatch() {
        let pb = json!({ "Life": 100.0 });
        let ok = compare_deltas(&pb, &json!({ "Life": 150.0 }), &json!({ "Life": 100.0 }), &json!({ "Life": 150.0 }));
        assert_eq!(ok["match"], json!(true));
        let bad = compare_deltas(&pb, &json!({ "Life": 150.0 }), &json!({ "Life": 100.0 }), &json!({ "Life": 140.0 }));
        assert_eq!(bad["match"], json!(false));
        let none = compare_deltas(&json!({}), &json!({}), &json!({}), &json!({}));
        assert_eq!(none["match"], json!(false));
    }

    #[test]
    fn errors_lose_traceback() {
        let e = "...home/ext/whatif.lua:217: nothing to deallocate\nstack traceback:\n\t[C]: in function 'error'";
        assert_eq!(clean_error(e), "nothing to deallocate");
        assert_eq!(clean_error("no build loaded"), "no build loaded");
    }

    #[test]
    fn config_and_weights_parsing() {
        let (v, r) = parse_config(&["enemyIsBoss=Pinnacle".into(), "usePowerCharges=true".into(), "x=3".into(), "y=null".into()]).unwrap();
        assert_eq!(v["enemyIsBoss"], json!("Pinnacle"));
        assert_eq!(v["usePowerCharges"], json!(true));
        assert_eq!(v["x"], json!(3.0));
        assert_eq!(r, vec!["y".to_string()]);
        assert!(parse_config(&["bad".into()]).is_err());
        assert_eq!(parse_weights(Some("FullDPS=1, TotalEHP=0.5")).unwrap(), json!([{ "stat": "FullDPS", "weight": 1.0 }, { "stat": "TotalEHP", "weight": 0.5 }]));
        assert_eq!(parse_weights(None).unwrap(), json!([]));
        assert!(parse_weights(Some("Life")).is_err());
    }

    #[test]
    fn trade_urls_roundtrip() {
        let q = json!({ "status": { "option": "securable" }, "stats": [{ "type": "weight", "value": { "min": 12.5 }, "filters": [] }] });
        let url = trade_search_url(Game::Poe1, "Covens of Umbra", &q).unwrap();
        let prefix = "https://www.pathofexile.com/trade/search/Covens%20of%20Umbra/";
        assert!(url.starts_with(prefix), "{url}");
        let enc = url[prefix.len()..].replace('-', "+").replace('_', "/");
        let bytes = base64::engine::general_purpose::STANDARD.decode(enc).unwrap();
        let mut s = String::new();
        GzDecoder::new(&bytes[..]).read_to_string(&mut s).unwrap();
        assert_eq!(serde_json::from_str::<Value>(&s).unwrap(), q);
        // a wrapped query is unwrapped for PoE1 (PoB puts only the query in the URL)
        assert_eq!(trade_search_url(Game::Poe1, "X", &json!({ "query": q, "sort": {} })).unwrap(), trade_search_url(Game::Poe1, "X", &q).unwrap());
        let url2 = trade_search_url(Game::Poe2, "Rise of the Abyssal", &q).unwrap();
        let (head, tail) = url2.split_once("?q=").unwrap();
        assert_eq!(head, "https://www.pathofexile.com/trade2/search/poe2/Rise%20of%20the%20Abyssal");
        let decoded: Value = serde_json::from_str(&urlencoding::decode(tail).unwrap()).unwrap();
        assert_eq!(decoded["query"], q);
        assert_eq!(decoded["engine"], json!("new"));
    }
}
