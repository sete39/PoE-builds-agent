# Build UI: design and API contract

The build UI is a PoB-like web page for the person using the skill. It is a two-way window onto
the same headless-PoB session the agent drives:

- **Person → agent:** every edit made in the UI (tree, gems, items, config, level, class) runs in
  real PoB inside the daemon session and lands in that session's **change log**. The agent reads
  it with `poe-agent pob changes`, together with `pob view`/`pob stats`. The person can also leave
  a **note for the agent** from the UI ("want more ES", "can't afford this ring").
- **Agent → person:** the agent posts its review (verdict, findings, upgrade plan) with
  `poe-agent pob findings set <file.json>`; the UI shows it next to the numbers.

One front-end file, `engine/ui/app.html`, is embedded in the binary (`include_str!`) and runs in
two modes:

| Mode | Started by | Edits | Data |
|---|---|---|---|
| `live` | `poe-agent ui [--session S]` (daemon serves it on 127.0.0.1) | Yes, recalculated by PoB | `/api/*` |
| `static` | `poe-agent pob report --out build.html [--findings f.json]` | No (shows a "requested changes" list the person can copy back to the agent) | embedded JSON |

The static file is fully self-contained (no network), so it can be opened locally, attached, or
published as a claude.ai artifact. Artifacts can't reach localhost, so there is no live recalculation
there; export is a Copy button (downloads are blocked in artifacts).

## Boot object

The server replaces the literal `/*POE_UI_BOOT*/null` in `app.html` with a JSON object
(serialised with `</` → `<\/`, U+2028/U+2029 escaped):

```jsonc
// live
{ "mode": "live", "session": "default", "token": "<hex>", "sessions": ["default", "..."] }
// static
{ "mode": "static", "generated": "2026-12-05T13:50:00Z",
  "view": { /* pob view */ }, "tree": { /* pob tree-layout */ }, "config": [ /* pob config-options */ ],
  "audit": { /* pob audit, optional */ }, "findings": { /* findings, optional */ },
  "code": "<PoB import code>", "changes": [ /* change log, optional */ ] }
```

## HTTP API (live mode)

Served by the daemon on its existing random port, HTTP/1.1, JSON bodies.

Security: bind 127.0.0.1 only; reject requests whose `Host` is not `127.0.0.1:<port>` or
`localhost:<port>` (DNS rebinding); every `/api/*` request must carry header `X-Poe-Token: <token>`
(token from the boot object; the page itself is only served at `/ui?t=<token>`); no CORS headers.
The token is 128 bits from the OS RNG.

All responses: `{ "ok": true, "result": ... }` or `{ "ok": false, "error": "..." }`. Command-level
failures (bridge errors, bad args, a command not on the whitelist, a missing session) are HTTP 200
with `ok: false`; only protocol and security failures use 4xx (also with an `ok: false` body).
Clients must check `ok`. Sessions whose names start with `_` are internal: not logged, not listed.
`?session=S` selects the session (default `default`).

| Method, path | Result |
|---|---|
| `GET /ui?t=TOKEN&session=S` | `app.html` with live boot object |
| `GET /api/sessions` | `[{ "name", "game", "label" }]` |
| `GET /api/view` | `pob view` |
| `GET /api/tree` | `pob tree-layout` (server caches per game + tree_version) |
| `GET /api/config` | `pob config-options` |
| `GET /api/audit` | `pob audit` (slow: up to a few seconds) |
| `GET /api/validate` | `pob validate` |
| `GET /api/export` | `{ "code": "<PoB import code>", "xml": "<xml>" }` |
| `GET /api/changes?since=N` | `{ "seq": <latest>, "changes": [Change] }` |
| `GET /api/findings` | findings object or `null` |
| `POST /api/cmd` body `{ "cmd", "args" }` | `{ "result", "seq", "delta", "view" }` |
| `POST /api/undo` | `{ "seq", "view", "delta" }` restores the XML from before the last edit |
| `POST /api/note` body `{ "text" }` | `{ "seq" }` adds a note-for-the-agent to the change log |
| `POST /api/load` body `{ "input", "name"? }` (code, pobb.in/pastebin link or XML; never a local file) | `{ "seq", "view" }` |

`POST /api/cmd` accepts only these bridge commands (anything else → error):

