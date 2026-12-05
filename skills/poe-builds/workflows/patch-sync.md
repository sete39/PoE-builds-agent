# Patch sync: keep engine and knowledge current

Run when: a new league or patch launches, `poe-agent version-check` shows a newer PoB
release, a knowledge file's `game_version` is behind the live game, or the user says
"new patch".

## 1. Detect

```
poe-agent version-check
```

Note: pinned vs latest PoB tag per game, poe.ninja leagues (a new league name = new
league), and the `game_version` headers in `knowledge/<game>/*.md`.

## 2. Engine (PoB)

If a newer PoB release exists:

```
poe-agent pob setup --game <g> --ref <new tag>
tests/smoke.sh                      # from the repo, if available
```

If it works, bump `engine/pob-versions.json` (ref, game_version, notes) in the repo and
commit. If the bridge breaks (PoB internals changed), keep the old pin, note it in
`pob-versions.json`, and open an issue/TODO. The transpiler (`poe-agent luafix <file>`)
and `engine/lua/bridge.lua` are the usual places to fix.

**When the game patched but PoB hasn't released yet**: PoB numbers are approximate.
Changed skills/items may be wrong; new ones are missing. Say so in every answer
until a release lands (check again each session).

## 3. Knowledge

1. Get the official patch notes (forum, or poedb/poe2db `Version_x.y.z` mirror). Read
   them in full, including hotfix letters.
2. Update `knowledge/<game>/current.md`: league mechanic, systemic changes (item
   generation, crafting, defences, ailments), balance changes by archetype, new/removed
   uniques. Header: new `game_version`, `last_verified`, `sources`.
3. Check each durable file against the notes and mark or fix what changed:
   - `mechanics.md`: mechanic reworks.
   - `benchmarks.md`: monster damage, defence formula changes, new map mods.
   - `archetypes.md`: nerfed/buffed scaling routes, removed interactions.
   - `pob-pitfalls.md`: new config options or mechanics PoB handles differently.
4. Anything you can't verify yet goes in an "Unverified" section with source tier, not
   in the main text.
5. Commit with a message like `knowledge(poe1): 3.31 patch sync`.

## 4. Big resets

For a major version change (e.g. PoE2 0.x → 1.0, a new PoE1 era), treat **all**
benchmarks, archetypes and current notes for that game as void until re-derived. Say so
in answers and lean on research + PoB (once updated) rather than stored knowledge.
