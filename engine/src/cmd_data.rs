//! Game data lookups from Path of Building's bundled data (read-only; bridge side: `lua/ext/data.lua`).
//! With `--game` they run in a `_data_<game>` session, so no build is needed; without it they use
//! the session's build (and its game), which `supports-for` needs to rank supports by DPS.

use anyhow::{Result, anyhow, bail};
use clap::Subcommand;
use serde_json::{Value, json};

use crate::daemon;
use crate::pob::Game;

#[derive(Subcommand)]
pub enum Cmd {
    /// Gem detail: tags, requirements, cost/reservation, stat lines at a level/quality, quality effects, variants
    Gem {
        name: String,
        /// Gem level (default: its natural max level)
        #[arg(long)]
        level: Option<u32>,
        #[arg(long, default_value_t = 0)]
        quality: u32,
        /// Per-level table, e.g. 1,10,20,21 or 18-21
        #[arg(long)]
        levels: Option<String>,
        /// Leave out PoB's rendered tooltip text
        #[arg(long)]
        no_tooltip: bool,
        #[arg(long, value_enum)]
        game: Option<Game>,
    },
    /// Support gems that can support an active skill (PoB's own matching); ranked by DPS when the
    /// session's build has the skill in a socket group
    SupportsFor {
        skill: String,
        /// Only the first N (after ranking)
        #[arg(long)]
        top: Option<usize>,
        /// List matches without measuring DPS
        #[arg(long)]
        no_rank: bool,
        /// Match on the gem's own skill types, ignoring the build's socket group
        #[arg(long = "static")]
        static_match: bool,
        /// Include legacy (Standard-only) supports
        #[arg(long)]
        legacy: bool,
        /// Include imbued-only supports (PoE1)
        #[arg(long)]
        imbued: bool,
        #[arg(long, value_enum)]
        game: Option<Game>,
    },
    /// A unique's variants with mod lines per variant, roll ranges, league/source and legacy status
    Unique {
        name: String,
        #[arg(long, value_enum)]
        game: Option<Game>,
    },
    /// The explicit mod pool of a base (tiers, item level, weights), plus bench crafts and essences
    Mods {
        #[arg(long)]
        base: String,
        #[arg(long, default_value_t = 100)]
        ilvl: u32,
        /// prefix, suffix or all
        #[arg(long = "type", default_value = "all")]
        affix_type: String,
        /// Influence(s), comma-separated: shaper, elder, warlord, hunter, crusader, redeemer, exarch, eater (PoE1)
        #[arg(long)]
        influence: Option<String>,
        /// Also list bench crafts and essence mods for the base
        #[arg(long)]
        craft: bool,
        /// Only mods whose text, group or tags contain this
        #[arg(long)]
        search: Option<String>,
        /// PoE1: include mods from other mod files (delve, synthesis, eldritch, mercenary, ...)
        #[arg(long)]
        all_sources: bool,
        #[arg(long, value_enum)]
        game: Option<Game>,
    },
    /// An ascendancy's notables with full stat text, small nodes summarised
    Ascendancy {
        name: String,
        #[arg(long, value_enum)]
        game: Option<Game>,
    },
}

/// `--game` → the game's data session (Some(game) is only ever paired with a `_data_` name, because
/// sending a game to a user session holding the other game would replace its build).
fn call(session: &str, game: Option<Game>, cmd: &str, args: Value) -> Result<Value> {
    raw_call(session, game, cmd, args).map_err(|e| anyhow!("{}", clean_error(&format!("{e:#}"))))
}

/// Bridge errors carry the Lua location and a traceback; keep just the message.
pub fn clean_error(msg: &str) -> String {
    let first = msg.split("\nstack traceback:").next().unwrap_or(msg);
    let first = first.lines().next().unwrap_or(first);
    match first.find(".lua:") {
        Some(i) => {
            let rest = &first[i + 5..];
            let rest = rest.trim_start_matches(|c: char| c.is_ascii_digit());
            rest.strip_prefix(": ").unwrap_or(rest).to_string()
        }
        None => first.to_string(),
    }
}