| cmd | args |
|---|---|
| `alloc_nodes` / `dealloc_nodes` | `{ "nodes": [id or name, ...] }` (PoB pathing allocates the path) |
| `set_config` | `{ "values": { "var": value or null } }` (null resets to default) |
| `set_main_skill` | `{ "group_index", "active_index"? }` |
| `set_gem` | `{ "group_index", "gem_index", "level"?, "quality"?, "enabled"? }` |
| `set_group` | `{ "group_index", "enabled"?, "include_full_dps"? }` |
| `add_item` | `{ "text": "<item text as copied in game>", "slot"? }` |
| `unequip` | `{ "slot" }` |
| `add_skill_group` | `{ "text": "Gem Name 20/20\n...", "main"? }` |
| `remove_skill_group` | `{ "group_index" }` |
| `set_level` | `{ "level" }` |
| `set_class` | `{ "class"?, "ascendancy"? }` |
| `alloc_nodes` (extra args) | `"effect": id` (the one mastery in `nodes`), `"mastery_effects": { "<node>": id }`, `"weapon_set": 1 \| 2` (PoE2) |
| `set_mastery` | `{ "node", "effect" }` allocates the mastery with that effect, or changes the effect |
| `use_set` | `{ "kind", "index" }` switch the active set; `kind` is `spec`, `item_set`, `skill_set` or `config_set`; `index` is the 1-based list position |
| `new_set` | `{ "kind", "title"?, "activate"? }` copies the active set (default title "<title> (Copy)") and switches to it unless `activate: false` |
| `rename_set` | `{ "kind", "index", "title" }` |
| `delete_set` | `{ "kind", "index" }` (refused for the last one; deleting the active one activates the previous) |
| `set_weapon_set` | `{ "set": 1 \| 2 }` active weapon set (PoE2; in PoE1 it is the weapon swap). Moves the main skill like PoB's buttons |
| `set_group_slot` | `{ "group_index", "slot" }` binds a skill group to an item slot (`""` clears). PoE2: `Weapon 1 Swap`/`Weapon 2 Swap` = weapon set 2 skills |

Each of these returns `_summary` (the change-log line). `alloc_nodes` without an effect for a mastery
does not allocate it: the entry in `failed` has a `reason` listing the choices (`28676 = 100% increased
Evasion Rating from Equipped Body Armour; ...`).

`delta` is `{ "<stat>": [before, after] }` for key stats that changed (FullDPS, CombinedDPS,
TotalEHP, Life, EnergyShield, Mana, Spirit, resists, max hits, Armour, Evasion, block, suppression,
movement speed).

## Data shapes added by `ext/state.lua`

`pob view` (and every `view` the API returns) carries these fields besides the original ones:

