---
game: poe2
game_version: "0.5"
pob_version: "0.23.1"
last_verified: 2026-12-06
expires: 2026-12-11 (PoE2 1.0 adds over 120 new bases plus more class bases and rebalances supports; re-derive every table from pob mods once PoB-PoE2 supports 1.0)
notes_checked: "2026-12-08 against the official 1.0.0 notes: banner added; tables are still 0.5 PoB data"
sources:
  - PoB-PoE2 0.23.1 data through poe-agent pob mods --base ... --ilvl 82 (Helix Spear, Critical Wand, Gold Ring, Gold Amulet, Adorned Gloves, Volant Quiver, Ruby/Emerald/Sapphire, Ruby Charm, Ultimate Life Flask) and pob gem "Lightning Arrow"; read 2026-12-06. Tiers are derived by the engine; PoE2 weights are eligibility flags only.
  - Reference weapon DPS computed by PoB-PoE2 0.23.1 (poe-agent pob add-item + pob underbuilt) for the exact items listed, 2026-12-06.
  - Budget tiers, slot priorities and weapon targets are expert judgement, tagged [heuristic, unverified].
---

# PoE2 gear: what to put in each slot

Lower confidence than PoE1: PoE2 changes every patch, and PoB-PoE2 lags (`pob-pitfalls.md`).
**Prefer the engine to this file.**

> **1.0.0 item changes (official notes, 2026-12-08; `patch-1.0/items.md`).** The tables below
> are 0.5 PoB data. In 1.0.0: caster +gem-level mods are **prefixes** with lower maximums (staff
> +4 all spells / +5 to a specific spell tag, wand +3 / +4, focus +1); cast speed mods lower; ring fire/cold/lightning/chaos
> damage (T1 35-40%) and amulet spell damage (T1 39-45%) mods higher; martial-weapon crit is a **local increase** (57-66% at tier
> 1, not +5% flat); gloves roll crit chance, not crit damage; two-handed martial weapons (quarterstaves,
> two-hand maces, crossbows) roughly 1.3× one-handers (was roughly 1.4×) and two-hand physical
> and elemental added damage mods about 9% lower; quivers lose the Cremating, Entombing and Electrocuting
> added-elemental attack mods and bow damage tops at 41-45%; body armour life tier 1 +225-250; jewels lose crit chance, weapon- and skill-type-specific
> crit damage and bleed/poison/blind/daze/incision chance (generic crit damage rolls on all jewels), radius jewels 30% smaller; charm slots up to 6 (was 3) but belt implicits
> +1-2 (was +1-3), and new flask-charge prefixes; runes in wands and staves much stronger; item
> quality cap 50%. Staff, wand and focus damage prefixes now give *more* damage
> of their type instead of *increased*; the notes say those values are not final (generally lower,
> mostly at high tiers) and new suffixes for these bases are still to come. Re-read the pools with `pob mods` once PoB-PoE2 supports 1.0.

| Need | Command |
|---|---|
| Mod pool, tiers and ranges for a base | `poe-agent pob mods --base "<base>" --ilvl 82 [--type prefix\|suffix] [--search "<text>"] --game poe2` (no bench crafts, no desecrated pool in PoB-PoE2 data) |
| Which stats PoB values most in a slot | `poe-agent pob trade-query --slot "<slot>" -s <s>` (`weights` list) |
| Effect of a candidate item | `poe-agent pob what-if item <file> --slot "<slot>" -s <s>` |
| Weapon numbers, empty slots and sockets | `poe-agent pob underbuilt -s <s>` |
| Prices | poe.ninja covers currency, runes, soul cores, essences, gems, not uniques or rares: use trade links (`market trade-url`, `pob trade-query`) |

Item text format: `knowledge/principles/item-text.md` (rune and desecrated lines included).

## Budget tiers [heuristic, unverified, 0.5]

| Tier | What the rares look like |
|---|---|
| **Starter** | Life/ES + resists; one or two damage mods at T5–T6; cheap uniques; runes in sockets |
| **Mid** | T2–T3 key mods, a weapon that clearly beats starter, +skill levels where the slot offers them |
| **Endgame** | T1 key mods, desecrated/omen-crafted items, best runes or soul cores, chase uniques only when `what-if` justifies them |

