---
scope: both games
lifetime: durable (principles); prices are always live data
last_verified: 2026-12-05
sources:
  - PoB 2.69.0 data (pantheon config options) and poe.ninja economy API via poe-agent market price (Mageblood flask-count and Foulborn variants, 2026-12-05); game-specific lines only
---

# Budget and progression

## Value per cost

Rank upgrades by **realistic gain ÷ price**, counting defence gains as well as DPS. Use
PoB to measure (scratch session) and poe.ninja/trade to price. Rules of thumb:

1. **Free first**: tree respec, gem swaps, gem levels/quality, support choices, flask and
   charm setup, pantheon (PoE1), crafting-bench mods, aura/herald choices, config of
   the player's own buffs.
2. **Fix single points of failure** (uncapped res, no freeze answer, negative chaos in
   juiced content) before buying damage. Deaths cost more than slow kills.
3. **Cheap multipliers** next: a missing more-multiplier, penetration/exposure, +levels
   to gems, a key support, a mid-tier unique that enables the build's engine.
4. **Big-ticket items last**, and only when their marginal gain justifies the price.
   Chase items (Mageblood, Headhunter, mirror-tier rares) are luxuries, not plans.

## Prices are traps

- **Variants**: same name, different item (Mageblood by flask count, Foulborn versions,
  six-link vs unlinked, gem level/quality/corruption). Check the variant field.
- **Listing count**: few listings means price fixing or no real market. Say so.
- **Timing**: prices crash over the first weeks of a league and spike when a build
  becomes popular. Date every price.
- **Rares** aren't on poe.ninja. Price them with trade links filtered to the stats that
  matter and a max price. Crafting may be cheaper; give expected cost and variance if known.
- **Currency units**: chaos/divine in PoE1; exalt/divine (and chaos) in PoE2. Use the
  league's actual ratio (poe.ninja provides it).

## Progression stages

Describe builds in stages so the user always has a next step:

| Stage | Typical content | What matters |
|---|---|---|
| Levelling / campaign | Acts | Levelling skills, movement, capped res by the end, key levelling uniques, ascendancy timing |
| Early maps / starter | Low-tier maps | Resists capped, life/ES pool, core links/skills, cheap uniques |
| Mid | Mid-to-high maps, normal bosses | Defence layers, main multipliers, key uniques, decent rares |
| Endgame | Juiced maps, pinnacles | Max hit benchmarks, ailment immunity, damage push, chase items optional |
| Uber / min-max | Uber bosses, deep content | Specialised gear swaps, very high max hits, expensive items |

For each stage say: budget, what to buy or craft, realistic numbers (PoB, realistic
config), and what the stage unlocks.

## SSF and Ruthless

No trade: plan around drops, crafting and target farming. Avoid builds that need one
specific rare unique. Value deterministic crafting and bases you can find. Ruthless
(PoE1) has much scarcer currency and items, so builds must work with far less.
