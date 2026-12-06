//! Levelling planner (`pob level-plan`) and DPS composition (`pob dps-breakdown`).
//!
//! Both are READ-ONLY (not in `changelog::UI_COMMANDS`). The bridge side (`lua/ext/analysis.lua`)
//! measures with PoB's misc calculator and restores what it changes in memory (character level, gem
//! levels, the weapon-set flag); `cmd_whatif::guarded` then checks the saved XML and the full stat
//! output before and after. `--verify` repeats measurements for real in a scratch session.

use anyhow::{Result, anyhow, bail};
use clap::Subcommand;
use serde_json::{Map, Value, json};

use crate::cmd_whatif::{Metric, guarded, stat_delta, stats_for};
use crate::daemon;
use crate::pob::Game;

const VERIFY_SESSION: &str = "_analysis_verify";

const LEVEL_NOTE: &str = "Stats use the build's current endgame gear, gems (levels as in the build unless --gems-at-level), \
config and flasks; only the passive tree subset, the character level (and with it PoB's default enemy level) and, with \
--gems-at-level, gem levels change per stage. They are not real levelling numbers: use them to compare stages, not as \
what a character at that level will have.";
const HEURISTIC_NOTE: &str = "Greedy order (best PoB score per passive point among target-tree nodes near the taken set); \
not an optimiser and not a levelling guide: it ignores gear, gem and quest timing, and early respecs.";

#[derive(Subcommand)]
pub enum Cmd {
    /// Levelling order for the build's own passive tree (heuristic; PoB numbers at each stage; read-only)
    LevelPlan {
        /// dps: % DPS gain per point; ehp: % TotalEHP gain; both: sum of the two
        #[arg(long, value_enum, default_value = "both")]
        metric: Metric,
        /// Stage levels, e.g. "10,20,30" or "20-90:10" (default: every 10 levels, PoB act table, PoE1 labs, build level)
        #[arg(long)]
        levels: Option<String>,
        /// Look ahead: candidates are target nodes at most this many points from the taken set
        #[arg(long, default_value_t = 4)]
        depth: u32,
        /// Cap each gem at the highest level its level requirement allows at the stage's character level
        #[arg(long)]
        gems_at_level: bool,
        /// Include every greedy step (path, gain per point) in the output
        #[arg(long)]
        steps: bool,
        /// Re-check N stages for real in a scratch session (dealloc, set level, compare stats)
        #[arg(long, default_value_t = 0)]
        verify: usize,
    },
    /// Full DPS composition, main-skill CombinedDPS parts and per-weapon-set numbers (PoB's numbers only; read-only)
    DpsBreakdown {
        /// Re-measure the other weapon set for real in a scratch session and compare
        #[arg(long)]
        verify: bool,
    },
}

pub fn run(cmd: Cmd, session: &str) -> Result<Value> {
    match cmd {
        Cmd::LevelPlan { metric, levels, depth, gems_at_level, steps, verify } => {
            level_plan(session, metric, levels.as_deref(), depth, gems_at_level, steps, verify)
        }
        Cmd::DpsBreakdown { verify } => dps_breakdown(session, verify),
    }
}

fn call_guarded(session: &str, cmd: &str, args: Value) -> Result<Value> {
    guarded(session, cmd, args).map_err(|e| anyhow!(clean_ext_error(&format!("{e:#}"))))
}

// ---------------------------------------------------------------------------
// level-plan
// ---------------------------------------------------------------------------

