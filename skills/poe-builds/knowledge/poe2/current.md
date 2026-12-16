---
game: poe2
game_version: "0.5.5h live until 1.0.0 launches 2026-12-11; this file describes 1.0.0 from the official notes"
leagues: "Conquerors of Wraeclast (1.0, from 2026-12-11; SC, HC and SSF); Standard and Hardcore. Early Access league character creation closed with 1.0"
pob_support: "PoB-PoE2 0.26.0 (2026-12-14): 1.0 tree (from 0.25.0) and 1.0 skills, supports and wording. Still no Shade echoes, Lethal Venom/Necrotic Poison stacking or Herald of Chayula Decay explosions (checked 2026-12-16)"
last_verified: 2026-12-11
notes_checked: "1.0.0 notes read in full on 2026-12-08, including the 'Updates for 8th December' log"
expires: "When GGG amends the 1.0.0 notes or posts 1.0 hotfixes; when PoB-PoE2 ships a 1.0 release"
sources:
  - https://pathofexile2.com/news/683 (official 1.0.0 patch notes, posted 2026-12-08, with an update log; tier 1). Per-topic digests in `patch-1.0/`
  - https://www.pathofexile.com/forum/view-thread/4013917 (official 1.0 press release, 2026-11-11; tier 1)
  - https://poe2db.tw/us/Version_1.0.0 (2026-12-03 compilation of GGG interviews; tier 3; only for claims the notes don't cover)
  - poe-agent version-check 2026-12-08 (PoB-PoE2 latest tag v0.23.1; poe.ninja lists only Standard and Hardcore for PoE2)
  - poe-agent version-check 2026-12-11 (PoB-PoE2 v0.24.0, still 0.5 data; dev branch commit be5bcfb adds the 1.0 tree)
  - "PoB-PoE2 v0.26.0 (2026-12-14) pinned 2026-12-16"
  - "Official hotfix and 1.0.0b posts plus What We Are Working On (2026-12-15), read 2026-12-16: see patch-1.0/launch-week.md"
  - "Official passive tree, pathofexile2.com/game/passive-skill-tree (data: /internal-api/content/game-passive-skill-tree), read 2026-12-11; tier 1"
  - "1.0.0 notes update logs for 10/12/26 and 11/12/26 (NZT), read 2026-12-11; tier 1"
---

# PoE2: current state (1.0.0 "Full Release", launching 2026-12-11)

> **PoB-PoE2 0.26.0 models 1.0** (tree, skills, supports). It does not model Shade echoes,
> Lethal Venom/Necrotic Poison stacking or Herald of Chayula's Decay explosions; judge those from
> the skill text. Launch-week patches, announced changes and community signals:
> `patch-1.0/launch-week.md`.

Detail per topic, paraphrased from the notes (a script checked each line's quote and numbers
against the notes; a sample was read by hand):
`patch-1.0/mechanics-and-tree.md`, `ascendancies.md`, `new-ascendancies.md`, `skills.md`,
`supports.md`, `uniques.md`, `items.md`, `endgame-and-fixes.md`. Read the file for the build's
skills and items before giving 1.0 advice.

## What 1.0.0 changes for builds (official notes, tier 1)

**Release and league**
- Acts 5 and 6 added; Interludes removed (their content moved elsewhere). Over 120 new bases.
- League **Conquerors of Wraeclast**: recruit troops, a faction stronghold, castles with a
  crafting material that replaces unwanted mods with **random fractured mods**; commanders who
  run maps for you; a global faction war over 100+ castles. SC, HC and SSF versions.
- Early Access characters stay accessible, but Early Access league character creation closed.
- Existing characters got a **free passive tree refund**; multi-choice ascendancy nodes must be
  re-selected.

