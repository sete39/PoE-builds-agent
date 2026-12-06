//! Change-log helpers: which commands mutate a build, key-stat deltas, short human
//! summaries of each edit, and UTC timestamps. Pure functions so they are unit-testable;
//! the daemon (`daemon.rs`) owns the log itself.

use serde_json::{Map, Value, json};
use std::collections::HashMap;
use std::time::{SystemTime, UNIX_EPOCH};

/// Bridge commands the build UI may run through `POST /api/cmd` (docs/ui.md). Every command that
/// changes the build must be listed here (or in `is_mutating`) so it is logged, undoable and
/// autosaved. Read-only commands (what-if, data, power) must NOT be listed.
pub const UI_COMMANDS: &[&str] = &[
    "alloc_nodes", "dealloc_nodes", "set_config", "set_main_skill", "set_gem", "set_group", "add_item",
    "unequip", "add_skill_group", "remove_skill_group", "set_level", "set_class",
    // ext/state.lua
    "set_mastery", "use_set", "new_set", "rename_set", "delete_set", "set_weapon_set", "set_group_slot",
    // ext/quality.lua
    "set_flask",
];

/// Commands that change the loaded build and therefore land in the change log
/// (and get an undo snapshot), whatever their source.
pub fn is_mutating(cmd: &str) -> bool {
    UI_COMMANDS.contains(&cmd) || cmd == "load_xml" || cmd == "new_build"
}

/// Key stats reported in `delta` (docs/ui.md). Requested from the bridge by name.
pub const DELTA_STATS: &[&str] = &[
    "FullDPS", "CombinedDPS", "TotalEHP", "Life", "EnergyShield", "Mana", "Spirit",
    "FireResist", "ColdResist", "LightningResist", "ChaosResist",
    "PhysicalMaximumHitTaken", "FireMaximumHitTaken", "ColdMaximumHitTaken", "LightningMaximumHitTaken",
    "ChaosMaximumHitTaken", "Armour", "Evasion", "BlockChance", "SpellBlockChance", "SpellSuppressionChance",
    "EffectiveMovementSpeedMod",
];

/// `{ stat: [before, after] }` for every delta stat that changed. A stat present on only one
/// side is reported with `null` on the other. Tiny float noise is ignored.
pub fn compute_delta(before: &Value, after: &Value) -> Value {
    let mut out = Map::new();
    for &k in DELTA_STATS {
        let b = before.get(k).and_then(Value::as_f64);
        let a = after.get(k).and_then(Value::as_f64);
        let changed = match (b, a) {
            (None, None) => false,
            (Some(x), Some(y)) => (x - y).abs() > 1e-9 * x.abs().max(1.0),
            _ => true,
        };
        if changed {
            out.insert(k.to_string(), json!([b, a]));
        }
    }
    Value::Object(out)
}

/// Whether a logged change altered the build (everything except notes).
pub fn changes_build(change: &Value) -> bool {
    change["kind"].as_str() != Some("note")
}

/// `view.build_rev` for a loaded log: the seq of the last change that altered the build.
pub fn build_rev(changes: &[Value]) -> u64 {
    changes.iter().filter(|c| changes_build(c)).filter_map(|c| c["seq"].as_u64()).max().unwrap_or(0)
}

/// The change-log `kind` for a mutating command.
pub fn kind_for(cmd: &str) -> &'static str {
    match cmd {
        "load_xml" | "new_build" => "load",
        _ => "cmd",
    }
}

/// Args as stored in the log: drop whole build XML (huge, and the snapshot covers it).
pub fn logged_args(cmd: &str, args: &Value) -> Value {
    if cmd == "load_xml" {
        json!({ "name": args.get("name").cloned().unwrap_or(Value::Null) })
    } else {
        args.clone()
    }
}

