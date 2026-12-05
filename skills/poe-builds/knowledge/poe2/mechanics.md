---
game: poe2
game_version: "0.5"
last_verified: 2026-12-05
expires: 2026-12-11 (1.0 reworks the tree, supports, several ascendancies and defences); needs a full 1.0 pass
sources:
  - Expert knowledge of PoE2 design (stable concepts)
  - https://poe2db.tw/us/Version_0.5.0 (mirror of official 0.5.0 notes; tier 2; re-fetched 2026-12-05)
  - PoB-PoE2 0.23.1 data (TreeData/0_5 classes and ascendancies; Modules/ConfigOptions.lua resistance penalty; Modules/CalcSetup.lua; Modules/CalcDefence.lua deflect; Data/Misc.lua constants), checked 2026-12-05
---

# PoE2 mechanics cheat-sheet

PoE2 is a different game from PoE1. **Never transfer a PoE1 mechanic without checking.**
After 1.0 launches, verify each section against the 1.0 notes before relying on it.

## How PoE2 differs (concepts)

- **Skill gems**: uncut gems are cut into a chosen skill or support; skills are socketed
  into the skill panel (not gear), and supports go into the skill gem's own sockets.
  Each support gem can generally be used only once across the build (limited copies),
  so support choice is a build-wide budget. Lineage supports are special, rare supports.
- **Spirit**: a resource reserved by persistent buffs (auras, heralds, minions,
  meta/trigger gems). It's a key build budget: count it like mana reservation in PoE1.
- **Weapon sets**: two weapon sets with passives assignable to a set; set-specific stats
  apply only while that set is active.
- **Combat**: dodge roll (no i-frames vs everything; positioning matters), heavier
  emphasis on telegraphed boss attacks, combos and setup/payoff skills.
- **Ailments and build-ups**: freeze, electrocute, heavy stun, pin, daze, armour break
  build up per enemy; thresholds and immunity windows on bosses. Payoffs ("consume
  freeze", "vs armour broken") are central to many builds.
- **Charges**: power/frenzy/endurance charges often generated and consumed by specific
  skills, not passively maintained.
- **Charms** (conditional automatic utility, e.g. against freeze/stun) and life/mana
  flasks that recover over time.
- **Currency**: exalted and divine orbs are the main trade currency (chaos also used);
  poe.ninja reports rates per league.

## Defence (0.5 state, verify for 1.0)

- Resistances: elemental cap 75%; campaign penalty to **elemental** resistances, −10%
  per act up to −60% in endgame (PoB-PoE2 0.23.1 applies it to fire, cold and lightning
  only, not chaos).
- Armour vs physical (and, with modifiers, part of elemental), evasion, **deflection**
  (0.5: chance = 150 × (1 − A / (A + 0.12 × D)), cap 95%; modelled in PoB-PoE2 0.23.1), block, energy shield (recharge nerfed in 0.5), **Runic Ward**
  (new in 0.5), life.
- Leech limited to one instance per resource; hits over 40,000 damage count as 40,000
  for leech (0.5).
- Stun threshold and ailment threshold for the player: real failure points.
- Endgame death costs (limited attempts per map, XP loss) [unverified: not in PoB data; re-check against the 1.0 notes].

## Damage

- Similar building blocks to PoE1 (added/increased/more, crit, penetration, exposure),
  but different numbers, skill structure and support limits. Weapon "+ to skill level"
  mods were reduced in 0.5 (e.g. +Level of all Melee Skills on two-handers: +5 at tier 1,
  previously +7).
- Crit: base from skill/weapon; base critical damage bonus +100% for players in
  PoB-PoE2 0.23.1 (`base_critical_hit_damage_bonus`); check PoE2-specific crit rules in PoB.
- Ailment magnitude depends on hit damage relative to the enemy's threshold.

## Classes and ascendancies

0.5 (PoB-PoE2 0.23.1 tree): Warrior, Ranger, Huntress, Witch, Sorceress, Mercenary, Monk,
Druid. Ascendancies: Ranger (Deadeye, Pathfinder), Huntress (Amazon, Spirit Walker,
Ritualist), Warrior (Titan, Warbringer, Smith of Kitava), Mercenary (Tactician,
Witchhunter, Gemling Legionnaire), Druid (Oracle, Shaman), Witch (Infernalist, Blood
Mage, Lich; PoB also lists an Abyssal Lich variant), Sorceress (Stormweaver,
Chronomancer, Disciple of Varashta), Monk (Martial Artist, Invoker, Acolyte of Chayula).
0.5 added Martial Artist (Monk) and Spirit Walker (Huntress).
**1.0 adds Shadow and Duelist** (10 classes, 26 ascendancies reported; see `current.md`).
Ascendancy trials: Trial of the Sekhemas (honour), Trial of Chaos (overhauled in 0.5.5).