fn level_plan(session: &str, metric: Metric, levels: Option<&str>, depth: u32, gems: bool, steps: bool, verify: usize) -> Result<Value> {
    if depth == 0 {
        bail!("--depth must be at least 1");
    }
    let levels = levels.map(parse_levels).transpose()?;
    let started = std::time::Instant::now();
    let metric_s = format!("{metric:?}").to_lowercase();
    let mut res = call_guarded(session, "level_plan", json!({ "metric": metric_s, "levels": levels, "depth": depth, "gems_at_level": gems }))?;
    if let Some(stages) = res["stages"].as_array_mut() {
        annotate_stages(stages);
    }
    res["heuristic"] = json!(true);
    res["heuristic_note"] = json!(HEURISTIC_NOTE);
    res["note"] = json!(LEVEL_NOTE);
    res["stage_inputs"] = json!({
        "at_stage_level": if gems { vec!["passive tree subset", "character level", "enemy level (PoB default from character level, unless set in config)", "gem levels (capped by level requirement)"] }
            else { vec!["passive tree subset", "character level", "enemy level (PoB default from character level, unless set in config)"] },
        "at_build_state": if gems { vec!["gear", "gem quality", "config", "flasks"] } else { vec!["gear", "gem levels and quality", "config", "flasks"] },
    });
    res["weapon_set_passives"] = json!("PoE2 weapon-set passives are ordered like other nodes and scored with the active weapon set (the other set's nodes score 0); points follow PoB (normal points exclude the points matched across both sets)");
    let n_steps = res["steps"].as_array().map(Vec::len).unwrap_or(0);
    if !steps {
        res["steps"] = json!(n_steps);
    }
    if verify > 0 {
        res["verification"] = verify_stages(session, &res, verify)?;
    }
    res["seconds"] = json!(started.elapsed().as_secs_f64());
    Ok(res)
}

/// Per stage: change of the key stats from the previous stage (first stage: none).
pub fn annotate_stages(stages: &mut [Value]) {
    let mut prev: Option<Value> = None;
    for st in stages.iter_mut() {
        let stats = st["stats"].clone();
        if let Some(p) = &prev {
            st["change"] = stat_delta(p, &stats);
        }
        prev = Some(stats);
    }
}

/// "10,20,35" or ranges "20-90:10" (step defaults to 10) → sorted, unique levels in 1..=100.
pub fn parse_levels(s: &str) -> Result<Vec<u32>> {
    let mut out = Vec::new();
    for part in s.split(',').map(str::trim).filter(|p| !p.is_empty()) {
        let num = |x: &str| -> Result<u32> { x.trim().parse::<u32>().map_err(|_| anyhow!("bad level '{x}' in --levels")) };
        if let Some((range, step)) = part.split_once(':').map(|(a, b)| (a, Some(b))).or(Some((part, None))) {
            if let Some((a, b)) = range.split_once('-') {
                let (a, b) = (num(a)?, num(b)?);
                let step = step.map(num).transpose()?.unwrap_or(10).max(1);
                if a > b {
                    bail!("range {a}-{b} is backwards");
                }
                let mut l = a;
                while l <= b {
                    out.push(l);
                    l += step;
                }
            } else {
                if step.is_some() {
                    bail!("a step needs a range, e.g. 20-90:10");
                }
                out.push(num(range)?);
            }
        }
    }
    if let Some(bad) = out.iter().find(|&&l| l == 0 || l > 100) {
        bail!("level {bad} is outside 1-100");
    }
    out.sort();
    out.dedup();
    if out.is_empty() {
        bail!("--levels is empty");
    }
    Ok(out)
}

/// Which stages to verify: up to `n`, spread over the list, always including the first and last.
pub fn pick_stages(count: usize, n: usize) -> Vec<usize> {
    if count == 0 || n == 0 {
        return vec![];
    }
    if n >= count {
        return (0..count).collect();
    }
    if n == 1 {
        return vec![count - 1];
    }
    let mut v: Vec<usize> = (0..n).map(|i| (i * (count - 1) + (n - 1) / 2) / (n - 1)).collect();
    v.dedup();
    v
}

/// Absolute comparison of predicted and real stats (keys of `pred`).
pub fn compare_abs(pred: &Value, real: &Value) -> Value {
    let mut max_err: f64 = 0.0;
    let mut compared = 0;
    let mut diffs = Map::new();
    if let Some(p) = pred.as_object() {
        for (k, pv) in p {
            let (Some(a), Some(b)) = (pv.as_f64(), real.get(k).and_then(Value::as_f64)) else { continue };
            compared += 1;
            let err = (a - b).abs() / a.abs().max(b.abs()).max(1.0);
            max_err = max_err.max(err);
            if err >= 1e-9 {
                diffs.insert(k.clone(), json!({ "predicted": a, "real": b }));
            }
        }
    }
    json!({ "max_relative_error": max_err, "compared": compared, "match": compared > 0 && max_err < 1e-9, "differences": diffs })
}

