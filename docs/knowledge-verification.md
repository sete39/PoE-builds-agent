# Knowledge verification, 2026-12-05

Scope: `skills/poe-builds/knowledge/` on branch `feat/knowledge`. PoE1 was checked against
PoB 2.69.0 (game 3.30) and the official 3.29.0/3.30.0 notes. PoE2 was checked only against
PoB-PoE2 0.23.1 (tree list ends at `0_5`) and the official 0.5.0 notes. PoE2 was not
rewritten for 1.0, which launches 2026-12-11.

## Method and sources

- **Counting unit:** one bullet, sub-bullet or table row is one claim. Counts are
  **approximate**, because some bullets bundle several facts or carry two statuses. "Kept" means
  judgement or opinion (realistic-uptime advice, archetype scaling) that no data source can
  confirm. It was left alone and isn't counted as verified.
- **PoB 2.69.0:** `Modules/ConfigOptions.lua` (all 632 `var` names were extracted and every
  var cited in the knowledge files was matched exactly), `Modules/Data.lua`,
  `Data/Misc.lua`, `Modules/CalcSetup.lua`, `CalcDefence.lua`, `CalcOffence.lua`,
  `CalcPerform.lua`, `CalcTriggers.lua`, `Classes/ConfigTab.lua`, `TreeData/3_30`,
  `Modules/Build.lua`, `CHANGELOG.md`. After editing, every backticked identifier in the
  final poe1/poe2 files was diffed against the extracted var lists. The only misses are
  non-config identifiers: values like `Pinnacle`, stat names like `PhysicalMaximumHitTaken`,
  `skillStageCount`, `CustomModifierBlock`, and the legacy `customMods`. Engine `pob data` was used to check that every gem
  and unique the files name exists.
- **PoB-PoE2 0.23.1:** the same modules, plus `TreeData/0_5` and `Data/Skills/sup_dex.lua`.
- **Patch notes** (tier 2 mirrors of the official text): https://poedb.tw/us/Version_3.30.0,
  https://poedb.tw/us/Version_3.29.0,
  https://patchbot.io/games/path-of-exile/articles/2188-content-update-3300-path-of-exile-covens-of-umbra,
  https://poe2db.tw/us/Version_0.5.0. All were fetched 2026-12-05. Only text the fetch
  quoted was used; the mirror's Shadowstitch line looked garbled and was not used.
- **Other:** GGG Terms of Use (https://www.pathofexile.com/legal/terms-of-use-and-privacy-policy,
  2026-12-05); poe.ninja economy API via `poe-agent market price` / `market leagues`, and
  `poe-agent version-check` (2026-12-05).
- **`last_verified`:** every file already carried `2026-12-05` (today), so the date can't
  show what was re-checked. Instead, a `sources` entry naming what was checked was added
  to each file that was re-checked.

## Summary table

| File | Verified | Corrected | Unverified (tagged) | Kept (judgement) |
|---|---|---|---|---|
| poe1/pob-pitfalls.md | 22 | 10 | 3 | 7 |
| poe1/mechanics.md | 16 | 3 | 0 | 9 |
| poe1/current.md | 22 | 8 | 4 | 1 |
| poe1/benchmarks.md | 7 | 1 | 9 | 0 |
| poe1/archetypes.md | 14 (names exist) | 1 | 0 | 2 |
| principles/build-evaluation.md (game-specific) | 1 | 1 | 0 | – |
| principles/damage-scaling.md (game-specific) | 0 | 1 | 0 | – |
| principles/defence-layers.md (game-specific) | 3 | 0 | 0 | 1 |
| principles/data-access.md | 1 | 0 | 0 | 2 not re-checked |
| principles/budget-progression.md (game-specific) | 3 | 0 | 0 | – |
| principles/playability-qol.md, source-reliability.md, ladder-data.md | 0 | 0 | 0 | not re-checked (few or no game facts) |
| poe2/pob-pitfalls.md | 13 | 2 | 1 | 9 |
| poe2/mechanics.md | 6 | 1 | 1 | 12 |
| poe2/current.md | 7 | 0 | 5 | 1.0 section (tier 4) left as is |
| poe2/archetypes.md | 3 | 0 | 0 | 9 |
| poe2/benchmarks.md | 0 | 0 | 1 | rest (no numbers) |

## Notable corrections (before → after, source)

1. **PoE1/PoE2 `enemyIsBoss` default**: "a build left on 'None'" → PoB's default is
   **Pinnacle** (`defaultIndex = 3`). PoB saves only non-default config values, so a code
   without `enemyIsBoss` loads as Pinnacle, and `None` is the author's choice. Source:
   ConfigOptions.lua:2116 (PoE1), :1964 (PoE2); ConfigTab.lua:973. Confirmed empirically:
   the Deadeye fixture stores no `enemyIsBoss` and `pob config-options` reports `Pinnacle`. This also changed
   principles/build-evaluation.md.
2. **PoE1 boss curse penalty**: "Bosses resist curses and ailments more; PoB applies the
   related penalties" → PoB 2.69.0 presets raise the enemy **ailment threshold** (MORE 488
   Standard, MORE 404 Pinnacle/Uber) and flag Rare/Unique, but apply **no curse-effect
   penalty**. A grep for `CurseEffectOnSelf` across all of `src` finds no boss source.
   PoE2's presets *do* apply 50% less curse/exposure/slow effect and a higher poise (stun)
   threshold. principles/damage-scaling.md was fixed per game.
3. **PoE1 spell suppression**: "50% less spell damage" → **40%** (`SuppressionEffect = 40`,
   Modules/Data.lua:251).
