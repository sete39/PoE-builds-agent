# Build UI, report and export

The engine ships a PoB-like page for the person: stats sidebar, passive tree, skills, items,
config, a reality-check tab with your findings, a change log and an export tab. It is a window
onto the **same PoB session you drive**, so you and the person work on one build.

## Which one to offer

| Situation | Use |
|---|---|
| The agent runs on the person's own machine (local Claude Code, Codex, Hermes, a desktop app) | **Live UI**: `poe-agent ui -s <session>` prints `{ "url" }` and opens a browser. Edits recalculate in real PoB. |
| The agent runs remotely (cloud session, a chat with a sandbox), so the person can't open `127.0.0.1` | **Report**: `poe-agent pob report -s <session> --out build.html [--findings f.json] [--power]`, then share the file (below). |
| The person only wants the build in PoB | **Export**: `poe-agent pob save --code` and the import steps at the end. |

Offer the UI or report once a build exists (after create, review or improve); don't force it on
someone who asked a quick question.

## Live UI: the loop

1. Make sure the build is loaded in a named session (`pob load ... -s mine`), then
   `poe-agent ui -s mine`. Give the person the URL.
2. Post your review into the page so they see it next to the numbers:
   write a findings JSON (shape below) and run `poe-agent pob findings set f.json -s mine`.
3. Before answering each new message while the UI is open, run
   `poe-agent pob changes -s mine --since <last seq you saw>`. Each change has `source`
   (`ui` = the person, `cli` = you, `engine` = automatic), a summary and the stat delta.
   `kind: "note"` entries are the person's notes to you, written from the UI; treat them like
   a chat message from them. Only act on entries after the latest `kind: "load"`: older ones
   belong to a previous build. `kind: "restore"` means the engine restarted and reloaded the
   last saved build; nothing was lost except undo history.
4. Respond to what they changed: explain the delta, warn if an edit broke something
   (`pob validate`), suggest the next step. Never silently undo their edits. If you change
   the build yourself, say what you changed; it appears in their change log and the page
   refreshes on its own.
5. Re-post findings when your verdict changes.

Newer versions of the page may add panels for node power and what-if (trying an item, node or
gem without applying it). If the person uses them, their results come from the same engine
commands you use (`pob power`, `pob what-if`); check `pob changes` to see what they applied.

## Report (static page)

`pob report` writes one self-contained HTML file with the whole build, your findings, the audit,
the validate issues and the PoB code. Add `--power` to embed the top-10 passive upgrades by
gain per point (adds a few seconds). It needs no network and no engine to view.

- In a runtime that can publish or display HTML (for example a Claude artifact tool, or a
  file viewer in the app), publish or show the file. Artifacts start private; the person
  chooses whether to share.
- Otherwise give the person the file path and tell them to open it in a browser.
- The report can't recalculate. Edits the person makes there are queued as a "requested
  changes" list they copy back to you. Apply them with the engine, then send a new report.

## Findings JSON

```json
{
  "verdict": "Solid mapper, not ready for pinnacle bosses",
  "confidence": "medium",
  "summary": "One or two sentences.",
  "findings": [
    { "severity": "high", "title": "Shock 50% inflates DPS", "detail": "...", "fix": "...",
      "evidence": "pob audit: conditionShockEffect reset -> -18% CombinedDPS" }
  ],
  "upgrades": [
    { "step": 1, "change": "Life/res ring", "cost": "~2 div", "gain": "+700 life, caps cold res", "slot": "Ring 1" }
  ],
  "realistic": { "label": "Pinnacle profile", "stats": { "CombinedDPS": 4100000, "TotalEHP": 61000 } }
}
```

`severity` is `high | medium | low | info`. Every number in it must come from the engine
(audit, stats, compare) or a cited price; the rules in `review-build.md` apply.

## Export to Path of Building

- `poe-agent pob save --code -s mine` prints the import code. In PoB: **Import/Export Build →
  Import from code** (PoE1 and PoE2 PoB both accept it). `--out file.xml` without `--code`
  writes raw XML.
- The export round-trips without loss on the test builds (stats, gems, items, tree, gem and
  group edits).
- Uploading to pobb.in or pastebin publishes the build. Do it only if the person asks.
