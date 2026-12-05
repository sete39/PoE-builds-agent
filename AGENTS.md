# Agent instructions (all runtimes)

This repo builds a Path of Exile 1 + 2 build assistant. Two kinds of work happen here:

1. **Using the assistant** (making or reviewing builds): follow `skills/poe-builds/SKILL.md`.
2. **Developing the assistant** (editing skills, knowledge, engine): read `docs/design.md` first.

## Conventions

- Keep `skills/poe-builds/` self-contained. Never reference files outside it from a skill
  file, because the folder gets copied into other agents on its own.
- Volatile knowledge files carry a YAML header: `game`, `game_version`, `last_verified`
  (YYYY-MM-DD), `sources`. Update `last_verified` only when you actually re-checked the content.
- Never write DPS/EHP numbers into knowledge files as facts unless they are clearly labelled
  benchmarks with a version and a source.
- Engine output is JSON on stdout; logs go to stderr.
- Run tests: `cd engine && cargo test` (unit), `tests/smoke.sh` (end-to-end; needs LuaJIT and `poe-agent pob setup`)
  and `tests/ui/run.sh` (build UI in headless Chromium; needs Node + Playwright). Rebuild the engine after
  editing `engine/ui/app.html` (it is embedded).
- After changing `engine/lua/bridge.lua`, rebuild the engine (the bridge is embedded) and
  restart the daemon: `poe-agent daemon stop`.
- Commit small and often.
