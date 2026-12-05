---
scope: both games (game specifics in knowledge/<game>/mechanics.md and benchmarks.md)
lifetime: durable (principles)
last_verified: 2026-12-05
sources:
  - https://poedb.tw/us/Version_3.29.0 (mirror of official 3.29.0 notes; Thorns line, fetched 2026-12-05)
---

# Defence layers and single points of failure

## Layers multiply, gaps kill

Think of defence as a chain of filters a hit passes through. The game-specific maths
differs, but the categories are the same in both games:

1. **Avoid the hit**: evasion (and PoE2 deflection), block, spell suppression (PoE1),
   dodge roll / movement (PoE2), positioning.
2. **Reduce the hit**: resistances, armour (strong against many small physical hits,
   weak against single big ones unless very high), damage taken as/converted to another
   type, "less damage taken", endurance charges, fortification (PoE1), guard skills.
3. **Absorb it**: life, energy shield, ward/runic ward, mana (MoM/Eldritch Battery-type
   setups), "damage taken from mana before life".
4. **Recover**: leech, regeneration, recoup, life/ES on hit or kill, flasks, ES recharge.
5. **Stay in control**: avoid or shorten freeze, stun, shock, chill, bleed, poison, ignite,
   curses, slows. In PoE2 also heavy stun and the thresholds for player ailments.

A build with one huge layer and nothing else dies to whatever bypasses that layer.
Two or three solid layers beat one perfect layer.

## Single-point-of-failure checklist

Walk this for every review. Each "no" is a finding.

- **Elemental resistances capped**, with slack for curses (Elemental Weakness) and map
  mods (reduced max res). Overcap matters on curse-heavy content.
- **Chaos resistance**: not deeply negative. Chaos DoT and big chaos hits are a classic
  killer once maps get juiced.
- **Max hit per damage type**, with temporary buffs off, at or above the benchmark
  for the content (`knowledge/<game>/benchmarks.md`). Look for the *weakest* type.
- **Physical**: what mitigates big physical hits? Armour alone vs big hits is weak;
  conversion, endurance charges, "less damage taken", block and evasion matter.
- **Ailments**: answers to freeze (critical), stun, shock (more damage taken),
  bleed/corrupted blood, poison, ignite, chill/slow. PoE1: flask suffixes, pantheon,
  ascendancy, keystones. PoE2: charms, passives, thresholds.
- **Curses / hexes**: a build that depends on its resists or recovery should handle being cursed.
- **Recovery on bosses**: on-kill recovery doesn't work on bosses. Is there leech,
  regen or recoup that does? Does it survive "no regen/no leech/less recovery" map mods?
- **Mana**: the main skill is sustainable without spamming flasks or relying on kills.
- **Movement**: a fast, reliable way out of ground effects and slams.
- **Dependency**: does the build fall over if a guard skill is on cooldown, a flask is
  empty, an aura is turned off by a map mod, or one specific item is swapped?
- **Reflect/Thorns** (PoE1 3.29+: reflect map mods now give rare monsters Physical or
  Elemental Thorns; red tier 800 physical / 1,500 elemental):
  fast-hitting builds should know their exposure.

## Diagnosing deaths

| What it looked like | Usual missing layer |
|---|---|
| Instantly dead to a big slam or boss hit | Physical max hit; armour vs big hits; conversion; less damage taken |
| Dead to a spell or elemental nova | Elemental max hit; resists/max res; suppression (PoE1) or ES/ward pool |
| Melted while standing in something | Chaos res, DoT handling, recovery, movement |
| Frozen/stunned then died | Ailment/stun avoidance, threshold, immunity |
| Died slowly in juiced maps | Sustain: recovery per second, flask uptime, leech caps |
| Died when a flask/guard was down | Dependency on temporary defences |
| Died to "nothing" (packs off-screen, degen) | Visual clarity, chaos/degen, layers missing for that type |

## Hardcore

Everything above, stricter. No reliance on temporary defences for survival, no logout
as a defence, real answers to every ailment, and max hits well above the softcore
benchmark. A good HC build accepts lower DPS for consistency.
