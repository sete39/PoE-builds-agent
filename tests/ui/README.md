# UI tests (Playwright)

Browser tests for `engine/ui/app.html`: static report pages, live mode against a mocked `fetch`, and the item parser.

- `gen-data.sh` regenerates the JSON inputs into `data/` (gitignored) via the engine CLI, using a private `POE_AGENT_HOME` and daemon (if `POE_AGENT_HOME` is set it uses that one and stops its daemon at the end). Needs the engine built (`$POE_AGENT_BIN` or `engine/target/release/poe-agent`) and `poe-agent pob setup`. Data sets: `poe1`/`poe2` (old fixtures), `c1` (PoE1 3.30 cluster jewel + mastery) and `w2` (PoE2 0.5 weapon sets), the last two also with `validate`, `underbuilt`, `power`, `mastery` and `whatif` outputs.
- `build.js` builds `out/` pages: `static-{poe1,poe2,c1,w2}`, `live` (session ui1), `live-c1` (ui3), `live-w2` (ui4) with a mocked, stateful `fetch` (masteries, sets, weapon sets, gem swap, `build_rev`; read-only `/api/power`, `/api/whatif`, `/api/mastery`, `/api/validate`, `/api/underbuilt`), and `raw`. One c1 item gets synthetic mods of every kind plus `corrupted`.
- `test.js` loads every page at 3 widths and every tab: console errors, horizontal overflow, tree node click.
- `func.js` live interactions (edits, config, notes, undo, polling, session switch, offline banner, tree controls; mastery picker with taken_by, cluster alloc, set new/rename/switch/delete, weapon-set switch and alloc mode, group slot, gem swap, power panel, item what-if + equip, mod kinds, stale markers) and static request recording (including disabled power / what-if).
- `parse.js` checks the item parser against the view JSON.
- `run.sh [--no-gen]` runs all; non-zero exit on failure. `SHOTS=1` writes screenshots to `out/shots/`. `PAGES`, `SIZES`, `TABS`, `THEME` env vars narrow `test.js`.

Requires `playwright` resolvable from node (chromium installed).