4. **PoE1 chaos res campaign penalty** (`[verify]`): "no campaign floor change" → the −60%
   penalty applies to chaos as well (CalcSetup.lua:617-620). Also added the −30% Act 5 step
   (ConfigOptions.lua:135).
5. **`enemyMaxResist`**: listed as a resist override → it is a checkbox ("Enemy Max
   Resistance is always 75%"). The real override vars are now listed: `enemyFireResist`,
   `enemyColdResist`, `enemyLightningResist`, `enemyChaosResist`, `enemyArmour`,
   `enemyEvasion`, `enemyLevel`.
6. **Stages/overlaps**: Blade Vortex blades, Blade Flurry/Flameblast/Incinerate/Divine
   Ire/Winter Orb stages and Tornado Shot/Kinetic Blast/Barrage/Ice Nova overlaps were
   listed as config vars → they are socket-group **skill parts** or **stage count**
   (`skillStageCount`), not ConfigOptions vars (Data/Skills/act_dex.lua parts;
   CalcActiveSkill.lua:686). All `...Xxx` abbreviations were expanded to exact var names.
7. **`customMods`**: given as a config var → not in ConfigOptions.lua. In 2.69.0, custom
   mods are `CustomModifierBlock`s and the legacy `customMods` input is migrated and
   cleared on load (ConfigTab.lua:928-935, 997). `pob audit`, `pob view`, `pob config` and
   `summary` don't show them, so the file now says to `pob save --out` and grep the XML.
8. **PoE1 classes**: "7 classes + Scion" → 6 classes + Scion. Scion = Ascendant,
   Reliquarian, Luminary (TreeData/3_30; Luminary per 3.29 notes). Passive points made
   exact: 99 + 23 quest + 1 bandit = 123 (Build.lua:644-682; ConfigOptions bandit tooltip).
9. **3.30 crafting**: "single prefix/suffix locks (1–2 divine)" → 1 Divine Orb for one
   mod and 2 for two (the original was roughly right); full-lock costs per item class were
   added from quoted note lines. **Mercenary nerf** (`[verify]`) → up to 20% less attack damage at level 83;
   −30% resists in level 46–67 areas, −60% in level 68+ areas and hideouts. **Minions**
   → non-Spectre only (3.29). **Shavronne's Wrappings** "buffed" → mixed change. **Flame
   Link** "changed" → buffed. **Pathfinder** "reworked" → named notable changes.
10. **PoB 2.69.0 release date**: 2026-11-25 → 2026-11-24 (local CHANGELOG.md).
11. **Prices** re-pulled 2026-12-05: Headhunter 107 → 105 div; Mageblood 3/4-flask 165/294 →
    166/297 div. PoB's Mageblood text is "Leftmost (2-4) Magic Utility Flasks", so the
    5-flask variant is tagged.
12. **Ignite "calc mode"** → PoB's `ailmentMode` ("Average" / "Crits Only").
13. **PoE2**: the resistance penalty is elemental only, −10% per act to −60% (PoB-PoE2
    ConfigOptions:113, CalcSetup:681-683). "Combo cap 10" → specific to Culmination II (10
    Combo, previously 20; 4% more per Combo, previously 2%). "Confirm PoB models Deflect" →
    0.23.1 implements the 0.5 formula (CalcDefence.lua:48-52). The ascendancy list was
    confirmed from TreeData/0_5.

## Open questions

1. **Engine bug (PoE1 only):** `pob audit` returns `custom_mods: null` for PoB 2.69.0 builds
   even when custom mods are active. The bridge reads `cfg.input.customMods`, which 2.69.0
   clears after migrating it into `customModsList`. Test: a scratch copy of the Deadeye
   fixture with "100% more Damage" in its custom-mod block went from 19,000 to 38,184
   CombinedDPS in `pob stats`, yet the audit reported `custom_mods: null`. PoB-PoE2 0.23.1
   still uses `input.customMods`. Not fixed here (out of scope).
2. **Avoid-all additivity:** the 3.29 notes make avoid-all additive with type-specific
   avoidance, but PoB 2.69.0 still multiplies `AvoidAllDamageFromHitsChance` into the
   not-hit chances (CalcDefence.lua:1717-1721). This may be a PoB lag.
3. Do PoE1 3.30 bosses have reduced curse effect in game? PoB models none.
4. Does Wickerman/Viscera power carry into Standard? The notes are silent. It is tagged
   league-only and unverified.
5. **poe.ninja units:** item `divineValue` implies about 189 chaos per divine, while the
   currency overview `chaosEquivalent` (which the engine's currency branch uses) says 108.6
   (2026-12-05). The "Divine ≈ 108" line is now tagged unverified.
6. Where do 5-flask Magebloods come from (PoB rolls 2-4)?
7. How completely does PoB-PoE2 0.23.1 model Runic Ward? It parses "maximum runic ward" as Ward.
8. **poe1/benchmarks.md:** every number lacks a tier 1–2 source. Replace them with observed
   HC medians.
9. **Not re-checked:** PoE2 1.0 pre-release section (tier 4, expires 2026-12-11), 0.5.x
   event details, the 3.30.0e hotfix, poe.ninja/OAuth policy claims in data-access.md, and
   meta claims.

10. **PoE1 boss curse penalty:** poewiki.net blocked the fetch (bot protection), so the tag
    stays.
11. **Follow-ups outside knowledge/:** none found. `workflows/review-build.md:35` ("not
    'None'") is consistent with the corrected text.

## 1.0 note

All PoE2 files keep `expires: 2026-12-11` and need a full pass against the official 1.0
notes and the first PoB-PoE2 release that supports 1.0 (new tree, classes and support
rebalance).
