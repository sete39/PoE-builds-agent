---
game: poe1
game_version: "3.30"
last_verified: 2026-12-05
sources:
  - Community heuristics from expert experience (advisor review 2026-12-05). Not GGG figures.
  - No tier 1–2 source exists for these numbers; checked 2026-12-05 and left tagged [unverified]. Non-numeric checks re-checked against PoB 2.69.0 data and the 3.29 notes (https://poedb.tw/us/Version_3.29.0).
note: Re-derive each league from HC-ladder medians for comparable builds. Numbers are PoB values with temporary buffs (flasks, guard skills, charges) OFF.
---

# PoE1 defence and damage benchmarks (heuristics)

These are rules of thumb for *comfortable* play, not hard requirements. Skilled players
do content with less; HC players want more. Always say they're heuristics.
**[unverified: every number in this file is an unsourced community heuristic for 3.30;
replace with observed poe.ninja HC medians when available.]**

## Defence, by content (softcore)

| Content | Life (or eHP equivalent) | Phys max hit | Elemental max hit | Chaos | Other |
|---|---|---|---|---|---|
| End of campaign, white maps | ~3–3.5k | n/a | Elemental res 75% | Not deeply negative | Some bleed/freeze answer |
| Yellow → early red maps | ~4.5–5.5k | ~6–8k | ~15–20k | Res ≥ 0, ideally +30% | One real avoidance or mitigation layer |
| Juiced T16/T17, non-uber pinnacles | PoB EHP ~80–150k | ~12–15k | ~30–40k | max hit ~15–20k, res 60–75% | Freeze & corrupted blood immune; shock/ignite/stun handled; recovery > ~1k/s from two sources |
| Ubers, hard T17 mods, deep Delve | PoB EHP 200k+ | 20k+ | 50–60k+ | 30k+ | Skilled players do ubers with less by dodging mechanics; say so |

**Hardcore**: treat the next row up as the minimum, and with temporary buffs off.

## Single-point checks (PoE1-specific)

- Elemental res capped with slack (curses/map mods); note raised max res.
- Chaos res (or CI) appropriate to content.
- Max hit per type (phys, fire, cold, lightning, chaos).
- Spell suppression 100% or an explicit alternative (block, high max res, big ES pool).
- Block/evasion reliability; ailments (freeze, chill, shock, ignite, bleed, corrupted
  blood, poison); stun; curse sensitivity.
- Thorns (3.29+: reflect map mods became Physical/Elemental Thorns on rare monsters)
  exposure for fast hitters.
- Recovery: at least two sources, one that works on bosses and under no-leech/no-regen mods.
- Mana and reservation; flask dependence; guard-skill dependence; one-item dependency.

## Damage (very rough, realistic config, Pinnacle preset) [unverified heuristics]

| Goal | Single-target DPS |
|---|---|
| Campaign comfortable | ~50–200k at the end of acts |
| Red maps comfortable | ~1–3M |
| Pinnacle bosses comfortable | ~5–10M+ |
| Uber bosses comfortable | ~20M+ (Uber preset numbers) |

Clear speed depends on area coverage and movement more than DPS. These DPS figures are
the least reliable numbers in this file; weight defences first.