fn raw_call(session: &str, game: Option<Game>, cmd: &str, args: Value) -> Result<Value> {
    match game {
        Some(g) => daemon::call(&format!("_data_{}", g.as_str()), Some(g), cmd, args),
        None => daemon::call(session, None, cmd, args).map_err(|e| {
            let msg = format!("{e:#}");
            if msg.contains("does not exist") { anyhow!("{msg} (or pass --game poe1|poe2 to read game data without a build)") } else { e }
        }),
    }
}

pub fn run(cmd: Cmd, session: &str) -> Result<Value> {
    match cmd {
        Cmd::Gem { name, level, quality, levels, no_tooltip, game } => {
            let levels = levels.as_deref().map(parse_levels).transpose()?;
            call(session, game, "data_gem", json!({ "name": name, "level": level, "quality": quality, "levels": levels, "no_tooltip": no_tooltip }))
        }
        Cmd::SupportsFor { skill, top, no_rank, static_match, legacy, imbued, game } => call(
            session,
            game,
            "data_supports_for",
            json!({ "skill": skill, "top": top, "no_rank": no_rank, "static": static_match, "legacy": legacy, "imbued": imbued }),
        ),
        Cmd::Unique { name, game } => {
            let mut v = call(session, game, "data_unique", json!({ "name": name }))?;
            annotate_unique(&mut v);
            Ok(v)
        }
        Cmd::Mods { base, ilvl, affix_type, influence, craft, search, all_sources, game } => {
            let t = affix_type.to_lowercase();
            if !["prefix", "suffix", "all"].contains(&t.as_str()) {
                bail!("--type must be prefix, suffix or all");
            }
            let influences = match &influence {
                Some(s) => s.split(',').filter(|x| !x.trim().is_empty()).map(influence_display).collect::<Result<Vec<_>>>()?,
                None => vec![],
            };
            call(
                session,
                game,
                "data_mods",
                json!({ "base": base, "ilvl": ilvl, "type": t, "influences": influences, "craft": craft, "search": search, "all_sources": all_sources }),
            )
        }
        Cmd::Ascendancy { name, game } => call(session, game, "data_ascendancy", json!({ "name": name })),
    }
}

/// "1,10,20-21" → [1, 10, 20, 21]
pub fn parse_levels(s: &str) -> Result<Vec<u32>> {
    let mut out = Vec::new();
    for part in s.split(',').map(str::trim).filter(|p| !p.is_empty()) {
        if let Some((a, b)) = part.split_once('-') {
            let (a, b): (u32, u32) = (a.trim().parse()?, b.trim().parse()?);
            if b < a || b - a > 60 {
                bail!("bad level range {part}");
            }
            out.extend(a..=b);
        } else {
            out.push(part.parse().map_err(|_| anyhow!("bad level '{part}'"))?);
        }
    }
    if out.is_empty() {
        bail!("--levels needs at least one level");
    }
    Ok(out)
}

/// User spelling of a PoE1 influence → the display name PoB's item parser expects ("<X> Item").
pub fn influence_display(s: &str) -> Result<String> {
    let k: String = s.trim().to_lowercase().chars().filter(|c| c.is_alphanumeric()).collect();
    Ok(match k.as_str() {
        "shaper" => "Shaper",
        "elder" => "Elder",
        "warlord" | "adjudicator" => "Warlord",
        "hunter" | "basilisk" => "Hunter",
        "crusader" => "Crusader",
        "redeemer" | "eyrie" => "Redeemer",
        "exarch" | "searingexarch" | "cleansing" => "Searing Exarch",
        "eater" | "eaterofworlds" | "tangle" => "Eater of Worlds",
        _ => bail!("unknown influence '{s}' (shaper, elder, warlord, hunter, crusader, redeemer, exarch, eater)"),
    }
    .to_string())
}

