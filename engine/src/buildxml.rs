//! Offline build summary straight from PoB XML (no Lua needed). PoB saves the GUI's last
//! calculated stats as <PlayerStat> elements, so this gives useful numbers even when the
//! engine is not installed. They reflect the author's config, so treat them as "as authored".

use anyhow::Result;
use serde_json::{Map, Value, json};

/// Config inputs that commonly inflate numbers. Matching is by name pattern; the engine's
/// `pob audit` gives exact per-option effects.
const SUSPECT_PATTERNS: &[&str] = &[
    "condition", "buff", "use", "multiplier", "enemy", "override", "custom", "Charges", "Stacks",
    "Shock", "Exposure", "Wither", "Impale", "Rage", "Onslaught", "Elusive", "Fortif",
];

pub fn summarize(xml: &str) -> Result<Value> {
    let doc = roxmltree::Document::parse(xml)?;
    let root = doc.root_element();
    let game = if root.tag_name().name() == "PathOfBuilding2" { "poe2" } else { "unknown" };
    let mut out = Map::new();

    let build = root.children().find(|n| n.has_tag_name("Build"));
    if let Some(b) = build {
        for attr in ["level", "className", "ascendClassName", "targetVersion", "mainSocketGroup", "bandit", "pantheonMajorGod", "pantheonMinorGod"] {
            if let Some(v) = b.attribute(attr) {
                out.insert(attr.to_string(), json!(v));
            }
        }
        let mut stats = Map::new();
        for s in b.children().filter(|n| n.has_tag_name("PlayerStat")) {
            if let (Some(k), Some(v)) = (s.attribute("stat"), s.attribute("value")) {
                stats.insert(k.to_string(), v.parse::<f64>().map(|f| json!(f)).unwrap_or(json!(v)));
            }
        }
        if !stats.is_empty() {
            out.insert("saved_stats_as_authored".into(), Value::Object(stats));
        }
    }
    out.insert("root".into(), json!(root.tag_name().name()));
    out.insert("game_hint".into(), json!(game));

    // Tree
    if let Some(tree) = root.children().find(|n| n.has_tag_name("Tree")) {
        let active: usize = tree.attribute("activeSpec").and_then(|s| s.parse().ok()).unwrap_or(1);
        let specs: Vec<_> = tree.children().filter(|n| n.has_tag_name("Spec")).collect();
        if let Some(spec) = specs.get(active.saturating_sub(1)).or(specs.first()) {
            let nodes = spec.attribute("nodes").map(|n| n.split(',').filter(|s| !s.is_empty()).count()).unwrap_or(0);
            out.insert(
                "tree".into(),
                json!({ "version": spec.attribute("treeVersion"), "allocated_nodes": nodes,
                        "title": spec.attribute("title"), "spec_count": specs.len() }),
            );
        }
    }

    // Skills
    let mut groups = Vec::new();
    if let Some(skills) = root.children().find(|n| n.has_tag_name("Skills")) {
        let sets: Vec<_> = skills.children().filter(|n| n.has_tag_name("SkillSet")).collect();
        let active_set = skills.attribute("activeSkillSet").and_then(|s| s.parse::<usize>().ok()).unwrap_or(1);
        let skill_nodes: Vec<_> = if sets.is_empty() {
            skills.children().filter(|n| n.has_tag_name("Skill")).collect()
        } else {
            sets.get(active_set - 1).or(sets.first()).map(|s| s.children().filter(|n| n.has_tag_name("Skill")).collect()).unwrap_or_default()
        };
        for (i, s) in skill_nodes.iter().enumerate() {
            let gems: Vec<Value> = s
                .children()
                .filter(|n| n.has_tag_name("Gem"))
                .map(|g| {
                    json!({ "name": g.attribute("nameSpec").or(g.attribute("skillId")), "level": g.attribute("level"),
                            "quality": g.attribute("quality"), "enabled": g.attribute("enabled") != Some("false"),
                            "count": g.attribute("count") })
                })
                .collect();
            groups.push(json!({ "index": i + 1, "label": s.attribute("label"), "slot": s.attribute("slot"),
                "enabled": s.attribute("enabled") != Some("false"),
                "include_in_full_dps": s.attribute("includeInFullDPS") == Some("true"), "gems": gems }));
        }
    }
    out.insert("skill_groups".into(), Value::Array(groups));

    // Items: equipped in the active item set
    let mut items = Vec::new();
    if let Some(items_el) = root.children().find(|n| n.has_tag_name("Items")) {
        let by_id: std::collections::HashMap<&str, &str> = items_el
            .children()
            .filter(|n| n.has_tag_name("Item"))
            .filter_map(|n| Some((n.attribute("id")?, n.text().unwrap_or(""))))
            .collect();
        let active_set = items_el.attribute("activeItemSet").unwrap_or("1");
        let set = items_el.children().find(|n| n.has_tag_name("ItemSet") && n.attribute("id") == Some(active_set));
        let slots: Vec<_> = match set {
            Some(s) => s.children().filter(|n| n.has_tag_name("Slot")).collect(),
            None => items_el.children().filter(|n| n.has_tag_name("Slot")).collect(),
        };
        for slot in slots {
            let (Some(name), Some(id)) = (slot.attribute("name"), slot.attribute("itemId")) else { continue };
            if id == "0" {
                continue;
            }
            let text = by_id.get(id).copied().unwrap_or("");
            let lines: Vec<&str> = text.lines().map(str::trim).filter(|l| !l.is_empty()).collect();
            let rarity = lines.iter().find_map(|l| l.strip_prefix("Rarity: ")).map(str::to_string);
            let title: Vec<&str> = lines
                .iter()
                .skip_while(|l| !l.starts_with("Rarity:"))
                .skip(1)
                .take_while(|l| !l.contains(": ") && !l.starts_with("--"))
                .take(2)
                .copied()
                .collect();
            let base = if title.len() > 1 { title.get(1) } else { title.first() };
            items.push(json!({ "slot": name, "rarity": rarity, "name": title.first(), "base": base,
                               "active": slot.attribute("active") }));
        }
    }
    out.insert("items".into(), Value::Array(items));

    // Config inputs (as authored), flagging likely inflation toggles
    if let Some(cfg) = root.children().find(|n| n.has_tag_name("Config")) {
        let active = cfg.attribute("activeConfigSet");
        let set = cfg.children().find(|n| n.has_tag_name("ConfigSet") && (active.is_none() || n.attribute("id") == active));
        let container = set.unwrap_or(cfg);
        let mut inputs = Vec::new();
        for inp in container.children().filter(|n| n.has_tag_name("Input")) {
            let name = inp.attribute("name").unwrap_or("");
            let value = inp.attribute("boolean").or(inp.attribute("number")).or(inp.attribute("string")).unwrap_or("");
            let suspect = SUSPECT_PATTERNS.iter().any(|p| name.contains(p));
            inputs.push(json!({ "name": name, "value": value, "possible_inflation": suspect }));
        }
        out.insert("config_inputs".into(), Value::Array(inputs));
    }

    if let Some(notes) = root.children().find(|n| n.has_tag_name("Notes")).and_then(|n| n.text()) {
        let t = notes.trim();
        if !t.is_empty() {
            let short: String = t.chars().take(1500).collect();
            out.insert("notes".into(), json!(short));
        }
    }
    Ok(Value::Object(out))
}