```jsonc
{
  "build_rev": 14,            // increases on every build-changing edit (any source, undo, load, restore);
                              // not on notes. Survives daemon restarts. Tag an audit with it: stale if it differs.
  "points_used": 102,         // PoE2: normal passives = PoB's count − min(weapon set 1, weapon set 2)
  "points_max": 115,          // PoB's budget for the character level (inverse of Build.lua EstimatePlayerProgress,
                              // using PoB's act/quest-point table: level − 1 + quest points + extra/bandit)
  "points_max_at_100": 123, "points_source": "Build.lua acts",   // PoE2: "Build.acts"
  "ascendancy_points_max": 8, // PoB's constant
  "ascendancy_points_expected": 8,   // PoE1 only: labs by level from PoB's lab hints (33/55/68/75 → 2/4/6/8); PoE2 null
  "masteries": [ { "id": 50757, "name": "Evasion Mastery", "effect": 28676,
                   "stats": ["100% increased Evasion Rating from Equipped Body Armour"] } ],
  // Cluster jewels: generated nodes (ids >= 65536) are NOT in tree-layout; medium/small cluster sockets
  // are, but flagged `proxy: true` and placed where PoB hides them.
  // view.allocated contains their ids. Draw them like tree nodes: same keys as tree-layout nodes,
  // `g` is the subgraph id (centre in cluster_groups), `o` an orbit index into tree-layout orbit_radii.
  "cluster_nodes": [ { "id": 65898, "x": 5055, "y": -7869, "n": "Repeater", "t": "N",
                       "sd": ["30% increased Projectile Damage", "8% increased Attack and Cast Speed"],
                       "g": 65888, "o": 3, "socket": 21984, "alloc": true, "path_cost": 2 },   // path_cost when unallocated
                     { "id": 13170, "t": "J", "jewel": true, "n": "Medium Jewel Socket", "...": "..." },
                     { "id": 65900, "t": "M", "n": "Nothingness", "o": 0, "...": "..." } ],   // decorative centre
  "cluster_edges": [ [64583, 65890, 1], [21984, 65888, 0] ],   // [a, b, arc]; arc 1 = same group and orbit
                                                                // (draw an arc round the group centre)
  "cluster_groups": { "65888": { "x": 4888, "y": -8159, "socket": 21984, "slot": "Jewel 21984",
                                 "jewel": "Storm Spiral, Large Cluster Jewel" } },
  // A cluster_nodes entry with the id of a tree-layout node (medium sockets inside a large cluster)
  // replaces it. Tree-layout nodes with `proxy: true` are hidden by PoB; draw them only via cluster_nodes.
  "tree_specs":  { "active": 1, "list": [ { "index": 1, "id": 1, "title": "Default", "class": "Ranger",
                   "ascendancy": "Deadeye", "points_used": 108, "ascendancy_points_used": 8, "tree_version": "3_30" } ] },
  "item_sets":   { "active": 2, "list": [ { "index": 1, "id": 1, "title": "Default", "weapon_set": 1 }, { "index": 2, "id": 2, "title": "Swap", "weapon_set": 1 } ] },
  "skill_sets":  { "active": 1, "list": [ { "index": 1, "id": 1, "title": "Default", "groups": 3 } ] },
  "config_sets": { "active": 1, "list": [ { "index": 1, "id": 1, "title": "Default" } ] },
  // `active` and `index` are list positions (use them with use_set/rename_set/delete_set); `id` is PoB's.
  "weapon_sets": { "active": 1, "passives": true,          // PoE1: { "active": 1|2, "passives": false }
                   "nodes": { "1": [60230], "2": [15408, 26682, 29432] },   // passives allocated to each set
                   "points_used": [1, 3], "points_max": 24, "alloc_mode": 0 },
  "items": [ { "slot": "Weapon 1 Swap", "weapon_set": 2, "active": true, "corrupted": true,   // weapon_set/active on weapon slots
               "mods": [ { "line": "+10% to Fire Resistance", "kind": "rune", "flags": ["enchant", "implicit", "rune"] },
                         { "line": "Allocates Hollow Palm Technique", "kind": "enchant", "anoint": true, "crafted": true, "flags": ["crafted", "enchant", "implicit"] },
                         { "line": "+30% to Cold Resistance", "kind": "desecrated", "flags": ["desecrated"] } ],
               "...": "..." } ],
  "skills": [ { "index": 1, "slot": "Weapon 1 Swap", "weapon_set": 2, "slot_enabled": false, "...": "..." } ]
}
```

Mod `kind` comes from the line table PoB parsed the line into, refined by PoB's line flags:
`enchant` (includes anoints, `anoint: true`, and PoE1 `{crafted}` lines inside the implicit count),
`rune` (PoE2 runes/soul cores), `scourge`, `crucible`, `implicit` / `synthesised` / `eater` / `exarch` /
`crafted-implicit`, `explicit` / `fractured` / `desecrated` / `mutated` (foulborn) / `crafted` / `custom`.
`flags` lists every PoB flag on the line; `crafted` and `unsupported` stay as before; `inactive: true`
marks lines of another unique variant (PoB hides them). PoB has no per-line "corrupted implicit": an
item-level `corrupted: true` is all it knows.

`pob tree-layout` additions (still static per tree version, cached): mastery nodes carry
`me: [{ "id", "sd" }]` (their effect choices; an effect is unavailable when another allocated mastery in
`view.masteries` has it); PoE2 class starts carry `cls: [classIndex, ...]` (one start serves two classes;
so `cls` is a number in PoE1 and an array in PoE2: find a class's start with `classes[].start_node`
rather than comparing `cls`); `classes[].start_node` for both games; `proxy: true` on cluster proxy nodes.

Read-only CLI equivalents: `pob mastery <node>` (choices with `taken_by`), `pob clusters`, `pob specs`,
`pob item-sets`, `pob skill-sets`, `pob config-sets`, `pob weapon-set`.