**New classes**: Duelist (Knight; the notes also list "New Ascendancy: The Master at Arms" but
show no tree, and the November press release said it would come later, so check in game) and
Shadow (Assassin, Infiltrator), each with 20+ new skills and new bases (swords, daggers,
traps). Knight, Assassin and Infiltrator nodes: `patch-1.0/new-ascendancies.md` (transcribed
from the notes' images). The notes only name the new skills:
- Duelist: Arcane Parry, Blade Conduit, Blade Plunge, Bloodied Blade, Charged Slash, Cyclone,
  Earthrend, Echoing Strikes, Engage, Eviscerate, Gladiator's Prowess, Haemorrhage, Intimidate,
  Perforate, Rain of Steel, Rending Dash, Sand Scour, Sandblast, Seething Metal, Slicing Winds,
  Shock and Awe, Skewer, Worldcutter.
- Shadow: Blade of Night, Blade Vortex, Cloak of Darkness, Cluster Trap, Cobra Lash, Concussive
  Trap, Contingency Plan, Detonate, Duplicity, Eclipse, Electrocution Trap, Ethereal Knives, Fire
  Trap, Freezing Trap, Grim Bargain, Jagged Edge, Nightmare, Null Trap, Pestilent Volley, Poison
  Trap, Scrap Collector, Shadow Assault, Shadow Extraction, Shroud, Viper's Bite, Viper Strike,
  Weaver's Trap, Whirling Blades, Whispers of the Damned.
- Others: Molten Forge (mace), Blood Rage (spear), Spirits of Solerai (Sorceress persistent),
  Soul Extraction (occult), Soul Rend (on the new Rending Staff base).

**Passive tree**
- 63 jewel sockets, now behind notables, off the attribute highways; passive-radius jewels
  (uniques included) have 30% smaller radius.
- **Removed from the tree:** almost all increased critical hit chance; sources of bleed,
  poison and incision; armour break, blind, daze and impale; maximum charges except the
  former +2 notables (now +1).
- Flask nodes multiplied about 2× to 2.5× (most mana flask recovery nodes 25%, was 10%; life
  20%, was 10%; charge gain 0.25/s, was 0.1);
  "during flask effect" bonuses now last a fixed duration.
- New keystones: Emergency Aid, Trarthan Ingenuity (grenades with any main-hand martial weapon, cost 10
  mana flask charges), Arcane Archery (wand with a bow), Withering Disintegration, Indomitable
  Will (mana instead of ES for stun/ailment threshold), Embrace the Night (no Spirit;
  Nightguard). Pain Attunement and Unwavering Stance reworked; Dance with Death removed (11/12/26 update).

**Ailments and debuffs**
- Poison: base duration 4 s (was 2); new **Necrotic Poison** doesn't count towards the poison
  limit; gas clouds apply one Necrotic Poison that stays on the target while it is in the cloud. Poison I-III supports
  removed; poison chance gone from jewels and corruptions.
- Bleed: magnitude 30% of pre-mitigation physical hit damage per second (was 15%); 8 s on
  monsters (was 5). Bleed I-IV supports removed; bleed chance gone from jewels and several
  other mod pools.
- Ignite: 5 s (was 4). Exposure: −30% resistance (was −20%). Fully Broken Armour: 25% increased
  physical damage taken (was 20%), armour break 15 s.
- **Critical Weakness**: +1% to *total* crit chance per stack (was base), 8 s, max 10 stacks
  (was 20).
- Freeze and Pin can be consumed several times (rares twice, uniques three times).
- Impale: limit 20 stacks (was 60), easier to apply. Withered: 5% increased damage over time
  taken, up to 10 stacks. Corrupted Blood reworked. New **Decay** debuff for chaos skills.
- **Volatility removed** entirely; the Volatility and Catharsis supports are deleted on login.

**Supports**: 82 new support entries (including Elemental Penetration, which replaces the removed Fire, Cold
and Lightning Penetration supports: existing gems are converted) and 38 removed entries (among them
Bleed, Poison, Armour Break, Pin II/III, Inexorable/Pinpoint Critical, Volatility). Check every
support in a build against `patch-1.0/supports.md`. Supports no longer assume attacks hit
(Hollow Form and trap throwing lose many supports). Gems can be reshaped back to uncut gems for
gold (Hooded One).

**Crit**: tree crit chance removed, Critical Weakness weaker, crit chance gone from jewels,
martial weapon crit mods are now *local increased* crit (57-66% at tier 1), gloves can roll crit
chance and lost crit damage. Energy from skills that scale with the enemy's Ailment
Threshold: base Energy per instance is capped at the target's Monster Power. Cast on Critical
lost a hidden multiplier that gave extra energy. Expect crit builds and CoC loops
to lose a lot.

**Casters**: +gem-level mods are now prefixes and smaller (staff all-spell +4, was +6; staff
+5 to a specific spell tag, was +7; wand +3 all / +4 tag, was +4/+5; focus +1, was +2); cast speed mods lower. Staff, wand and
focus damage prefixes now give *more* damage of their type instead of *increased*; the notes say
those values are not final and will generally be lower, mostly at high tiers, and new suffixes for
these bases are still to be announced. Ring
fire/cold/lightning/chaos damage (T1 35-40%, was 27-30%) and amulet spell damage (T1 39-45%) mods
higher; runes in wands and staves much stronger.

**Attacks**: Total Attack Time replaced by Added Attack Time on every skill that had it (slams,
leaps, Escape Shot, Spiral Volley and others), so global attack speed now fully applies; two-handed
martial weapons (quarterstaves, two-hand maces, crossbows) roughly 1.3× one-handed (was roughly
1.4×) and two-hand physical and elemental added damage mods about 9% lower; many base attack speeds changed; quivers can no longer roll the
Cremating, Entombing and Electrocuting added-elemental attack mods, and bow damage on quivers
tops at 41-45% (was 51-58%); crossbow skills reworked. Spark projectiles (and Twisters) fired at the same
time can hit the same target at most once per 1 s (was 0.66 s), and Twister's damage fell (65-171%, was 80-232%). Item quality
cap 50% (was 40%).

**Minions**: a bug fix cuts Spectre and Tamed Beast spell and flat-attack damage by about 25% /
55% / 70% at gem level 10 / 20 / 30 (a second fix significantly offsets it for high-power attackers:
Quadrilla +100%, Mighty Silverfist +363% added damage); companions
revive after 15 s (others 7.5 s); Archon of Undeath now only for Undead minions (25% more Undead
Minion Damage); Infernal Hound no longer a
companion.

**Defence and utility**: up to 6 charm slots (max was 3; belt implicits +1-2, was +1-3); Arcane Surge 8 s;
body armour life T1 +225-250 (was 200-214); Stone runes add ailment threshold; Witchhunter's
Sorcery Ward capped at 5,000 (was 32,000).

**Totems**: you pay the totem's skill cost on every use, and totems use your skill's cooldown.

**Ascendancies**: reworks or large changes for Infernalist (Covenants, Demon Magus, hound
command), Blood Mage (Dominate, Exsanguinate, Blood Reservoir), Acolyte of Chayula (Keeper of
the Flame companion, Herald of the Dreamer, Unravelling choices) and Invoker (Elemental
Expression is an attack); all 78 of Gemling Legionnaire's listed quality effects changed (many
reduced, often halved; many replaced by other effects, often damage or area, a few by attack speed;
three raised: Frostflame Nova, Skyfall, Herald of Blood);
Pathfinder concoctions buffed; Martial Artist and Witchhunter nerfed. `patch-1.0/ascendancies.md`.

