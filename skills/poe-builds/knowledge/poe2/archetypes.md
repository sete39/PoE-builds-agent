---
game: poe2
game_version: "0.5"
last_verified: 2026-12-05
expires: 2026-12-11 (support gem rebalance, tree overhaul and ascendancy reworks in 1.0)
notes_checked: "2026-12-08 against the official 1.0.0 notes: the 1.0.0 banner and the DoT row were updated; the rest is 0.5"
sources:
  - Expert knowledge of PoE2 design patterns; mid-0.5 usage from https://timesaver.gg/blog/poe2-0-5-4-best-builds-tier-list (tier 4, low confidence)
  - PoB-PoE2 0.23.1 data (poison stack limit 1, Culmination II combo values, ascendancy names; checked 2026-12-05). Needs a full 1.0 pass.
  - "How 0.5 guide builds are put together" (added 2026-12-07): 119 maxroll PoE2 guides (76 text guides read by extraction with quotes checked against the source, 43 planners converted and measured by the engine). Tier 3: the authors' designs and claims, not verified mechanics.
  - "Weapon-skill scaling" section (added 2026-12-06): Lightning Arrow per-level values from poe-agent pob gem --game poe2; advice is expert judgement.
---

# PoE2 archetypes: structures, not tier lists

PoE2 archetypes are built around **setup → payoff** loops and a **Spirit budget**.
After 1.0, re-derive specifics from patch notes, PoB and the poe.ninja PoE2 builds page.

> **1.0.0 (official notes, 2026-12-08) changes the scaling routes below.** Almost all increased crit
> chance left the tree, base Energy per instance is capped at the target's Power and Cast on Critical
> lost a hidden energy multiplier (crit and CoC loops weaker); the tree no longer inflicts bleed,
> poison, impale or armour break, and the Bleed, Poison and Armour Break supports were removed
> (impale got new tree options instead), while bleed
> and poison themselves got stronger (inflict them from skills, items or ascendancy); caster
> +gem-level mods shrank; two-handed martial weapons and quivers were cut; Spectres and Tamed Beasts lost
> spell and flat-attack damage (high-power attackers largely compensated); you pay the cost of
> each skill a totem uses, and totems share your cooldowns; flask investment
> was buffed and charm slots go up to 6. The table and the 0.5 guide patterns below are 0.5.
> See `current.md` and `patch-1.0/`.

| Family | Loop / engine | Typical needs | Watch out for |
|---|---|---|---|
| **Freeze/cold payoff (spells)** | Build freeze with cold hits → consume/shatter for burst | Cast speed, cold damage, freeze build-up, ES/Spirit for buffs | Boss freeze thresholds; payoff uptime; PoB showing payoff as permanent |
| **Electrocute/shock lightning** | Build electrocute/shock → payoff skills | Hit size vs threshold, lightning scaling | Shock assumptions; small-hit builds vs bosses |
| **Armour break / heavy stun melee** | Break armour or heavy stun → big slams/payoffs | Slam damage, stun build-up, attack time | Fixed slam attack time; break/stun uptime; rotation DPS vs single-skill DPS |
| **Bow/crossbow projectile attacks** | Projectile count, chaining, ammo/grenade mechanics (crossbow) | Crit or elemental scaling, attack speed | Overlap/projectile count assumptions; ammo reload |
| **Combo/martial (Monk-style)** | Build combo/charges → culminations/finishers | Attack speed, charge generation | Combo/charge assumptions at max; 0.5 Culmination II changes (max 10 Combo, 4% more per Combo) |
| **Minions** | Spirit-limited minion count, minion gem levels, command skills | Spirit, +minion levels, minion defences | Revive timers; minion count vs Spirit; boss AoE |
| **DoT / ailment (poison, bleed, ignite)** | Stack application, magnitude, duration | Hit rate, stack limit increases | 0.5: default poison stack limit 1; ramp time. 1.0.0: Bleed I-IV and Poison I-III supports and tree bleed/poison sources removed (inflict them from skills, items, ascendancy); poison base 4 s (was 2), bleed 30% magnitude and 8 s on monsters, ignite 5 s; Necrotic Poison ignores the poison limit |
| **Trigger / meta gems** | Energy generation → triggered spells | Energy sources, Spirit for meta gems | Energy varies by enemy rarity; complexity |
| **Attribute or defence stacking** (e.g. Gemling Legionnaire-style) | A stat converted into power via ascendancy/uniques | Specific items/ascendancy | Nerf-prone; item dependency |

Observed mid-0.5 popularity (tier 4, July 2026, low confidence): Martial Artist ~20%,
Gemling ~16%, Spirit Walker ~13% of characters. **Void after 1.0.**