At every tier: resists capped after the campaign penalty, attribute requirements met, enough
Spirit for the planned buffs and minions, movement speed on boots.

## Per-slot templates by archetype

| Slot | Attack | Spell | DoT / ailment | Minion |
|---|---|---|---|---|
| Weapon | Local % phys or flat elemental, flat phys, attack speed, crit chance, **+levels of Melee/Projectile skills**: the biggest DPS item | +levels of <element> spell skills, spell damage, cast speed, crit, "gain % as extra" | +levels, ailment magnitude, element % | +minion levels, Spirit (sceptre) |
| Off-hand | Quiver (flat added, bow damage %, crit), shield, or second weapon | Focus (ES, spell mods) | Focus | Focus/shield, Spirit |
| Helmet, body, boots | Life/ES/armour/evasion, resists; boots movement speed | Same | Same | Same; Spirit on body if offered |
| Gloves | Flat added to attacks, attack speed, crit damage, +2 melee skills, life/res | Life/ES/res | Life/res | Life/res |
| Amulet | +3 Melee/Projectile skills (T1), crit, life, Spirit; anoint | +3 spell skills, spell damage, cast speed, ES | +levels | +3 minion skills, Spirit |
| Rings | Flat added to attacks, accuracy, attack speed, life/res | Spell damage, cast speed, +1 spell skills, life/res | Element %, life/res | Minion damage/life |
| Belt | Life/res, charm slots, flask recovery | Same | Same | Same |
| Jewels | Attack/weapon/projectile/melee damage, attack speed, crit, penetration | Spell/element damage, cast speed, crit | Ailment magnitude, element % | Minion damage/life |

## Damage mods per slot by budget tier

From PoB-PoE2 0.23.1 data (`pob mods --ilvl 82`). Starter / mid / endgame ≈ T5–T6 / T3 / T1
(mapping [heuristic, unverified]).

**Spear (Helix Spear)**, other martial weapons are similar:

| Mod (prefix/suffix) | Starter | Mid | Endgame |
|---|---|---|---|
| % increased Physical Damage (P) | 65–84% | 135–154% | 170–179% |
| Hybrid % phys + accuracy (P) | 25–34% / +47–72 | 55–64% / +124–149 | 75–79% / +175–200 |
| Adds # to # Physical Damage (P) | 8–12 to 14–21 | 16–24 to 28–42 | 26–39 to 44–66 |
| Adds # to # Fire Damage (P) | 13–19 to 21–29 (T7) | 47–59 to 74–97 | 88–101 to 133–154 |
| Adds # to # Lightning Damage (P) | 1–2 to 36–52 (T7) | 1–8 to 111–152 | 1–12 to 202–234 |
| % increased Attack Speed (S) | 11–13% | 20–22% | 26–28% |
| +% to Critical Hit Chance (S, local) | +1.51–2.1% | +3.11–3.8% | +4.41–5% |
| +# to Level of all Projectile / Melee Skills (S) | – | +2 | +4 (item level 81) |

**Wand (Critical Wand)**: spell damage 45–54% / 75–89% / 105–119%; +# to Level of all
<element> Spell Skills +2 / +3 / +5; cast speed 17–20% / 25–28% / 33–35%; gain 16–18% / 22–24% /
28–30% of damage as extra <element>.

**Other slots**:

| Slot | Mod | Starter | Mid | Endgame |
|---|---|---|---|---|
| Ring / gloves / quiver | Adds # to # Physical Damage to Attacks (P) | 4–6 to 8–11 | 7–11 to 14–20 | 12–19 to 22–32 |
| Ring / gloves / quiver | Adds # to # Fire damage to Attacks (P) | 9–11 to 14–17 | 13–19 to 27–32 | 25–29 to 37–45 |
| Ring | % increased Spell Damage (P) | 14–17% | 26–29% | 35–39% |
| Ring | % increased Cast Speed (S) | 13–15% | 16–18% | 22–24% |
| Gloves / quiver | % increased Attack Speed (S) | – | 8–10% | 14–16% |
| Gloves | +2 to Level of all Melee Skills (S) | | | one tier, level 41 |
| Amulet | +# to Level of all Spell / Melee / Projectile / Minion Skills (S) | +1 | +1 to +2 | +3 (level 75) |
| Amulet | % increased Critical Damage Bonus (S) | 15–19% | 25–29% | 35–39% |
| Amulet | +# to Spirit (P) | +34–37 | +38–42 | +47–50 |
| Quiver | % increased Damage with Bow Skills (P) | 21–30% | 37–42% | 51–59% |

