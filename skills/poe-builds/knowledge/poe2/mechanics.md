---
game: poe2
game_version: "0.5"
last_verified: 2026-12-05
sections_checked_2026-12-06: "Skill gems bullet, Damage multi-hit bullet, Mechanics confirmed on poe2db, Numbers as PoB-PoE2 0.23.1 calculates them"
expires: 2026-12-11 (1.0 reworks the tree, supports, several ascendancies and defences); needs a full 1.0 pass
notes_checked: "2026-12-08: compared with the official 1.0.0 notes; differences listed in '1.0.0 changes to this sheet'. Body text and tables still describe 0.5 / PoB-PoE2 0.23.1."
sources:
  - Expert knowledge of PoE2 design (stable concepts)
  - https://poe2db.tw/us/Version_0.5.0 (mirror of official 0.5.0 notes; tier 2; re-fetched 2026-12-05)
  - PoB-PoE2 0.23.1 data (TreeData/0_5 classes and ascendancies; Modules/ConfigOptions.lua resistance penalty; Modules/CalcSetup.lua; Modules/CalcDefence.lua hit/deflect/armour functions; Modules/Data.lua data.misc; Data/Misc.lua constants), re-checked 2026-12-06
  - https://www.pathofexile.com/forum/view-thread/3826682 (official 0.3.0 notes; support gem copy rule removed; quotes re-fetched 2026-12-06; no later reversal found in the sources read)
  - https://www.pathofexile.com/forum/view-thread/3932540 (official 0.5.0 notes thread; Runic Ward text re-fetched 2026-12-06; deflect and leech figures from the poe2db 0.5.0 mirror and PoB code)
  - poe2db.tw /us/Monster_Power, /us/Cast_on_Critical, /us/Fully_Broken_Armour, /us/Crushing_Blows (tier 2), re-fetched 2026-12-06
  - https://pathofexile2.com/news/683 (official 1.0.0 notes, 2026-12-08; tier 1), for the 1.0.0 section only
  - poe2db.tw /us/Projectile, /us/Chain, /us/Fork, /us/Ignite, /us/Bleeding, /us/Poison, /us/Exposure, /us/Accuracy, /us/Deflect, /us/Runic_Ward (tier 2), quotes re-fetched and checked 2026-12-06
---

# PoE2 mechanics cheat-sheet

PoE2 is a different game from PoE1. **Never transfer a PoE1 mechanic without checking.**
After 1.0 launches, verify each section against the 1.0 notes before relying on it.

## 1.0.0 changes to this sheet (official notes, 2026-12-08)

The rest of this file is 0.5 and what PoB-PoE2 0.23.1 computes. In 1.0.0, per the notes
(details in `patch-1.0/mechanics-and-tree.md`):

| Mechanic | 0.5 / PoB 0.23.1 | 1.0.0 |
|---|---|---|
| Poison | 2 s; limit 1 unless raised | 4 s base; **Necrotic Poison** doesn't count towards the limit; gas clouds apply one Necrotic Poison while the target stays in them |
| Bleed | 15% of the hit per second, 5 s | 30% per second; 8 s on monsters (players and minions unchanged) |
| Ignite | 4 s | 5 s; Wildfire-style spreading every 0.5 s (was 1 s) |
| Exposure | −20% | −30% unless specified |
| Critical Weakness | +1% base crit per stack, 4 s, 20 stacks | +1% **total** crit per stack (ignores % increases), 8 s, 10 stacks |
| Fully Broken Armour / Sundered | 20% / +20% increased physical damage taken, 12 s | 25% / +25%, 15 s |
| Impale | 60 stacks | 20 stacks, easier to apply; extracting from a poisoned target explodes |
| Freeze, Pin consumption | once | rares twice, uniques three times before the effect ends |
| Withered | 5% increased chaos damage taken | 5% increased damage over time taken, up to 10 stacks |
| Charm slots | up to 3 | up to 6 |
| Arcane Surge | 4 s | 8 s |
| Volatility | exists | removed |
| Combo | falloff set per skill | always falls off after 6 s |
| Companion revive | 7.5 s | 15 s (other minions 7.5 s) |
| Energy (meta gems) | scales past the ailment threshold | % of ailment threshold capped at 100%, so max base Energy per instance = the target's Power; Cast on Critical lost a hidden energy multiplier |
| Totems | own cooldowns, skill cost free | use your skill's cooldown and can consume your charges or infusions; you pay the cost on each use |
| Skill cooldowns | start on use | most start when the effect begins (interrupts no longer waste them); bypassing a cooldown restarts it |
| Attack time | some skills had Total Attack Time | all now Added Attack Time: global attack speed fully applies |
| Dual wield | inconsistent | skills hitting with both weapons use the average attack speed |
| Tree | crit chance; sources of bleed, poison, impale, armour break, blind, daze; max charges | almost all increased crit chance and all those ailment/debuff sources removed (impale gets new scaling nodes; max-charge +2 notables now +1); 63 jewel sockets behind notables; radius jewels 30% smaller |
| Corrupted Blood | old rules | reworked: extra life loss when taking damage, capped at half maximum life |
| New | – | Decay (chaos debuff), Opening Blows (hits above 65/80/90/95% life for normal/magic/rare/unique), Necrotic Poison, Nightguard (Embrace the Night) |

