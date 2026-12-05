---
game: poe2
game_version: "0.5"
last_verified: 2026-12-05
expires: 2026-12-11 (1.0 reworks the tree, supports, several ascendancies and defences)
sources:
  - Expert knowledge of PoE2 design (stable concepts)
  - https://poe2db.tw/us/Version_0.5.0 (mirror of official 0.5.0 notes; tier 2)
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

- Resistances: elemental cap 75%, campaign penalty applies in later acts/endgame.
- Armour vs physical (and, with modifiers, part of elemental), evasion, **deflection**
  (formula changed in 0.5), block, energy shield (recharge nerfed in 0.5), **Runic Ward**
  (new in 0.5), life.
- Leech limited to one instance per resource with a per-hit cap (40,000 in 0.5).
- Stun threshold and ailment threshold for the player: real failure points.
- Endgame death costs (limited attempts per map, XP loss) [verify current rules].

## Damage

- Similar building blocks to PoE1 (added/increased/more, crit, penetration, exposure),
  but different numbers, skill structure and support limits. Weapon "+ to skill level"
  mods were reduced in 0.5.
- Crit: base from skill/weapon; crit damage bonus; check PoE2-specific crit rules in PoB.
- Ailment magnitude depends on hit damage relative to the enemy's threshold.

## Classes and ascendancies

0.5: Warrior, Ranger, Huntress, Witch, Sorceress, Mercenary, Monk, Druid (verify list)
with 2–3 ascendancies each; 0.5 added Martial Artist (Monk) and Spirit Walker (Huntress).
**1.0 adds Shadow and Duelist** (10 classes, 26 ascendancies reported; see `current.md`).
Ascendancy trials: Trial of the Sekhemas (honour), Trial of Chaos (overhauled in 0.5.5).