fn ids_of(v: &Value) -> Vec<i64> {
    v.as_array().into_iter().flatten().filter_map(|n| n["id"].as_i64()).collect()
}

fn load_scratch(session: &str) -> Result<()> {
    let saved = daemon::call(session, None, "save_xml", json!({}))?;
    let game = Game::parse(saved["_game"].as_str().unwrap_or("poe1"))?;
    let xml = saved["xml"].as_str().ok_or_else(|| anyhow!("save_xml returned no xml"))?;
    daemon::call(VERIFY_SESSION, Some(game), "load_xml", json!({ "xml": xml, "name": "analysis-verify" }))?;
    Ok(())
}

fn allocated(s: &str) -> Result<Vec<i64>> {
    let v = daemon::call(s, None, "view", json!({}))?;
    let mut a: Vec<i64> = v["allocated"].as_array().into_iter().flatten().filter_map(Value::as_i64).collect();
    a.sort();
    Ok(a)
}

/// Stages from last to first in a scratch session: dealloc the nodes added after the stage (newest
/// first, so each is a leaf), set the level (and capped gem levels), compare with the plan's stats.
fn verify_stages(session: &str, plan: &Value, n: usize) -> Result<Value> {
    let stages = plan["stages"].as_array().cloned().unwrap_or_default();
    let picks = pick_stages(stages.len(), n);
    let gems = plan["gems"].as_array().cloned().unwrap_or_default();
    let gems_at_level = plan["gems_at_level"].as_bool().unwrap_or(false);
    load_scratch(session)?;
    let res = (|| -> Result<Vec<Value>> {
        let full = allocated(VERIFY_SESSION)?;
        let mut removed: Vec<i64> = Vec::new();
        let mut out = Vec::new();
        let mut gem_now: Vec<(Option<i64>, bool)> = gems.iter().map(|g| (g["level"].as_i64(), g["enabled"] != json!(false))).collect();
        for idx in (0..stages.len()).rev() {
            if !picks.contains(&idx) {
                continue;
            }
            // everything added by later stages
            let mut drop: Vec<i64> = Vec::new();
            for later in &stages[idx + 1..] {
                drop.extend(ids_of(&later["nodes_added"]));
            }
            let todo: Vec<String> = drop.iter().rev().filter(|id| !removed.contains(id)).map(|id| id.to_string()).collect();
            if !todo.is_empty() {
                daemon::call(VERIFY_SESSION, None, "dealloc_nodes", json!({ "nodes": todo }))?;
            }
            removed = drop;
            let level = stages[idx]["level"].as_i64().unwrap_or(1);
            daemon::call(VERIFY_SESSION, None, "set_level", json!({ "level": level }))?;
            if gems_at_level {
                for (gi, g) in gems.iter().enumerate() {
                    let cap = g["capped_at_stages"].as_array().into_iter().flatten().find(|c| c["level"].as_i64() == Some(level));
                    let level_want = cap.and_then(|c| c["gem_level"].as_i64()).or(g["level"].as_i64());
                    let enabled_want = g["enabled"] != json!(false) && cap.is_none_or(|c| c["available"] != json!(false));
                    let want = (level_want, enabled_want);
                    if level_want.is_some() && want != gem_now[gi] && g["no_gem_data"].is_null() {
                        daemon::call(VERIFY_SESSION, None, "set_gem",
                            json!({ "group_index": g["group"], "gem_index": g["index"], "level": level_want, "enabled": enabled_want }))?;
                        gem_now[gi] = want;
                    }
                }
            }
            let pred = &stages[idx]["stats"];
            let keys: Vec<String> = pred.as_object().map(|o| o.keys().cloned().collect()).unwrap_or_default();
            let real = stats_for(VERIFY_SESSION, &keys)?;
            let mut cmp = compare_abs(pred, &real);
            let mut expected: Vec<i64> = full.iter().copied().filter(|id| !removed.contains(id)).collect();
            expected.sort();
            let now = allocated(VERIFY_SESSION)?;
            cmp["level"] = json!(level);
            cmp["same_nodes"] = json!(now == expected);
            cmp["nodes_allocated"] = json!(now.len());
            out.push(cmp);
        }
        Ok(out)
    })();
    let _ = daemon::call(VERIFY_SESSION, None, "close", json!({}));
    let results = res?;
    let all = !results.is_empty() && results.iter().all(|r| r["match"] == json!(true) && r["same_nodes"] == json!(true));
    Ok(json!({
        "method": "scratch session: real dealloc_nodes of the nodes added after each stage (newest first), set_level (and set_gem with --gems-at-level), stats compared with the plan",
        "all_match": all, "results": results,
    }))
}

