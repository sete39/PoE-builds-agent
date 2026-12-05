---
scope: both games (game specifics in knowledge/<game>/mechanics.md)
lifetime: durable (principles); check specifics per patch
last_verified: 2026-12-05
sources:
  - PoB 2.69.0 data and PoB-PoE2 0.23.1 data (boss presets in Modules/ConfigOptions.lua; game-specific lines only, checked 2026-12-05)
---

# Damage scaling: how builds actually get damage

## The multiplication principle

Damage is a product of mostly independent factors. Doubling one factor that's
small relative to its peers is worth more than adding to one that's already big:

    damage ≈ base × (1 + Σ increased) × Π(1 + more) × crit factor × speed × (1 − enemy mitigation) × ...

- **"Increased"** modifiers add together into one bucket: each extra 10% is worth less
  as the bucket grows (diminishing).
- **"More"** modifiers multiply each other and everything else: usually the best value.
- **Enemy-side multipliers** (penetration, exposure, resistance reduction, curses,
  "increased damage taken", shock, wither and similar) multiply everything and often
  outvalue more "increased". Bosses resist some of these: PoB's PoE1 boss presets raise
  the enemy ailment threshold (weaker shock/chill) but apply no curse penalty; PoE2's
  presets raise the stun (poise) threshold and give 50% less curse, exposure and slow
  effect.
- **Speed** multiplies hit DPS but also costs (mana, attack-time breakpoints, triggers).
- **Base damage** (added flat, gem level, weapon base for attacks) multiplies with every
  "increased/more", so it's strong when multipliers are high.

**Practical rule:** when choosing between two upgrades, measure both in PoB with
realistic config. Don't reason about it in your head. The engine gives you the answer
in milliseconds.

## Hits vs damage over time

- **Hit builds**: scale with base damage, crit, speed, more multipliers, penetration.
  Gain from overlap/shotgun/projectiles (with realistic counts).
- **DoT builds** (ignite, poison, bleed, degens): don't crit-scale the DoT itself in
  most cases. They scale with DoT multipliers, duration, "faster damage", stack
  counts/limits, and for ailments the hit that applies them. Watch for stack ramp time
  and DoT caps. PoB shows fully ramped numbers.
- **Hybrids** (hit + ailment) need both halves scaled or one is dead weight.

## Archetype engines (generic)

- **Crit**: crit chance → crit multiplier → accuracy (attacks). Weak until chance is
  high; unreliable crit is worse than none.
- **Elemental conversion**: converting physical → elemental to benefit from both sets of
  modifiers; check conversion order and caps.
- **Minions/totems/traps/mines/brands**: scale the summon's own stats; count limits and
  placement/AI uptime are the hidden costs. Minion survivability is invisible in DPS.
- **Triggers**: rates capped by cooldowns and breakpoints. More attack/cast speed past
  the cap adds nothing (or less).
- **Stacking archetypes** (an attribute, a defence, charges, a resource converted into
  damage): strong but item-dependent and fragile to nerfs. Check they still work this patch.

## Clear vs single target

Clear needs area, chains, pierce, explosions, projectile count and movement. Single
target needs sustained multipliers, uptime and boss-relevant config. A build can be
great at one and bad at the other; that's fine if it has a second skill or the user's
content matches. Say which it is.

## Common mistakes in builds you'll review

- Stacking "increased" damage when a cheap "more" multiplier or penetration is missing.
- Crit investment with low base crit chance or no accuracy.
- Speed beyond trigger/animation breakpoints.
- Damage gems under-levelled (+levels are often the biggest single multiplier for spells
  and minions).
- Supports that don't apply to the skill or conflict with its mechanics (check PoB's
  support validity, not just the text).
- Ignoring enemy resistance: high-resist bosses punish elemental builds without
  penetration/exposure.
