//! Template for a feature's CLI: its own clap enum, flattened into `poe-agent pob`.
//! To add a feature: create `src/cmd_<name>.rs` like this, then add `mod cmd_<name>;`,
//! one `#[command(flatten)]` variant in `PobCmd` and one dispatch arm in main.rs.

use anyhow::Result;
use clap::Subcommand;
use serde_json::{Value, json};

use crate::daemon;

#[derive(Subcommand)]
pub enum Cmd {
    /// List loaded bridge extensions (sanity check)
    ExtPing,
    /// Gear completeness: empty slots and jewel sockets, flasks, anoint, weapon DPS (also in `audit`)
    Underbuilt,
    /// Switch a flask/charm/tincture slot on (counted in stats) or off. Engine-added flasks start off.
    Flask {
        /// Slot, e.g. "Flask 1"
        #[arg(long)]
        slot: String,
        /// Switch it off instead
        #[arg(long)]
        off: bool,
    },
}

pub fn run(cmd: Cmd, session: &str) -> Result<Value> {
    match cmd {
        Cmd::ExtPing => daemon::call(session, None, "ext_ping", json!({})),
        Cmd::Underbuilt => daemon::call(session, None, "underbuilt", json!({})),
        Cmd::Flask { slot, off } => daemon::call(session, None, "set_flask", json!({ "slot": slot, "active": !off })),
    }
}