// ---------------------------------------------------------------------------
// dps-breakdown
// ---------------------------------------------------------------------------

fn dps_breakdown(session: &str, verify: bool) -> Result<Value> {
    let started = std::time::Instant::now();
    let mut res = call_guarded(session, "dps_breakdown", json!({}))?;
    annotate_measure(&mut res["current"]);
    let mut sets = res["weapon_sets"].as_array().cloned();
    if let Some(sets) = sets.as_mut() {
        for m in sets.iter_mut() {
            annotate_measure(m);
        }
        res["weapon_set_comparison"] = compare_sets(&sets[0], &sets[1]);
        res["weapon_sets"] = json!(sets);
        res["combining_sets"] = json!("Not combined: how much time each set is active (swapping, which skills are used on which set) depends on how the build is played, so no rotation or uptime is assumed. Use the per-set numbers.");
        if verify {
            res["verification"] = verify_other_set(session, &res)?;
        }
    } else if verify {
        res["verification"] = json!({ "skipped": "no second weapon set to re-measure" });
    }
    if res["full_dps_used"] != json!(true) {
        res["full_dps_note"] = json!("No socket group is included in Full DPS, so PoB's FullDPS is 0 and SkillDPS is empty. Mark groups with `pob set-group --group <n> --full-dps true` to get PoB's Full DPS list.");
    }
    res["seconds"] = json!(started.elapsed().as_secs_f64());
    Ok(res)
}

fn round(x: f64, places: i32) -> f64 {
    let m = 10f64.powi(places);
    (x * m).round() / m
}

/// Shares of FullDPS per SkillDPS entry, and the main skill's parts as shares of CombinedDPS.
pub fn annotate_measure(m: &mut Value) {
    if m.is_null() {
        return;
    }
    let full = m["full_dps"].as_f64().unwrap_or(0.0);
    let mut sum = 0.0;
    if let Some(skills) = m["skill_dps"].as_array_mut() {
        for s in skills.iter_mut() {
            let total = s["dps"].as_f64().unwrap_or(0.0) * s["count"].as_f64().unwrap_or(1.0);
            sum += total;
            s["total"] = json!(total);
            s["share_of_full_dps"] = if full > 0.0 { json!(round(total / full, 4)) } else { Value::Null };
        }
    }
    if full > 0.0 {
        // FullDPS = Σ dps×count, except that PoB caps the summed DoT (data.misc.DotDpsCap)
        m["full_dps_check"] = json!({ "sum_of_entries": sum, "full_dps": full, "unexplained": full - sum });
    }
    let ms = &m["main_skill"];
    let combined = ms["CombinedDPS"].as_f64().unwrap_or(0.0);
    let g = |k: &str| ms.get(k).and_then(Value::as_f64).unwrap_or(0.0);
    let hit = if ms.get("TotalDPS").is_some() { g("TotalDPS") } else { g("AverageDamage") };
    let parts = [("hit (TotalDPS)", hit), ("ImpaleDPS", g("ImpaleDPS")), ("MirageDPS", g("MirageDPS")), ("TotalDotDPS", g("TotalDotDPS")),
        ("CullingDPS", g("CullingDPS")), ("ReservationDPS", g("ReservationDPS"))];
    let mut shares = Map::new();
    let mut acc = 0.0;
    for (k, v) in parts {
        if v != 0.0 {
            acc += v;
            shares.insert(k.to_string(), if combined > 0.0 { json!(round(v / combined, 4)) } else { Value::Null });
        }
    }
    m["main_skill_parts"] = json!({
        "share_of_combined_dps": shares,
        "unexplained": combined - acc,
        "pob_formula": "CalcOffence: CombinedDPS = (TotalDPS [AverageDamage for show-average skills] + ImpaleDPS + MirageDPS + TotalDotDPS [not for show-average skills]) x cull multiplier x ReservationDpsMultiplier; TotalDotDPS = min(TotalDot + poison + caustic ground + ignite + burning ground + bleed + corrupting blood + decay, DoT cap); CullingDPS/ReservationDPS are the parts those multipliers add. 'unexplained' is non-zero for show-average skills, mirage ailments, or both multipliers above 1.",
    });
}

