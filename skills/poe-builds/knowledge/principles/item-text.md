---
game: both
game_version: "PoE1 3.30 (PoB 2.69.0), PoE2 0.5 (PoB-PoE2 0.23.1)"
last_verified: 2026-12-06
sources:
  - Checked with poe-agent pob add-item, pob what-if item, pob view and pob underbuilt on both games (2026-12-06). Every example below was loaded and its parsed mod kinds read back.
---

# Item text for `pob add-item` and `pob what-if item`

Both commands take item text from a file or `-` (stdin). Two formats parse. Use whichever is
easier; mix them freely across items. **Always check the result** (last section).

## Format 1: Path of Building's own format

```
Rarity: RARE
Test Loop
Two-Stone Ring
Item Level: 84
Implicits: 1
+15% to Cold and Lightning Resistances
+60 to maximum Life
+40% to Fire Resistance
+38% to Cold Resistance
Adds 7 to 14 Physical Damage to Attacks
```

- Line order: `Rarity:`, name, base (rares and uniques; magic and normal items have one name
  line), optional property lines, `Implicits: N`, then exactly N implicit lines, then the
  explicit lines.
- `Implicits: N` is parsed. The first N lines after it become implicits and the rest
  explicits. A wrong count shifts lines between the two: with `Implicits: 2` above,
  `+60 to maximum Life` becomes an implicit. With no `Implicits:` line, every mod is an explicit.
- Line prefixes mark the mod type: `{crafted}`, `{fractured}`, `{enchant}` (put enchants
  inside the implicit count, e.g. `{enchant}Allocates Acuity` for an anoint), and on PoE2
  `{rune}` (inside the implicit count) and `{desecrated}`. All were checked as input.
- Property lines: `Quality: 20`, an influence line such as `Shaper Item` or `Hunter Item`
  (before `Item Level:`), and `Corrupted` as the last line.
- A roll range such as `(20-24)% increased ...` is kept as a range and PoB uses the middle
  roll (`{range:0.5}`). Write a number when you want a specific roll, or prefix the line with
  `{range:1}` for the top roll (`{range:0}` for the bottom).

## Format 2: in-game copy (Ctrl+C)

```
Item Class: Rings
Rarity: Rare
Gale Coil
Two-Stone Ring
--------
Requirements:
Level: 70
--------
Item Level: 84
--------
+14% to Fire and Lightning Resistances (implicit)
--------
+68 to maximum Life
+42% to Cold Resistance (fractured)
Adds 8 to 15 Physical Damage to Attacks
+35% to Lightning Resistance
+25 to Dexterity (crafted)
--------
Shaper Item
--------
Corrupted
```

- `--------` separates blocks. Suffixes mark the mod type: `(implicit)`, `(crafted)`,
  `(fractured)`, `(enchant)`, and on PoE2 `(rune)` and `(desecrated)`.
- An anoint in this format: `Allocates Acuity (enchant)` in its own block before the
  implicit. It parses as an enchant with `anoint: true`.
- PoE2 example that parsed (rune and desecrated lines):

```
Item Class: Foci
Rarity: Rare
Grim Ward
Hallowed Focus
--------
Item Level: 80
--------
+10% to Fire Resistance (rune)
+120 to maximum Energy Shield
+80 to maximum Life
+30% to Cold Resistance (desecrated)
```

## What `add-item` changes on its own

- **Quality is set to 20** on items that take quality (PoB's `NormaliseQuality`), and
  weapons and armour get default sockets. Weapon DPS numbers include that quality.
- **Base implicits are not added from the base name.** A rare with no implicit line has no
  implicit. Write it yourself. To read a base's implicit from PoB's data:
  `poe-agent pob lua 'return data.itemBases["Jewelled Foil"].implicit' -s <session>`
  (prints `+25% to Global Critical Strike Multiplier`).
- Base damage, attack speed, crit and armour/evasion/ES come from the base name, so the base
  line must match PoB's base name exactly (`pob data "<base>" --kind base`).
- Magic items (flasks too): PoB finds the base inside the name line
  (`Experimenter's Quicksilver Flask of the Rainbow` → Quicksilver Flask), but the affix
  names give **no mods**. Write each mod as its own line under the name, e.g.
  `38% increased Duration` and `19% additional Elemental Resistances during Effect`.
- Flasks added this way are **not active** in PoB, so they add nothing to DPS or defences and
  the audit shows no flask assumption. Your numbers are the flasks-off floor; say so, and
  tell the person to tick the flasks they keep up in PoB.

## Uniques

Don't write unique text from memory. Take PoB's own text:

```
poe-agent pob unique "Lioneye's Glare" --game poe1     # variants, which lines are legacy, roll ranges
poe-agent pob data "Lioneye's Glare" --kind unique --game poe1 --full   # "raw": PoB's item text
```

- Save the `raw` field to a file and pass it to `add-item` as it is (a `Rarity: UNIQUE` first
  line is optional). PoB selects the **last variant** (normally `Current`) and middle rolls.
- To pick another variant, add `Selected Variant: N` after the `Variant:` lines (N counts
  from 1 in their order). Lines of other variants show as `inactive: true` in `pob view`.
- Check `legacy` in `pob unique`: `Pre x.y.z` variants exist only on old items (Standard).
  Don't put a legacy variant in a build for a current league.

## Rare item checklist

- At most 3 prefixes and 3 suffixes (plus crafted mods within those limits). `pob mods
  --base "<base>" --ilvl N` shows which family is a prefix or suffix.
- Every roll inside a tier range that `pob mods` lists for that base and item level.
- The budget decides the tiers (see `knowledge/<game>/gear.md`). A starter-budget item with
  six T1 mods is fiction.

## Check the result

1. `add-item` prints `unsupported_lines`: lines PoB did not understand and **ignores in every
   calculation**. Fix the wording (copy it from `pob mods` or `pob unique`) or remove the line.
   An unparsed enchant shows here too.
2. `poe-agent pob view` lists every item with `mods[]`, each with `kind`
   (`implicit`, `explicit`, `crafted`, `fractured`, `enchant`, `rune`, `desecrated`), flags
   such as `anoint`, `unsupported` and `inactive`, and `corrupted` on the item. Check that the
   implicit count and the crafted/fractured marks came out as intended. The influence line
   stays in the item's `raw` text.
3. `poe-agent pob audit` and `pob view` also list `unsupported_item_lines` for the whole build.
4. Before you equip, `poe-agent pob what-if item <file> --slot "<slot>"` shows the stat delta
   without changing the build.