## How PoE2 differs (concepts)

- **Skill gems**: uncut gems are cut into a chosen skill or support; skills are socketed
  into the skill panel (not gear), and supports go into the skill gem's own sockets.
  Since 0.3.0 the same support can be used on several skills: "We've removed the restriction
  of having one of each support gem per character." "You can use as many copies as you
  like." (official 0.3.0 announcement, tier 1). 0.3.0 also added 40 **Lineage supports**,
  "much more powerful Supports that are only available in Endgame"; whether lineage supports
  have their own copy limit in 0.5 is unverified. A support whose attribute requirement you
  don't meet is disabled on its own (0.3.0), not the whole skill.
- **Spirit**: a resource reserved by persistent buffs (auras, heralds, minions,
  meta/trigger gems). It's a key build budget: count it like mana reservation in PoE1.
- **Weapon sets**: two weapon sets with passives assignable to a set; set-specific stats
  apply only while that set is active.
- **Combat**: dodge roll (no i-frames vs everything; positioning matters), heavier
  emphasis on telegraphed boss attacks, combos and setup/payoff skills.
- **Ailments and build-ups**: freeze, electrocute, heavy stun, pin, daze, armour break
  build up per enemy; thresholds and immunity windows on bosses. Payoffs ("consume
  freeze", "vs armour broken") are central to many builds.
- **Charges**: power/frenzy/endurance charges often generated and consumed by specific
  skills, not passively maintained.
- **Charms** (conditional automatic utility, e.g. against freeze/stun; up to 6 slots in
  1.0.0, was 3) and life/mana flasks that recover over time.
- **Currency**: exalted and divine orbs are the main trade currency (chaos also used);
  poe.ninja reports rates per league.

## Defence (0.5 state, verify for 1.0)

- Resistances: elemental cap 75%; campaign penalty to **elemental** resistances, −10%
  per act up to −60% in endgame (PoB-PoE2 0.23.1 applies it to fire, cold and lightning
  only, not chaos). The 1.0.0 notes do not give the penalty schedule for the new six-act
  campaign without Interludes; check it in game.
- Armour vs physical (and, with modifiers, part of elemental), evasion, **deflection**
  (0.5: chance = 150 × (1 − A / (A + 0.12 × D)), cap 95%; modelled in PoB-PoE2 0.23.1), block, energy shield (recharge nerfed in 0.5), **Runic Ward**
  (new in 0.5), life.
- Leech limited to one instance per resource; hits over 40,000 damage count as 40,000
  for leech (0.5).
- Stun threshold and ailment threshold for the player: real failure points.
- Endgame death costs (limited attempts per map, XP loss) [unverified: not in PoB data; re-check against the 1.0 notes].

## Damage

- Similar building blocks to PoE1 (added/increased/more, crit, penetration, exposure),
  but different numbers, skill structure and support limits. Weapon "+ to skill level"
  mods were reduced in 0.5 (e.g. +Level of all Melee Skills on two-handers: +5 at tier 1,
  previously +7).
- Crit: base from skill/weapon; base critical damage bonus +100% for players in
  PoB-PoE2 0.23.1 (`base_critical_hit_damage_bonus`); check PoE2-specific crit rules in PoB.
- Ailment **chance** for shock/freeze-type build-ups depends on hit damage relative to the
  enemy's ailment threshold; damage-over-time magnitudes are a share of the hit (below).
- Multi-hit: "only one Projectile in the group can hit each target unless otherwise
  specified" (poe2db, 0.5). See `knowledge/principles/hit-counts.md` for the exceptions and
  the skills whose hit limits PoB-PoE2 does not calculate.

## Mechanics confirmed on poe2db (0.5; quotes re-fetched 2026-12-06)

- **Monster Power** drives many effects: "Normal: 1", "Magic: 2", "Rare: 5", "Unique monsters
  always have 20 Power." Glory: "actions taken against enemies will generate Glory equal to the
  monster's Power". Flask and charm charges and warcries also scale with Power. So on-hit/on-kill
  engines behave very differently against a single boss (20) than against packs.
- **Meta gems and Energy**: Cast on Critical "Gains 1 Energy per Power of enemies you Critically
  Hit with Skills", "modified by the percentage of the enemy's Ailment Threshold the Critical Hit
  will deal", and "Triggers all Socketed Spells and loses all Energy on reaching maximum Energy".
  Trigger rate therefore depends on enemy Power and on hit size relative to the enemy's ailment
  threshold, which PoB's trigger-rate maths may not reflect; check the trigger rate PoB assumes.
- **Fully Broken Armour**: "Debuff negates all Armour, and causes increased Physical damage taken
  from Hits except on players." **Crushing Blows**: "Crushing Blows cause a Heavy Stun on enemies
  that are Primed for Stun."
- **Charges** are mostly a resource spent by skills, not a passive bonus (forum explanation,
  tier 4: "They all just get used as a resource to spend on skills"; poe2db Spell Totem:
  "Consume any combination of 3 Power and/or Endurance Charges to raise a Totem"). A build that
  "uses" charges needs a generator and a consumer; check both.

## Numbers as PoB-PoE2 0.23.1 calculates them (0.5)

Source: PoB-PoE2 0.23.1 source code, checked 2026-12-06 (tier 1 for "what PoB computes";
the game may differ where PoB is wrong). Re-check after a PoB-PoE2 release for 1.0.

| Mechanic | PoB-PoE2 0.23.1 |
|---|---|
| Armour | Reduction % = A / (A + 10 × raw hit damage) × 100 (`ArmourRatio = 10`); player cap 90% (`maximum_physical_damage_reduction_%`), monsters 75% |
| Your hit chance | 1.25 × Acc / (Acc + 0.3 × Evasion) × 100, clamped 5–100%; accuracy falls off with distance to −90% at max range (poe2db: no penalty within 2 m, up to 90% less beyond 9 m) |
| Monster hit chance vs your evasion | (1 − 0.95 × Eva / (Eva + 4 × Acc)) × 100, clamped 5–100%; evade cap 95% |
| Deflect | chance = 100 − (Acc / (Acc + 0.12 × Deflection) × 150 − 50), cap 95% (matches the official 0.5.0 formula); a deflected hit takes 40% less damage (`BasePercentDamageDeflected`) |
| Block | base maximum 50%, hard cap 90% |
| Resistances | base maximum 75%, hard cap 90%; campaign penalty −10% per act to −60% in endgame, elemental only |
| Energy shield | recharge 12.5% of max per second (750%/minute) after a 4 s delay (PoB constant; the 0.5 nerf changed passive values, see `current.md`) |
| Runic Ward | regenerates 5% per second (300%/minute); absorbs fatal damage once life reaches 1 (poe2db, 0.5 notes) |
| Leech | effective max hit for leech 40,000; one instance per resource (0.5 notes) |
| Mana regen | 4% of max mana per second base (240%/minute) |
| Crit | base critical damage bonus +100% |
| Charges | maximum 3 frenzy, 3 power, 3 endurance; 15 s duration |
| Curses | 1 curse and 1 mark per enemy by default |
| Ailment caps | 1 ignite, 1 bleed, 1 poison, 1 shock, 1 chill on an enemy by default (items and passives raise poison and others) |
| Ignite | 20% of the hit's fire damage per second, 4 s (poe2db: "calculated using the final damage dealt by the Hit, but not any modifiers on the target"; re-igniting with the same skill use replaces the old ignite) |
| Bleed | 15% of pre-mitigation physical hit damage per second, 5 s; ×2 while the target moves or when aggravated |
| Poison | 20% of pre-mitigation physical + chaos hit damage per second, 2 s; bypasses energy shield; needs an explicit poison chance |
| Shock | base magnitude 20% increased damage taken, 8 s on monsters (4 s on players) |
| Chill | base 30%, max 50%; 8 s on monsters (2 s on players) |
| Freeze / Electrocute | build-up meters; freeze 4 s on monsters (2 s on players), electrocute 5 s (2 s on players) |
| Exposure | −20% to the element's resistance for 4 s; can take resistance below 0 (poe2db) |
| Heavy stun | physical and player melee damage each build 50% more heavy stun |
| Player ailment and poise thresholds | 50% of maximum life each, before modifiers |

## Classes and ascendancies

0.5 (PoB-PoE2 0.23.1 tree): Warrior, Ranger, Huntress, Witch, Sorceress, Mercenary, Monk,
Druid. Ascendancies: Ranger (Deadeye, Pathfinder), Huntress (Amazon, Spirit Walker,
Ritualist), Warrior (Titan, Warbringer, Smith of Kitava), Mercenary (Tactician,
Witchhunter, Gemling Legionnaire), Druid (Oracle, Shaman), Witch (Infernalist, Blood
Mage, Lich; PoB also lists an Abyssal Lich variant), Sorceress (Stormweaver,
Chronomancer, Disciple of Varashta), Monk (Martial Artist, Invoker, Acolyte of Chayula).
0.5 added Martial Artist (Monk) and Spirit Walker (Huntress).
**1.0.0 adds Duelist** (Knight; the notes also name Master at Arms but show no tree) **and
Shadow** (Assassin, Infiltrator): 10 classes. New nodes: `patch-1.0/new-ascendancies.md`.
Ascendancy trials: Trial of the Sekhemas (honour), Trial of Chaos (overhauled in 0.5.5).