## Weapon-skill scaling (attacks)

PoE2 attacks also take base damage from the weapon, so the weapon is the biggest DPS item
(`gear.md`, weapon targets; `pob underbuilt` weapon block). Unlike PoE1, **skill levels matter a
lot for attacks**: PoB-PoE2 0.23.1 lists Lightning Arrow at 80% of base attack damage at level
1, 250% at 20 and 262% at 21 (about +5% for the 21st level). So "+# to Level of all
Projectile/Melee Skills" on weapon, amulet, gloves and quiver ranks with weapon damage, not
behind it. Check a skill with `pob gem "<skill>" --levels 1,20,21 --game poe2`.

## How 0.5 guide builds are put together (maxroll, tier 3)

> 0.5 patterns. Trees, supports and several ascendancies changed in 1.0.0: use these for how
> authors structure a build, not as a 1.0 recipe. Cast on Critical Comet in particular lost
> energy (base Energy per instance capped at the target's Power, a hidden multiplier removed).

From 119 maxroll PoE2 guides (2026-12-07): 76 text guides (21 for 0.5.5, 5 for 0.5.4, the
rest 0.1-0.4 or undated) and 43 planners for 0.5.4/0.5.5. Patterns that repeat across
authors, in our words. They are designs and claims, not verified numbers; 1.0 changes much of
this (`current.md`).

**Defence by family.** The same few packages recur:
- *Casters (Stormweaver, Lich, Oracle, Blood Mage)*: energy shield, moving to Chaos
  Inoculation once the ES pool is large (one minion guide gives "about 5-6k ES" for the
  switch); Convalescence or similar for ES recovery; resists capped at 75%. Blood Mage replaces
  this with life, Life Remnants and leech.
- *Rangers and Monks (Deadeye, Pathfinder, Amazon, Acolyte of Chayula)*: evasion/ES hybrid
  bases, Wind Dancer for evasion, Ghost Dance for ES recovery when hit, a high-ES helmet
  (Subterfuge Mask), deflection from the tree. Two 0.5.5 guides say their deflection setup
  was still untested, so check it in PoB rather than trust the guide.
- *Warriors (Titan, Warbringer, Smith of Kitava)*: life from Strength, armour, and block
  near 75% with a shield (two guides name The Surrender); Warbringer guides lean on block.
- *Minions (Infernalist, Lich, Shaman, Spirit Walker, Acolyte)*: ES with a shield for block,
  a Loyalty-supported minion for 10% less damage taken, Pain Offering for damage, curses
  (Despair, Elemental Weakness) on bosses.

**Damage engines that repeat:**
- *Setup and payoff with Remnants or Infusions*: Sorceress builds make Cold or Lightning
  Infusions (Frost Bomb, Snap, Spell Cascade, Living Bomb) that a main spell consumes for more
  damage or extra projectiles.
- *Cast on Critical Comet*: Frostbolt or Spark crits fill the meta gem's energy and Comet is
  the boss damage. In PoB the group's first skill is the meta gem; pick Comet as the active
  skill or the group shows 0 DPS.
- *Detonations*: grenades or gas clouds detonated by Explosive Shot or Explosive Grenade
  (Mercenary); Earthshatter spikes detonated by a warcry (Warrior); Ice Crystals detonated by a
  projectile (Frostbolt, Glacial Bolt).
- *Poison spread (Pathfinder, Acolyte)*: Poisonburst or Gas Arrow applies poison, Herald of
  Plague or similar spreads and explodes it through packs; poison is scaled by the hit's
  damage type, as several guides stress.
- *Minion gas arrows on ignited enemies*: Volcano or Flame Wall ignites, the Skeletal
  Snipers' command arrow explodes on ignited targets; later Spectres (Gelid Zealot, Powered
  Zealot, wasps) or Wolf Pack carry the damage.
- *Rage and Glory (Shaman, Warrior)*: build Rage, spend Glory on a big skill (Walking
  Calamity, warcries).

**Progression.** Planners almost always have Campaign → Maps → Endgame → Aspirational or
Min-Max profiles. Between profiles the support links and the main skill change less than the
gear does. The PoB DPS step from an "Endgame" to an "Aspirational"/"Min-Max" profile ranged
from 0.4× to 7.5× across the 8 guides that have both (median about 2×; the biggest drop, a Glacial Lance profile, leans on
jewels the extract lacks).
For comparison against a person's build, use the profile that matches their gear, not the top
one.

**What the guides leave out.** Many text guides give defence as a list of stats with no
targets: only a minority state resist, life or ES targets. The planner items often have
resists uncapped (`reference-builds.md`). When you use a guide as a reference, measure its
defences in the engine instead of copying its list.

