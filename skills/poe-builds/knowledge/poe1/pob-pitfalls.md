---
game: poe1
game_version: "3.30"
pob_version: "2.69.0"
last_verified: 2026-12-05
sources:
  - PoB Community 2.69.0 source (Modules/ConfigOptions.lua, Modules/Data.lua)
  - Advisor review 2026-12-05 (expert knowledge; items marked [verify] not yet checked)
---

# PoE1: Path of Building pitfalls

`poe-agent pob audit` measures each of these on the actual build. This file tells you
**which settings are realistic**. Config variable names are PoB's (use them with
`poe-agent pob config var=value`).

## Enemy setup

- **`enemyIsBoss`**: values `None`, `Boss`, `Pinnacle`, `Uber`. PoB's presets (2.69.0):
  - Standard Boss: +40% enemy elemental res, +25% chaos res.
  - Pinnacle: +50% elemental, +30% chaos res, boss armour/evasion, higher boss damage and
    penetration for defensive calcs.
  - Uber: as Pinnacle plus **70% less damage taken** and more boss damage.
  - Quote **Pinnacle** for endgame bossing claims, **Uber** for uber claims. The same build
    often reads 3–6x lower on Uber than on "None". The preset also changes the boss
    damage used for max-hit calcs.
  - Bosses resist curses and ailments more; PoB applies the related penalties under these
    presets, so a build left on "None" overstates curse and ailment value as well.
- **`enemyMaxResist`, enemy resistance/armour/evasion overrides**: should be preset values
  unless the user targets a specific monster. Zeroed resists = fiction.
- **Shock and friends**: `conditionEnemyShocked` + `conditionShockEffect` (manual %).
  Realistic: let PoB compute shock from hit size vs ailment threshold, or set what the
  build's *actual* shock source gives against bosses (often low, under 10–15% on
  pinnacles, unless there's a guaranteed source). Same idea for `conditionEnemyChilledEffect`,
  Scorch/Brittle/Sap grounds (`conditionEnemyOnScorchedGround`, `...BrittleGround`, `...SappedGround`).
- **Enemy conditions**: `conditionEnemyIntimidated`, `...Unnerved`, `...Crushed`,
  `...CoveredInAsh`, `...CoveredInFrost`, `...Blinded`, `...Maimed`, `...Hindered`,
  `...Taunted`, `...OnConsecratedGround`, `...Bleeding/Poisoned/Ignited/Chilled/Frozen`,
  `conditionEnemyCursed`. Each needs a **named source in the build** and a plausible
  uptime against the target. Frozen bosses are rare; "Taunted" needs a taunt source.
- **Exposure**: `conditionEnemyFireExposure` / `Cold` / `Lightning`. Is there a real
  applicator (Wave of Conviction, Elemental Army, Frost Bomb, Scorching Ray, items,
  ascendancy) used in the boss rotation?
- **Curses**: check curse limit, application method, Hexproof map mod; marks hit one target.
- **Wither / impale / poison / bleed stacks** at max: fully ramped. Ask about ramp time;
  phases and repositioning reset ramp.

## Self conditions and buffs

- **Charges**: `usePowerCharges`, `useFrenzyCharges`, `useEnduranceCharges` (+ Brine,
  Siphoning, Challenger, Blitz). Realistic only with sustained generation on a
  single target without kills.
- **"Recently" and states**: `conditionKilledRecently` and kill multipliers (false on
  bosses), `conditionCritRecently`, `conditionBeenHitRecently`, `conditionBlockedRecently`,
  `conditionUsedWarcryRecently`, `conditionConsumedCorpseRecently`, `conditionFullLife`,
  `conditionLowLife`, `conditionStationary`, `conditionMoving`, `conditionLeeching*`.
- **Buffs**: `buffOnslaught`, `buffFortification` / `overrideFortification`,
  `buffTailwind`, `buffAdrenaline`, `buffElusive`, `multiplierRage`, Arcane Surge,
  Convergence, Focus. Each needs a source and uptime. Max Fortification on a ranged
  character is a red flag.