#[cfg(test)]
mod tests {
    #[test]
    fn summary_basic() {
        let xml = r#"<PathOfBuilding><Build level="92" className="Ranger" ascendClassName="Deadeye" targetVersion="3_0">
            <PlayerStat stat="Life" value="4800"/><PlayerStat stat="CombinedDPS" value="1234567.5"/></Build>
            <Tree activeSpec="1"><Spec treeVersion="3_30" nodes="1,2,3"/></Tree>
            <Skills activeSkillSet="1"><SkillSet id="1"><Skill label="Main" includeInFullDPS="true"><Gem nameSpec="Lightning Arrow" level="20" quality="20"/></Skill></SkillSet></Skills>
            <Config><Input name="conditionShockEffect" number="50"/><Input name="bandit" string="None"/></Config></PathOfBuilding>"#;
        let v = super::summarize(xml).unwrap();
        assert_eq!(v["ascendClassName"], "Deadeye");
        assert_eq!(v["saved_stats_as_authored"]["Life"], 4800.0);
        assert_eq!(v["tree"]["allocated_nodes"], 3);
        assert_eq!(v["skill_groups"][0]["gems"][0]["name"], "Lightning Arrow");
        assert_eq!(v["config_inputs"][0]["possible_inflation"], true);
        assert_eq!(v["config_inputs"][1]["possible_inflation"], false);
    }
}
