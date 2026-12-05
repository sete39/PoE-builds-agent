---
game: poe1
game_version: "3.30"
league: "Covens of Umbra (poe.ninja id: Covens)"
league_start: 2026-11-13 (tier 3 sources agree; the official notes mirror gives no date)
pob_support: "PoB 2.68.0 (2026-11-17) added league support; pinned 2.69.0 (2026-11-24 per its CHANGELOG)"
last_verified: 2026-12-05
sources:
  - https://poedb.tw/us/Version_3.30.0 (mirror of official 3.30 patch notes; tier 2)
  - https://poedb.tw/us/Version_3.29.0 (mirror of official 3.29 patch notes; tier 2)
  - https://patchbot.io/games/path-of-exile/articles/2419-3300e-patch-notes (hotfix 3.30.0e)
  - https://patchbot.io/games/path-of-exile/articles/2188-content-update-3300-path-of-exile-covens-of-umbra (mirror of official 3.30.0 notes; fetched 2026-12-05)
  - https://mobalytics.gg/poe/guides/3-30-patch-notes-covens-of-umbra (league start date; tier 3)
  - PoB 2.69.0 data (CHANGELOG.md release dates and Covens support; Mageblood unique text)
  - poe.ninja economy API (prices, re-checked 2026-12-05 via poe-agent market price)
---

# PoE1: current state (3.30 Covens of Umbra)

Volatile. Re-verify when `poe-agent version-check` shows a new league or patch.

## League mechanic

Disrupt the Covenites' rituals and choose a Fate for the boss (harder fight, more reward).
Bosses empowered by Fates drop Viscera, placed on your own Wickerman for a piece of the
boss's power. PoB supports the Wickerman in the Items tab (since 2.68.0). **Treat
Wickerman power as league-only** [unverified: the notes don't say whether it carries into
Standard]: don't assume it in builds meant for later or for Standard.

## Systemic changes in 3.30 (matter for builds and budgets)

- **Scarabs removed**, replaced by **Threads** (up to 8 per map, 10 league types). Atlas
  tree reworked (150 points, start at the centre and head outwards). 31 maps added back,
  31 removed.
- **Item generation overhaul**: item rarity on monsters/chests now selects which drop
  pools can roll; rare/magic monster mods and Delirium fog no longer add item quantity
  and map quantity was replaced by Atlas Drops; new Item Tiers 2–5 (not in Ruthless);
  some bases need high tiers (e.g. Stygian Vise needs Tier 5, Steel Ring Tier 3+); many
  fractured-item sources removed (Legion, Ritual, Heist, Blight, Delirium, Delve,
  Incursion). **Old price and crafting intuition is unreliable**; check prices and
  research crafting methods.
- **Crafting**: new bench options to lock 1 prefix or 1 suffix (1 Divine Orb) or 2
  prefixes or 2 suffixes (2 Divine Orbs), alongside full prefix/suffix locks (4 Divine
  Orbs plus 1 Sacred Orb on weapons, 4 Blessed Orbs on armour/quivers, 8 Exalted Orbs on
  jewellery); Orbs of Chance much rarer but much more
  likely to make uniques (no longer sold by vendors); Delirium Orbs now reforge rare maps
  instead of enchanting them.
- **Atziri** moved into the Temple of Atzoatl; Mirages appear in map areas (core);
  Harvest encounters are no longer in a separate subarea.

## Balance highlights (3.30)

Light balance patch:
- Trickster buffed (Heartstopper 75% less DoT; action speed floor 105%).
- Pathfinder flask notables changed (e.g. Master Surgeon now 50% less Life Flask Recovery
  Rate; Master Alchemist removes ailments on flask use); Warden adjusted (e.g. Enduring
  Suffusion 50% less Mana Burn Rate).
- Winter Orb (2 projectiles at all levels, previously 2–3) and Flame/Stone Golem buffs
  nerfed; Flame Link buffed (36–54 added fire at gem level 1, previously 23–35).
- Atziri's Acuity lost Vaal Pact; Shavronne's Wrappings changed (lost 10% faster start of
  ES recharge, gained 20–30% of damage taken recouped as ES); Shadowstitch changed
  [unverified: the mirror's new attribute range looks garbled]; Ralakesh's Impatience now
  has −1 to maximum Power, Endurance or Frenzy charges.
- Mercenaries nerfed: lower attack damage scaling at high levels (up to 20% less attack
  damage at level 83); −30% to all resistances in level 46–67 areas, −60% in level 68+
  areas and hideouts.

## Carried over from 3.29 (Curse of the Allflame) and still relevant

- **Sockets**: any gem fits any socket; matching colour gives +10% quality.
- **Reflect map mods replaced by Thorns on rare monsters** (red tier: 800 physical /
  1,500 elemental per hit, mitigable).
- **Mercenaries core** (from Act 3); Luminary (Scion) ascendancy permanently hires up to
  three (one active in combat) with editable gear.
- Avoid-all-hits is additive with type-specific avoidance.
- Non-Spectre minions no longer pause while attacking (a DPS gain for them).
- New single-element keystones (Bitter Frost, Roiling Tempest, Voracious Flame).
- Cast while Channelling changed (triggers every 0.4–0.32 s at gem levels 1–20); passive
  tree cost reduction converted to cost efficiency.
- Life-stacking pieces nerfed (e.g. Rathpith Globe 3% spell damage per 100 life, from 5%).
- Non-unique Synthesised items no longer obtainable (except by corrupting Synthesis
  uniques into rares).
- Bench: reroll one mod (8 chaos) or three mods (3 chaos) on rares.

## Prices snapshot (poe.ninja, league Covens, 2026-12-05)

Divine ≈ 108 chaos (currency overview `chaosEquivalent`) [unverified: poe.ninja's item
overview implies ≈189, see below]. Mageblood by flask count: 2 ≈ 59 div, 3 ≈ 166,
4 ≈ 297, 5 ≈ 2,100 (Foulborn versions priced separately). PoB's Mageblood rolls (2-4)
flasks, so the 5-flask variant comes from outside the normal roll [unverified: how].
Headhunter ≈ 105 div, Nimis ≈ 179 div. poe.ninja's item `divine` values imply about 189
chaos per divine, not 108, so convert units with care and quote what poe.ninja shows.
Re-check with `poe-agent market price` before quoting.

## Meta

Not verified from poe.ninja ladder data yet (pages need a browser). Secondary sources
(tier 4) mention Luminary, Lightning Arrow Deadeye and Earthshatter Berserker as popular.
**Verify via the poe.ninja builds page before stating meta.**

## Unverified

- Exact patch that introduced Mageblood flask-count variants on poe.ninja, and the source
  of 5-flask Magebloods.
- Hotfix details after 3.30.0e (not re-checked 2026-12-05).
- Why poe.ninja's item divine values and its currency rate disagree (2026-12-05).
