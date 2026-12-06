# PoE Builds Agent

An AI build assistant for **Path of Exile 1 and Path of Exile 2**. It ships as an
[Agent Skill](https://agentskills.io) (Claude Code, Codex, Hermes, or any agent that
reads `SKILL.md`) plus a small engine that drives the real **Path of Building**
calculation code, so numbers come from PoB rather than from model arithmetic.

What it is meant to do:

- **Create builds** from an idea, archetype, skill, item or ascendancy, for either game,
  compared against a reference build and benchmarks, with every gear slot filled for the
  budget and numbers per stage (end of campaign, early maps, target level).
- **Review builds** honestly: separate what's real from what's PoB or poe.ninja inflation,
  such as config toggles, buffs you can't keep up, deleted defences, mirror-tier fantasy
  items, legacy gear or QoL that has been stripped out.
- **Improve builds**: find gaps (defence layers, ailments, recovery, damage scaling),
  compare against a target build or against benchmarks, and plan upgrades within a budget.
- **Research**: patch notes, meta, prices and mechanics, using web search and a browser
  when available. It cites and dates what it finds, and checks it before trusting it.
- **Stay current**: knowledge is split into durable principles and patch-specific notes,
  and a patch-sync workflow refreshes both the notes and the pinned PoB versions.

> This product isn't affiliated with or endorsed by Grinding Gear Games in any way.

## Layout

```
skills/poe-builds/        The skill: one portable folder. Copy or symlink it into any agent.
  SKILL.md                Entry point: routing, hard rules, tool index
  workflows/              Step-by-step procedures (create, review, improve, research, market, patch-sync)
  knowledge/principles/   Durable build knowledge shared by both games
  knowledge/poe1/         PoE1 mechanics, benchmarks, archetypes, current-patch notes
  knowledge/poe2/         PoE2 mechanics, benchmarks, archetypes, current-patch notes
  scripts/poe-agent       Shim that runs the engine CLI
engine/                   Rust CLI `poe-agent` + Lua bridge into headless Path of Building
scripts/                  setup.sh (build + fetch PoB for both games), install_skill.sh
docs/                     Design, data sources & policies, roadmap
tests/                    Engine tests and fixture builds
```

## Quick start

Needs Rust (cargo), git and LuaJIT 2.1 (`apt install luajit`, `brew install luajit`).

```bash
scripts/setup.sh                  # builds engine/target/release/poe-agent, fetches pinned PoB for poe1+poe2, smoke test
ln -s "$PWD/engine/target/release/poe-agent" ~/.local/bin/poe-agent   # or set POE_AGENT_BIN

scripts/install_skill.sh claude   # ~/.claude/skills/poe-builds
scripts/install_skill.sh codex    # ~/.codex/skills/poe-builds
scripts/install_skill.sh hermes   # ~/.hermes/skills/poe-builds
```

Working inside this repo, Claude Code picks the skill up from `.claude/skills/` and Codex
from `.agents/skills/` (both are symlinks to `skills/poe-builds`).

### Try the engine

```bash
poe-agent pob load https://pobb.in/<id>        # or a PoB code / file; game auto-detected
poe-agent pob audit                            # which assumptions inflate the numbers, and by how much
poe-agent pob validate                         # also flags trigger links that can't fire and unsustained mana
poe-agent pob underbuilt                       # empty slots/jewel sockets, no flasks/anoint, weapon DPS
poe-agent pob power --metric both              # best unallocated passives per point
poe-agent pob what-if item ring.txt --slot "Ring 1"   # delta without changing the build
poe-agent market price "Mageblood" --game poe1
poe-agent version-check
```

### Build UI

```bash
poe-agent pob load <code|url|file> -s mine
poe-agent ui -s mine                            # PoB-like page on 127.0.0.1, live PoB recalculation
poe-agent pob changes -s mine                   # what you changed in the page (the agent reads this)
poe-agent pob report -s mine --out build.html   # self-contained page, no engine needed (e.g. a Claude artifact)
poe-agent pob save --code -s mine               # PoB import code
```

The page has a stats sidebar, the passive tree (click to allocate), skills and gems, items,
every config option, a reality-check tab with the agent's findings and the audit, a change
log with notes for the agent and undo, and export. Edits made there run in the same PoB
session the agent uses, so it sees them. See [docs/ui.md](docs/ui.md).

Example `pob audit` finding on a test build: "# of Overlapping Spikes = 8" accounts
for −87.5% of the DPS, flasks for −43%, Rage 25 for −28%; the Uber preset shows 11.5M
against 37.5M as authored.

## Status

Working engine for both games, build UI, skill and knowledge base in place; evals and
more engine features next. See [docs/roadmap.md](docs/roadmap.md).