## Change log

Kept per session by the daemon, in memory and appended to `<home>/sessions/<session>.changes.jsonl`.
Recorded for every mutating command from **any** source (UI, CLI, undo, load, note), so the agent
and the person see the same history. After every logged edit the build is autosaved to
`<home>/sessions/<session>.xml`; if the daemon restarts (idle exit, `daemon stop`), the next call
for that session restores it and logs a `restore` entry (undo history is lost). `pob close`
deletes the autosave.

```jsonc
// Change
{ "seq": 12, "ts": "2026-12-05T13:51:02Z", "source": "ui" | "cli" | "agent" | "engine",
  "kind": "cmd" | "undo" | "load" | "note" | "restore",
  "cmd": "set_gem", "args": { ... }, "summary": "Perforate: level 20 → 21",
  "delta": { "CombinedDPS": [1.2e6, 1.31e6] }, "text": "for notes" }
```

CLI: `poe-agent pob changes [--since N]` prints `{ seq, changes }`. CLI edits are recorded with
source `cli` (agents running the CLI count as `cli`).

## Findings (agent → UI)

`poe-agent pob findings set <file.json|->` stores this per session (and `pob report --findings`
embeds it):

```jsonc
{ "verdict": "Solid mapper, not ready for pinnacle bosses", "confidence": "medium",
  "summary": "One or two sentences.",
  "findings": [ { "severity": "high" | "medium" | "low" | "info", "title": "...", "detail": "...",
                  "fix": "...", "evidence": "pob audit: shock 50% → −18% DPS" } ],
  "upgrades": [ { "step": 1, "change": "...", "cost": "~2 div", "gain": "+18% eHP", "slot": "Ring 1" } ],
  "realistic": { "label": "Pinnacle profile", "stats": { "CombinedDPS": 4.1e6, "TotalEHP": 61000 } } }
```

## Front-end features (app.html)

Layout like PoB: a left **stats sidebar** (always visible) and tabs **Tree, Skills, Items, Config,
Reality check, Changes, Export**.

- Sidebar: class/ascendancy/level, main skill picker, key offence and defence stats grouped like PoB
  (DPS, hit, speed, crit; Life/ES/Mana/Spirit, EHP, max hits by type, resists with over-cap,
  armour/evasion, block, suppression, regen, movement). After an edit each changed stat shows its
  delta (green better, red worse; "better" is per-stat).
- Tree: canvas, pan (drag) and zoom (wheel, pinch, buttons), fit-to-allocated on load, arcs for
  same-orbit edges, node sizes by type, allocated path highlighted, ascendancy nodes drawn, hover
  tooltip (name + stat lines), search box that highlights matches, click to allocate or deallocate
  (live mode), points used / available. Reasonable at 2.3k–5k nodes.
- Skills: socket groups with gems (support vs active styling, level/quality editable, enable toggles,
  include-in-Full-DPS, set main skill), add a group from pasted text, remove a group.
- Items: equipped slots grid like PoB's item list, item card with rarity colour, implicit/explicit
  and crafted mods, unsupported lines flagged, paste item text to equip into a slot, unequip.
- Config: PoB's options grouped by section with search and a "changed only" filter; check / count /
  list inputs; set options marked; reset to default.
- Reality check: findings (verdict, confidence, severity-sorted list, upgrade plan) and audit results
  (each inflated config with its % effect, flasks, boss presets) as horizontal bars.
- Changes: the change log (source, summary, delta), "note for the agent" box, Undo.
- Export: Copy PoB code (clipboard on click, with a select-all textarea fallback), download `.xml`
  where downloads work (live mode), and in static mode the requested-changes list to copy.
- Works at 400 px wide and beside a chat (~700 px). Dark theme by default; Light and Auto
  (follow the system) are opt-in from the header and remembered. No external requests in static
  mode except optional Google Fonts with fallbacks.
- Static mode keeps the controls but queues each edit as a requested change (Export tab, Copy).
- Mastery nodes: clicking one offers its effects (`tree.nodes[].me`, minus effects taken in
  `view.masteries`) and sends `set_mastery` (or `alloc_nodes` with `effect`).
- All build text (item names, mods, labels, notes) is treated as untrusted: set via `textContent`
  or escaped.