/// Args as sent to the bridge. `set_config` values of `null` mean "reset to default", but the
/// bridge's JSON decoder drops nulls, so they travel as a separate `reset` list.
pub fn bridge_args(cmd: &str, args: &Value) -> Value {
    if cmd != "set_config" {
        return args.clone();
    }
    let mut out = args.clone();
    if let Some(values) = args["values"].as_object() {
        let reset: Vec<&String> = values.iter().filter(|(_, v)| v.is_null()).map(|(k, _)| k).collect();
        if !reset.is_empty() {
            let kept: Map<String, Value> = values.iter().filter(|(_, v)| !v.is_null()).map(|(k, v)| (k.clone(), v.clone())).collect();
            out["values"] = Value::Object(kept);
            out["reset"] = json!(reset);
        }
    }
    out
}

/// Seconds since the Unix epoch → `YYYY-MM-DDTHH:MM:SSZ`.
pub fn format_utc(secs: u64) -> String {
    let days = (secs / 86_400) as i64;
    let rem = secs % 86_400;
    // Civil-from-days (Howard Hinnant's algorithm), proleptic Gregorian.
    let z = days + 719_468;
    let era = z.div_euclid(146_097);
    let doe = z.rem_euclid(146_097);
    let yoe = (doe - doe / 1460 + doe / 36_524 - doe / 146_096) / 365;
    let doy = doe - (365 * yoe + yoe / 4 - yoe / 100);
    let mp = (5 * doy + 2) / 153;
    let d = doy - (153 * mp + 2) / 5 + 1;
    let m = if mp < 10 { mp + 3 } else { mp - 9 };
    let y = yoe + era * 400 + if m <= 2 { 1 } else { 0 };
    format!("{y:04}-{m:02}-{d:02}T{:02}:{:02}:{:02}Z", rem / 3600, rem % 3600 / 60, rem % 60)
}

pub fn now_iso() -> String {
    format_utc(SystemTime::now().duration_since(UNIX_EPOCH).map(|d| d.as_secs()).unwrap_or(0))
}

/// Short display form of a config/stat value.
fn show(v: &Value) -> String {
    match v {
        Value::Null => "default".into(),
        Value::Bool(true) => "on".into(),
        Value::Bool(false) => "off".into(),
        Value::Number(n) => match n.as_f64() {
            Some(f) if f.fract() == 0.0 && f.abs() < 1e15 => format!("{}", f as i64),
            Some(f) => format!("{f}"),
            None => n.to_string(),
        },
        Value::String(s) => s.clone(),
        other => other.to_string(),
    }
}

/// "A, B, C" with at most `max` names, then "+N more".
fn name_list(names: &[String], max: usize) -> String {
    let mut s = names.iter().take(max).cloned().collect::<Vec<_>>().join(", ");
    if names.len() > max {
        s.push_str(&format!(" +{} more", names.len() - max));
    }
    s
}

fn names_of(list: &Value) -> Vec<String> {
    list.as_array()
        .map(|a| a.iter().map(|n| n["name"].as_str().map(String::from).unwrap_or_else(|| show(&n["id"]))).collect())
        .unwrap_or_default()
}

fn group_of<'a>(view: Option<&'a Value>, idx: &Value) -> Option<&'a Value> {
    let idx = idx.as_u64().or_else(|| idx.as_f64().map(|f| f as u64))?;
    view?["skills"].as_array()?.iter().find(|g| g["index"].as_u64() == Some(idx))
}

/// A readable name for a socket group: its label, else its active skills, else its gems.
fn group_name(g: &Value) -> String {
    if let Some(l) = g["label"].as_str().filter(|l| !l.is_empty()) {
        return l.to_string();
    }
    let actives: Vec<String> = g["actives"].as_array().map(|a| a.iter().filter_map(|x| x.as_str().map(String::from)).collect()).unwrap_or_default();
    if !actives.is_empty() {
        return actives.join(", ");
    }
    name_list(&names_of(&g["gems"]), 3)
}

fn points_suffix(before: Option<&Value>, result: &Value) -> String {
    match (before.and_then(|v| v["points_used"].as_f64()), result["points_used"].as_f64()) {
        (Some(b), Some(a)) if (a - b).abs() > 0.5 => format!(" ({:+} points)", (a - b) as i64),
        _ => String::new(),
    }
}

