---
scope: both games
lifetime: durable (principles)
last_verified: 2026-12-05
sources:
  - PoB 2.69.0 data and PoB-PoE2 0.23.1 data (enemyIsBoss default, Modules/ConfigOptions.lua; game-specific lines only, checked 2026-12-05)
---

# Evaluating a build: beyond the big number

A PoB DPS figure is a calculation under assumptions. A poe.ninja DPS figure is poe.ninja's
PoB run under *its* assumptions, on a snapshot of gear. Neither is what happens in the
game. Your job is to estimate what happens in the game.

## The questions that actually decide a build

1. **Does it survive the content it's meant for?** Max hit by damage type, layers,
   ailment/stun handling, recovery that works on bosses. Deaths cost more than slow kills.
2. **Can it kill that content in reasonable time with realistic uptime?** Realistic
   config, Pinnacle/Uber presets, ramp time, movement, phases.
3. **Is it pleasant to play?** Buttons, clear speed, movement, mana and flask babysitting,
   positioning demands, map mods it can't run.
4. **Is it achievable?** Budget, item availability (league-only, legacy, SSF), crafting
   difficulty, respec and levelling path.
5. **Is it robust?** Does it collapse if one item, flask or buff is missing? Does it scale
   smoothly with investment, or only work at the end?

## How numbers get inflated (both games)

Detailed game-specific lists are in `knowledge/<game>/pob-pitfalls.md`. The families:

| Family | Example | What to do |
|---|---|---|
| **Config toggles** | Enemy shocked 50%, "killed recently" on a boss, max charges with no generator | `pob audit`; keep only what the build reliably maintains in the target content |
| **Boss preset** | Enemy set to "None"/Standard Boss (PoB's default is Pinnacle in both games, so this is the author's choice) | Quote Pinnacle (and Uber when relevant) |
| **Uptime fantasies** | Vaal skills, long-cooldown buffs, all flasks, ramping stacks at max | Report sustained and burst separately; flasks-off number |
| **Count/overlap** | Projectiles overlapping 5x, 8 spikes overlapping, 20 minions all hitting | Use realistic counts for the target's size and the user's play. The opposite also happens: skills that re-hit (Spectral Throw) are under-counted by PoB (`hit-counts.md`) |
| **Full DPS double counting** | Same skill twice, swap sets, skills that can't run together | Inspect `full_dps_skills` |
| **Custom modifiers** | Free text in the config "custom mods" box | Justify or remove |
| **Fantasy gear** | Perfect-roll mirror rares, double corrupts, legacy uniques | Price it; flag legacy/league-only power |
| **Party / external buffs** | Aurabot, link skills, mercenary auras | Solo numbers unless they really play in a group |
| **Unsupported mechanics** | PoB lagging a patch, unparsed mod lines | `calc_validity`; lower confidence |

**The rule:** for every assumption that moves DPS or EHP by more than ~5%, you must be
able to say where it comes from in the real game and how often it's up. If you can't,
remove it from the realistic profile.

## Defence inflation is as real as DPS inflation

- EHP folds in *chances* (block, suppression, evasion). A character can show a big EHP
  and still get one-shot by an unlucky hit. **Max hit by type is the primary metric.**
- Max hit computed with flasks up, a guard skill active, max charges or full ES on a
  recharge build is the *best case*. Report the floor with temporary effects off.
- PoB doesn't put DoT pools, ground effects, map mods (less recovery, reduced max res,
  no regen/leech, curses), boss penetration or recovery timing into max hit.
- Recovery per second averages over time; deaths happen in under a second.

## Ladder and showcase builds

High DPS on poe.ninja often means defences were deleted for one activity, gear was
swapped for a boss or for magic find, or the character plays in a party. See
`ladder-data.md`. A "500M DPS" character with 4k life is a *specialist*, not a template.

## What "good" looks like

- **Balanced for its goal**: defences meet the benchmark for the content first; damage is
  then pushed as far as budget allows.
- **Layered defences**: at least one strong mitigation layer + one avoidance/recovery layer,
  with no single points of failure (`defence-layers.md`).
- **Damage that holds up under realistic config**: the realistic number is a good fraction
  of the as-authored one (a 3x gap is a red flag; a 10x gap means the PoB is fiction).
- **Scales with investment**: playable on a starter budget, with clear upgrade steps.
- **Honest about its weaknesses**: every build has map mods or bosses it hates; know them.

## Your confidence

State it. High: PoB version matches the patch, no unparsed mods, assumptions are
standard. Medium: some uncertainty (new patch, a few unparsed mods, unusual mechanics).
Low: PoB doesn't support the mechanic, the patch is newer than the data, or you're
reasoning from guides and memory.
