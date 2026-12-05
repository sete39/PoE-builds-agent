---
game: poe2
game_version: "0.5"
pob_version: "0.23.1"
last_verified: 2026-12-05
expires: 2026-12-11 (PoE2 1.0); re-verify everything after a PoB-PoE2 release supports 1.0
sources:
  - PoB-PoE2 0.23.1 source (Modules/ConfigOptions.lua, Modules/Data.lua)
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

- **`enemyIsBoss`**: `None`, `Boss`, `Pinnacle`, `Uber`. PoB presets (0.23.1): Standard
  +30% elemental res; Pinnacle +50% elemental res, boss armour/evasion, more boss damage
  and penetration; Uber adds 70% less damage taken. (PoE2 presets don't add chaos res.)
  Quote Pinnacle/Uber for bossing claims.
- **Payoff conditions assumed permanent**: `conditionEnemyArmourBroken` (fully broken
  armour), `conditionEnemyFrozen`, `conditionEnemyElectrocuted`, `conditionEnemyPinned`,
  `conditionEnemyHeavyStunned`, `conditionEnemyImmobilised`, `conditionEnemyDazed`,
  `conditionEnemyBlinded`, exposure (`conditionEnemyFireExposure` etc.), critical weakness,
  marks. On bosses, freeze/electrocute/stun build-up is slow and thresholds rise after each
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
  `multiplierRage`, `infusedChannellingInfusion`, stages (`whirlwindStages` and others).
  0.5 changed Combo (cap 10, +4% per combo on Culmination II) and unified Seals; values
  from older guides are wrong.
- **Recently/kill conditions**: `conditionKilledRecently` and multipliers, `conditionCritRecently`,
  `conditionFrozenEnemyRecently`, `multiplierShockedEnemyKilledRecently`: false on bosses.
- **Buffs**: `buffOnslaught`, `buffAdrenaline`, `buffElusive`, `multiplierTailwind`,
  `overrideFortification`: need a source and uptime.
- **Attack time**: slams have fixed added attack time; verify time per use vs claims.
- **Triggers and meta gems**: energy generation varies by enemy rarity and ailment
  application; reservation is paid in Spirit.
- **Weapon sets**: Spirit from the second weapon set and passives allocated to a weapon
  set apply only while that set is active. PoB shows one set at a time.
- **Presence-limited effects** (auras, some minion/debuff effects) need you near the target.
- **Poison/bleed**: default poison stack limit is 1 unless raised; bleed bonuses vs moving
  or aggravated targets are situational.
- **Minions**: count limited by Spirit; revive timers and boss AoE make uptime < 100%.
- **Mana**: high gem levels are costly; check cost/s against regen/leech and flask reliance.

## Defence calcs

- Flasks aren't instant; charms only trigger on their condition.
- **ES recharge was heavily nerfed in 0.5**: old ES benchmarks are wrong.
- Leech: one instance per resource with a per-hit cap (40,000 in 0.5).
- **Deflect** (formula changed in 0.5) and **Runic Ward** (new in 0.5) change the
  armour/evasion maths. Confirm PoB-PoE2 models them for the user's version.
- Player stun, freeze and ailment thresholds are real failure points EHP doesn't show.
- Max hit with temporary buffs on is the best case; report the floor.
