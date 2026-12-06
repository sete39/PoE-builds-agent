# Design

## Goals

1. Full build assistant for **both** PoE1 and PoE2: create, review, improve, plan
   upgrades by budget, explain mechanics.
2. **Judgment, not just numbers.** A higher PoB number is not automatically better. The
   agent has to spot inflated or unrealistic numbers and weigh survivability, playability,
   QoL, cost and how well a build holds up when gear is incomplete.
3. **Stays correct across patches and leagues** without a rewrite every three months.
4. **Portable** across agent runtimes (Claude Code, Codex, Hermes, and others).
5. **Researches on its own** when its knowledge is missing or stale, and shows its sources.

## Architecture

```
┌─────────────────────────── Agent runtime (Claude / Codex / Hermes) ───────────────────────────┐
│  skills/poe-builds  (SKILL.md → workflows/*.md → knowledge/**/*.md, loaded on demand)        │
│        │                                   │                                 │                │
│        ▼                                   ▼                                 ▼                │
│  poe-agent CLI (Rust engine)            Web search / fetch                 Browser (if available)  │
│   ├─ code: decode/encode PoB codes  (patch notes, guides,             (poe.ninja builds pages,│
│   ├─ build: summarize/inspect XML    wiki, forum, reddit)              trade listings, JS     │
│   ├─ pob:  headless PoB calc  ──► Lua bridge ──► PathOfBuilding (PoE1) or PathOfBuilding-PoE2│
│   ├─ ninja: economy prices (poe.ninja documented endpoints)                                   │
│   ├─ trade: build trade-site search URLs                                                      │
│   └─ notes: user-local research notes with source tiers                                       │
└───────────────────────────────────────────────────────────────────────────────────────────────┘
```

### Why one skill folder instead of many skills

Skills get installed by copying a directory. Links between skills (`../other-skill/...`)
break when only one is installed. So everything lives in one folder, `skills/poe-builds/`.
It stays cheap on context through progressive disclosure: `SKILL.md` is a short router,
and workflows and knowledge files are read only when the task needs them.

### Why a CLI rather than (only) MCP

Every runtime that supports skills can run a shell command; MCP support varies. The CLI
prints JSON so agents can parse it. An MCP wrapper over the same functions can be added
later without changing the skill.

### Language: Rust engine, Lua inside PoB

