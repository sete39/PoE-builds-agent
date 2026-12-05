# PoE Builds Agent

An AI build assistant for **Path of Exile 1 and Path of Exile 2**. It ships as an
[Agent Skill](https://agentskills.io) (Claude Code, Codex, Hermes, or any agent that
reads `SKILL.md`) plus a small engine that drives the real **Path of Building**
calculation code, so numbers come from PoB rather than from model arithmetic.

What it is meant to do:

- **Create builds** from an idea, archetype, skill, item or ascendancy, for either game.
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
engine/                   Python CLI `poe-agent` + Lua bridge into headless Path of Building
scripts/                  Setup: fetch/pin PoB, install skill into agents
docs/                     Design, data sources & policies, roadmap
tests/                    Engine tests and fixture builds
```

## Quick start

```bash
# 1. Engine (Python 3.10+). uv recommended.
cd engine && uv sync && cd ..

# 2. Path of Building checkouts (pinned in engine/pob-versions.toml) + LuaJIT
scripts/setup_pob.sh            # needs git, luajit, luarocks (for luautf8)

# 3. Install the skill into your agent(s)
scripts/install_skill.sh claude   # ~/.claude/skills
scripts/install_skill.sh codex    # ~/.codex/skills  (repo-local: .agents/skills is already linked)
scripts/install_skill.sh hermes   # ~/.hermes/skills
```

Working inside this repo, Claude Code picks the skill up from `.claude/skills/` and Codex
from `.agents/skills/` (both are symlinks to `skills/poe-builds`).

## Status

Early scaffold. See [docs/roadmap.md](docs/roadmap.md).
