//! Market data: poe.ninja economy endpoints (documented, no SLA) with a disk cache, and
//! trade-site search URL building (we generate links for the user; we do not query the
//! trade API, whose automated use is outside GGG's documented API).

use anyhow::{Context, Result, anyhow};
use base64::Engine;
use flate2::Compression;
use flate2::write::GzEncoder;
use serde_json::{Value, json};
use std::io::Write;
use std::time::{Duration, SystemTime};

use crate::pob::{Game, home};

const NINJA: &str = "https://poe.ninja";

/// PoE1 stash-overview item types searched by `price`.
const POE1_ITEM_TYPES: &[&str] = &[
    "UniqueWeapon", "UniqueArmour", "UniqueAccessory", "UniqueFlask", "UniqueJewel", "UniqueTincture",
    "SkillGem", "ClusterJewel", "DivinationCard",
];
const POE1_CURRENCY_TYPES: &[&str] = &["Currency", "Fragment"];
/// PoE2 exchange categories that return data (probed 2026-12-05).
const POE2_EXCHANGE_TYPES: &[&str] = &[
    "Currency", "Fragments", "Runes", "Essences", "SoulCores", "UncutGems", "LineageSupportGems",
    "Expedition", "Ritual", "Delirium", "Breach", "Abyss", "Idols",
];

fn cache_get(url: &str, ttl: Duration) -> Option<Value> {
    let path = cache_path(url);
    let meta = std::fs::metadata(&path).ok()?;
    let age = SystemTime::now().duration_since(meta.modified().ok()?).ok()?;
    if age > ttl {
        return None;
    }
    serde_json::from_str(&std::fs::read_to_string(path).ok()?).ok()
}

fn cache_path(url: &str) -> std::path::PathBuf {
    let mut h: u64 = 1469598103934665603;
    for b in url.bytes() {
        h = (h ^ b as u64).wrapping_mul(1099511628211);
    }
    home().join("cache").join("http").join(format!("{h:016x}.json"))
}

pub fn get_json(url: &str, ttl_secs: u64) -> Result<Value> {
    if let Some(v) = cache_get(url, Duration::from_secs(ttl_secs)) {
        return Ok(v);
    }
    let mut resp = crate::http().get(url)
        .header("User-Agent", crate::USER_AGENT)
        .call()
        .with_context(|| format!("GET {url}"))?;
    let v: Value = resp.body_mut().read_json()?;
    let path = cache_path(url);
    std::fs::create_dir_all(path.parent().unwrap())?;
    std::fs::write(&path, v.to_string())?;
    Ok(v)
}

pub fn leagues(game: Game) -> Result<Value> {
    get_json(&format!("{NINJA}/{}/api/economy/leagues", game.as_str()), 3600)
}

/// The current challenge league (poe.ninja lists it first), unless overridden.
pub fn resolve_league(game: Game, league: Option<&str>) -> Result<String> {
    if let Some(l) = league {
        return Ok(l.to_string());
    }
    let ls = leagues(game)?;
    ls.as_array()
        .and_then(|a| a.first())
        .and_then(|l| l["id"].as_str().or(l["name"].as_str()))
        .map(String::from)
        .ok_or_else(|| anyhow!("could not determine current league from poe.ninja"))
}

fn enc(s: &str) -> String {
    urlencoding::encode(s).into_owned()
}

fn matches(name: &str, q: &str) -> bool {
    name.to_lowercase().contains(q)
}

