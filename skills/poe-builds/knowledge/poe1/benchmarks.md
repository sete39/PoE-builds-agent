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

### Cross-check against real builds (2026-12-06)

`reference-builds.md` has 41 community builds (forum and poe-vault, 3.27–3.30 trees,
recalculated by PoB 2.69.0). The 28 level 90+ builds with a representative main skill reach,
with their authors' configs: Pinnacle-preset DPS 6.6M / 27.6M / 70.4M (25th / median / 75th
percentile), Uber preset 2.0M / 8.3M / 21.1M, PoB EHP 53k / 110k / 173k, physical max hit
12k / 14k / 27k, lowest elemental max hit 34k / 51k / 66k. Showcase builds lean well-geared
and their configs are generous, so the heuristic rows above (Pinnacle ~5–10M+) sit near the
25th percentile, which fits "comfortable" for a realistic config. A level 90 build at tens of
thousands of DPS is two orders of magnitude below these builds.

## How to use in the benchmark gate

`workflows/create-build.md` step 8 compares every build you make against this file before
delivery:

1. Get realistic numbers: `pob audit`, reset the assumptions the build can't keep up,
   `enemyIsBoss=Pinnacle` (Uber for uber goals). Flasks added by the engine start inactive, so
   the numbers are the flasks-off floor (keep them off for the gate). DPS stat: `FullDPS` if non-zero, else `CombinedDPS`.
2. Pick the row for the stage and goal: end of campaign → "Campaign comfortable"; early maps →
   between that and "Red maps"; level 90+ → "Red maps" at least, "Pinnacle bosses" when the
   goal includes pinnacles [heuristic mapping].
3. Far below (under about half the row's lower bound) → iterate (weapon, links, tree, gear,
   jewels/anoint/flasks, masteries). Still below → deliver with the gap disclosed and explained.
4. Defences use the same rows. Don't trade defences below the row for DPS.

The numbers are unverified heuristics: compare, iterate, disclose; never a hard pass/fail.
Example builds from the user are expected; they will be imported, audited and used to ground
these numbers (with version and source) in a later pass.