/// Roll ranges in a mod line: "+(8-12) to Strength" → [[8, 12]]; handles decimals and negatives.
pub fn ranges(line: &str) -> Vec<[f64; 2]> {
    let mut out = Vec::new();
    let mut rest = line;
    while let Some(open) = rest.find('(') {
        let after = &rest[open + 1..];
        let Some(close) = after.find(')') else { break };
        let inner = &after[..close];
        // split on the '-' that separates two numbers (skip a leading sign on either side)
        let bytes = inner.as_bytes();
        let sep = (1..bytes.len()).find(|&i| bytes[i] == b'-' && bytes[i - 1].is_ascii_digit());
        if let Some(i) = sep {
            if let (Ok(a), Ok(b)) = (inner[..i].trim().parse::<f64>(), inner[i + 1..].trim().parse::<f64>()) {
                out.push([a, b]);
            }
        }
        rest = &after[close + 1..];
    }
    out
}

/// PoB's source markup ("Drops from unique{Atziri} in normal{Alluring Abyss}") → plain text.
pub fn strip_markup(s: &str) -> String {
    let mut out = String::with_capacity(s.len());
    let mut chars = s.chars().peekable();
    let mut word = String::new();
    while let Some(c) = chars.next() {
        if c.is_ascii_alphabetic() {
            word.push(c);
            continue;
        }
        if c == '{' && !word.is_empty() {
            // drop the markup word (unique, currency, normal, ...) and keep the braced text
            word.clear();
            for d in chars.by_ref() {
                if d == '}' {
                    break;
                }
                out.push(d);
            }
            continue;
        }
        out.push_str(&word);
        word.clear();
        out.push(c);
    }
    out.push_str(&word);
    out
}

fn annotate_unique(v: &mut Value) {
    for m in v["matches"].as_array_mut().into_iter().flatten() {
        if let Some(src) = m["source"].as_str() {
            m["source"] = json!(strip_markup(src));
        }
        for l in m["lines"].as_array_mut().into_iter().flatten() {
            let r = ranges(l["text"].as_str().unwrap_or(""));
            if !r.is_empty() {
                l["ranges"] = json!(r);
            }
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn levels() {
        assert_eq!(parse_levels("1,10,20,21").unwrap(), vec![1, 10, 20, 21]);
        assert_eq!(parse_levels(" 18-21 ,1").unwrap(), vec![18, 19, 20, 21, 1]);
        assert!(parse_levels("").is_err());
        assert!(parse_levels("a").is_err());
        assert!(parse_levels("5-1").is_err());
    }

    #[test]
    fn influences() {
        assert_eq!(influence_display("Shaper").unwrap(), "Shaper");
        assert_eq!(influence_display("searing exarch").unwrap(), "Searing Exarch");
        assert_eq!(influence_display("eater").unwrap(), "Eater of Worlds");
        assert_eq!(influence_display("basilisk").unwrap(), "Hunter");
        assert!(influence_display("synthesis").is_err());
    }

    #[test]
    fn roll_ranges() {
        assert_eq!(ranges("+(8-12) to Strength"), vec![[8.0, 12.0]]);
        assert_eq!(ranges("Adds (10-15) to (25-30) Fire Damage"), vec![[10.0, 15.0], [25.0, 30.0]]);
        assert_eq!(ranges("Regenerate (0.8-1)% of Life per second"), vec![[0.8, 1.0]]);
        assert_eq!(ranges("(-10--5)% to Fire Resistance"), vec![[-10.0, -5.0]]);
        assert!(ranges("50% increased Flask Life Recovery rate").is_empty());
        assert!(ranges("Trigger (Level 20) Skill").is_empty());
    }

    #[test]
    fn errors() {
        let e = "...home/ext/data.lua:77: no gem named 'x'\nstack traceback:\n\t[C]: in function 'error'";
        assert_eq!(clean_error(e), "no gem named 'x'");
        assert_eq!(clean_error("session 'a' does not exist"), "session 'a' does not exist");
    }

    #[test]
    fn markup() {
        assert_eq!(
            strip_markup("Drops from unique{It That Was Esh} in normal{Hive Colony}"),
            "Drops from It That Was Esh in Hive Colony"
        );
        assert_eq!(strip_markup("Use currency{Vaal Orb} on normal{Viridian Jewel}"), "Use Vaal Orb on Viridian Jewel");
        assert_eq!(strip_markup("No longer obtainable"), "No longer obtainable");
    }
}
