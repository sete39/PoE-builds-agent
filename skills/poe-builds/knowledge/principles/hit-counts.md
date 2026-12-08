---
scope: both games
lifetime: durable method; the per-skill examples follow the game version named on each
last_verified: 2026-12-06
sources:
  - PoB 2.69.0 (PoE1) and PoB-PoE2 0.23.1 source (Classes/GemTooltip.lua marks lines with no stat handler as unsupported; Data/Skills/*.lua; Modules/ConfigOptions.lua), checked 2026-12-06
  - https://poedb.tw/us/Spectral_Throw (tier 2; 3.21.0 note "reduced from 300ms to 225ms"), fetched 2026-12-06
  - https://poe2db.tw/us/Projectile and https://poe2db.tw/us/Chain (tier 2), fetched 2026-12-06
  - https://www.pathofexile.com/forum/view-thread/4013318 (PoE2 0.5 forum guide, tier 3), fetched 2026-12-06
  - https://pathofexile2.com/news/683 (official PoE2 1.0.0 notes, 2026-12-08; tier 1), for the 1.0.0 paragraph and the Spark/Twister row only
---

# Hit counts: what a PoB DPS number counts

PoB's DPS for a hit skill is **one hit per use, on one target**, times uses per second.
Builders who know a skill well read that number together with how many times the skill
really hits a boss. Check this in both directions before you judge a build:

- **Under-count**: the skill hits the same enemy more than once per use (returning
  projectiles, re-hit timers, multiple projectiles allowed to hit, pulses, repeats), and
  PoB does not model it. The real damage is higher than PoB shows.
- **Over-count**: the author set overlap counts, projectile counts or socket group `count`
  higher than the skill can deliver on the target (see `build-evaluation.md`, inflation
  table). The real damage is lower.

## Find the mechanics PoB ignores

1. `poe-agent pob audit` → `main_skill_unmodelled`: for every gem in the main group, the
   tooltip lines with no PoB stat handler (`unmodelled_lines`, the same test as PoB's red
   "unsupported" lines) and hidden game stats with no tooltip line and no PoB handler
   (`hidden_unmodelled_stats`, cosmetic stats filtered out).
2. `poe-agent pob gem "<skill>" --game <g>` shows the same per stat set
   (`unmodelled`, `hidden_unmodelled`).
3. Look for hit-related wording: "can Hit the same target", "once every X seconds",
   "Repeats", "Pulses", "Additional Hits", "first Hit against each enemy", "number of hits",
   "forget hit list", "return". A stat id alone is not a source: find what it does in the gem
   text, poedb/poe2db or patch notes before you use it.
4. Check the skill-specific config options (`pob config-options`): overlap and projectile
   counts exist for some skills only (PoE1: Perforate, Toxic Rain, Storm Rain, Shrapnel
   Ballista, Tornado Shot secondary hits, Doom Blast curse overlaps).

## Report it

- Give PoB's one-hit DPS as the measured number. Add an **estimate** only for a re-hit
  mechanic that shows up as unmodelled **and** has no skill part, stage or config option for
  it in PoB (otherwise set that option instead, or you count the hits twice): PoB hit DPS ×
  realistic hits per use, with the reason and its source, and the target size and
  positioning it assumes. This labelled estimate is the one allowed exception to "numbers
  come from PoB"; never present it as PoB's.
- If the hit count is unknown, say that the PoB number is a floor for this skill and why.
- When you compare against `reference-builds.md`, compare like with like: those numbers
  are PoB's too, so they carry the same one-hit convention.
- Authors sometimes say PoB is wrong for their build and quote the in-game tooltip instead;
  one 0.5 guide says on-hit effects (its Heatshiver, Elemental Weakness, Frost Bomb exposure,
  Flame Wall) "do not show in the tooltip, so real fight damage is higher than these numbers"
  (forum thread 4013318, tier 3). Neither PoB nor the tooltip is the whole truth: say which
  one you quote and what it leaves out.

## Examples

**PoE1, Spectral Throw (3.x, PoB 2.69.0).** The gem has the hidden stat
`spectral_throw_forget_hit_list_time_override = 225`. poedb's 3.21.0 note: "The timer that
prevents Spectral Throw from hitting the same target again after a hit has been reduced from
300ms to 225ms. This means it can hit the same target more often than before." poedb's
tutorial line: the projectile "pierces enemies and returns back to the player, potentially
hitting an enemy a second time." PoB counts one hit per throw and has no setting for more.
Known (2026-12-06): a target can be hit again by Spectral Throw after 225 ms, and the return
can hit it a second time. Unknown from readable sources: how many hits a boss takes per throw
in practice, any cap, and whether extra projectiles from one throw each hit the same target
or share the timer. So PoB's number is a floor for Spectral Throw; any higher figure is an
estimate that must state these assumptions.

**PoE2, general projectile rule (0.5, poe2db).** "only one Projectile in the group can hit
each target unless otherwise specified." Exceptions named on the same page: Freezing Shards
("Multiple Projectiles can hit the same enemy"), Ethereal Knives ("multiple of which can Hit
the same target"), Whirling Blades ("Multiple knives can hit the same target"). Chain:
"Enemies cannot be targeted more than once in the same Chain." Whether a pierced or returning
projectile can hit the same enemy again is not stated there (2026-12-06).

**PoE2 skills whose hit-limit text has no PoB-PoE2 0.23.1 handler** (from the gem data; no
stat-map entry, and a search of PoB's modules found no special case for Spark's or Tornado
Shot's limits; PoB can still special-case a skill elsewhere, so read the line as "probably not
calculated". Re-run the check on the current version, the list changes):

| Skill | Line or stat PoB ignores |
|---|---|
| Spark, Twister | Projectiles (Twisters) fired at the same time can Hit the same target no more than once every 0.66 seconds (0.5; **1 second in 1.0.0**) |
| Hailstorm Rounds | Impact: Can Hit each enemy only once every 0.2 seconds |
| Tornado Shot | `tornado_shot_number_of_hits_allowed=8` (hidden) |
| Herald of Thunder | `herald_of_thunder_storm_max_hits=3` (hidden) |
| Eye of Winter | Each use deals 900% more damage with its first Hit against each enemy |
| Fulmination | Additional Hits deal 71% less damage |
| Freezing Salvo | Modifiers to number of Projectiles apply to the number of Repeats |
| Unleash | Empowered Spell Repeats 2 times |
| Apocalypse | Crash Lightning pulses 3 times before final strike |
| Walking Calamity, The Stars Answer | Large meteors/stars can target one enemy only once every 2 seconds |
| Shockchain Arrow | Chains 3 additional times on first hitting a Shocked or Electrocuted enemy |
| Glacial Lance, Lightning Spear | `projectiles_cannot_return=1` (hidden) |

For each, decide whether PoB's number is too high or too low for the content, from the
line's meaning, and say so.

**PoE2 1.0.0 hit-rule changes (official notes, 2026-12-08; PoB-PoE2 0.23.1 has none of them).**
Spark and Twister re-hit timer 1 s (was 0.66 s) for projectiles fired at the same time. Molten
Fissure aftershocks (Volcanic Fissure, Forge Hammer and others): aftershocks from several
different fissures under a target at the same time can each hit it (branches count as one
fissure); aftershocks happen at most every 0.5 s (was 0.2 s) and deal 70% less damage. Ice Tipped Arrows' Ice Fragments trigger once
per enemy per skill use. Ice Shot's shards are a fixed 7 projectiles. Ancestral Boost creates 2
Ancestors that often hit the same target, each dealing 50% less damage. Gas clouds apply one
Necrotic Poison per target while it stays inside. Details: `knowledge/poe2/patch-1.0/skills.md`.
