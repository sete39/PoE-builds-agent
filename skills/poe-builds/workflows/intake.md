# Intake

Goal: know enough about the player and context that the advice fits. Ask in **one**
compact message, only for what you can't infer from the request or a build they pasted.
If they want a quick answer, state your assumptions and go.

## Always establish

| Item | Why it matters | Default if unknown |
|---|---|---|
| **Game**: PoE1 or PoE2 | Different games. Detect from a PoB code (`PathOfBuilding2` root = PoE2) or wording (Spirit, dodge roll, uncut gems = PoE2; Labyrinth, Awakened gems, 6-links = PoE1) | Ask |
| **League / version** | Mechanics, items and prices are league-specific | Current challenge league (`poe-agent market leagues --game g`) |
| **SC or HC** | HC needs much stronger defences and no "log out to survive" | SC |
| **Trade, SSF, Ruthless** | SSF can't buy the key unique; Ruthless changes everything | Trade |
| **Budget** in that league's real currency | Determines what's realistic | Ask; otherwise give a ladder: starter / mid / high |
| **Content goal** | Mapping speed, bossing, ubers, Delve, Sanctum, Simulacrum, Heist, PoE2 pinnacles... | "Comfortable endgame mapping + main bosses" |

## Ask when relevant

- **Playstyle**: melee/ranged/minions/totems/DoT, button tolerance (1-button vs combo),
  flask/charm piano tolerance, controller vs keyboard, comfort with self-damage or
  low-life setups, latency.
- **Where they are now**: level, act/maps, current gear (a PoB code or pobb.in link is
  best; else a poe.ninja character link; else pasted item text).
- **What they like or hate** about their current or past builds.
- For reviews: **what's going wrong** (dying to what? too slow? can't kill bosses?).

## Checks before any current-patch advice

1. `poe-agent version-check`: are the pinned PoB versions current, and what leagues exist?
2. Compare with the `game_version` header of `knowledge/<game>/current.md`. If the game
   is newer, follow `workflows/research.md` before claiming anything patch-specific.
3. `poe-agent notes show --game <g>` for facts learned in earlier sessions.

## Output

A two-to-four line restatement: "PoE1 3.30 Covens SC trade, ~20 div, want a tanky
bosser, hate piano flasks. Assuming no Mageblood." Then proceed.