## Weapons for attack builds

PoE2 attacks take base damage from the weapon, and **skill levels matter more than in PoE1**:
PoB-PoE2 lists Lightning Arrow at 80% of base attack damage at level 1, 250% at 20 and 262% at
21 (`pob gem "Lightning Arrow" --game poe2 --levels 1,20,21`). So "+levels of Projectile/Melee
skills" on weapon, amulet, gloves and quiver are major damage mods, unlike PoE1 attack builds.

### Reference weapons (PoB-PoE2 0.23.1 calc, quality 20, 2026-12-06)

| Item | Mods | APS | Weapon DPS |
|---|---|---|---|
| Helix Spear, starter | 75% phys, adds 10–18 phys, 12% AS | 1.79 | 251 phys |
| Helix Spear, mid | 145% phys, adds 20–35 phys, 21% AS, +3.5% crit | 1.94 | 457 phys |
| Helix Spear, endgame | 175% phys, 77% phys + 188 acc, adds 32–55 phys, 27% AS, +4.7% crit | 2.03 | 823 phys |
| Helix Spear, flat elemental endgame | adds 94–143 fire, 76–116 cold, 6–218 lightning, 27% AS | 2.03 | 791 total (663 ele) |

### Weapon targets by stage [heuristic, unverified, 0.5; void in 1.0: base damage and speeds changed]

| Stage | One-handed martial weapon |
|---|---|
| End of campaign | ~200+ weapon DPS |
| Early endgame maps, starter budget | ~250–400 |
| Level 90+, mid budget | ~450–600, plus +levels on the weapon or amulet |
| Level 90+, endgame budget | ~750+ and +3/+4 levels |

Two-handed weapons and crossbows run higher; bows depend on quiver and skill levels. Measure
candidates with `pob what-if item` rather than trusting the table.

## Jewels

- Fill every allocated jewel socket (`underbuilt` counts empty ones). Slot name `"Jewel <nodeId>"`.
- Ruby (str), Emerald (dex), Sapphire (int) carry single-tier mods, e.g. 5–15% increased
  attack/projectile/melee/element damage, 6–16% damage with <weapon>, 2–4% attack or cast speed,
  6–16% / 10–20% crit chance / crit damage for attacks, `Damage Penetrates (5-10)% <element>
  Resistance`, 10–20% increased maximum ES (Sapphire).
- `pob mods --base "Emerald" --ilvl 82 --game poe2` lists the full pool.

## Anoint (amulet)

`underbuilt` flags a missing anoint on PoE2 too. Rank candidates with
`pob power --kind notable --metric dps --sort total` (an upper bound: it includes path nodes),
then check `Allocates <Notable> (enchant)` on a copy of the current amulet (every other line
identical) with `pob what-if item`.
[unverified: which notables can be anointed in 0.5 and what the distilled emotions cost; check
poe2db before recommending.]

## Flasks and charms

- Two flask slots: life and mana. Check mana sustain (`validate` flags cost above regen).
  Recovery mods: `pob mods --base "Ultimate Life Flask" --game poe2`.
- Charms trigger on a condition (freeze, stun, ignite...) and the belt sets how many you can
  equip. `underbuilt` counts flasks only, not charms: check charm slots by hand. Charm mods
  (`pob mods --base "Ruby Charm"`) include guard, life/mana on use and duration.
- Flasks added through the engine start inactive in PoB (numbers are the flasks-off floor);
  `pob flask --slot "Flask N"` switches one on.

## Rares or uniques?

Same rule as PoE1: uniques when they enable the build or are cheap and strong early; rares
where the build needs many specific stats. Measure both with `pob what-if item`. Price PoE2
uniques with trade links (poe.ninja's PoE2 economy API doesn't list them).