/// Set 2 minus set 1 for the headline numbers.
pub fn compare_sets(a: &Value, b: &Value) -> Value {
    let pick = |m: &Value| {
        let mut o = Map::new();
        o.insert("FullDPS".into(), m["full_dps"].clone());
        for k in ["CombinedDPS", "TotalDPS", "TotalDotDPS"] {
            if let Some(v) = m["main_skill"].get(k) {
                o.insert(k.into(), v.clone());
            }
        }
        Value::Object(o)
    };
    json!({ "set_1": pick(a), "set_2": pick(b), "set_2_vs_set_1": stat_delta(&pick(a), &pick(b)) })
}

/// The inactive set, measured for real: flip the flag in a scratch session, recalculate, compare.
fn verify_other_set(session: &str, res: &Value) -> Result<Value> {
    let active = res["active_weapon_set"].as_i64().unwrap_or(1);
    let other = if active == 1 { 2 } else { 1 };
    let Some(pred) = res["weapon_sets"].as_array().and_then(|s| s.get((other - 1) as usize)) else { bail!("no weapon set data") };
    load_scratch(session)?;
    let out = (|| -> Result<Value> {
        let code = format!("build.itemsTab.activeItemSet.useSecondWeaponSet = {}; build.buildFlag = true; runCallback('OnFrame'); runCallback('OnFrame'); return true", other == 2);
        daemon::call(VERIFY_SESSION, None, "lua", json!({ "code": code }))?;
        let mut pred_stats = Map::new();
        if let Some(o) = pred["main_skill"].as_object() {
            for (k, v) in o {
                if v.is_number() {
                    pred_stats.insert(k.clone(), v.clone());
                }
            }
        }
        let keys: Vec<String> = pred_stats.keys().cloned().collect();
        let real = stats_for(VERIFY_SESSION, &keys)?;
        let mut cmp = compare_abs(&Value::Object(pred_stats), &real);
        cmp["weapon_set"] = json!(other);
        Ok(cmp)
    })();
    let _ = daemon::call(VERIFY_SESSION, None, "close", json!({}));
    let mut cmp = out?;
    cmp["method"] = json!("scratch session: weapon-set flag set for real, full recalculation (main output), main-skill numbers compared");
    Ok(cmp)
}

