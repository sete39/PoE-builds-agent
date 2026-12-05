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
│  poe-agent CLI (engine)            Web search / fetch                 Browser (if available)  │
│   ├─ code: decode/encode PoB codes  (patch notes, guides,             (poe.ninja builds pages,│
│   ├─ build: summarize/inspect XML    wiki, forum, reddit)              trade listings, JS     │
│   ├─ pob:  headless PoB calc  ──► Lua bridge ──► PathOfBuilding (PoE1) or PathOfBuilding-PoE2│
│   ├─ ninja: economy prices (poe.ninja documented endpoints)                                   │
│   ├─ trade: build trade-site search URLs                                                      │
│   └─ browse: render a JS page to text (optional, Playwright)                                  │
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

### Engine: numbers come from Path of Building

- Both PoB forks share most of their structure (`src/HeadlessWrapper.lua`, `Modules/Build`,
  `Modules/Calcs`). The Lua bridge (`engine/lua/bridge.lua`) loads PoB through
  `HeadlessWrapper.lua` and serves a JSON-lines protocol on stdin/stdout:
  `load_xml`, `stats`, `set_config`, `compare`, ...
- PoB versions are **pinned** in `engine/pob-versions.toml`. `scripts/setup_pob.sh` checks
  out the pinned versions. The patch-sync workflow bumps the pin, runs fixture builds,
  and records any differences.
- The model never invents DPS or EHP numbers. When the engine isn't available, it says
  so and reasons qualitatively, or asks the user for PoB output.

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
- Research results worth keeping get written back into `current.md` with source and date,
  so the knowledge base improves over time instead of being re-researched every session.

## Data sources and policy (summary; details in data-sources.md)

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

1. Recompute with realistic config (map vs boss presets, uptime-honest buffs).
2. List each inflated assumption and its effect on DPS.
3. Check defence layers against the benchmark for the user's content goal.
4. Check QoL and playability: movement, ailment handling, mana sustain, clear vs single
   target, button count, how it feels to play.
5. Report a *confidence* level and what would change the verdict.