- The engine is **Rust**: it runs on every agent tool call, so start-up time matters, it
  ships as one binary (no Python environment for Codex/Hermes users), and the CPU-heavy
  parts (transpiling PoB's Lua, parsing builds, future tree optimisation) are fast.
- The calculation hot path stays in **LuaJIT** because it *is* Path of Building.
  Reimplementing PoB's calcs would drift from the real tool every patch.
- PoB ships a patched LuaJIT with syntax extensions (`+=`, `continue`, `?.`). `pob setup`
  transpiles the affected files (`engine/src/luafix.rs`) into an overlay directory that the
  bridge loads first, so stock LuaJIT 2.1 works and PoB's checkout stays untouched.
- Booting PoB takes ~6 s, so a local **daemon** keeps bridges alive in named sessions
  (127.0.0.1, random port and token in `<home>/daemon.json`, idle exit after 30 min).
  Later calls take milliseconds.

### Engine: numbers come from Path of Building

- Both PoB forks share most of their structure (`src/HeadlessWrapper.lua`, `Modules/Build`,
  `Modules/Calcs`). The Lua bridge (`engine/lua/bridge.lua`) loads PoB through
  `HeadlessWrapper.lua` and serves a JSON-lines protocol on stdin/stdout:
  `load_xml`, `info`, `stats`, `audit`, `validate`, `set_config`, editing primitives...
- PoB versions are **pinned** in `engine/pob-versions.json`. `poe-agent pob setup` checks
  out the pinned versions. The patch-sync workflow bumps the pin, runs fixture builds,
  and records any differences.
- The model never invents DPS or EHP numbers. When the engine isn't available, it says
  so and reasons qualitatively, or asks the user for PoB output.

### Build UI

`engine/ui/app.html` is a PoB-like page embedded in the binary. `poe-agent ui` serves it from the
daemon (same port, Host and token checks) so the person edits the same session the agent uses;
every edit lands in a per-session change log the agent reads (`pob changes`), and the agent
posts its findings into the page (`pob findings set`). `pob report` writes the same page as a
self-contained static file (it can be published as a Claude artifact, which can't reach the
engine, so edits there become a copyable list of requested changes). Contract: `docs/ui.md`.

## Knowledge model, and handling updates

PoE knowledge rots at different speeds, so it is stored in layers:

| Layer | Example | Lifetime | Where |
|---|---|---|---|
| Principles | "Defence layers multiply; avoid single points of failure", "PoB config toggles inflate DPS" | Years | `knowledge/principles/` |
| Game mechanics | PoE1 damage-conversion order, PoE2 Spirit/stun/ailment thresholds | Until a major rework | `knowledge/poe{1,2}/mechanics.md` |
| Benchmarks and archetypes | "Pinnacle-ready max hit is roughly X", common scaling approaches | One or two leagues | `knowledge/poe{1,2}/benchmarks.md`, `archetypes.md` |
| Current patch | League mechanic, nerfs and buffs, meta, notable prices | One league | `knowledge/poe{1,2}/current.md` (has `version` and `verified` dates) |

Rules:

- Every volatile file has a header with `game_version`, `last_verified` and `sources`.
- When the running game version (from leagues, patch notes or the user) is newer than a
  file's `game_version`, the agent treats that file as **suspect**. It verifies with
  research before relying on it and tells the user.
- `workflows/patch-sync.md` is the procedure for a new patch or league. It covers: read
  patch notes, update `current.md`, flag affected archetypes and benchmarks, bump the
  pinned PoB version, run the fixtures, and commit.
- Research results worth keeping go to **user-local notes** (`poe-agent notes add`, tagged
  with source tier 1–4), which survive skill reinstalls. Tier 1–2 facts can also be proposed
  as edits to `current.md` when working in the repo. Tier 3–4 stays marked unverified.
- `poe-agent version-check` compares the pinned PoB with the latest release tag and lists
  poe.ninja's leagues, so staleness is detected automatically, not by memory.

## Data sources and policy (summary; details in skills/poe-builds/knowledge/principles/data-access.md)

- **Prices:** poe.ninja economy endpoints (`/poe1/api/economy/...`, `/poe2/api/economy/...`).
  These are documented and supported, but with no SLA. Cache responses and keep request
  volume low.
- **Meta and popular builds:** poe.ninja's builds *API* is internal. The agent reads the
  public builds *pages* the way a person would (browser or fetch, on demand, a few pages),
  or uses other public sources such as guides, ladders, reddit and forums. No bulk
  crawling.
- **Trade:** the trade API is not an official API, and GGG's terms forbid
  reverse-engineering undocumented endpoints. By default the engine **builds search URLs**
  for the user to open. With a browser tool, the agent may look at a results page the user
  asked about, at human pace. No automated bulk price scanning.
- **Characters:** GGG's OAuth app registration is closed. Characters come in through PoB's
  own import, or a poe.ninja character page, as a PoB code or XML.

## Judgment layer

The most important knowledge files are `principles/build-evaluation.md` and
`principles/pob-pitfalls.md`. Every review or create workflow ends with a **reality
check** step that must:

1. Run `pob audit`: the engine resets each non-default config option alone, turns flasks
   off, and evaluates every boss preset, reporting the % effect of each.
2. List each inflated assumption and its effect on DPS, and recompute with a realistic profile.
3. Check defence layers against the benchmark for the user's content goal.
4. Check QoL and playability: movement, ailment handling, mana sustain, clear vs single
   target, button count, how it feels to play.
5. Report a *confidence* level and what would change the verdict.

## Adding an engine feature

Features are additive so several can be developed in parallel:

1. **Bridge:** `engine/lua/ext/<name>.lua` receives `ctx` (bridge helpers such as
   `requireBuild`, `recalc`, `snap`, `delta`, `resolveNode`, `newItem`, `configVarList`, plus
   `ctx.commands`) and adds functions to `ctx.commands`. Register it with one line in
   `engine/src/lua_ext.rs`. Template: `ext/core.lua`.
2. **CLI:** `engine/src/cmd_<name>.rs` with its own clap `Cmd` enum and `run(cmd, session)`;
   add `mod cmd_<name>;`, one `#[command(flatten)]` variant in `PobCmd` and one dispatch arm in
   `main.rs`. Template: `cmd_core.rs`.
3. **Edits vs reads:** a command that changes the build must be listed in
   `changelog::UI_COMMANDS` (logged, undoable, autosaved) and may return `_summary` for the log.
   Read-only commands (what-if, data, power) must not be listed and must leave the build as
   they found it.
4. **Tests:** a smoke step in `tests/smoke.sh` on the current-tree fixtures.

## Game data

Read-only lookups over the data bundled with the pinned PoB (`engine/lua/ext/data.lua`,
`engine/src/cmd_data.rs`). With `--game poe1|poe2` they run in a `_data_<game>` session and need no
build; without it they use the session's build (its game and tree version). They use PoB's own
helpers, so the text matches what Path of Building shows.

| Command | What it returns | PoB code and data it reads |
|---|---|---|
| `pob gem "<name>" [--level L] [--quality Q] [--levels 1,10,20-21]` | tags, colour, support/active, requirements, cost/reservation/cast or attack time/crit/effectiveness, stat lines per stat set, quality effects, transfigured/Vaal/awakened/family variants, PoB's rendered tooltip | `Data/Gems.lua`, `Data/Skills/*.lua`, `calcLib.buildSkillInstanceStats` and `getGemStatRequirement` (`Modules/CalcTools.lua`), `Modules/StatDescriber.lua` + `Data/StatDescriptions`, `Data/SkillStatMap.lua`, `Data/Costs.lua`, `Classes/GemTooltip.lua` |
| `pob supports-for "<skill>" [--top N] [--no-rank] [--static] [--legacy] [--imbued]` | supports PoB says can support the skill (`calcLib.canGrantedEffectSupportActiveSkill`: require/exclude/add skill types, weapon types); ranked by DPS gain when the session's build has the skill in a socket group | as above, plus `calcs.getMiscCalculator` (`Modules/Calcs.lua`) the way `Classes/GemSelectControl.lua` sorts gems: each support is added alone to the group, measured, removed; main group/skill are restored, the build is not rebuilt |
| `pob unique "<name>"` | every exact match, per-variant line lists, all lines with variants/versions and roll ranges, league, source, legacy flags (`Pre x.y.z` variants, "No longer obtainable") | `Data/Uniques/*.lua` parsed by `Classes/Item.lua` (`main.uniqueDB`) |
| `pob mods --base "<base>" [--ilvl N] [--type prefix\|suffix\|all] [--influence shaper,...] [--craft] [--search s] [--all-sources]` | explicit mod families that can roll on the base at that item level, with derived tiers, required level, weight, group, tags, influence/elevated flags; `--craft` adds bench crafts and essence mods | `Data/Bases/*.lua`, `Data/ModExplicit.lua` and friends (PoE1) / `Data/ModItem.lua` (PoE2) through a probe `Item` (`item.affixes`, `Item:GetModSpawnWeight`), `Data/ModMaster.lua` (PoE1 only), `Data/Essence.lua` |
| `pob ascendancy "<name>"` | class, notables with full stat text (wrapped tree lines joined; lines PoB's parser does not recognise flagged), small nodes summarised | the passive tree of the session (`TreeData/<version>/tree.lua` via `Classes/PassiveTree.lua`) |

Gaps in PoB's data: tiers are not stored (derived per affix type and stat, highest required level
= T1); PoE2 mod weights are only 1/0 eligibility flags (no `weightVal` above 1 and no
`weightMultiplierVal` in any PoE2 `Data/Mod*.lua`); PoE2 has no bench craft data; PoE2's
desecrated mod pool is not included in `mods`; PoE1 Viscera and PoE2 Transcendent Limb bases have no
mod pool in PoB. Ranked support gains are PoB's numbers for one support added alone at its max
natural level (legacy and imbued-only supports are left out unless asked for).

## What-if and node power

Read-only analysis in `engine/lua/ext/whatif.lua` + `engine/src/cmd_whatif.rs`. None of these
commands is in `changelog::UI_COMMANDS`; they never call `recalc()` and leave the build as found.

| Command | How PoB evaluates it |
|---|---|
| `pob power [--metric dps\|ehp\|both] [--top N] [--max-cost K] [--kind notable\|keystone\|major\|all] [--sort per-point\|total] [--verify N]` | One `calcFunc({ addNodes = node + its path })` per unallocated candidate, the same call as `CalcsTab:PowerBuilder`'s path power. Gain is % DPS (FullDPS when the build has Full DPS groups, else CombinedDPS + minion CombinedDPS), % TotalEHP, or their sum; `gain_per_point` divides by the path cost. Skips masteries, ascendancy nodes and multiple-choice nodes. Default `--kind major` (notables + keystones); `all` defaults to `--max-cost 6`. |
| `pob what-if item <file\|-> [--slot S]` | `calcFunc({ repSlotName, repItem })` (item gets `NormaliseQuality` like `add-item`). Without `--slot`, the first slot the item fits. |
| `pob what-if alloc <nodes...>` / `dealloc <nodes...>` | `addNodes` with each node's path (later nodes path through earlier ones, same 0-1 BFS rules as `PassiveSpec`), or `removeNodes` with the node and its dependents. On PoE2, attribute nodes on a path count as the attribute the real allocation would pick (`spec.attributeIndex`, Strength by default), using switched copies so `spec.hashOverrides` is untouched. |
| `pob what-if gem --group G --gem N [--level L] [--quality Q] [--enabled B] [--name GEM]` | No override exists: the gem instance is changed in memory, `calcFunc({})` runs, every field is put back. This is PoB's `GemSelectControl:CalcOutputWithThisGem` pattern. |
| `pob what-if config key=value ...` | Config input changed in memory, `BuildModList()`, `calcFunc({})`, input restored, `BuildModList()`. |
| `pob trade-query --slot S [--max-price N --currency C --league L --weights Stat=w,...]` | PoB's `TradeQueryGenerator`: `ExecuteQuery`/`GenerateModWeights` test every mod in the bundled `Data/QueryMods.lua` for the slot's category at mid roll on a blank base with `calcFunc({ repSlotName, repItem })`, and `FinishQuery` assembles the weighted-sum query. Default stat weights are PoB's (FullDPS 1, TotalEHP 0.5). The generator's constructor is never run (it only downloads when `QueryMods.lua` is missing), `launch.DownloadPage` is blocked for the call, and the engine builds the URL itself. **No request goes to pathofexile.com.** PoE1 uses PoB 2.69's URL format (`/trade/search/<league>/<base64url(gzip(query))>`). PoE2 uses PoB-PoE2's (`/trade2/search/poe2/<league>?q=<json>`). |

Output: `before`, `after` and `delta` (`{stat: {before, after, change, pct}}`), or ranked
`results` for power, plus the proof fields below.

Validation, at three levels:

1. **Every call:** the engine compares the session's full `stats --all` before and after
   (`build_unchanged`, and it is an error if they differ).
2. **Bridge proof:** after measuring, `calcFunc({})` must equal the calculator's base output
   (`restored.calc_matches_base`). Gem and config also check that `SaveDB` XML is byte-identical
   (`restored.xml_identical`). `base_matches_main` checks that the calculator's base equals
   `mainOutput` on every stat both produce.
3. **`--verify`:** the session's XML is loaded into a scratch session (`_whatif_verify`) and the change
   is applied for real there (`alloc_nodes`, `add_item` in the chosen slot, `set_gem`, `set_config`;
   for power: alloc → stats → dealloc the path → stats). The real deltas are compared with the
   predicted ones (`max_relative_error`, `match` below 1e-9 and at least one stat compared). A gem swap (`--name`) is applied for
   real by setting the gem id the way PoB's gem picker does, then running `set_gem`, which calls
   `ProcessSocketGroup` and recalculates. On both fixtures the error was 0.0 for every subcommand.

Timings (release build, warm daemon): power with `--kind major` takes about 3.6 s on the PoE1 3.30
fixture (462 candidates) and 4.2 s on the PoE2 0.5 fixture (825 candidates). `--kind all` takes
7.5 s on PoE1 (1025 candidates within 6 points) and 16 s for the whole tree. With one Full DPS group
it takes about 6 s, with two about 11 s: each group adds a calc pass per candidate. trade-query
takes about 1.5 s per slot.

Limits: masteries (PoE1 effect choice), ascendancy nodes and cluster-jewel notables aren't ranked.
Radius or timeless jewels that transform tree nodes are evaluated without the transformation (PoB
needs a cloned spec for that). Flask slots give no trade weights, because PoB's generator doesn't
value flask mods, and `what-if item` on a flask shows only passive effects, since PoB doesn't
count a newly equipped flask as active. Jewels in tree sockets go through `repSlotName` like any
other slot, but this hasn't been checked against a real equip. In power verification PoB can break
a tie between two equal-cost paths differently (`same_path: false`, e.g. on cluster jewel rings).
The numbers still match, and the scratch session removes exactly the nodes the real allocation
added.
