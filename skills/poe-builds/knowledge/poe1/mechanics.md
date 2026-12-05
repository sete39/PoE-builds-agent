---
game: poe1
game_version: "3.30"
last_verified: 2026-12-05
sources:
  - Expert knowledge (stable mechanics); recent changes from poedb Version_3.29.0 / 3.30.0 mirrors of official notes
note: Mechanics drift too. Recent leagues changed sockets, reflect, scarabs and item generation. Check current.md first.
---

# PoE1 mechanics cheat-sheet

Durable core mechanics. When in doubt, PoB's calculation and the wiki (poewiki.net) are
the references. Verify anything patch-sensitive.

## Damage

- **Order**: base damage → added damage → conversion (physical → lightning → cold → fire →
  chaos; conversion caps at 100%; "gained as extra" adds without removing) → increased
  (additive bucket) → more (multiplicative) → crit → enemy mitigation.
- **Damage keeps tags of every type it passed through** in conversion, so phys-converted
  fire benefits from both physical and fire modifiers.
- **Crit**: base crit chance from skill/weapon × (1 + increased crit chance); crit
  multiplier base 150%. Accuracy matters for attacks (hit chance).
- **Penetration and resistance reduction**: enemy resists can be lowered below 0 by
  reduction (curses, exposure); penetration applies at hit time only (not to DoT).
  Exposure: −% to one element (typically −10%, higher with modifiers); one exposure per element.
- **Boss defences**: see `pob-pitfalls.md` (`enemyIsBoss` presets).
- **Ailments**: ignite/poison/bleed scale with the hit that applies them and DoT
  multipliers; non-damaging ailments (shock, chill, freeze, brittle, sap, scorch) scale
  with hit size relative to the enemy's ailment threshold; bosses have high thresholds.
- **DoT doesn't crit**, except where specific mechanics say otherwise (crit-based ailment
  scaling via the applying hit).

## Defence

- **Resistances**: elemental cap 75% (raised by max res), campaign penalty −60% after Act
  10. Chaos res has no campaign floor change [verify for current campaign]. Overcap
  offsets curses and map mods.
- **Armour**: damage reduction = armour / (armour + 5 × damage) for physical (strong vs
  small hits, weak vs big hits). Capped at 90%.
- **Evasion**: chance to evade attacks (entropy-based); doesn't apply to spells.
- **Spell suppression**: chance to take 50% less spell damage (more with modifiers);
  100% is the expected endgame target for dex-based characters; an alternative must exist
  otherwise.
- **Block**: attack and spell block, cap 75% (raised by max block).
- **Life, ES, Ward, MoM**: CI (immune to chaos, life = 1), low life, hybrid,
  Mind over Matter (damage taken from mana before life), Eldritch Battery.
- **Recovery**: leech (capped instances and rates), regen, recoup, life/ES on hit, flasks,
  ES recharge.
- **Ailment and stun avoidance**: flask suffixes, pantheon, keystones, ascendancies.
  Freeze and corrupted blood immunity are expected for endgame.
- **Map mods** that kill builds: reduced max res, less recovery, no regen, no leech,
  elemental/physical damage, extra crit for monsters, curses (Elemental Weakness,
  Enfeeble, Temporal Chains, Vulnerability). Since 3.29, **reflect map mods were replaced
  by Thorns on rare monsters** (mitigable).

## Gems and gear

- **Sockets (3.29+)**: any gem fits any socket colour; a matching colour gives +10% quality.
  Colour-based gearing constraints are gone. Links still matter (6-link body/two-hander).
- **Supports** apply only to linked skills they support (check PoB for validity). Awakened
  gems; exceptional supports (Empower/Enlighten/Enhance); Vaal gems; transfigured gems.
- **Gem levels**: +level modifiers are huge for spells and minions.
- **Cluster jewels, Timeless jewels, anoints, Forbidden Flame/Flesh, Watcher's Eye,
  Megalomaniac** are common late-game power sources; price them.
- **Item generation was overhauled in 3.30** (item tiers 2–5, rarity changes, some bases
  only at high tiers). Don't reuse older crafting intuition without checking `current.md`.

## Character

- 7 classes + Scion; 3 ascendancies each (plus Luminary for Scion since 3.29 [verify]).
- Labyrinth for ascendancy points (Normal/Cruel/Merciless/Uber); Bandits (kill all = +1
  passive point); Pantheon major/minor gods.
- Passive points: ~123 at 100 from levels and quests, plus extra from some sources.
- Mercenaries (core since 3.29) can provide buffs; nerfed in 3.30 [verify].
