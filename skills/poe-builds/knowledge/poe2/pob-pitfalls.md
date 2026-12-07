---
game: poe2
game_version: "0.5"
pob_version: "0.23.1"
last_verified: 2026-12-05
expires: 2026-12-11 (PoE2 1.0); needs a full 1.0 pass once a PoB-PoE2 release supports 1.0
sources:
  - PoB-PoE2 0.23.1 data (Modules/ConfigOptions.lua var names, labels, defaults and boss presets; Modules/Data.lua; Modules/CalcSetup.lua; Modules/CalcDefence.lua; Data/Misc.lua; Data/Skills/sup_dex.lua; GameVersions.lua tree list ends at 0_5), checked 2026-12-05
  - https://poe2db.tw/us/Version_0.5.0 (mirror of official 0.5.0 notes; fetched 2026-12-05)
  - poe-agent version-check 2026-12-05 (latest PoB-PoE2 tag v0.23.1)
  - Advisor review 2026-12-05 (expert knowledge, lower confidence for PoE2)
---

# PoE2: Path of Building pitfalls

Lower confidence than PoE1: PoE2 changes every patch, and PoB-PoE2 lags. `poe-agent pob
audit` measures each setting on the actual build; this file says what's realistic.

## The biggest issue: PoB lagging the game

- PoB-PoE2 0.23.1 (2026-07-28) is the latest release. It likely supports 0.5 only
  partially (0.5.5 changes after it) and **will not support 1.0 at launch** (new tree,
  jewel sockets in clusters, two new classes, support rebalance, 200+ new bases).
- Always read `calc_validity`, list unparsed lines, and treat builds using new classes,
  skills or mechanics as **theorycraft** until PoB supports them. Say so in the answer.

## Enemy setup

- **`enemyIsBoss`** ("Is the enemy a Boss?"): `None`, `Boss`, `Pinnacle`, `Uber`.
  **Default is `Pinnacle`** (`defaultIndex = 3`); a build that doesn't store it loads as
  Pinnacle. PoB presets (0.23.1): Standard +30% elemental res; Pinnacle +50% elemental
  res, boss armour/evasion, more boss damage and penetration; Uber adds 70% less damage
  taken. Enemy level falls back to 82 (at least 82 for Pinnacle/Uber); chaos res placeholder 0 (no chaos res added).
  Every boss preset also gives the enemy **50% less curse effect, 50% less exposure
  effect, 50% less slow effect** and a much higher poise (stun) threshold, so curse,
  exposure and stun value drop on bosses. Quote Pinnacle/Uber for bossing claims.
- **Payoff conditions assumed permanent**: `conditionEnemyArmourBroken` (fully broken
  armour), `conditionEnemyFrozen`, `conditionEnemyElectrocuted`, `conditionEnemyPinned`,
  `conditionEnemyHeavyStunned`, `conditionEnemyImmobilised`, `conditionEnemyDazed`,
  `conditionEnemyBlinded`, exposure (`conditionEnemyFireExposure`,
  `conditionEnemyColdExposure`, `conditionEnemyLightningExposure`; −20% res each in
  0.23.1, halved on bosses), critical weakness (`conditionEnemyCriticalWeakness`,
  `enemyCriticalWeaknessStacks`), marks (`conditionCastMarkRecently` and skill-specific
  ones). `conditionEnemyArmourBroken` ("Is enemy Armour Broken?") assumes **fully**
  broken armour unless `multiplierArmourBreak` sets a partial break. On bosses, freeze/electrocute/stun build-up is slow and thresholds rise after each
  application, so uptime is a **fraction**. Model the payoff window separately from
  sustained DPS.
- **Shock**: `conditionEnemyShocked` + `conditionShockEffect`, `conditionShockConsumed`.
  Shock chance depends on hit size vs ailment threshold; fast small hits rarely shock
  bosses reliably.
- **Enemy resist overrides** (`enemyFireResist`, `enemyColdResist`, `enemyLightningResist`,
  `enemyChaosResist`): should be preset values.

## Self conditions

- **Per-skill DPS isn't rotation DPS.** PoE2 builds are combos (setup → payoff). PoB
  shows one skill at a time, so payoff skills with cooldowns or setup requirements look
  enormous. Ask for the rotation and cycle time; estimate DPS over the cycle.
- **Charges consumed by skills** at max: `usePowerCharges`, `useFrenzyCharges`,
  `useEnduranceCharges`. Generation must match the consumption rate.
- **Combo, Rage, Seals, infusions, perfect-timing bonuses** at max: `multiplierCombo`,
  `multiplierRage`, `infusedChannellingInfusion`, `waitForMaxSeals`, stages
  (`whirlwindStages` and others). 0.5 changed Culmination II (up to 10 Combo, previously
  20; 4% more damage per Combo, previously 2%) and made all Seal supports share one Seal
  concept; values from older guides are wrong.