- **Skill-specific counts**: overlaps and stages are the biggest offenders:
  `perforateSpikeOverlap`, `toxicRainPodOverlap`, `stormRainBeamOverlap`,
  `ShrapnelBallistaProjectileOverlap`, `configSnipeStages`, `MomentumStacks`, Blade
  Vortex blades, Blade Flurry/Scourge Arrow/Flameblast/Incinerate/Divine Ire/Winter Orb
  stages, Kinetic Blast/Molten Strike/Tornado Shot/Barrage/Ice Nova overlaps. Use a range
  (best case on a big boss vs typical), not the max.
- **Vaal skills and long-cooldown buffs** (Vaal Haste, Vaal RF, Berserk, Vaal Molten
  Shell): report with them off; give a separate burst number.
- **Flasks/tinctures**: the audit's flasks-off number is the floor. Without Mageblood or a
  flask-sustain ascendancy (Pathfinder; check 3.30 rework), utility flask uptime on bosses
  is partial. Mageblood does **not** sustain unique flasks (Bottled Faith, Dying Sun,
  Progenesis, Taste of Hate...). Tinctures cost mana burn.
- **Custom modifiers** (`customMods`): unverified power. Print it, ablate it.
- **Party/external buffs**: party tab, aurabots, link skills, mercenary or spectre buffs.
  Solo unless the user really plays with them. Mercenaries were nerfed in 3.30 (including
  −60% resists in level 68+ areas) [verify details].
- **Distance**: Point Blank, Far Shot, Close Combat, Snipe stages: realistic distance.

## Full DPS

- Socket group `count` > 1 multiplies. Check it matches reality: mines per throw, totems
  alive, brands attached, minion count.
- Double counting: same skill in two groups, weapon-swap groups, Vaal + non-Vaal, a hit
  skill plus a DoT skill that can't both be maintained, cooldown skills as continuous.

## Triggers, minions, totems

- **Triggers**: Cast on Crit and other triggers are capped by cooldown and server-tick
  breakpoints; speed past the breakpoint lowers or doesn't raise trigger rate. Check PoB's
  reported trigger rate and crit chance. Loop builds (ward loop, cast-when-damage-taken
  loops) aren't really simulated.
- **Totems/traps/mines**: PoB assumes all placed and active. Subtract placement time and
  re-placement after boss movement or totem death.
- **Minions**: max count, always attacking, in range, alive, with all on-kill/offering
  buffs. Derive Summon Raging Spirit-style counts from cast rate × duration. Minion
  survivability is invisible in DPS. 3.29: minions no longer pause while attacking [verify].
- **DoT**: poison/impale numbers are fully ramped; ignite depends on PoB's calc mode and
  which hit ignites; check the DoT cap.
- **Accuracy**: hit chance under 100% hurts crit builds twice.

## Defence calcs

- EHP folds in chance-based layers; **use max hit by type** as primary.
- Max hit with flasks, guard skill, charges, Fortification, "not hit recently" effects or
  full ES is the best case. Report the floor with those off.
- Armour is quoted vs a reference hit; check `PhysicalMaximumHitTaken` specifically.
- Suppression under 100%, block under cap, evasion alone are partial layers.
- Not in max hit: DoT/ground effects, map mods (reduced max res, penetration, less
  recovery, no leech/regen, curses), recovery timing.

## Items that inflate

- Mirror-tier/impossible rares; double-corrupted or perfect-roll uniques.
- Legacy and Standard-only items (check against current league availability).
- League-only power assumed later: in 3.30, Wickerman/Viscera bonuses are league-only.
- As of 3.29 non-unique Synthesised items are no longer obtainable; 3.30 removed many
  fractured-item sources. Builds leaning on them are legacy or far pricier than they look.
- Unparsed lines (`unsupported_item_lines`): PoB ignores them, so the item's real effect
  might be bigger or smaller.
