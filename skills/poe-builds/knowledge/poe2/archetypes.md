---
game: poe2
game_version: "0.5"
last_verified: 2026-12-05
expires: 2026-12-11 (support gem rebalance, tree overhaul and ascendancy reworks in 1.0)
sources:
  - Expert knowledge of PoE2 design patterns; mid-0.5 usage from https://timesaver.gg/blog/poe2-0-5-4-best-builds-tier-list (tier 4, low confidence)
  - PoB-PoE2 0.23.1 data (poison stack limit 1, Culmination II combo values, ascendancy names; checked 2026-12-05). Needs a full 1.0 pass.
  - "Weapon-skill scaling" section (added 2026-12-06): Lightning Arrow per-level values from poe-agent pob gem --game poe2; advice is expert judgement.
---

# PoE2 archetypes: structures, not tier lists

PoE2 archetypes are built around **setup → payoff** loops and a **Spirit budget**.
After 1.0, re-derive specifics from patch notes, PoB and the poe.ninja PoE2 builds page.

| Family | Loop / engine | Typical needs | Watch out for |
|---|---|---|---|
| **Freeze/cold payoff (spells)** | Build freeze with cold hits → consume/shatter for burst | Cast speed, cold damage, freeze build-up, ES/Spirit for buffs | Boss freeze thresholds; payoff uptime; PoB showing payoff as permanent |
| **Electrocute/shock lightning** | Build electrocute/shock → payoff skills | Hit size vs threshold, lightning scaling | Shock assumptions; small-hit builds vs bosses |
| **Armour break / heavy stun melee** | Break armour or heavy stun → big slams/payoffs | Slam damage, stun build-up, attack time | Fixed slam attack time; break/stun uptime; rotation DPS vs single-skill DPS |
| **Bow/crossbow projectile attacks** | Projectile count, chaining, ammo/grenade mechanics (crossbow) | Crit or elemental scaling, attack speed | Overlap/projectile count assumptions; ammo reload |
| **Combo/martial (Monk-style)** | Build combo/charges → culminations/finishers | Attack speed, charge generation | Combo/charge assumptions at max; 0.5 Culmination II changes (max 10 Combo, 4% more per Combo) |
| **Minions** | Spirit-limited minion count, minion gem levels, command skills | Spirit, +minion levels, minion defences | Revive timers; minion count vs Spirit; boss AoE |
| **DoT / ailment (poison, bleed, ignite)** | Stack application, magnitude, duration | Hit rate, stack limit increases | Default poison stack limit 1; ramp time |
| **Trigger / meta gems** | Energy generation → triggered spells | Energy sources, Spirit for meta gems | Energy varies by enemy rarity; complexity |
| **Attribute or defence stacking** (e.g. Gemling Legionnaire-style) | A stat converted into power via ascendancy/uniques | Specific items/ascendancy | Nerf-prone; item dependency |

Observed mid-0.5 popularity (tier 4, July 2026, low confidence): Martial Artist ~20%,
Gemling ~16%, Spirit Walker ~13% of characters. **Void after 1.0.**

## Weapon-skill scaling (attacks)

PoE2 attacks also take base damage from the weapon, so the weapon is the biggest DPS item
(`gear.md`, weapon targets; `pob underbuilt` weapon block). Unlike PoE1, **skill levels matter a
lot for attacks**: PoB-PoE2 0.23.1 lists Lightning Arrow at 80% of base attack damage at level
1, 250% at 20 and 262% at 21 (about +5% for the 21st level). So "+# to Level of all
Projectile/Melee Skills" on weapon, amulet, gloves and quiver ranks with weapon damage, not
behind it. Check a skill with `pob gem "<skill>" --levels 1,20,21 --game poe2`.