/// Bridge errors carry a traceback and an `ext/<file>.lua:<line>:` prefix; keep the message.
pub fn clean_ext_error(e: &str) -> String {
    let msg = e.split("\nstack traceback:").next().unwrap_or(e).trim();
    for marker in ["analysis.lua:", "whatif.lua:"] {
        if let Some(i) = msg.find(marker) {
            if let Some(rest) = msg[i..].splitn(3, ':').nth(2) {
                return rest.trim().to_string();
            }
        }
    }
    msg.to_string()
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn levels_parse() {
        assert_eq!(parse_levels("30,10,20,10").unwrap(), vec![10, 20, 30]);
        assert_eq!(parse_levels("20-50").unwrap(), vec![20, 30, 40, 50]);
        assert_eq!(parse_levels("20-30:5, 33").unwrap(), vec![20, 25, 30, 33]);
        assert!(parse_levels("0").is_err());
        assert!(parse_levels("101").is_err());
        assert!(parse_levels("50-20").is_err());
        assert!(parse_levels("x").is_err());
        assert!(parse_levels("30:5").is_err());
        assert!(parse_levels(" , ").is_err());
    }

    #[test]
    fn stage_picks_spread() {
        assert_eq!(pick_stages(10, 0), Vec::<usize>::new());
        assert_eq!(pick_stages(10, 1), vec![9]);
        assert_eq!(pick_stages(10, 2), vec![0, 9]);
        assert_eq!(pick_stages(10, 3), vec![0, 5, 9]);
        assert_eq!(pick_stages(3, 5), vec![0, 1, 2]);
    }

    #[test]
    fn abs_compare() {
        let ok = compare_abs(&json!({ "Life": 100.0, "X": 0.0 }), &json!({ "Life": 100.0, "X": 0.0, "Other": 5 }));
        assert_eq!(ok["match"], json!(true));
        assert_eq!(ok["compared"], json!(2));
        let bad = compare_abs(&json!({ "Life": 100.0 }), &json!({ "Life": 90.0 }));
        assert_eq!(bad["match"], json!(false));
        assert_eq!(bad["differences"]["Life"]["real"], json!(90.0));
        assert_eq!(compare_abs(&json!({ "Life": 1.0 }), &json!({}))["match"], json!(false));
    }

    #[test]
    fn stage_changes() {
        let mut st = vec![json!({ "stats": { "Life": 100.0 } }), json!({ "stats": { "Life": 150.0 } })];
        annotate_stages(&mut st);
        assert!(st[0].get("change").is_none());
        assert_eq!(st[1]["change"]["Life"]["pct"], json!(50.0));
    }

    #[test]
    fn measure_shares() {
        let mut m = json!({
            "full_dps": 1000.0,
            "skill_dps": [ { "name": "A", "dps": 300.0, "count": 2 }, { "name": "Best Ignite DPS", "dps": 400.0, "count": 1 } ],
            "main_skill": { "CombinedDPS": 1000.0, "TotalDPS": 600.0, "TotalDotDPS": 400.0 },
        });
        annotate_measure(&mut m);
        assert_eq!(m["skill_dps"][0]["share_of_full_dps"], json!(0.6));
        assert_eq!(m["skill_dps"][1]["total"], json!(400.0));
        assert_eq!(m["full_dps_check"]["unexplained"], json!(0.0));
        assert_eq!(m["main_skill_parts"]["share_of_combined_dps"]["hit (TotalDPS)"], json!(0.6));
        assert_eq!(m["main_skill_parts"]["unexplained"], json!(0.0));
        // no Full DPS: shares are null, no check
        let mut z = json!({ "full_dps": 0.0, "skill_dps": [], "main_skill": { "CombinedDPS": 10.0, "AverageDamage": 10.0 } });
        annotate_measure(&mut z);
        assert!(z.get("full_dps_check").is_none());
        assert_eq!(z["main_skill_parts"]["share_of_combined_dps"]["hit (TotalDPS)"], json!(1.0));
    }

    #[test]
    fn set_comparison() {
        let a = json!({ "full_dps": 0.0, "main_skill": { "CombinedDPS": 100.0 } });
        let b = json!({ "full_dps": 0.0, "main_skill": { "CombinedDPS": 150.0 } });
        let c = compare_sets(&a, &b);
        assert_eq!(c["set_2_vs_set_1"]["CombinedDPS"]["change"], json!(50.0));
        assert!(c["set_2_vs_set_1"].get("FullDPS").is_none());
    }

    #[test]
    fn ext_errors_cleaned() {
        assert_eq!(clean_ext_error("x/ext/analysis.lua:12: metric must be dps\nstack traceback:\n..."), "metric must be dps");
        assert_eq!(clean_ext_error("no build loaded"), "no build loaded");
    }
}
