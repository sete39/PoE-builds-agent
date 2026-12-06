---
game: poe1
game_version: "3.30"
pob_version: "2.69.0"
last_verified: 2026-12-06
sources:
  - PoB 2.69.0 data through poe-agent pob mods --base ... --ilvl 86 (mod families, tiers, ranges, required levels), pob mods --base "Quicksilver Flask", pob gem; read 2026-12-06. Tiers are derived by the engine (PoB stores none).
  - Reference weapon DPS computed by PoB 2.69.0 (poe-agent pob add-item + pob underbuilt) for the exact items listed, 2026-12-06.
  - Budget tiers, slot priorities and weapon targets are expert judgement, tagged [heuristic, unverified].
---

# PoE1 gear: what to put in each slot

Use this to fill every slot of a build with a plausible item at the stated budget. **Prefer
the engine to this file**: it knows the exact build.

| Need | Command |
|---|---|
| Mod pool, tiers and ranges for a base | `poe-agent pob mods --base "<base>" --ilvl 86 [--type prefix\|suffix] [--search "<text>"] [--influence hunter] [--craft] --game poe1` |
| Which stats PoB values most in a slot, for this build | `poe-agent pob trade-query --slot "<slot>" -s <s>` (its `weights` list, highest first) |
| Effect of a candidate item | `poe-agent pob what-if item <file> --slot "<slot>" -s <s>` |
| Weapon numbers and empty slots | `poe-agent pob underbuilt -s <s>` |
| Price | `poe-agent market price "<unique>" --game poe1`; rares: the `trade-query` URL |

Item text format: `knowledge/principles/item-text.md`.

## Budget tiers [heuristic, unverified, 3.30]

| Tier | Typical spend | What the rares look like |
|---|---|---|
| **Starter** | chaos to a few divines | Life + resists first; one or two damage mods per item at T4–T6; self-crafted or cheap trade rares; cheap build-enabling uniques |
| **Mid** | ~5–30 divines | Life + resists at T2–T3 plus the slot's key damage mods at T2–T3; a crafted or bought weapon that clearly beats starter; core uniques |
| **Endgame** | 30+ divines | T1–T2 key mods, influenced or eldritch mods, fractured bases, top-tier weapon; chase uniques only when `what-if` shows they beat a rare |

At **every** tier: elemental resists capped, attribute requirements met, life (or ES) in
almost every armour/jewellery slot, movement speed on boots.

## Per-slot templates by archetype

What to look for, in order. "Life/res" means maximum life plus elemental/chaos resists.
For ES builds swap life for flat + % energy shield on ES bases (helmet, body, gloves, boots,
shield) and on the amulet and belt.