/// Search prices by name across the relevant poe.ninja categories.
pub fn price(game: Game, league: Option<&str>, query: &str, limit: usize) -> Result<Value> {
    let league = resolve_league(game, league)?;
    let q = query.to_lowercase();
    let mut results = Vec::new();
    match game {
        Game::Poe1 => {
            for t in POE1_CURRENCY_TYPES {
                let url = format!("{NINJA}/poe1/api/economy/stash/current/currency/overview?league={}&type={t}", enc(&league));
                let Ok(v) = get_json(&url, 1800) else { continue };
                for l in v["lines"].as_array().into_iter().flatten() {
                    let name = l["currencyTypeName"].as_str().unwrap_or("");
                    if matches(name, &q) {
                        results.push(json!({ "category": t, "name": name, "chaos": l["chaosEquivalent"],
                            "listings": l["receive"]["listing_count"], "details_id": l["detailsId"] }));
                    }
                }
            }
            for t in POE1_ITEM_TYPES {
                let url = format!("{NINJA}/poe1/api/economy/stash/current/item/overview?league={}&type={t}", enc(&league));
                let Ok(v) = get_json(&url, 1800) else { continue };
                for l in v["lines"].as_array().into_iter().flatten() {
                    let name = l["name"].as_str().unwrap_or("");
                    if matches(name, &q) || l["baseType"].as_str().is_some_and(|b| matches(b, &q)) {
                        results.push(json!({ "category": t, "name": name, "base": l["baseType"], "variant": l["variant"],
                            "links": l["links"], "gem_level": l["gemLevel"], "gem_quality": l["gemQuality"], "corrupted": l["corrupted"],
                            "chaos": l["chaosValue"], "divine": l["divineValue"], "listings": l["listingCount"],
                            "low_confidence": l["count"].as_u64().map(|c| c < 10), "details_id": l["detailsId"] }));
                    }
                }
            }
        }
        Game::Poe2 => {
            for t in POE2_EXCHANGE_TYPES {
                let url = format!("{NINJA}/poe2/api/economy/exchange/current/overview?league={}&type={t}", enc(&league));
                let Ok(v) = get_json(&url, 1800) else { continue };
                let primary = v["core"]["primary"].as_str().unwrap_or("?").to_string();
                let names: std::collections::HashMap<&str, &str> = v["items"]
                    .as_array()
                    .into_iter()
                    .flatten()
                    .filter_map(|i| Some((i["id"].as_str()?, i["name"].as_str()?)))
                    .collect();
                for l in v["lines"].as_array().into_iter().flatten() {
                    let id = l["id"].as_str().unwrap_or("");
                    let name = names.get(id).copied().unwrap_or(id);
                    if matches(name, &q) {
                        results.push(json!({ "category": t, "name": name, "value": l["primaryValue"], "unit": primary,
                            "volume": l["volumePrimaryValue"], "rates": v["core"]["rates"] }));
                    }
                }
            }
        }
    }
    results.truncate(limit);
    Ok(json!({ "game": game.as_str(), "league": league, "query": query, "results": results,
        "note": match game { Game::Poe2 => "poe.ninja's PoE2 economy API covers exchange items only; price uniques/rares via trade links", Game::Poe1 => "chaos values; check variant, links and listings before trusting" } }))
}

/// Fetch any poe.ninja economy path (for exploration). Only /poe1|poe2/api/(economy|data)/ paths.
pub fn raw(path: &str) -> Result<Value> {
    let p = path.trim_start_matches('/');
    let ok = ["poe1/api/economy/", "poe2/api/economy/", "poe1/api/data/index-state", "poe2/api/data/index-state"]
        .iter()
        .any(|pre| p.starts_with(pre));
    if !ok {
        return Err(anyhow!("only documented economy endpoints are allowed (poe1|poe2/api/economy/..., /api/data/index-state)"));
    }
    get_json(&format!("{NINJA}/{p}"), 900)
}

fn b64gzip(s: &str) -> Result<String> {
    let mut enc = GzEncoder::new(Vec::new(), Compression::default());
    enc.write_all(s.as_bytes())?;
    Ok(base64::engine::general_purpose::STANDARD.encode(enc.finish()?).replace('+', "-").replace('/', "_"))
}

/// Build a trade-site search URL from a query object
/// ({"query": {...}, "sort": {...}} or just the inner query).
pub fn trade_url(game: Game, league: &str, query: Value) -> Result<String> {
    let q = if query.get("query").is_some() { query } else { json!({ "query": query, "sort": { "price": "asc" } }) };
    let encoded_league = enc(league);
    let base = match game {
        Game::Poe1 => format!("https://www.pathofexile.com/trade/search/{encoded_league}"),
        Game::Poe2 => format!("https://www.pathofexile.com/trade2/search/poe2/{encoded_league}"),
    };
    Ok(format!("{base}/{}", b64gzip(&q.to_string())?))
}

/// Convenience query for a named item (unique or base) with optional max price.
pub fn simple_query(game: Game, name: Option<&str>, base: Option<&str>, max_price: Option<f64>, currency: &str) -> Value {
    let mut query = json!({ "status": { "option": if game == Game::Poe2 { "securable" } else { "online" } } });
    if let Some(n) = name {
        query["name"] = json!(n);
    }
    if let Some(b) = base {
        query["type"] = json!(b);
    }
    if let Some(p) = max_price {
        query["filters"] = json!({ "trade_filters": { "filters": { "price": { "max": p, "option": currency } } } });
    }
    json!({ "query": query, "sort": { "price": "asc" } })
}

#[cfg(test)]
mod tests {
    use super::*;
    use flate2::read::GzDecoder;
    use std::io::Read;

    #[test]
    fn trade_url_roundtrip() {
        let q = simple_query(Game::Poe1, Some("Mageblood"), None, Some(100.0), "divine");
        let url = trade_url(Game::Poe1, "Covens", q.clone()).unwrap();
        assert!(url.starts_with("https://www.pathofexile.com/trade/search/Covens/"));
        let enc = url.rsplit('/').next().unwrap().replace('-', "+").replace('_', "/");
        let bytes = base64::engine::general_purpose::STANDARD.decode(enc).unwrap();
        let mut s = String::new();
        GzDecoder::new(&bytes[..]).read_to_string(&mut s).unwrap();
        assert_eq!(serde_json::from_str::<Value>(&s).unwrap(), q);
        let url2 = trade_url(Game::Poe2, "Runes of Aldur", json!({"name": "X"})).unwrap();
        assert!(url2.starts_with("https://www.pathofexile.com/trade2/search/poe2/Runes%20of%20Aldur/"));
    }
}