**Endgame**: the Core Atlas tree is rebuilt (75 points to fill), points only from maps with icons in
the fortress or quest objectives; league pinnacle bosses give 3 points in their own atlas tree (was
6; Expedition unchanged); some maps can now be failed
(no retry on death).

## Pre-launch claims checked against the notes

| Claim (source) | Notes say |
|---|---|
| Crit chance gone from the tree (GGG interviews) | Confirmed: "Removed almost all sources of increased Critical Hit chance" |
| "60 something" jewel sockets | Confirmed: 63 |
| No masteries, no life nodes on the tree | Not in the notes (tree data pending): still tier 3 |
| Bleed support removed; bleed 8 s | Confirmed (8 s on monsters only; magnitude doubled to 30%) |
| Poison duration "probably 6 s" | **Wrong: 4 s**. One gas-cloud poison per target and Necrotic Poison stacking freely: confirmed |
| Gemling nerf | Confirmed in effect: most of the 78 Advanced Thaumaturgy quality effects listed were reduced or replaced with different effects; a few rose (Frostflame Nova, Skyfall, Herald of Blood) |
| Master of Arms after launch (press release) | Wrong: the notes' 2026-12-10 update added its tree images, and the official 1.0 tree has its nodes |
| Reworks of Infernalist, Blood Mage, Acolyte, Mercenary | Infernalist, Blood Mage, Acolyte: confirmed large reworks. Mercenary: Gemling's 78 quality effects changed, Witchhunter's Sorcery Ward cap 32,000 → 5,000, smaller Tactician changes |
| Up to 6 charm slots | Confirmed |
| Maces lose fixed attack times | Confirmed in general: Total Attack Time removed from all skills |
| Atlas tree about 70 nodes | 75 points to fully allocate |
| Death Recap | Confirmed ("Added the new Death Recap UI") |
| No free respec | Existing characters got a free tree refund at launch; later respec rules not stated |
| Traps count as attacks and leech; Aftershocks per damage type | Throwing a trap is named as an attack that doesn't hit (many supports stop applying); trap leech and per-type aftershocks are not in the notes. All slam aftershock chance is now Surpassing |