- **Recently/kill conditions**: `conditionKilledRecently` and multipliers, `conditionCritRecently`,
  `conditionFrozenEnemyRecently`, `multiplierShockedEnemyKilledRecently`: false on bosses.
- **Buffs**: `buffOnslaught`, `buffAdrenaline`, `buffElusive`, `multiplierTailwind`
  (Tailwind stacks), `overrideFortification`: need a source and uptime.
- **Attack time**: slams have fixed added attack time; verify time per use vs claims.
- **Triggers and meta gems**: energy generation varies by enemy rarity and ailment
  application; reservation is paid in Spirit.
- **Weapon sets**: Spirit from the second weapon set and passives allocated to a weapon
  set apply only while that set is active. PoB shows one set at a time.
- **Presence-limited effects** (auras, some minion/debuff effects) need you near the target.
- **Poison/bleed**: default poison stack limit is 1 unless raised (PoB base
  `PoisonStacksMax` 1); bleed bonuses vs moving
  or aggravated targets are situational.
- **Minions**: count limited by Spirit; revive timers and boss AoE make uptime < 100%.
- **Mana**: high gem levels are costly; check cost/s against regen/leech and flask reliance.

## Defence calcs

- Flasks aren't instant; charms only trigger on their condition.
- **ES recharge was nerfed in 0.5** (e.g. small faster-start passives 6%, previously
  15%; many notables changed): old ES benchmarks are wrong.
- Leech: one instance per resource; hits above 40,000 damage are treated as 40,000 for
  leech (0.5 notes; PoB `EffectiveMaxDamageForLeech` 40000).
- **Deflect** (0.5 formula: chance = 150 × (1 − A / (A + 0.12 × D)), capped at 95%) is
  modelled in PoB-PoE2 0.23.1. **Runic Ward** (new in 0.5) appears in 0.23.1 as Ward
  [unverified: how completely its 0.5 behaviour is modelled]. Re-check both for 1.0.
- Player stun, freeze and ailment thresholds are real failure points EHP doesn't show.
- Max hit with temporary buffs on is the best case; report the floor.

## PoB versus the in-game tooltip (what PoE2 build makers do)

- Some 0.5 guide authors say PoB is wrong for their build and quote the in-game skill
  tooltip instead: "The PoB is not correct... Trust in-game tooltips for damage, not the
  export" (Shiverhood CI Ritualist, forum thread 4013318, 2026-11-08, tier 3). When a build
  relies on recent uniques or interactions, ask for the in-game tooltip number and compare.
- The tooltip leaves things out too. The same author: on-hit effects such as Heatshiver,
  Elemental Weakness, Frost Bomb exposure and Flame Wall "do not show in the tooltip, so real
  fight damage is higher than these numbers". Say which number you quote and what it omits.
- Gem lines PoB doesn't calculate (re-hit limits, repeats, pulses, first-hit bonuses) are
  listed by `pob audit` → `main_skill_unmodelled`; see `knowledge/principles/hit-counts.md`.

## Picking the skill PoB measures (found converting 43 maxroll planners, 2026-12-07)

- **Skill options default to off.** Some skills only show their damage with PoB's skill
  options set. Twister: elements picked up and Whirlwind stages (the stages belong to
  Whirling Slash, in another group). One Twister Deadeye profile read 14k by default and 110k
  with three stages and two elements. `pob audit` → `main_skill_options_at_default` lists them
  with the DPS each adds; set the ones the build gets in play, and say so.
- **Meta gems.** In a Cast on Critical (or other meta gem) group, the first active skill is
  the meta gem and shows 0 DPS. Pick the triggered skill with `pob main-skill <group>
  --active 2` (active skills count in gem order, supports skipped; the reply names the skill
  chosen). PoB-PoE2 0.23.1 then shows the spell **as if you cast it yourself** (a 0.5.5 Comet
  Oracle: 0.72 uses/s, 0.84M average hit, 0.60M DPS). A copy of the group without the meta
  gem gave the same 0.72 uses/s, so the rate is Comet's own cast rate, not a trigger rate
  (checked 2026-12-07). The real rate is set by crits per second and the energy each trigger needs:
  work it out from `pob gem "Cast on Critical"` and the build's crit rate, and label it an
  estimate.
- **Damage PoB doesn't put in a group.** Companion builds, Infernal Legion builds (damage from
  burning your own minions) and curse/aura support builds can show 0 or a tiny number for
  every group. Don't call those builds weak from PoB; say the main damage isn't measured.