| Slot | Attack (self-hit) | Spell (self-cast) | DoT / ailment | Minion |
|---|---|---|---|---|
| Weapon | Local % phys or flat elemental, flat phys, attack speed, crit (crit builds): **the biggest DPS item** | +gem levels, spell damage, cast speed, crit | +gem levels, DoT multiplier, element % | +minion gem levels (and the minion's own scaling mods) |
| Off-hand / quiver / shield | 1h: second weapon or shield; bow: quiver flat added, bow damage %, crit | Spell damage, +levels, cast speed (focus/shield) | DoT multi, +levels | Minion damage/levels |
| Helmet | Life/res; influenced: socketed support or % damage mods | Life/ES/res; influenced spell mods | Life/res | +2 minion gem levels (base pool) |
| Body | Life/res, the main defence (armour/evasion/ES) | Same | Same | Same |
| Gloves | Flat added damage to attacks, attack speed, life/res | Life/ES/res | Life/res | Life/res |
| Boots | Movement speed, life/res, suppression on dex bases | Same | Same | Same |
| Amulet | +1 to level of all <element/physical> gems or all skill gems, flat added, crit multi, elemental damage with attacks, life; **anoint** | +levels, spell damage, cast speed, crit | DoT multi, +levels | Life/res |
| Rings | Flat added to attacks, elemental damage with attacks, life/res, attack speed | Spell damage via cast speed, life/res | Element %, life/res | Life/res |
| Belt | Life/res, elemental damage with attacks | Life/res | Life/res | Life/res |
| Jewels | % damage of the skill's type/weapon, attack speed, crit multi, life | Spell/element %, cast speed, crit multi, ES or life | DoT multi, element %, life | Minion damage/life |

## Damage mods per slot by budget tier

From PoB 2.69.0 data (`pob mods --ilvl 86`). "Starter / mid / endgame" correspond roughly to
T5–T6 / T3 / T1 (the tier-to-budget mapping is [heuristic, unverified]). Re-run `pob mods` for
the exact base; ranges differ by base and item level.

**One-handed weapon** (Jewelled Foil, Imperial Claw):

| Mod (prefix/suffix) | Starter | Mid | Endgame |
|---|---|---|---|
| % increased Physical Damage (P) | 65–84% | 135–154% | 170–179% |
| Hybrid % phys + accuracy (P) | 25–34% / +47–72 | 55–64% / +124–149 | 75–79% / +175–200 |
| Adds # to # Physical Damage (P) | 8–12 to 17–20 | 16–21 to 32–38 | 22–29 to 45–52 |
| Adds # to # Fire Damage (P) | 17–24 to 35–41 | 59–81 to 120–140 | 89–121 to 180–210 |
| Adds # to # Cold Damage (P) | 16–21 to 31–37 | 54–74 to 108–126 | 81–111 to 163–189 |
| Adds # to # Lightning Damage (P) | 3 to 57–67 | 10–14 to 197–229 | 15–21 to 296–344 |
| % increased Attack Speed (S) | 11–13% | 20–22% | 26–27% |
| % increased Critical Strike Chance (S) | 15–19% | 25–29% | 35–38% |
| +% Global Critical Strike Multiplier (S) | 15–19% | 25–29% | 35–38% |

**Two-handed weapon** (Vaal Axe): % phys and attack speed as above; flat phys 13–17 to 28–32 /
25–33 to 52–61 / 34–47 to 72–84; flat fire 32–44 to 65–76 / 110–150 to 223–260 / 165–225 to
335–390; elemental damage with attack skills 36–51% / 63–71% / 87–100%.
Bows add `+1/+2 to Level of Socketed Bow Gems` (prefix).

**Jewellery and gloves** (attack builds):

| Slot | Mod | Starter | Mid | Endgame |
|---|---|---|---|---|
| Ring | Adds # to # Physical Damage to Attacks (P) | 2–3 to 4–5 | 4–6 to 9–10 | 6–9 to 13–15 |
| Ring | Adds # to # Fire Damage to Attacks (P) | 7–10 to 15–18 | 13–18 to 27–31 | 19–25 to 39–45 |
| Ring | Elemental Damage with Attack Skills (P) | 11–20% | 21–30% | 37–42% |
| Ring | % increased Attack Speed (S) | 5–7% (one tier only) | 5–7% | 5–7% |
| Amulet | Adds # to # Physical Damage to Attacks (P) | 4–6 to 9–10 | 7–10 to 15–18 | 11–15 to 22–26 |
| Amulet | +1 to Level of all <Physical/Fire/Cold/Lightning/Chaos> Skill Gems, or all Skill Gems (P) | – | – | +1 (one tier, item level 75+) |
| Amulet | +% Global Critical Strike Multiplier (S) | 13–19% | 25–29% | 35–38% |
| Amulet | Elemental Damage with Attack Skills (P) | 11–20% | 31–36% | 43–50% |
| Gloves | Adds # to # Fire Damage to Attacks (P) | 3–5 to 7–8 | 7–10 to 15–18 | 11–15 to 23–27 |
| Gloves | % increased Attack Speed (S) | – | 8–10% | 14–16% |
| Quiver | Adds # to # Physical Damage to Attacks (P) | 6–9 to 13–16 | 11–16 to 23–26 | 17–23 to 34–39 |
| Quiver | % increased Damage with Bow Skills (P) | 11–20% | 31–36% | 43–50% |
| Belt | Elemental Damage with Attack Skills (P) | 11–20% | 31–36% | 43–50% |

**Spell builds**: amulet `(23–26)% increased Spell Damage` at T1, cast speed 17–20% (T1);
influenced helmets add `Adds # to # <Element> Damage to Spells` and socketed-support mods
(`pob mods --base "<helmet>" --influence shaper,elder,...`).

**Normal (non-influenced) helmets, body armour and boots have no damage mods** in the base
pool. They carry life, resists and defence; boots carry movement speed (15% starter, 25% mid,
35% endgame tier). Damage on those slots comes from influence, eldritch implicits, enchants or
uniques.

## Weapons for attack builds

Self-cast attacks (Spectral Throw, Lightning Arrow, Cyclone, Tornado Shot...) take their base
damage from the weapon. Weapon base damage, local % physical, local flat added damage and
local attack speed multiply with every other modifier, so **the weapon is usually the largest
single DPS item**. See `archetypes.md` (weapon-skill scaling) for why.

### Reference weapons (PoB 2.69.0 calc, quality 20, 2026-12-06)

These items were built from the tiers above and measured with `pob underbuilt`. They are
calculation results for those exact items, not market prices.

| Item | Mods | APS | Weapon DPS |
|---|---|---|---|
| Jewelled Foil, starter | 75% phys, adds 10–18 phys, 12% AS | 1.79 | 226 phys |
| Jewelled Foil, mid | 145% phys, adds 18–35 phys, 21% AS | 1.94 | 413 phys |
| Jewelled Foil, endgame | 175% phys, 77% phys + 188 acc, adds 25–48 phys, 26% AS | 2.02 | 704 phys |
| Jewelled Foil, flat elemental starter | adds 20–38 fire, 18–34 cold, 12% AS | 1.79 | 197 total (98 phys + 98 ele) |
| Jewelled Foil, flat elemental endgame | adds 105–195 fire, 95–175 cold, 18–320 lightning, 26% AS | 2.02 | 1028 total (917 ele) |
| Vaal Axe, starter | 75% phys, adds 15–30 phys, 12% AS | 1.29 | 437 phys |
| Vaal Axe, mid | 145% phys, adds 29–56 phys, 21% AS | 1.39 | 742 phys |
| Vaal Axe, endgame | 175% phys, 77% phys + 188 acc, adds 40–78 phys, 26% AS | 1.45 | 1212 phys |

`underbuilt`'s `elemental_dps` counts the weapon's local flat elemental damage only; global
mods such as "% increased Elemental Damage with Attack Skills" are not in it.

### Weapon targets by stage [heuristic, unverified, 3.30]

| Stage | One-hander | Two-hander |
|---|---|---|
| End of campaign (~level 68–70) | ~200+ weapon DPS (starter row) | ~400+ |
| Early maps (~level 75–85), starter budget | ~250–350 | ~450–600 |
| Level 90+, mid budget | ~400–550 | ~700–900 |
| Level 90+, endgame budget | ~650+ (phys) or ~900+ (flat elemental) | ~1100+ |

Below the row for the stated stage and budget, the weapon is the first thing to fix. Get
candidates from `pob mods` (crafting targets) and `pob trade-query --slot "Weapon 1"`, then
measure them with `pob what-if item`. A build-enabling unique weapon can have lower weapon DPS
and still win; trust `what-if`, not this table.

## Jewels

- **Fill every allocated jewel socket.** `pob underbuilt` counts empty ones. A tree that paths
  to a socket and leaves it empty is wasted points.
- Rare jewels (Cobalt/Crimson/Viridian, abyss jewels in abyssal sockets) carry up to four
  mods. Typical damage mods in the base pool, one tier each: 14–16% increased <element>/global
  physical damage, 14–16% damage with <weapon>, 6–8% attack speed with <weapon>, 4–6% attack
  speed with one/two-handed melee weapons, 14–18% crit chance with <type>, 15–18% crit multi with
  <type>. Pair two damage mods with life (5–7% increased maximum Life) or, on Cobalt jewels, ES (6–8% increased maximum Energy Shield). Check the pool with
  `pob mods --base "Viridian Jewel" --ilvl 86 --game poe1`.
- Slot name for a tree socket: `--slot "Jewel <nodeId>"` (node id from `pob find-nodes "Jewel Socket"`).
- Cluster jewels: add to a large socket, then `pob clusters` lists their nodes; allocate by id.
- Build-defining uniques (timeless, Watcher's Eye, Forbidden pairs) are endgame; price them.

## Anoint (amulet)

An anoint is a free notable. Every finished PoE1 build should have one (`underbuilt` flags a
missing anoint).

1. Candidates: `poe-agent pob power --kind notable --metric dps --sort total --top 15 -s <s>`
   (use `--metric both` or `ehp` when the build needs defence). The gain includes the path's
   small nodes, so it is an upper bound for the anoint.
2. Measure the real effect: copy the current amulet's text (`pob view`, its `raw`), add only
   the line `Allocates <Notable> (enchant)` (Ctrl+C format) or `{enchant}Allocates <Notable>`
   inside the implicit count (PoB format), keep every other line identical, and run
   `pob what-if item amulet.txt --slot Amulet`. Keep the best.
3. Keystones, masteries, ascendancy and cluster notables can't be anointed, and not every
   notable has an oil recipe [unverified: check the recipe on poewiki before recommending].
   Blight oils cost currency; price the oils for expensive anoints.

## Flasks

`underbuilt` flags no flasks. Five slots. A usual starting set [heuristic]:

1. Life flask (instant or partial-instant recovery) with an ailment-immunity suffix
   (bleed/corrupted blood is the common one).
2. Quicksilver (movement) with an ailment-immunity suffix (freeze/chill or ignite).
3. Defensive: Granite (armour), Jade (evasion), Basalt, Amethyst (chaos res).
4. Offensive or defensive: Diamond (lucky crits), Silver (Onslaught), Sulphur, or a unique
   (Bottled Faith, Dying Sun, Taste of Hate...). `what-if item` on a flask shows only its
   passive effects (PoB doesn't count a newly equipped flask as active), so judge flask value
   by uptime and the build's needs, not by a what-if number.
5. The remaining ailment (shock, poison) or a second recovery flask.

Ailment suffixes from `pob mods --base "Quicksilver Flask"`: `Immunity to Bleeding and
Corrupted Blood`, `Immunity to Freeze and Chill`, `Immunity to Ignite`, `Immunity to Poison`,
`Immunity to Shock` (each with "less Duration"). Write flask mods as lines (item-text.md).
Flasks added through the engine start inactive in PoB, so numbers exclude them until you run
`pob flask --slot "Flask N"`; report flask
uptime honestly (`pob-pitfalls.md`).

## Rares or uniques?

- **Uniques** win when they enable the build (Mageblood, a trigger weapon, a conversion item),
  give a multiplier rares can't (a "more" modifier, extra gem levels), or are cheap and
  strong at starter budget (life + res + a key stat). Check variants and legacy lines with
  `pob unique` and price with `market price`.
- **Rares** win in slots where a build needs many specific stats: weapon for most attack
  builds at mid+ budget, rings, amulet, gloves, boots, and anything that has to cap resists.
- Decide with `pob what-if item` on both options at the same budget, never by habit.
