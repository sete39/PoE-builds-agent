---
game: poe1
game_version: "3.30"
pob_version: "2.69.0"
last_verified: 2026-12-05
sources:
  - PoB 2.69.0 data (Modules/ConfigOptions.lua var names, labels and defaults; Modules/Data.lua boss constants; Modules/CalcPerform.lua, CalcOffence.lua, CalcTriggers.lua; Classes/ConfigTab.lua)
  - Official 3.29.0 / 3.30.0 patch notes via poedb.tw mirrors (https://poedb.tw/us/Version_3.29.0, https://poedb.tw/us/Version_3.30.0; fetched 2026-12-05)
  - Advisor review 2026-12-05 (expert knowledge for the judgement parts; claims tagged [unverified] are not confirmed)
---

# PoE1: Path of Building pitfalls

`poe-agent pob audit` measures each of these on the actual build. This file tells you
**which settings are realistic**. Config variable names are PoB's exact `var` names
from `Modules/ConfigOptions.lua` (use them with `poe-agent pob config var=value`; list
them with `poe-agent pob config-options`). Labels in quotes are PoB's UI labels.

## Enemy setup

- **`enemyIsBoss`** ("Is the enemy a Boss?"): values `None` ("No"), `Boss` ("Standard
  Boss"), `Pinnacle` ("Guardian/Pinnacle Boss"), `Uber` ("Uber Pinnacle Boss").
  **PoB's default is `Pinnacle`** (`defaultIndex = 3`), and PoB saves only non-default
  config values, so a build whose code doesn't store `enemyIsBoss` loads as Pinnacle.
  `None` or `Boss` in a build is a deliberate choice by its author. Presets (2.69.0):
  - Standard Boss: +40% enemy elemental res, +25% chaos res (enemy level falls back to 83
    if the build sets none).
  - Pinnacle: +50% elemental, +30% chaos res, boss armour/evasion multipliers, enemy
    level at least 84, higher boss damage and 3% elemental penetration for defensive calcs.
  - Uber: as Pinnacle plus **70% less damage taken**, enemy level at least 85, more boss
    damage and 8% penetration.
  - Quote **Pinnacle** for endgame bossing claims, **Uber** for uber claims. The same build
    often reads several times lower on Uber than on `None` (70% less damage taken alone
    is a 3.33x cut). The preset also changes the boss damage used for max-hit calcs.
  - All boss presets flag the enemy as Rare/Unique (so "against Unique enemies" mods
    apply) and raise the enemy's **ailment threshold**, which shrinks shock, chill and
    other non-damaging ailments. PoB 2.69.0 applies **no curse-effect penalty** for bosses
    [unverified: whether 3.30 bosses resist curses in game].
- **Enemy overrides** (`enemyFireResist`, `enemyColdResist`, `enemyLightningResist`,
  `enemyChaosResist`, `enemyArmour`, `enemyEvasion`, `enemyLevel`): should be left at the
  preset placeholders unless the user targets a specific monster. Zeroed resists =
  fiction. `enemyMaxResist` ("Enemy Max Resistance is always 75%") is a checkbox that
  stops the resist overrides from raising enemy max res; it is not a resist value.
- **Shock and friends**: `conditionEnemyShocked` + `conditionShockEffect` ("Effect of
  Shock", manual %; a guaranteed shock source in the build overrides it if stronger).
  Realistic: let PoB compute shock from hit size vs ailment threshold, or set what the
  build's *actual* shock source gives against bosses (often low, under 10–15% on
  pinnacles, unless there's a guaranteed source) [unverified: rule of thumb]. Same idea for
  `conditionEnemyChilled` + `conditionEnemyChilledEffect` and the ground effects
  (`conditionEnemyOnScorchedGround`, `conditionEnemyOnBrittleGround`,
  `conditionEnemyOnSappedGround`, `conditionEnemyOnShockedGround`).
- **Enemy conditions**: `conditionEnemyIntimidated`, `conditionEnemyUnnerved`,
  `conditionEnemyCrushed`, `conditionEnemyCoveredInAsh`, `conditionEnemyCoveredInFrost`,
  `conditionEnemyBlinded`, `conditionEnemyMaimed`, `conditionEnemyHindered`,
  `conditionEnemyTaunted`, `conditionEnemyOnConsecratedGround`,
  `conditionEnemyOnProfaneGround`, `conditionEnemyBleeding`, `conditionEnemyPoisoned`,
  `conditionEnemyIgnited`, `conditionEnemyChilled`, `conditionEnemyFrozen`,
  `conditionEnemyCursed`. Each needs a **named source in the build** and a plausible
  uptime against the target. Frozen bosses are rare; "Taunted" needs a taunt source.
- **Exposure**: `conditionEnemyFireExposure`, `conditionEnemyColdExposure`,
  `conditionEnemyLightningExposure` (each −10% res; PoB only offers them when the build
  has an exposure source). Is there a real applicator (Wave of Conviction, Elemental Army, Frost Bomb, Scorching Ray, items,
  ascendancy) used in the boss rotation?
- **Curses**: check curse limit, application method, Hexproof map mod; marks hit one target.
- **Wither / impale / poison stacks** (`multiplierWitheredStackCount`,
  `multiplierImpalesOnEnemy`, `multiplierPoisonOnEnemy`) and bleed at max: fully ramped. Ask about ramp time;
  phases and repositioning reset ramp.

## Self conditions and buffs

- **Charges**: `usePowerCharges`, `useFrenzyCharges`, `useEnduranceCharges` (plus
  `useBrineCharges`, `useSiphoningCharges`, `useChallengerCharges`, `useBlitzCharges`). Realistic only with sustained generation on a
  single target without kills.
- **"Recently" and states**: `conditionKilledRecently` and kill multipliers
  (`multiplierKilledRecently`, `multiplierShockedEnemyKilledRecently`; false on
  bosses), `conditionCritRecently`, `conditionBeenHitRecently`, `conditionBlockedRecently`,
  `conditionUsedWarcryRecently`, `conditionConsumedCorpseRecently`, `conditionFullLife`,
  `conditionLowLife`, `conditionStationary`, `conditionMoving`, `conditionLeeching`
  (and `conditionLeechingLife` / `conditionLeechingEnergyShield` / `conditionLeechingMana`).
- **Buffs**: `buffOnslaught`, `buffFortification` / `overrideFortification`,
  `buffTailwind`, `buffAdrenaline`, `buffElusive`, `buffUnholyMight`, `multiplierRage`,
  `buffArcaneSurge`, `conditionConvergence`, `conditionFocused`. Each needs a source and uptime. Max Fortification on a ranged
  character is a red flag.
- **Skill-specific counts**: overlaps and stages are the biggest offenders. Two places:
  - Config vars: `perforateSpikeOverlap`, `toxicRainPodOverlap`, `stormRainBeamOverlap`,
    `ShrapnelBallistaProjectileOverlap`, `configSnipeStages`, `MomentumStacks`,
    `tornadoShotSecondaryHitChance`, `curseOverlaps`, `projectileDistance`.
  - **Not config vars**: Blade Vortex blades, Tornado Shot / Kinetic Blast / Molten Strike
    / Barrage / Ice Nova projectile or overlap modes are the socket group's **skill part**,
    and Blade Flurry / Scourge Arrow / Flameblast / Incinerate / Divine Ire / Winter Orb
    stages are the group's **stage count** (`skillStageCount`). Check them in the skill
    setup, not the config list.
  Use a range (best case on a big boss vs typical), not the max.
- **Vaal skills and long-cooldown buffs** (Vaal Haste, Vaal RF, Berserk, Vaal Molten
  Shell): report with them off; give a separate burst number.
- **Flasks/tinctures**: the audit's flasks-off number is the floor. Without Mageblood or a
  flask-sustain ascendancy (Pathfinder; several of its flask notables changed in 3.30,
  e.g. Master Surgeon), utility flask uptime on bosses is partial. Mageblood affects only
  **Magic** utility flasks ("Leftmost (2-4) Magic Utility Flasks constantly apply their
  Flask Effects"), so it does **not** sustain unique flasks (Bottled Faith, Dying Sun,
  Progenesis, Taste of Hate...). Tinctures cost mana burn.
- **Custom modifiers** (Configuration tab, "Custom Modifiers" section): unverified power.
  Print it, ablate it. In PoB 2.69.0 these are stored as custom-modifier blocks; the old
  `customMods` input is legacy and is migrated into a block on load, so it isn't in the
  config var list. `pob audit`, `pob view` and `summary` may not show these blocks: run
  `poe-agent pob save --out <file>` and grep the XML for `CustomModifierBlock`.
- **Party/external buffs**: party tab, aurabots, link skills, mercenary or spectre buffs.
  Solo unless the user really plays with them. Mercenaries were nerfed in 3.30: lower
  attack damage scaling at high levels (up to 20% less attack damage at level 83), −30%
  to all resistances in level 46–67 areas and −60% in level 68+ areas and hideouts.
- **Distance**: Point Blank, Far Shot, Close Combat (`projectileDistance`,
  `conditionAtCloseRange`), Snipe stages: realistic distance.

## Full DPS

- Socket group `count` > 1 multiplies. Check it matches reality: mines per throw, totems
  alive, brands attached, minion count.
- Double counting: same skill in two groups, weapon-swap groups, Vaal + non-Vaal, a hit
  skill plus a DoT skill that can't both be maintained, cooldown skills as continuous.

## Triggers, minions, totems

- **Triggers**: Cast on Crit and other triggers are capped by cooldown and server-tick
  breakpoints (PoB rounds trigger cooldowns to 0.033 s server ticks); speed past the breakpoint lowers or doesn't raise trigger rate. Check PoB's
  reported trigger rate and crit chance. Loop builds (ward loop, cast-when-damage-taken
  loops) aren't really simulated.
- **Totems/traps/mines**: PoB assumes all placed and active. Subtract placement time and
  re-placement after boss movement or totem death.
- **Minions**: max count, always attacking, in range, alive, with all on-kill/offering
  buffs. Derive Summon Raging Spirit-style counts from cast rate × duration. Minion
  survivability is invisible in DPS. Since 3.29, non-Spectre minions no longer pause while
  attacking.
- **DoT**: poison/impale numbers are fully ramped; ailment damage depends on `ailmentMode`
  ("Ailment calculation mode": Average vs Crits Only) and which hit applies it; PoB warns
  when ignite/bleed DPS exceeds the in-game DoT cap.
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
- League-only power assumed later: in 3.30, Wickerman/Viscera bonuses (PoB models the
  Wickerman in the Items tab since 2.68.0) [unverified: the 3.30 notes don't say whether
  Wickerman power carries into Standard; treat it as league power].
- As of 3.29 non-unique Synthesised items are no longer obtainable; 3.30 removed many
  fractured-item sources. Builds leaning on them are legacy or far pricier than they look.
- Unparsed lines (`unsupported_item_lines`): PoB ignores them, so the item's real effect
  might be bigger or smaller.
