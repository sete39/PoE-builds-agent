//! Build-state CLI (bridge side: `engine/lua/ext/state.lua`): masteries, tree specs / item sets /
//! skill sets / config sets, PoE2 weapon sets, skill-group slots, cluster-jewel nodes.

use anyhow::Result;
use clap::Subcommand;
use serde_json::{Value, json};

use crate::daemon;

#[derive(Subcommand)]
pub enum Cmd {
    /// A mastery's effect choices (ids and stat text); `taken_by` marks effects used elsewhere
    Mastery { node: String },
    /// Choose a mastery effect, allocating the mastery if needed (changes it if already allocated)
    SetMastery { node: String, effect: u32 },
    /// List tree specs (passive trees)
    Specs,
    /// Switch, copy, rename or delete a tree spec
    Spec {
        #[command(subcommand)]
        op: SetOp,
    },
    /// List item sets
    ItemSets,
    /// Switch, copy, rename or delete an item set
    ItemSet {
        #[command(subcommand)]
        op: SetOp,
    },
    /// List skill sets
    SkillSets,
    /// Switch, copy, rename or delete a skill set
    SkillSet {
        #[command(subcommand)]
        op: SetOp,
    },
    /// List config sets
    ConfigSets,
    /// Switch, copy, rename or delete a config set
    ConfigSet {
        #[command(subcommand)]
        op: SetOp,
    },
    /// Show the weapon sets, or switch the active one (1 or 2)
    WeaponSet { set: Option<u8> },
    /// Bind a skill group to an item slot (PoE2: "Weapon 1 Swap" = weapon set 2); no slot clears it
    GroupSlot { group: u32, slot: Option<String> },
    /// Cluster-jewel subgraph nodes and edges for socketed cluster jewels
    Clusters,
}

#[derive(Subcommand)]
pub enum SetOp {
    /// Make set <index> (1-based list position) active
    Use { index: u32 },
    /// Copy the active set into a new one and switch to it
    New {
        #[arg(long)]
        title: Option<String>,
        /// Keep the current set active
        #[arg(long)]
        no_switch: bool,
    },
    /// Rename set <index>
    Rename { index: u32, title: String },
    /// Delete set <index> (not the last one)
    Delete { index: u32 },
}

/// Bridge command and args for a set operation on `kind` (spec, item_set, skill_set, config_set).
pub fn set_call(kind: &str, op: SetOp) -> (&'static str, Value) {
    match op {
        SetOp::Use { index } => ("use_set", json!({ "kind": kind, "index": index })),
        SetOp::New { title, no_switch } => ("new_set", json!({ "kind": kind, "title": title, "activate": !no_switch })),
        SetOp::Rename { index, title } => ("rename_set", json!({ "kind": kind, "index": index, "title": title })),
        SetOp::Delete { index } => ("delete_set", json!({ "kind": kind, "index": index })),
    }
}

fn list(session: &str, key: &str) -> Result<Value> {
    let v = daemon::call(session, None, "list_sets", json!({}))?;
    Ok(v[key].clone())
}

pub fn run(cmd: Cmd, session: &str) -> Result<Value> {
    let call = |cmd: &str, args: Value| daemon::call(session, None, cmd, args);
    let op = |kind: &str, op: SetOp| {
        let (c, a) = set_call(kind, op);
        call(c, a)
    };
    match cmd {
        Cmd::Mastery { node } => call("mastery_options", json!({ "node": node })),
        Cmd::SetMastery { node, effect } => call("set_mastery", json!({ "node": node, "effect": effect })),
        Cmd::Specs => list(session, "tree_specs"),
        Cmd::Spec { op: o } => op("spec", o),
        Cmd::ItemSets => list(session, "item_sets"),
        Cmd::ItemSet { op: o } => op("item_set", o),
        Cmd::SkillSets => list(session, "skill_sets"),
        Cmd::SkillSet { op: o } => op("skill_set", o),
        Cmd::ConfigSets => list(session, "config_sets"),
        Cmd::ConfigSet { op: o } => op("config_set", o),
        Cmd::WeaponSet { set } => match set {
            Some(s) => call("set_weapon_set", json!({ "set": s })),
            None => Ok(call("view", json!({}))?["weapon_sets"].clone()),
        },
        Cmd::GroupSlot { group, slot } => call("set_group_slot", json!({ "group_index": group, "slot": slot.unwrap_or_default() })),
        Cmd::Clusters => call("cluster_data", json!({})),
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::changelog::UI_COMMANDS;

    #[test]
    fn set_ops_map_to_logged_commands() {
        let ops = [
            SetOp::Use { index: 2 },
            SetOp::New { title: Some("Swap".into()), no_switch: false },
            SetOp::Rename { index: 1, title: "Main".into() },
            SetOp::Delete { index: 2 },
        ];
        for o in ops {
            let (c, a) = set_call("item_set", o);
            assert!(UI_COMMANDS.contains(&c), "{c} must be logged/undoable");
            assert_eq!(a["kind"], "item_set");
        }
        let (c, a) = set_call("spec", SetOp::New { title: None, no_switch: true });
        assert_eq!((c, a["activate"].clone()), ("new_set", json!(false)));
    }
}
