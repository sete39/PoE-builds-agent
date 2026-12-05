# UI tests (Playwright)

Browser tests for `engine/ui/app.html`: static report pages, live mode against a mocked `fetch`, and the item parser.

- `gen-data.sh` regenerates the JSON inputs into `data/` (gitignored) via the engine CLI, using a private `POE_AGENT_HOME` and daemon. Needs the engine built (`$POE_AGENT_BIN` or `engine/target/release/poe-agent`) and `poe-agent pob setup`.
- `build.js` builds `out/` pages (static poe1/poe2, live with mocked fetch, raw).
- `test.js` loads every page at 3 widths and every tab: console errors, horizontal overflow, tree node click.
- `func.js` live interactions (edits, config, notes, undo, polling, session switch, offline banner, tree controls) and static request recording.
- `parse.js` checks the item parser against the view JSON.
- `run.sh [--no-gen]` runs all; non-zero exit on failure. `SHOTS=1` writes screenshots to `out/shots/`. `PAGES`, `SIZES`, `TABS`, `THEME` env vars narrow `test.js`.

Requires `playwright` resolvable from node (chromium installed).