/// One-line human summary of a mutating command. `before` is the `view` taken just before
/// the command (when available); `labels` maps config vars to PoB's labels.
pub fn summarize(cmd: &str, args: &Value, result: &Value, before: Option<&Value>, after: Option<&Value>, labels: &HashMap<String, String>) -> String {
    let s = match cmd {
        "alloc_nodes" | "dealloc_nodes" => {
            let (key, verb) = if cmd == "alloc_nodes" { ("allocated", "Allocated") } else { ("deallocated", "Deallocated") };
            let done = names_of(&result[key]);
            let mut s = if done.is_empty() {
                format!("{verb} nothing")
            } else {
                format!("{verb} {} node{}: {}", done.len(), if done.len() == 1 { "" } else { "s" }, name_list(&done, 6))
            };
            if let Some(ws) = args["weapon_set"].as_u64().or_else(|| args["weapon_set"].as_f64().map(|f| f as u64)).filter(|w| *w > 0) {
                s.push_str(&format!(" to weapon set {ws}"));
            }
            s.push_str(&points_suffix(before, result));
            let failed: Vec<String> = result["failed"].as_array().map(|a| a.iter().map(|f| show(&f["ref"])).collect()).unwrap_or_default();
            if !failed.is_empty() {
                s.push_str(&format!("; failed: {}", name_list(&failed, 4)));
            }
            s
        }
        "set_config" => {
            let cfg_before = before.and_then(|v| v["config"].as_array());
            let parts: Vec<String> = args["values"]
                .as_object()
                .map(|vals| {
                    vals.iter()
                        .map(|(var, new)| {
                            let entry = cfg_before.and_then(|c| c.iter().find(|e| e["var"].as_str() == Some(var)));
                            let label = entry
                                .and_then(|e| e["label"].as_str())
                                .or_else(|| labels.get(var).map(String::as_str))
                                .unwrap_or(var)
                                .trim()
                                .trim_end_matches(':')
                                .to_string();
                            let old = entry.map(|e| show(&e["value"])).unwrap_or_else(|| "default".into());
                            format!("{label} {old} → {}", show(new))
                        })
                        .collect()
                })
                .unwrap_or_default();
            format!("Set config: {}", parts.join("; "))
        }
        "set_main_skill" => {
            let old = before.and_then(|v| v["main_skill"]["skill"].as_str());
            let new = result["main_skill"]["skill"].as_str().unwrap_or("?");
            match old {
                Some(o) if o != new => format!("Main skill: {o} → {new}"),
                _ => format!("Main skill: {new}"),
            }
        }
        "set_gem" => {
            let group = group_of(before, &args["group_index"]);
            let gem = group.and_then(|g| g["gems"].as_array()?.iter().find(|x| x["index"] == args["gem_index"] || x["index"].as_f64() == args["gem_index"].as_f64()));
            let name = gem.and_then(|g| g["name"].as_str()).or_else(|| result["gem"]["name"].as_str()).unwrap_or("Gem");
            let mut parts = Vec::new();
            if let Some(new_name) = result["gem"]["name"].as_str().filter(|n| args["name"].is_string() && Some(*n) != gem.and_then(|g| g["name"].as_str())) {
                parts.push(format!("swapped for {new_name}"));
            }
            for (field, label) in [("level", "level"), ("quality", "quality")] {
                if !args[field].is_null() {
                    let old = gem.map(|g| show(&g[field]));
                    let new = show(&args[field]);
                    match old {
                        Some(o) if o != new => parts.push(format!("{label} {o} → {new}")),
                        Some(_) => {}
                        None => parts.push(format!("{label} {new}")),
                    }
                }
            }
            if let Some(en) = args["enabled"].as_bool() {
                if gem.and_then(|g| g["enabled"].as_bool()) != Some(en) {
                    parts.push(if en { "enabled".into() } else { "disabled".into() });
                }
            }
            if parts.is_empty() { format!("{name}: no change") } else { format!("{name}: {}", parts.join(", ")) }
        }
        "set_group" => {
            let name = group_of(before, &args["group_index"]).map(group_name).unwrap_or_else(|| format!("group {}", show(&args["group_index"])));
            let mut parts = Vec::new();
            if let Some(en) = args["enabled"].as_bool() {
                parts.push(if en { "enabled" } else { "disabled" });
            }
            if let Some(f) = args["include_full_dps"].as_bool() {
                parts.push(if f { "included in Full DPS" } else { "excluded from Full DPS" });
            }
            format!("Skill group {name}: {}", if parts.is_empty() { "no change".into() } else { parts.join(", ") })
        }
        "add_item" => {
            let name = result["name"].as_str().unwrap_or("item");
            match args["slot"].as_str().or_else(|| result["slot"].as_str()) {
                Some(slot) => format!("Equipped {name} in {slot}"),
                None => format!("Added item {name}"),
            }
        }
        "unequip" => {
            let slot = args["slot"].as_str().unwrap_or("?");
            let item = before.and_then(|v| v["items"].as_array()?.iter().find(|i| i["slot"].as_str() == Some(slot))?["name"].as_str());
            match item {
                Some(n) => format!("Unequipped {n} from {slot}"),
                None => format!("Unequipped {slot}"),
            }
        }
        "add_skill_group" => {
            let idx = result["group_index"].as_u64();
            let g = idx.and_then(|i| result["groups"].as_array()?.iter().find(|g| g["index"].as_u64() == Some(i)));
            let gems = g.map(|g| name_list(&names_of(&g["gems"]), 6)).unwrap_or_default();
            format!("Added skill group {}: {gems}", idx.map(|i| i.to_string()).unwrap_or_default())
        }
        "remove_skill_group" => match group_of(before, &args["group_index"]) {
            Some(g) => format!("Removed skill group {}: {}", show(&args["group_index"]), group_name(g)),
            None => format!("Removed skill group {}", show(&args["group_index"])),
        },
        "set_level" => match before.map(|v| show(&v["level"])) {
            Some(old) => format!("Level {old} → {}", show(&args["level"])),
            None => format!("Level {}", show(&args["level"])),
        },
        "set_class" => {
            let fmt = |c: &Value, a: &Value| match a.as_str().filter(|a| !a.is_empty() && *a != "None") {
                Some(a) => format!("{} ({a})", show(c)),
                None => show(c),
            };
            let new = fmt(&result["class"], &result["ascendancy"]);
            match before.map(|v| fmt(&v["class"], &v["ascendancy"])) {
                Some(old) if old != new => format!("Class: {old} → {new}"),
                _ => format!("Class: {new}"),
            }
        }
        "load_xml" => {
            let mut s = match args["name"].as_str() {
                Some(n) => format!("Loaded build '{n}'"),
                None => "Loaded build".into(),
            };
            if let Some(v) = after {
                s.push_str(&format!(": {} level {}", fmt_class(v), show(&v["level"])));
                if let Some(skill) = v["main_skill"]["skill"].as_str() {
                    s.push_str(&format!(", main skill {skill}"));
                }
            }
            s
        }
        "new_build" => format!("New build: {}", fmt_class(result)),
        // Feature commands describe themselves: a bridge command may return `_summary`.
        _ => result["_summary"].as_str().map(String::from).unwrap_or_else(|| cmd.to_string()),
    };
    if s.is_empty() { cmd.to_string() } else { s }
}