## Meta and prices

- No 1.0 meta yet. After launch, read the poe.ninja PoE2 builds page (browser) from the first
  days, with the caveats in `knowledge/principles/ladder-data.md`. Early meta follows guides
  and streamers, not proven power.
- On 2026-12-08 poe.ninja lists only **Standard and Hardcore** for PoE2, so market commands
  default to Standard. Pass `--league` once the Conquerors of Wraeclast economy appears.

## History (0.5)

- 0.5 "Return of the Ancients" (2026-05-29), league Runes of Aldur: Runic Ward, deflect formula
  change, ES recharge nerf, leech capped at one instance per resource and 40,000 damage, weapon
  +skill-level mods reduced, Martial Artist and Spirit Walker, Mageblood.
- 0.5.5 Forbidden Rites event (2026-09-04), last patch 0.5.5h (2026-11-17).

## Notes updates after 8 December (read 2026-12-11)

The notes gained "Updates for 10/12/26" and "Updates for 11/12/26" (NZT) logs. Build-relevant:
- Extracting Impale from a Poisoned target: the explosion now deals 20% of the Impale's stored
  damage (was 100% in the 8 December text) and inflicts Festering Wounds (+2% effect of Poison per
  stack, 4 s, up to 20 stacks).
- The Dance with Death keystone was removed (not moved to the Duelist area as first written).
- Master at Arms tree images added; new uniques Ako's Answer, Echo of Kalandra (was Iter Exilium),
  Silver Wolves Heirloom (was Domhan's Despair); Redblade Banner and The Fallen Formation reworked;
  Fairgraves' Curse, Original Sin and Sunsplinter rebalanced.
- New supports Sand and Death and Sin's Lament (lineage); Acidic Concoction (Pathfinder) now turns
  poison Necrotic; Elemental Storm (Stormweaver) 20% more damage; crossbow mana costs listed;
  caster weapon "more Spell Damage" prefix values and new caster suffixes are now final in the notes.
- Several bow, crossbow, spear and quarterstaff implicits replaced (new items only).
