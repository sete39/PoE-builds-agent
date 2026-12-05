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

`delta` is `{ "<stat>": [before, after] }` for key stats that changed (FullDPS, CombinedDPS,
TotalEHP, Life, EnergyShield, Mana, Spirit, resists, max hits, Armour, Evasion, block, suppression,
movement speed).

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
- Mastery nodes can't be allocated yet (the engine can't choose an effect); the page says so.
- All build text (item names, mods, labels, notes) is treated as untrusted: set via `textContent`
  or escaped.