fn fmt_class(result: &Value) -> String {
    match (result["class"].as_str(), result["ascendancy"].as_str().filter(|a| *a != "None")) {
        (Some(c), Some(a)) => format!("{c} ({a})"),
        (Some(c), None) => c.to_string(),
        _ => "empty".into(),
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn delta_reports_only_changes() {
        let before = json!({ "Life": 5000, "CombinedDPS": 1.2e6, "Armour": 100.0, "Spirit": 30, "Str": 10 });
        let after = json!({ "Life": 5000.0, "CombinedDPS": 1.31e6, "Armour": 100.0000000001, "Str": 99 });
        let d = compute_delta(&before, &after);
        assert_eq!(d, json!({ "CombinedDPS": [1.2e6, 1.31e6], "Spirit": [30.0, null] }));
        assert_eq!(compute_delta(&json!({}), &json!({})), json!({}));
    }

    #[test]
    fn config_resets_split_out() {
        let a = json!({ "values": { "a": null, "b": 3 } });
        assert_eq!(bridge_args("set_config", &a), json!({ "values": { "b": 3 }, "reset": ["a"] }));
        assert_eq!(bridge_args("set_config", &json!({ "values": { "b": true } })), json!({ "values": { "b": true } }));
        assert_eq!(bridge_args("set_gem", &json!({ "level": null })), json!({ "level": null }));
    }

    #[test]
    fn build_rev_skips_notes() {
        let log = vec![
            json!({ "seq": 1, "kind": "load" }),
            json!({ "seq": 2, "kind": "cmd" }),
            json!({ "seq": 3, "kind": "note" }),
        ];
        assert_eq!(build_rev(&log), 2);
        assert_eq!(build_rev(&[]), 0);
        assert!(changes_build(&json!({ "kind": "restore" })) && !changes_build(&json!({ "kind": "note" })));
    }

    #[test]
    fn utc_format() {
        assert_eq!(format_utc(0), "1970-01-01T00:00:00Z");
        assert_eq!(format_utc(951_782_400), "2000-02-29T00:00:00Z");
        assert_eq!(format_utc(1_796_478_662), "2026-12-05T13:51:02Z");
    }

    #[test]
    fn summaries() {
        let before = json!({
            "points_used": 100, "level": 93, "class": "Marauder", "ascendancy": "Berserker",
            "main_skill": { "skill": "Perforate" },
            "config": [{ "var": "conditionShockEffect", "label": "Effect of Shock:", "value": 50 }],
            "skills": [{ "index": 3, "label": "", "actives": ["Perforate"],
                "gems": [{ "index": 1, "name": "Perforate", "level": 20, "quality": 20, "enabled": true }] }],
            "items": [{ "slot": "Ring 1", "name": "Vermillion Ring" }],
        });
        let none = HashMap::new();
        let s = |cmd, args: Value, res: Value| summarize(cmd, &args, &res, Some(&before), None, &none);
        assert_eq!(s("set_gem", json!({ "group_index": 3, "gem_index": 1, "level": 21 }), json!({})), "Perforate: level 20 → 21");
        assert_eq!(s("set_config", json!({ "values": { "conditionShockEffect": null } }), json!({})), "Set config: Effect of Shock 50 → default");
        let labels = HashMap::from([("buffOnslaught".to_string(), "Do you have Onslaught?".to_string())]);
        assert_eq!(summarize("set_config", &json!({ "values": { "buffOnslaught": true } }), &json!({}), Some(&before), None, &labels),
            "Set config: Do you have Onslaught? default → on");
        assert_eq!(s("alloc_nodes", json!({}), json!({ "allocated": [{ "id": 1, "name": "A" }, { "id": 2, "name": "B" }], "failed": [], "points_used": 103 })),
            "Allocated 2 nodes: A, B (+3 points)");
        assert_eq!(s("alloc_nodes", json!({ "weapon_set": 2 }), json!({ "allocated": [{ "id": 1, "name": "A" }], "failed": [], "points_used": 101 })),
            "Allocated 1 node: A to weapon set 2 (+1 points)");
        assert_eq!(s("use_set", json!({ "kind": "spec" }), json!({ "_summary": "Tree: A → B" })), "Tree: A → B");
        assert!(UI_COMMANDS.contains(&"set_mastery") && is_mutating("new_set") && !is_mutating("list_sets"));
        assert_eq!(s("add_item", json!({ "slot": "Ring 1" }), json!({ "name": "Gold Ring" })), "Equipped Gold Ring in Ring 1");
        assert_eq!(s("unequip", json!({ "slot": "Ring 1" }), json!({})), "Unequipped Vermillion Ring from Ring 1");
        assert_eq!(s("set_level", json!({ "level": 95 }), json!({})), "Level 93 → 95");
        assert_eq!(s("remove_skill_group", json!({ "group_index": 3 }), json!({})), "Removed skill group 3: Perforate");
        assert_eq!(s("lua", json!({}), json!({})), "lua");
        let after = json!({ "class": "Marauder", "ascendancy": "Berserker", "level": 93, "main_skill": { "skill": "Perforate" } });
        assert_eq!(summarize("load_xml", &json!({ "name": "zerk" }), &json!({}), None, Some(&after), &none),
            "Loaded build 'zerk': Marauder (Berserker) level 93, main skill Perforate");
    }
}
