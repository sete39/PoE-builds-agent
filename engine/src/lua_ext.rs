//! Bridge extensions: one Lua file per feature in `engine/lua/ext/`, embedded here.
//! `Bridge::spawn` writes them to `<home>/ext/` and lists them in `POE_AGENT_EXT`; the bridge
//! runs each with a `ctx` table of helpers and its `commands` table (see the end of bridge.lua).
//!
//! To add a feature: create `engine/lua/ext/<name>.lua` and add one line below.

pub const EXT: &[(&str, &str)] = &[
    ("core", include_str!("../lua/ext/core.lua")),
    ("data", include_str!("../lua/ext/data.lua")),
    ("state", include_str!("../lua/ext/state.lua")),
    ("quality", include_str!("../lua/ext/quality.lua")),
    ("whatif", include_str!("../lua/ext/whatif.lua")),
    ("analysis", include_str!("../lua/ext/analysis.lua")),
];
