---
game: poe1
game_version: "3.30"
last_verified: 2026-12-05
sources:
  - Expert knowledge of durable archetype structures. Specific skills/uniques rise and fall per league; verify in current.md and research before recommending.
  - PoB 2.69.0 data (named gems, keystones and ascendancies exist in 3.30 data; checked 2026-12-05). The scaling descriptions are expert judgement, not checked line by line.
---

# PoE1 archetypes: how each family scales and what it needs

Use these as starting templates when creating builds. Each lists the damage engine,
natural defences, typical pitfalls, and PoB settings to watch.

| Archetype | Damage engine | Natural defences / pairings | Watch out for |
|---|---|---|---|
| **Crit attack (bow/melee)** | Weapon base + added, crit chance/multi, attack speed, penetration/exposure, more-multiplier supports | Evasion/suppression (dex), or armour/block (str) | Accuracy; crit chance too low; overlap counts (Tornado Shot, Barrage); charge assumptions |
| **Non-crit elemental hit** | Conversion, +levels or flat added, Elemental Overload/Resolute Technique-style keystones, exposure | Same as above | Shock/exposure config; boss resist without penetration |
| **Crit spell** | Spell crit, +gem levels, cast speed, penetration, power charges | ES/CI or hybrid; Arcane Surge; Mind over Matter | Power charge sustain; mana; Arcane Surge uptime |
| **Ignite / burning** | Hit size for ignite, DoT multi, burning damage, faster burn | Armour/life (Elementalist/Chieftain-style), fire immunity layers | PoB `ailmentMode` (Average vs Crits Only); DoT cap |
| **Poison / chaos DoT** | Poison chance, stack count (hits/s), duration, chaos DoT multi | Evasion/suppression (Assassin/Pathfinder-style) | Ramp time; stack assumptions; chaos res of bosses |
| **Bleed / impale (phys)** | Phys hit size, impale effect/stacks, bleed multi | Armour/endurance charges/fortify (melee) | Impale stack assumptions; "enemy moving" bleed bonus |
| **Degen / RF / aura** | Righteous Fire / degens scaling with life/ES, burning, DoT multi | Huge life/regen, fire res max | Self-degen sustainability; Vaal RF uptime |
| **Minions** | +minion gem levels, minion damage/more supports, auras, offerings | Player can be tanky because minions do the work | Minion count/uptime/AI; offering assumptions; minion survivability |
| **Totems / ballistas** | Totem count, placement speed, skill scaling | Player safety at range | Placement time; totem death; overlap counts |
| **Traps / mines** | Throw speed, detonation, cooldown, count | Range | Throw/detonate overhead; mines per throw |
| **Brands** | Activation frequency, attached count | Range, defensive passives | Recall/attach uptime on moving bosses |
| **Triggers (CoC, Cast while Channelling, CwDT)** | Trigger rate caps and breakpoints, spell scaling | Varies | Breakpoints; looping not simulated; complexity |
| **Stacking (attribute, life, ES, armour→damage, charges)** | A stat converted into damage via uniques/notables | Often tanky by nature | Item dependency; nerfs; price |
| **Low life / CI / MoM / ward** | (defensive archetypes paired with any damage) | ES or mana pools, specific uniques | Recovery and failure modes when the pool drops |

## Choosing an ascendancy

Look at what the ascendancy multiplies (damage engine) and what it protects (defence
layers, ailment immunity, flask sustain). The best pick is usually the one that removes
a single point of failure *and* adds a multiplier for the chosen engine. Check
`current.md` for this league's ascendancy changes before recommending.

## League-start friendliness

Strong starters: work with cheap or no uniques, level smoothly (often with the same
skill or a simple switch), have good clear, and get defences from the tree/ascendancy
rather than gear. Weak starters: need a specific expensive unique, or have weak clear
until heavily invested.
